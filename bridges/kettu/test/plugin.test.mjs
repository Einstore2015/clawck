import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import path from 'node:path'
import test from 'node:test'
import { loadPlugin } from '@kettuai/plugin-api/testing'

const root = path.resolve(import.meta.dirname, '..')
const deviceUrl = 'http://192.168.1.42'
const session = { id: 'private-id', origin: 'user', doing: 'read', projectName: 'Cube' }
const hash = createHash('sha256').update(session.id).digest('hex').slice(0, 12)
const idle = { ...session, doing: null }
const end = { session: idle, outcome: 'end_turn', durationMs: 2500 }
const activity = (plugin, doing) => plugin.emit('session.activityChanged', { session: { ...session, doing } })
const load = (options = {}) => loadPlugin(root, {
  now: 10000, settings: { deviceUrl }, fetch: () => ({ status: 204 }), ...options,
})
const plain = value => JSON.parse(JSON.stringify(value))

test('normalizes HTTP addresses and increments the device counter safely', () => {
  const { buildEndpoint, nextCounter } = load().exports
  assert.equal(buildEndpoint(' https://cube.local/// '), 'https://cube.local/clawd-cubic/api/status')
  assert.equal(buildEndpoint('file:///device'), null)
  assert.equal(nextCounter(100.9, 100), 101)
  assert.equal(nextCounter(0x40000000, 0x3fffffff), 0)
})

test('activity uses an allowlist, approval fallback and whole counts', () => {
  const { buildActivityPayload, resolveDoing } = load().exports
  const busy = { ...idle, state: 'awaiting_permission', title: 'secret', turnStartedAt: 1200,
    activity: { title: 'private', detail: 'private' }, plan: { done: 2.5, total: 4, step: 'secret' },
    background: { subagents: 3 } }
  assert.equal(resolveDoing(idle), null)
  assert.deepEqual(plain(buildActivityPayload(busy, hash, 4800, 1)),
    { s: hash, p: 'Cube', doing: 'approval', secs: 3, plan: [2, 4], team: 3, n: 1 })
  assert.deepEqual(plain(buildActivityPayload({}, hash, 0, 2)), { s: hash, n: 2 })
})

test('maps terminal states and omits invalid durations', () => {
  const { mapEndedOutcome, buildEndedPayload, buildGonePayload } = load().exports
  assert.equal(mapEndedOutcome('refusal'), 'done')
  assert.equal(mapEndedOutcome('cancelled'), 'cancelled')
  assert.deepEqual(plain(buildEndedPayload(session, hash, 'error', -1, 4)),
    { s: hash, p: 'Cube', ended: 'error', n: 4 })
  assert.deepEqual(plain(buildGonePayload(hash, 5)), { s: hash, gone: true, n: 5 })
})

test('backfills only busy user sessions and hashes their IDs', async () => {
  const plugin = load({ sessions: [session, { ...idle, id: 'b' }, { ...session, id: 'c', origin: 'subagent' }] })
  await plugin.advance(0)
  assert.deepEqual(plugin.requests.map(r => r.body), [{ s: hash, p: 'Cube', doing: 'read', n: 10000 }])
  const reply = await plugin.hook('view.action', { view: 'connection', action: 'sync', locale: 'zh-CN' })
  assert.match(reply.notice, /1 个会话/)
})

test('ignores non-user live events', async () => {
  const plugin = load()
  for (const event of ['activityChanged', 'turnEnded', 'archived']) {
    await plugin.emit('session.' + event, { ...end, session: { ...session, origin: 'subagent' } })
  }
  assert.equal(plugin.requests.length, 0)
})

test('sends immediately then sends the latest phase at one second', async () => {
  const plugin = load()
  await activity(plugin, 'read')
  await plugin.advance(250)
  await activity(plugin, 'edit')
  await activity(plugin, 'writing')
  await plugin.advance(749)
  assert.equal(plugin.requests.length, 1)
  await plugin.advance(1)
  assert.deepEqual(plugin.requests.map(r => r.body.doing), ['read', 'writing'])
})

test('turn end cancels deferred idle and suppresses duplicates until busy again', async () => {
  const plugin = load()
  await activity(plugin, null)
  await plugin.advance(599)
  assert.equal(plugin.requests.length, 0)
  await plugin.emit('session.turnEnded', end)
  await plugin.emit('session.turnEnded', end)
  await activity(plugin, null)
  await plugin.advance(1000)
  assert.deepEqual(plugin.requests.map(r => r.body), [{ s: hash, p: 'Cube', ended: 'done', secs: 3, n: 10599 }])
  await activity(plugin, 'read')
  await plugin.emit('session.turnEnded', end)
  assert.equal(plugin.requests.length, 3)
})

