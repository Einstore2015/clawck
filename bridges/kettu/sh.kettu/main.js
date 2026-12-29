// @ts-check
/// <reference types="@kettuai/plugin-api" />
/** @import { SessionInfo, ActionsViewData, ActionRunRequest } from '@kettuai/plugin-api' */

/** @param {string} deviceUrl */
function buildEndpoint(deviceUrl) {
  const base = deviceUrl.trim().replace(/\/+$/, '')
  return /^https?:\/\/[^/?#\s]+(?:\/[^?#\s]*)?$/i.test(base)
    ? base + '/clawd-cubic/api/status' : null
}

/** @param {string} outcome */
function mapEndedOutcome(outcome) {
  return outcome === 'cancelled' || outcome === 'error' ? outcome : 'done'
}

/** @param {number} nowMs @param {number} prevN */
function nextCounter(nowMs, prevN) {
  const modulus = 0x40000000
  const n = Math.floor(nowMs) % modulus
  return n <= prevN ? (prevN + 1) % modulus : n
}

/** The turn is over, but sub-agents it sent out still work and will bring the agent back. Background commands
 * do not count: a dev server never ends. Nor does a turn that was called off or failed.
 * @param {SessionInfo} session */
function awaitsSubagents({ background, lastTurn }) {
  return (background?.subagents ?? 0) > 0 && !['cancelled', 'failed', 'limit'].includes(lastTurn?.outcome ?? '')
}

/** @param {SessionInfo} session */
function resolveDoing(session) {
  if (typeof session.doing === 'string' && session.doing) return session.doing
  if (session.state === 'awaiting_permission') return 'approval'
  return awaitsSubagents(session) ? 'waiting_background' : null
}

/** @param {unknown} value */
function trimmed(value) {
  if (typeof value !== 'string') return null
  const text = value.trim()
  return text || null
}

/** @param {SessionInfo} session @param {string} [labelMode] */
function resolveLabel(session, labelMode = 'project') {
  if (labelMode === 'title') return trimmed(session.title) ?? trimmed(session.projectName)
  return trimmed(session.projectName)
}

/** @param {SessionInfo} session @param {string} hashedId @param {number} n @param {string} [labelMode] */
function sessionFields(session, hashedId, n, labelMode = 'project') {
  const p = resolveLabel(session, labelMode)
  return { s: hashedId, n, ...(p ? { p } : {}) }
}

/** @param {SessionInfo} session @param {string} hashedId @param {number} nowMs @param {number} n
 * @param {string} [labelMode] */
function buildActivityPayload(session, hashedId, nowMs, n, labelMode = 'project') {
  const doing = resolveDoing(session)
  const { turnStartedAt, plan, background } = session
  const team = background?.subagents
  return {
    ...sessionFields(session, hashedId, n, labelMode),
    ...(doing ? { doing } : {}),
    ...(doing && typeof turnStartedAt === 'number'
      ? { secs: Math.max(0, Math.floor((nowMs - turnStartedAt) / 1000)) } : {}),
    ...(plan && typeof plan.total === 'number' && plan.total > 0
      ? { plan: [Math.max(0, Math.floor(plan.done)), Math.floor(plan.total)] } : {}),
    ...(typeof team === 'number' && team > 0 ? { team: Math.floor(team) } : {}),
  }
}

/** @param {SessionInfo} session @param {string} hashedId @param {string} outcome
 * @param {number} durationMs @param {number} n @param {string} [labelMode] */
function buildEndedPayload(session, hashedId, outcome, durationMs, n, labelMode = 'project') {
  return {
    ...sessionFields(session, hashedId, n, labelMode),
    ended: mapEndedOutcome(outcome),
    ...(Number.isFinite(durationMs) && durationMs >= 0 ? { secs: Math.round(durationMs / 1000) } : {}),
  }
}

/** @param {string} hashedId @param {number} n */
function buildGonePayload(hashedId, n) {
  return { s: hashedId, gone: true, n }
}

Object.assign(exports, {
  buildEndpoint, mapEndedOutcome, nextCounter, resolveDoing, resolveLabel,
  buildActivityPayload, buildEndedPayload, buildGonePayload,
})

/** @typedef {[string, string]} Message */
/** startedAt: when the turn began that sent out sub-agents. What follows, the wait and the turns they bring the agent
 * back for, counts as one with it, until it ends for good. busy, alert: it is at work, and it waits for the user.
 * timer: an update held back for a moment, or the next try of a last word, which retry then sends at once.
 * attempt: the last word on its way; whatever is told after it takes it away, and a failure then counts for nothing.
 * @typedef {{timer?: number, retry?: () => Promise<Message|null>, attempt?: object, busy?: boolean, alert?: boolean,
 *   startedAt?: number, lastSend: number, sent?: Promise<Message|null>, ended?: number|string, hash?: Promise<string>}} Tracking */
/** @type {Map<string, Tracking>} */
const sessions = new Map()
/** @type {Set<Set<string>>} Live events take precedence over pending list snapshots. */
const listing = new Set()
// While a session is active, all active ones are told again this often: the device may have restarted, and it takes a
// session for idle after 20 minutes without a word.
const SWEEP = 30000
// After a failure the next sweep comes sooner, then later and later. Faster if a session waits for the user.
const PROBE = 5000, ALERT_PROBE = 1000, PROBE_MAX = 120000
// After so many failures in a row the device is away, and only the sweep still tells what active sessions do.
const AWAY = 3
// A last word (ended, idle, gone) is not in the next sweep, so it is tried again by itself. 17 minutes in all: then the
// device has soon dropped the session by itself.
const RETRIES = [2000, 4000, 8000, 16000, 32000, 64000, 128000, 256000, 512000]
// The device falls back from done and cancelled to idle after 90 s. A repeat of one it did get would then be a new end,
// and celebrated again, so the last try leaves well before that. From then on a plain idle is sent in its place: it ends
// the work on a device that missed the end, and changes nothing on one that did not.
const END_LIMIT = 80000
let config = { url: '', enabled: false, endpoint: buildEndpoint(''), labelMode: 'project' }
let counter = -1
let failures = 0 // in a row, whatever was sent
let probes = 0 // sweeps since the device last answered
/** @type {{timer: number, at: number}|null} */
let sweep = null
/** @type {Message|null} */
let lastStatus = null

/** @param {Message|null} message */
function report(message) {
  lastStatus = message
  void kettu.call('status.set', message?.join(' / ') ?? null).catch(() => {})
  void kettu.call('views.refresh', { view: 'connection' }).catch(() => {})
}

/** @returns {Message|null} */
function blocked() {
  if (!config.enabled) return ['Sync disabled', '同步已关闭']
  if (!config.url) return ['Enter and save device address in settings', '请在插件设置中输入并保存设备地址']
  if (!config.endpoint) return ['Invalid device address', '设备地址无效']
  return null
}

/** @param {string} id @returns {Tracking} */
function tracking(id) {
  let state = sessions.get(id)
  if (!state) {
    state = { lastSend: -Infinity }
    sessions.set(id, state)
  }
  return state
}

/** @param {Tracking} state */
function cancel(state) {
  if (state.timer !== undefined) clearTimeout(state.timer)
  delete state.timer
  delete state.retry
  delete state.attempt
}

/** @param {Tracking} state @param {string|null} doing */
function mark(state, doing) {
  const alert = doing === 'approval' || doing === 'question'
  if (alert && !state.alert) probes = 0 // worth trying often again, however long the device was away
  state.busy = doing !== null
  state.alert = alert
}

function stopSweep() {
  if (sweep) clearTimeout(sweep.timer)
  sweep = null
}

/** Sets the next sweep, or none if no session is active. One already set for sooner stays, so that a stream of events
 * does not put it off. @param {boolean} [now] */
function planSweep(now = false) {
  const active = [...sessions.values()].filter(state => state.busy)
  if (!active.length || blocked()) return stopSweep()
  const first = active.some(state => state.alert) ? ALERT_PROBE : PROBE
  const delay = now ? 0 : failures ? Math.min(first * 2 ** probes, PROBE_MAX) : SWEEP
  const at = Date.now() + delay
  if (sweep && sweep.at <= at) return
  stopSweep()
  sweep = { at, timer: setTimeout(() => {
    sweep = null
    if (listing.size) return // the sync under way sets the next one
    if (failures) probes++
    void syncRunningSessions()
  }, delay) }
}

/** Keeps count of what got through. Logs the first failure of a row only. @param {string|null} failure */
function settle(failure) {
  if (failure !== null) {
    if (failures++ === 0) console.error('[clawd-cubic] send failed:', failure)
    return
  }
  const back = failures >= AWAY
  failures = probes = 0
  if (!back) return
  console.log('[clawd-cubic] device is back')
  for (const state of [...sessions.values()]) void state.retry?.()
  if (!listing.size) planSweep(true)
}

async function loadSettings() {
  const old = config
  try {
    const [address, enabled, mode] = await Promise.all([
      kettu.call('settings.get', 'deviceUrl'),
      kettu.call('settings.get', 'enabled'),
      kettu.call('settings.get', 'labelMode'),
    ])
    const url = String(address).trim()
    const on = enabled === true
    const labelMode = mode === 'title' ? 'title' : 'project'
    if (config.url === url && config.enabled === on && config.labelMode === labelMode) return
    config = { url, enabled: on, endpoint: buildEndpoint(url), labelMode }
  } catch {
    config = { url: '', enabled: false, endpoint: null, labelMode: 'project' }
  }
  await clearDevice(old)
  report(blocked())
}

/** Closes on the device what was sent under the old settings. Stops at the first failure: the device is not there.
 * @param {typeof config} old */
async function clearDevice(old) {
  const tracked = [...sessions]
  stopSweep()
  failures = probes = 0
  sessions.forEach(cancel)
  sessions.clear()
  for (const [id, state] of tracked) {
    if (!state.sent) continue
    await state.sent
    if (await forward(id, state, buildGonePayload, old)) return
  }
}

/** @param {(n: number) => Promise<object>} makePayload @param {typeof config} [target]
 * @returns {Promise<Message|null>} */
async function send(makePayload, target = config) {
  const current = target === config
  if (!target.endpoint || !target.enabled) return blocked()
  counter = nextCounter(Date.now(), counter)
  /** @type {Message|null} */
  let error = null
  /** @type {string|null} */
  let failure = null
  try {
    const payload = await makePayload(counter)
    if (current && target !== config) return ['Settings changed', '设置已更改']
    const { status } = await kettu.call('network.fetch', target.endpoint, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify(payload),
      timeoutMs: 2000,
    })
    if (!(status >= 200 && status < 300)) {
      failure = 'HTTP ' + status
      error = [failure, failure]
    }
  } catch (err) {
    failure = err instanceof Error ? err.message : String(err)
    error = /only https|not allowed|custom/i.test(failure)
      ? ['Save device address in plugin settings to allow LAN HTTP.', '请在插件设置中保存设备地址以允许局域网 HTTP。']
      : ['Send failed. Check device connection.', '发送失败，请检查设备连接。']
  }
  if (target === config) {
    report(error ?? ['Status sent', '状态已发送'])
    settle(failure)
  }
  return error
}

