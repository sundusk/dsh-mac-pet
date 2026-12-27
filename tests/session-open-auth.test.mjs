import assert from 'node:assert/strict'
import { test } from 'node:test'

test('session-open queue accepts only a live owner peer', async () => {
  const { apply } = await import('../lib/index.js')
  const routes = new Map()
  const ctx = {
    on() {},
    get: () => undefined,
    attachments: { imageLimits: {} },
    effect: (fn, label) => {
      if (label === 'dsh-pet: status and session-open routes') fn()
    },
    webServer: {
      register: entry => {
        routes.set(entry.path, entry)
        return () => {}
      },
    },
  }
  apply(ctx)

  const pending = routes.get('/api/dsh-pet/session-open/pending')
  const ack = routes.get('/api/dsh-pet/session-open/ack')
  assert.ok(pending)
  assert.ok(ack)

  function response() {
    const result = { headers: {} }
    return {
      result,
      writeHead(status) { result.status = status },
      setHeader(name, value) { result.headers[name] = value },
      end(body) { result.body = body === undefined ? undefined : JSON.parse(body) },
    }
  }

  async function request(route, method = 'GET', peer) {
    const res = response()
    const req = {
      method,
      headers: {},
      async *[Symbol.asyncIterator]() {
        yield JSON.stringify({ requestId: 'missing-request' })
      },
    }
    await route.handler(req, res, peer)
    return res.result
  }

  // Harness 0.4 supplies the authenticated peer directly to the handler.
  assert.deepEqual(await request(pending), { status: 401, headers: {}, body: undefined })
  assert.deepEqual(await request(ack, 'POST'), { status: 401, headers: {}, body: undefined })
  const controller = new AbortController()
  const peer = { principal: { kind: 'owner' }, signal: controller.signal }
  assert.equal((await request(pending, 'GET', peer)).status, 200)
  assert.equal((await request(ack, 'POST', peer)).status, 404)
  const guest = { principal: { kind: 'guest' }, signal: controller.signal }
  assert.equal((await request(pending, 'GET', guest)).status, 403)
  assert.equal((await request(ack, 'POST', guest)).status, 403)
  controller.abort()
  assert.equal((await request(pending, 'GET', peer)).status, 401)
  assert.equal((await request(ack, 'POST', peer)).status, 401)
  const livePeer = { principal: { kind: 'owner' }, signal: new AbortController().signal }
  assert.deepEqual(await request(pending, 'GET', livePeer), {
    status: 200,
    headers: {},
    body: { request: null },
  })
  assert.deepEqual(await request(ack, 'POST', livePeer), {
    status: 404,
    headers: {},
    body: { ok: false, error: 'unknown-request' },
  })
})