const crew = { ...idle, background: { commands: 0, subagents: 2 } }

test('a turn that leaves sub-agents at work is not over until they are', async () => {
  const plugin = load()
  await activity(plugin, 'read')
  await plugin.advance(1000)
  await plugin.emit('session.turnEnded', { ...end, session: crew })
  await plugin.emit('session.activityChanged', { session: { ...crew, background: { subagents: 1 } } })
  await plugin.advance(1000)
  await activity(plugin, 'writing')
  await plugin.advance(1000)
  await plugin.emit('session.turnEnded', end)
  assert.deepEqual(plugin.requests.map(r => [r.body.doing ?? r.body.ended, r.body.team]),
    [['read', undefined], ['waiting_background', 2], ['waiting_background', 1], ['writing', undefined], ['done', undefined]])
})

test('the wait for sub-agents counts as part of the turn, and the next turn starts anew', async () => {
  const plugin = load({ now: 1000000 })
  const at = (doing, turnStartedAt) => plugin.emit('session.activityChanged', { session: { ...session, doing, turnStartedAt } })
  await plugin.emit('session.turnEnded', { ...end, session: crew, durationMs: 30000 })
  await plugin.advance(300000)
  await at('writing', 1300000)
  await plugin.advance(10000)
  await plugin.emit('session.turnEnded', { ...end, durationMs: 10000 })
  await plugin.advance(5000)
  await at('read', 1315000)
  await plugin.advance(5000)
  await plugin.emit('session.turnEnded', { ...end, durationMs: 5000 })
  assert.deepEqual(plugin.requests.map(r => [r.body.doing ?? r.body.ended, r.body.secs]),
    [['waiting_background', 30], ['writing', 330], ['done', 340], ['read', 0], ['done', 5]])
})

test('an empty turn right after the real end changes nothing, unless it failed', async () => {
  const plugin = load({ now: 1000000 })
  const last = (endedAt, durationMs) => ({ ...idle, lastTurn: { outcome: 'end_turn', endedAt, durationMs } })
  await plugin.emit('session.turnEnded', { ...end, session: crew, durationMs: 48000 })
  await plugin.advance(25000)
  await activity(plugin, 'writing')
  await plugin.emit('session.turnEnded', { session: last(1025000, 2159), outcome: 'end_turn', durationMs: 2159 })
  await plugin.emit('session.turnEnded', { session: last(1025010, 2), outcome: 'end_turn', durationMs: 2 })
  assert.deepEqual(plugin.requests.map(r => [r.body.doing ?? r.body.ended, r.body.secs]),
    [['waiting_background', 48], ['writing', 73], ['done', 73]])
  await plugin.emit('session.turnEnded', { session: last(1025020, 2), outcome: 'error', durationMs: 2 })
  assert.equal(plugin.requests.at(-1).body.ended, 'error')
})

test('a wait that goes quiet is forgotten, and one found at the start counts from its turn', async () => {
  const waiting = { ...crew, lastTurn: { outcome: 'end_turn', endedAt: 990000, durationMs: 40000 } }
  const plugin = load({ now: 1000000, sessions: [waiting] })
  await plugin.advance(0)
  assert.equal(plugin.requests[0].body.secs, 50)
  await activity(plugin, null)
  await plugin.advance(1000)
  await plugin.emit('session.turnEnded', { ...end, durationMs: 2000 })
  assert.equal(plugin.requests.at(-1).body.secs, 2)
})

test('a turn called off or failed is over, whatever still runs, and so is one with only a command left', async () => {
  for (const [outcome, last] of [['cancelled', 'cancelled'], ['error', 'failed'], ['error', 'limit']]) {
    const plugin = load()
    const session = { ...crew, lastTurn: { outcome: last, endedAt: 9000 } }
    await plugin.emit('session.turnEnded', { ...end, session, outcome })
    await plugin.emit('session.activityChanged', { session })
    await plugin.advance(2000)
    assert.deepEqual(plugin.requests.map(r => r.body.ended), [outcome])
  }
  const plugin = load()
  await plugin.emit('session.turnEnded', { ...end, session: { ...idle, background: { commands: 1, subagents: 0 } } })
  assert.deepEqual(plugin.requests.map(r => r.body.ended), ['done'])
})