/** @param {string} id @param {Tracking} state @param {(hash:string, n:number) => object} build
 * @param {typeof config} [target] */
function forward(id, state, build, target) {
  state.lastSend = Date.now()
  return state.sent = send(async n => {
    state.hash ??= kettu.call('crypto.sha256', { data: id }).then(result => result.hex.slice(0, 12))
    try {
      return build(await state.hash, n)
    } catch (error) {
      delete state.hash
      throw error
    }
  }, target)
}

/** Sends the last word on a session, for now or for good, and tries again until it gets through or something newer is
 * told. Each try has a counter of its own: the device takes one that lags by more than a minute for new.
 * @param {string} id @param {Tracking} state @param {(hash:string, n:number) => object} build
 * @param {(hash:string, n:number) => object} [late] what to send in its place, with tries of its own, once END_LIMIT is up */
function conclude(id, state, build, late) {
  const first = Date.now()
  let tries = 0
  /** @returns {Promise<Message|null>} */
  const attempt = async () => {
    cancel(state)
    if (late && Date.now() - first >= END_LIMIT) return conclude(id, state, late) // also if the computer slept meanwhile
    const mine = state.attempt = {}
    const error = await forward(id, state, build)
    if (state.attempt !== mine) return error
    delete state.attempt
    const wait = RETRIES[tries++]
    if (error && wait !== undefined) {
      state.retry = attempt
      state.timer = setTimeout(() => void attempt(), late ? Math.min(wait, Math.max(0, first + END_LIMIT - Date.now())) : wait)
    } else if (build === buildGonePayload) {
      sessions.delete(id)
    }
    return error
  }
  return attempt()
}

