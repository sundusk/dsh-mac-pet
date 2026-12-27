import assert from 'node:assert/strict'
import { test } from 'node:test'

test('install status requires an authenticated owner peer and exposes no paths', async () => {
  const { apply } = await import('../lib/index.js')
  let route
  const ctx = {
    on() {},
    get: () => undefined,
    attachments: { imageLimits: {} },
    effect: (fn, label) => {
      if (label === 'dsh-pet: status and session-open routes') fn()
    },
    webServer: {
      register: entry => {
        if (entry.path === '/api/dsh-pet/install-status') route = entry
        return () => {}
      },
    },
  }
  apply(ctx)
  assert.ok(route)
  async function request(method = 'GET', url = '/api/dsh-pet/install-status', peer) {
    const result = { headers: {} }
    await route.handler({ method, url, headers: {} }, {
      writeHead: status => { result.status = status },
      setHeader: (name, value) => { result.headers[name] = value },
      end: body => { result.body = body === undefined ? undefined : JSON.parse(body) },
    }, peer)
    return result
  }

  // Harness 0.4 authenticates a named route before dispatch; a handler reached
  // without a live owner peer fails closed.
  assert.deepEqual(await request(), { status: 401, headers: {}, body: undefined })
  const controller = new AbortController()
  const peer = { principal: { kind: 'owner' }, signal: controller.signal }
  assert.equal((await request('GET', undefined, peer)).status, 200)
  controller.abort()
  assert.equal((await request('GET', undefined, peer)).status, 401)
  const guest = { principal: { kind: 'guest' }, signal: new AbortController().signal }
  assert.equal((await request('GET', undefined, guest)).status, 403)
  const owner = { principal: { kind: 'owner' }, signal: new AbortController().signal }
  assert.equal((await request('POST', undefined, owner)).status, 405)
  const actual = await request('GET', undefined, owner)
  assert.equal(actual.status, 200)
  assert.equal(actual.headers['cache-control'], 'no-store')
  assert.deepEqual(Object.keys(actual.body), ['status'])
  assert.ok(['installed', 'not-found', 'unknown'].includes(actual.body.status))
  assert.equal((await request('GET', '/api/dsh-pet/install-status?refresh=1', owner)).status, 200)
})