test('archive cancels the trailing update and sends gone', async () => {
  const plugin = load()
  await activity(plugin, 'read')
  await activity(plugin, 'edit')
  await plugin.emit('session.archived', { session })
  await plugin.advance(1500)
  assert.deepEqual(plugin.requests.map(r => r.body.gone), [undefined, true])
  await change(plugin, 'enabled', false) // nothing left to close
  assert.equal(plugin.requests.length, 2)
})

test('Search test posts a synthetic status with the device timeout', async () => {
  const plugin = load()
  const reply = await plugin.hook('action.run', { action: 'test', locale: 'en' })
  assert.ok(reply.notice)
  const [req] = plugin.requests
  assert.equal(req.url, deviceUrl + '/clawd-cubic/api/status')
  assert.equal(req.method, 'POST')
  assert.equal(req.headers['content-type'], 'application/json')
  assert.equal(req.timeoutMs, 2000)
  assert.deepEqual(req.body, { s: 'kettu-test', p: 'Kettu', ended: 'done', secs: 5, n: 10000 })
})

test('connection reports offline and HTTP errors without retrying', async () => {
  let offline = true
  const plugin = load({ fetch: () => {
    if (offline) throw new Error('offline')
    return { status: 503 }
  } })
  const request = { view: 'connection', action: 'test', locale: 'zh-CN' }
  assert.match((await plugin.hook('view.action', request)).error, /失败/)
  offline = false
  assert.match((await plugin.hook('view.action', request)).error, /503/)
  await plugin.advance(3000)
  assert.match((await plugin.hook('view.data', request)).text, /503/)
  assert.equal(plugin.requests.length, 2)
})

test('disabled sync blocks startup and events until re-enabled', async () => {
  const plugin = load({ settings: { deviceUrl, enabled: false }, sessions: [session] })
  await activity(plugin, 'edit')
  await plugin.advance(1000)
  assert.equal(plugin.requests.length, 0)
  plugin.setSetting('enabled', true)
  await plugin.emit('settings.changed', { key: 'enabled', value: true, secret: false })
  assert.equal(plugin.requests.length, 1)
})

test('resolveLabel picks project name or session title with fallback', () => {
  const { resolveLabel, buildActivityPayload, buildEndedPayload } = load().exports
  const titled = { ...session, title: '  Fix OTA  ', projectName: ' Cube ' }
  assert.equal(resolveLabel(titled, 'project'), 'Cube')
  assert.equal(resolveLabel(titled, 'title'), 'Fix OTA')
  assert.equal(resolveLabel({ ...session, title: '   ' }, 'title'), 'Cube')
  assert.equal(resolveLabel({ ...session, title: null, projectName: '  ' }, 'title'), null)
  assert.equal(plain(buildActivityPayload(titled, hash, 0, 1, 'title')).p, 'Fix OTA')
  assert.equal(plain(buildEndedPayload(titled, hash, 'end_turn', 1000, 2, 'title')).p, 'Fix OTA')
})

test('session.renamed forwards busy sessions only in title mode', async () => {
  const projectMode = load()
  await projectMode.emit('session.renamed', { session: { ...session, title: 'Renamed' }, previous: null })
  assert.equal(projectMode.requests.length, 0)

  const titleMode = load({ settings: { deviceUrl, labelMode: 'title' } })
  await titleMode.emit('session.renamed', { session: { ...idle, title: 'Idle Title' }, previous: null })
  assert.equal(titleMode.requests.length, 0)
  await titleMode.emit('session.renamed', { session: { ...session, title: 'Fix OTA' }, previous: null })
  assert.deepEqual(titleMode.requests.map(r => r.body.p), ['Fix OTA'])
})

test('changing labelMode refreshes active sessions with the new label', async () => {
  const titled = { ...session, title: 'Fix OTA' }
  const plugin = load({ sessions: [titled] })
  await plugin.advance(0)
  assert.deepEqual(plugin.requests.map(r => r.body.p), ['Cube'])
  plugin.setSetting('labelMode', 'title')
  await plugin.emit('settings.changed', { key: 'labelMode', value: 'title', secret: false })
  assert.deepEqual(plugin.requests.map(r => r.body.gone ? 'gone' : r.body.p), ['Cube', 'gone', 'Fix OTA'])
  const counters = plugin.requests.map(r => r.body.n)
  assert.deepEqual(counters, [...counters].sort((a, b) => a - b))
})