/** @param {SessionInfo} session @param {Tracking} state */
async function activity(session, state) {
  const doing = resolveDoing(session)
  const { lastTurn } = session
  if (doing === null) delete state.startedAt
  // for a wait that was already on when the script was loaded
  else if (lastTurn && awaitsSubagents(session)) state.startedAt ??= lastTurn.endedAt - (lastTurn.durationMs ?? 0)
  const whole = { ...session, turnStartedAt: state.startedAt ?? session.turnStartedAt }
  mark(state, doing)
  /** @param {string} hash @param {number} n */
  const build = (hash, n) => buildActivityPayload(whole, hash, Date.now(), n, config.labelMode)
  if (doing === null) return conclude(session.id, state, build)
  const error = await forward(session.id, state, build)
  planSweep() // makes up for this one if it failed
  return error
}

/** Tells the device how every active session stands, one after the other. Stops at the first failure: the device is not
 * there, and the next sweep tries again.
 * @returns {Promise<{count:number, error:Message|null}>} */
async function syncRunningSessions() {
  const target = config
  const unavailable = blocked()
  if (unavailable) return { count: 0, error: unavailable }
  const changed = new Set()
  listing.add(changed)
  try {
    const result = await kettu.call('sessions.list', { limit: 50 })
    if (target !== config) return { count: 0, error: ['Settings changed', '设置已更改'] }
    const active = result.sessions.filter(s => s.origin === 'user' && resolveDoing(s) && !changed.has(s.id))
    const ids = new Set(active.map(s => s.id))
    for (const [id, state] of sessions) if (!ids.has(id) && !changed.has(id)) mark(state, null)
    for (const s of active) mark(tracking(s.id), resolveDoing(s))
    let count = 0
    // The latest changed is first in the list, and the device prefers to show the one it heard of last.
    for (const s of active.reverse()) {
      if (changed.has(s.id)) continue
      const state = tracking(s.id)
      cancel(state)
      delete state.ended
      const error = await activity(s, state)
      if (target !== config) return { count, error: ['Settings changed', '设置已更改'] }
      if (error) return { count, error }
      count++
    }
    return { count, error: null }
  } catch {
    /** @type {Message} */
    const error = ['Session sync failed', '会话同步失败']
    if (target === config) report(error)
    return { count: 0, error }
  } finally {
    listing.delete(changed)
    planSweep()
  }
}

