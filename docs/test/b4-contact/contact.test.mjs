import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { contact } from './netlify/functions/contact.mjs';
const origin = 'https://contact.example.invalid';
let forwarded;
let count = 0;
const testFn = contact({ origin, hmac: 'fixture-secret'.repeat(4), key: 'fixture-key',
  rpcFetch: async (target, options) => {
    count++;
    assert.match(target, /^https:\/\/fhlommbvycoqxcxfyjrf\.supabase\.co\//);
    forwarded = JSON.parse(options.body);
    return Response.json({ status: forwarded.p_action === 'submit' ? 201 : 200, response: 'Risposta fittizia' });
  } });
const valid = { action:'submit', category:'privacy', message:'Richiesta interamente sintetica', website:'' };
const request = (data, source = origin) => new Request(origin, { method:'POST',
  headers:{ 'origin': source, 'content-type':'application/json' }, body: JSON.stringify(data) });
const call = (data, source) => testFn(request(data, source), { ip:'192.0.2.1' });
assert.equal((await call(valid, 'https://other.example.invalid')).status, 403);
assert.equal((await call({ ...valid, website:'bot' })).status, 400);
assert.equal((await call({ ...valid, message:'a'.repeat(9000) })).status, 413);
assert.equal(count, 0);
const submitted = await call(valid);
assert.equal(submitted.status, 201);
assert.equal(submitted.headers.get('cache-control'), 'private, no-store');
const { receipt } = await submitted.json();
assert.match(receipt, /^[\w-]{43}$/);
assert.equal(forwarded.p_hash, createHash('sha256').update(receipt).digest('hex'));
assert.notEqual(forwarded.p_bucket, '192.0.2.1');
assert.ok(!JSON.stringify(forwarded).includes(receipt));
assert.equal((await call({ action:'read', receipt:'not-valid' })).status, 400);
const read = await call({ action:'read', receipt });
assert.equal((await read.json()).response, 'Risposta fittizia');
assert.equal((await testFn(request(valid), {})).status, 503);
console.log('PASS validazione, antispam, limiti input, codice e consultazione');