const change = (plugin, key, value) => {
  plugin.setSetting(key, value)
  return plugin.emit('settings.changed', { key, value, secret: false })
}

test('turning sync off closes finished and busy sessions on the device', async () => {
  const plugin = load()
  await plugin.emit('session.turnEnded', { ...end, outcome: 'error' })
  await plugin.emit('session.activityChanged', { session: { ...session, id: 'b' } })
  await plugin.emit('session.activityChanged', { session: { ...session, id: 'b', doing: 'edit' } })
  const sent = plugin.requests.map(r => r.body.s)
  assert.equal(sent.length, 2)
  await change(plugin, 'enabled', false)
  assert.deepEqual(plugin.requests.slice(2).map(r => [r.body.s, r.body.gone]), sent.map(s => [s, true]))
  await plugin.advance(2000)
  await change(plugin, 'enabled', false)
  assert.equal(plugin.requests.length, 4)
  assert.match((await plugin.hook('view.data', { view: 'connection', locale: 'en' })).text, /Sync disabled$/)
})

test('a device that does not answer is asked to close only once', async () => {
  let offline = false
  const plugin = load({ fetch: () => {
    if (offline) throw new Error('offline')
    return { status: 204 }
  } })
  for (const id of ['a', 'b', 'c']) await plugin.emit('session.activityChanged', { session: { ...session, id } })
  offline = true
  await change(plugin, 'enabled', false)
  assert.equal(plugin.requests.length, 4)
})

/** What package/claude.lua keeps of a session: old counters are dropped, a turn is celebrated as it becomes done, done
 * falls back to idle after 90 s, and a busy session nobody speaks of after 20 minutes. link: 'up', 'down' (nothing gets
 * there) or 'mute' (it gets there, the answer does not come back). */
function cube(...sessions) {
  const seen = new Map()
  const device = { link: 'up', cheers: 0, log: [], lists: 0, reboot: () => seen.clear() }
  const plugin = load({
    now: 1000000,
    sessionsList: () => { device.lists++; return structuredClone(sessions.filter(s => !s.archived)) },
    fetch: ({ body: b }) => {
      const at = plugin.clock.now
      device.log.push({ at, what: b.gone ? 'gone' : b.ended ?? b.doing ?? 'idle', s: b.s })
      if (device.link === 'down') throw new Error('offline')
      const s = device.state(b.s, true)
      if (!(s && b.n < s.n && b.n > s.n - 60000)) {
        if (b.gone) seen.delete(b.s)
        else {
          const resting = ['done', 'cancelled', 'error'].includes(s?.state)
          const state = b.ended ?? b.doing ?? (resting ? s.state : 'idle')
          if (state === 'done' && s?.state !== 'done') device.cheers++
          seen.set(b.s, { state, n: b.n, seen: at, since: s?.state === state ? s.since : at })
        }
      }
      if (device.link === 'mute') throw new Error('timeout')
      return { status: 200 }
    },
  })
  device.state = (s = hash, whole = false) => {
    const now = plugin.clock.now, e = seen.get(s)
    if (!e) return undefined
    if (['done', 'cancelled'].includes(e.state) ? now - e.since > 90000 : e.state !== 'error' && now - e.seen > 1200000) e.state = 'idle'
    return whole ? e : e.state
  }
  device.whats = (from = 0) => device.log.slice(from).map(r => r.what)
  const set = (patch, i = 0) => Object.assign(sessions[i], patch)
  return { plugin, device, sessions, set,
    act: (doing, i = 0) => plugin.emit('session.activityChanged', { session: set({ doing }, i) }),
    end: (outcome = 'end_turn', i = 0) => plugin.emit('session.turnEnded', { session: set({ doing: null }, i), outcome, durationMs: 60000 }) }
}
const MINUTE = 60000, HOUR = 60 * MINUTE

test('an end that was lost is sent again, once', async () => {
  const { plugin, device, act, end } = cube({ ...session })
  await act('execute')
  device.link = 'down'
  await end()
  assert.equal(device.state(), 'execute')
  device.link = 'up'
  await plugin.advance(3000)
  assert.equal(device.state(), 'done')
  await plugin.advance(HOUR)
  assert.deepEqual(device.whats(), ['execute', 'done', 'done'])
  assert.equal(device.cheers, 1)
})

