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

test('a long wait for sub-agents is repeated before the device gives up on it, and not once it is over', async () => {
  const sessions = [crew]
  const plugin = load({ sessions })
  await plugin.advance(0)
  await plugin.advance(1200000)
  assert.deepEqual(plugin.requests.map(r => r.body.doing), Array(3).fill('waiting_background'))
  await plugin.emit('session.turnEnded', end)
  await plugin.advance(1200000)
  assert.deepEqual(plugin.requests.slice(3).map(r => r.body.ended), ['done'])
})

test('archive cancels the trailing update and sends gone', async () => {
  const plugin = load()
  await activity(plugin, 'read')
  await activity(plugin, 'edit')
  await plugin.emit('session.archived', { session })
  await plugin.advance(1500)
  assert.deepEqual(plugin.requests.map(r => r.body.gone), [undefined, true])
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