/** @param {SessionInfo} session */
async function accept(session) {
  if (session.origin !== 'user') return false
  await ready
  listing.forEach(changed => changed.add(session.id))
  return !blocked()
}

kettu.on('session.activityChanged', async ({ session }) => {
  if (session.archived || !await accept(session)) return
  const state = tracking(session.id)
  const doing = resolveDoing(session)
  const busy = doing !== null
  if (busy) delete state.ended
  else if (state.ended !== undefined) return

  cancel(state)
  mark(state, doing)
  planSweep()
  if (busy && !state.alert && failures >= AWAY) return
  const delay = Math.max(busy ? 0 : 600, state.lastSend + 1000 - Date.now())
  if (delay === 0) {
    await activity(session, state)
  } else {
    state.timer = setTimeout(() => {
      delete state.timer
      void activity(session, state)
    }, delay)
  }
})

kettu.on('session.turnEnded', async ({ session, outcome, durationMs }) => {
  if (session.archived || !await accept(session)) return
  const state = tracking(session.id)
  if (mapEndedOutcome(outcome) === 'done' && awaitsSubagents(session)) {
    cancel(state)
    state.startedAt ??= Date.now() - Math.max(0, durationMs || 0)
    await activity({ ...session, doing: 'waiting_background' }, state)
    return
  }
  const key = session.lastTurn?.endedAt ?? session.turnStartedAt ?? 'ended'
  // Sub-agents that report back can leave an empty turn of a few ms behind the real one: it must not replace how long that took.
  if (state.ended === key || state.ended !== undefined && mapEndedOutcome(outcome) === 'done') return
  state.ended = key
  mark(state, null)
  planSweep()
  const took = state.startedAt === undefined ? durationMs : Date.now() - state.startedAt
  delete state.startedAt
  await conclude(session.id, state, (hash, n) => buildEndedPayload(session, hash, outcome, took, n, config.labelMode),
    mapEndedOutcome(outcome) === 'error' ? undefined : (hash, n) => sessionFields(session, hash, n, config.labelMode))
})