test('an end whose answers get lost is celebrated once, though it is repeated and an idle follows', async () => {
  for (const outcome of ['end_turn', 'cancelled']) {
    const { plugin, device, act, end } = cube({ ...session })
    await act('execute')
    device.link = 'mute'
    await end(outcome)
    const word = outcome === 'cancelled' ? 'cancelled' : 'done'
    await plugin.advance(HOUR)
    const ends = device.log.filter(r => r.what === word), idles = device.log.filter(r => r.what === 'idle')
    assert.ok(ends.length > 3 && idles.length > 3)
    assert.ok(ends.at(-1).at - ends[0].at < 80000)
    assert.ok(idles[0].at >= ends[0].at + 80000 && idles.at(-1).at <= ends[0].at + 20 * MINUTE)
    assert.equal(device.cheers, word === 'done' ? 1 : 0)
    assert.equal(device.state(), 'idle')
    assert.equal(plugin.pendingTimers(), 0)
  }
})

test('an end that did not get through for minutes becomes an idle: no longer at work, and no late cheer', async () => {
  for (const outcome of ['end_turn', 'cancelled']) {
    const { plugin, device, set, act, end } = cube({ ...session })
    await act('execute')
    device.link = 'down'
    set({ state: 'awaiting_permission', plan: { done: 1, total: 2 }, background: { commands: 1, subagents: 1 } }) // none of it is told
    set({ lastTurn: { outcome: 'cancelled' } })
    await end(outcome)
    await plugin.advance(3 * MINUTE)
    assert.equal(device.state(), 'execute')
    device.link = 'up'
    await plugin.advance(MINUTE)
    assert.equal(device.state(), 'idle')
    assert.equal(device.cheers, 0)
    assert.deepEqual(Object.keys(plugin.requests.at(-1).body).sort(), ['n', 'p', 's'])
    const sent = device.log.length
    await plugin.advance(HOUR)
    assert.deepEqual([device.log.length, plugin.pendingTimers()], [sent, 0])
  }
})

test('an end whose timer runs late, as after the computer slept, becomes an idle', async () => {
  const { plugin, device, act, end } = cube({ ...session })
  await act('execute')
  device.link = 'down'
  await end()
  device.link = 'up'
  plugin.clock.now += 10 * MINUTE
  await plugin.advance(1000)
  assert.deepEqual(device.whats(), ['execute', 'done', 'idle'])
  assert.deepEqual([device.state(), device.cheers, plugin.pendingTimers()], ['idle', 0, 0])
})

test('an end that got through is not followed by an idle', async () => {
  for (const outcome of ['end_turn', 'cancelled', 'error']) {
    const { plugin, device, act, end } = cube({ ...session })
    await act('execute')
    await end(outcome)
    await act(null)
    await plugin.advance(HOUR)
    assert.equal(device.log.length, 2)
  }
})

test('the idle in place of an end is void once there is something newer, or nothing to tell', async () => {
  const then = {
    'a new turn': c => c.act('thinking'),
    archived: c => c.plugin.emit('session.archived', { session: c.set({ archived: true }) }),
    enabled: c => change(c.plugin, 'enabled', false),
    deviceUrl: c => change(c.plugin, 'deviceUrl', 'http://192.168.1.77'),
    labelMode: c => change(c.plugin, 'labelMode', 'title'),
  }
  for (const [what, happen] of Object.entries(then)) for (const wait of [10000, 100000]) {
    const c = cube({ ...session, title: 'Title' }), { plugin, device } = c
    await c.act('execute')
    device.link = 'down'
    await c.end()
    await plugin.advance(wait)
    assert.equal(device.whats().includes('idle'), wait > 80000, what)
    const sent = device.log.length
    await happen(c)
    device.link = 'up'
    await plugin.advance(HOUR)
    assert.ok(!device.whats(sent).some(w => w === 'idle' || w === 'done'), what)
    if (what === 'a new turn') assert.equal(device.state(), 'thinking')
    else assert.equal(plugin.pendingTimers(), 0, what)
  }
})

test('an idle in place of an end that fails only after a new turn began is not tried again', async () => {
  let fail, hold = false
  const plugin = load({ fetch: ({ body }) => {
    if (body.doing) return { status: 200 }
    if (!hold) throw new Error('offline')
    return new Promise((_, reject) => { fail = reject })
  } })
  await activity(plugin, 'read')
  await plugin.emit('session.turnEnded', end)
  await plugin.advance(79000)
  hold = true
  await plugin.advance(1000)
  assert.deepEqual(Object.keys(plugin.requests.at(-1).body).sort(), ['n', 'p', 's'])
  await activity(plugin, 'edit')
  const sent = plugin.requests.length
  fail(new Error('timeout'))
  await plugin.advance(HOUR)
  assert.ok(plugin.requests.slice(sent).every(r => r.body.doing))
})

test('an error, a plain idle and a closed session are tried for longer, but not forever', async () => {
  for (const what of ['error', 'idle', 'gone']) {
    const { plugin, device, set, act, end } = cube({ ...session })
    await act('execute')
    device.link = 'down'
    if (what === 'error') await end('error')
    else if (what === 'idle') await act(null)
    else await plugin.emit('session.archived', { session: set({ archived: true }) })
    await plugin.advance(5 * MINUTE)
    device.link = 'up'
    await plugin.advance(5 * MINUTE)
    assert.equal(device.state(), what === 'gone' ? undefined : what)
    assert.equal(plugin.pendingTimers(), 0)
  }
  const { plugin, device, set, act } = cube({ ...session })
  await act('execute')
  device.link = 'down'
  await plugin.emit('session.archived', { session: set({ archived: true }) })
  // what a session still says while it is being closed does not bring it back
  await act(null)
  await plugin.advance(24 * HOUR)
  assert.deepEqual([...new Set(device.whats(1))], ['gone'])
  assert.ok(device.log.length <= 12)
  assert.equal(plugin.pendingTimers(), 0)
})

test('a lost request for approval or a question is sent again within seconds', async () => {
  for (const doing of ['approval', 'question']) {
    const { plugin, device, act } = cube({ ...session })
    await act('execute')
    await plugin.advance(5000)
    device.link = 'down'
    await act(doing)
    await plugin.advance(1000)
    device.link = 'up'
    await plugin.advance(2000)
    assert.equal(device.state(), doing)
  }
})

test('a long silent command and a long wait for sub-agents stay alive, and all is quiet once they end', async () => {
  for (const busy of [{ ...session, doing: 'execute' }, { ...session, doing: null, background: { subagents: 2 } }]) {
    const { plugin, device, set, end } = cube(busy)
    await plugin.advance(0)
    const state = device.state()
    for (let i = 0; i < 90; i++) {
      await plugin.advance(MINUTE)
      assert.equal(device.state(), state)
    }
    const gaps = device.log.slice(1).map((r, i) => r.at - device.log[i].at)
    assert.ok(Math.min(...gaps) >= 30000 && Math.max(...gaps) <= 60000)
    set({ background: null })
    await end()
    assert.equal(plugin.pendingTimers(), 0)
    const { lists } = device, sent = device.log.length
    await plugin.advance(HOUR)
    assert.deepEqual([device.lists, device.log.length], [lists, sent])
  }
})

test('the clock is not read for nothing: no active session, no timer', async () => {
  const { plugin, device } = cube({ ...idle }, { ...session, id: 'sub', origin: 'subagent' })
  await plugin.advance(HOUR)
  assert.deepEqual([device.lists, device.log.length, plugin.pendingTimers()], [1, 0, 0])
})

test('a device that restarts gets the active sessions back, and only those', async () => {
  const all = [session, { ...session, id: 'b', doing: 'approval' }, { ...session, id: 'c' }, { ...session, id: 'sub', origin: 'subagent' }]
  const { plugin, device, end } = cube(...all.map(s => ({ ...s })))
  await plugin.advance(0)
  await end('end_turn', 2)
  await plugin.advance(5000)
  const sent = device.log.length
  device.reboot()
  await plugin.advance(MINUTE)
  assert.equal(device.state(), 'read')
  assert.deepEqual([...new Set(device.whats(sent))].sort(), ['approval', 'read'])
  assert.equal(new Set(device.log.slice(sent).map(r => r.s)).size, 2)
})

test('the session that changed last is told last, so the device goes on showing it', async () => {
  const { plugin, device } = cube({ ...session, doing: 'edit' }, { ...session, id: 'b', doing: 'execute' })
  await plugin.advance(0)
  assert.deepEqual(device.whats(), ['execute', 'edit'])
})