kettu.on('session.renamed', async ({ session }) => {
  if (resolveDoing(session) === null) return
  await ready
  if (config.labelMode !== 'title') return
  if (!await accept(session)) return
  const state = tracking(session.id)
  cancel(state)
  delete state.ended
  await activity(session, state)
})

kettu.on('session.archived', async ({ session }) => {
  if (!await accept(session)) return
  const { lastSend, hash } = tracking(session.id)
  cancel(tracking(session.id))
  sessions.set(session.id, { lastSend, hash }) // still known, so that it can be tried again, but with no past
  planSweep()
  await conclude(session.id, tracking(session.id), buildGonePayload)
})

kettu.on('settings.changed', async () => {
  ready = ready.then(loadSettings)
  await ready
  report(blocked() ?? lastStatus)
  await syncRunningSessions()
})

kettu.on('view.data', async ({ view, locale = 'en' }) => {
  if (view !== 'connection') return
  await ready
  const zh = locale.startsWith('zh')
  const status = blocked() ?? lastStatus ?? ['No status sent yet', '尚未发送状态']
  const enabled = config.enabled ? ['Sync enabled', '同步已开启'] : ['Sync disabled', '同步已关闭']
  const i = zh ? 1 : 0
  /** @type {ActionsViewData} */
  const data = {
    text: [enabled[i], config.url.slice(0, 400), status[i]].join('\n'),
    actions: [
      { id: 'test', label: zh ? '发一条试试' : 'Send test status' },
      { id: 'sync', label: zh ? '立即同步' : 'Sync active sessions' },
    ],
  }
  return data
})

/** @param {ActionRunRequest} request */
async function runAction({ action, locale = 'en' }) {
  await ready
  const zh = locale.startsWith('zh')
  if (action === 'test') {
    const error = await send(async n => ({ s: 'kettu-test', p: 'Kettu', ended: 'done', secs: 5, n }))
    return error ? { error: error[zh ? 1 : 0] } : { notice: zh ? '测试状态已发送' : 'Test status sent' }
  }
  if (action === 'sync') {
    const { count, error } = await syncRunningSessions()
    if (error) return { error: error[zh ? 1 : 0] }
    return { notice: zh ? '已同步 ' + count + ' 个会话' : 'Sessions synced: ' + count }
  }
}

kettu.on('view.action', request => request.view === 'connection' ? runAction(request) : undefined)
kettu.on('action.run', runAction)

let ready = loadSettings()
void ready.then(syncRunningSessions)