test('a new state makes the old retry void', async () => {
  const { plugin, device, act, end } = cube({ ...session })
  await act('execute')
  device.link = 'down'
  await end()
  device.link = 'up'
  await plugin.advance(1000)
  await act('thinking')
  await plugin.advance(10 * MINUTE)
  assert.equal(device.whats().filter(w => w === 'done').length, 1)
  assert.equal(device.state(), 'thinking')
})

test('an end that fails only after a new turn began is not tried again', async () => {
  let fail
  const plugin = load({ fetch: ({ body }) => body.ended ? new Promise((_, reject) => { fail = reject }) : { status: 200 } })
  await activity(plugin, 'read')
  const ending = plugin.emit('session.turnEnded', end)
  await plugin.advance(1000)
  await activity(plugin, 'edit')
  fail(new Error('timeout'))
  await ending
  await plugin.advance(HOUR)
  assert.deepEqual(plugin.requests.map(r => r.body.doing ?? r.body.ended), ['read', 'done', 'edit'])
})

test('the empty turn and the idle that follow an end leave its retry alone', async () => {
  const { plugin, device, act, end } = cube({ ...session })
  await act('execute')
  device.link = 'down'
  await end()
  await end()
  await act(null)
  device.link = 'up'
  await plugin.advance(10 * MINUTE)
  assert.deepEqual(device.whats(), ['execute', 'done', 'done'])
})

test('a device that is away is asked less and less, and gets everything once it is back', async () => {
  const { plugin, device, act } = cube({ ...session }, { ...session, id: 'b', doing: 'execute' })
  await plugin.advance(0)
  device.link = 'down'
  const sent = device.log.length, logged = plugin.logs.length
  for (let i = 0; i < 4 * 60; i++) { // busy all the time, with something new to say every second or so
    await act(i % 2 ? 'read' : 'edit')
    await plugin.advance(1500)
    await act('thinking')
    await plugin.advance(MINUTE - 1500)
  }
  const tries = device.log.slice(sent)
  assert.ok(tries.length < 4 * 60, `${tries.length} requests in 4 hours`)
  const late = tries.filter(r => r.at > tries[0].at + HOUR)
  assert.ok(late.slice(1).every((r, i) => r.at - late[i].at >= 100000))
  assert.ok(plugin.logs.length - logged <= 2)
  assert.ok(plugin.pendingTimers() <= 2)

  await act('approval') // tells at once and often again, however long the device was away
  await plugin.advance(5000)
  device.link = 'up'
  await plugin.advance(10000)
  assert.equal(device.state(), 'approval')
  assert.equal(new Set(device.log.slice(-2).map(r => r.s)).size, 2)
})

test('turning sync off, a new address or a new label drops every timer and retry', async () => {
  const other = 'http://192.168.1.77'
  for (const [key, value] of [['enabled', false], ['deviceUrl', other], ['labelMode', 'title']]) {
    const { plugin, device, act, end } = cube({ ...session, title: 'Title' }, { ...session, id: 'b', title: 'Title' })
    await plugin.advance(0)
    device.link = 'down'
    await end()
    await act('approval', 1)
    await change(plugin, key, value)
    const sent = plugin.requests.length
    device.link = 'up'
    await plugin.advance(10 * MINUTE)
    const later = plugin.requests.slice(sent)
    if (key === 'enabled') {
      assert.equal(later.length, 0)
      assert.equal(plugin.pendingTimers(), 0)
    } else {
      assert.ok(later.length > 0)
      assert.ok(later.every(r => r.body.doing === 'approval'))
      if (key === 'deviceUrl') assert.ok(later.every(r => r.url.startsWith(other)))
      else assert.ok(later.every(r => r.body.p === 'Title'))
    }
  }
})

test('a sync that is under way stops when sync is turned off', async () => {
  const answers = []
  const plugin = load({
    sessions: ['a', 'b', 'c'].map(id => ({ ...session, id })),
    fetch: ({ body }) => body.gone ? { status: 200 } : new Promise(resolve => { answers.push(() => resolve({ status: 200 })) }),
  })
  await plugin.advance(0)
  const off = change(plugin, 'enabled', false)
  await plugin.advance(0)
  answers.forEach(answer => answer())
  await off
  await plugin.advance(HOUR)
  assert.deepEqual(plugin.requests.map(r => Boolean(r.body.gone)), [false, true])
  assert.equal(plugin.pendingTimers(), 0)
})
