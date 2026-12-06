import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { randomUUID } from 'node:crypto';
import { createClient } from '@supabase/supabase-js';

const config = JSON.parse(await readFile('.beta-local.json', 'utf8'));
const api = 'http://127.0.0.1:54321';
const site = 'http://127.0.0.1:3000';
assert.ok(['127.0.0.1', 'localhost'].includes(new URL(config.API_URL).hostname));
assert.equal(new URL(config.API_URL).port, '54321');
const publishable = config.PUBLISHABLE_KEY || config.ANON_KEY;
const privileged = config.SECRET_KEY || config.SERVICE_ROLE_KEY;
assert.ok(publishable && privileged);
function client(key = publishable) {
  return createClient(api, key, { auth: { persistSession:false, autoRefreshToken:false, detectSessionInUrl:false } });
}
function ok(result, title) {
  assert.ok(!result.error, title + ': ' + (result.error?.code || result.error?.statusCode || result.error?.name || 'errore'));
  return result.data;
}

import { execFileSync } from 'node:child_process';
import { betaGate } from './beta-edge.mjs';

const admin = client(privileged);
const password = randomUUID() + 'aA1!';
const sql = (statement) => execFileSync('docker', [
  'exec', 'supabase_db_angel-beta-ci', 'psql', '-Xq', '-U', 'postgres',
  '-d', 'postgres', '-v', 'ON_ERROR_STOP=1', '-c', statement,
], { stdio: ['ignore', 'ignore', 'pipe'] });
async function identity() {
  const email = 'beta-' + randomUUID() + '@example.invalid';
  const user = ok(await admin.auth.admin.createUser({ email, password, email_confirm: true }), 'creazione amministrativa').user;
  assert.match(user.id, /^[a-f0-9-]{36}$/);
  const apiClient = client();
  const { session } = ok(await apiClient.auth.signInWithPassword({ email, password }), 'login individuale');
  return { email, id: user.id, apiClient, session };
}
function admit(user, start = "now() - interval '1 minute'", end = "now() + interval '10 days'") {
  sql("INSERT INTO private.beta_admission VALUES ('" + user.id + "', " + start + ", " + end + ", NULL)");
}

const [active, outsider, expired, revoked, future] = await Promise.all(Array.from({ length: 5 }, identity));
admit(active);
admit(revoked);
admit(expired, "now() - interval '2 days'", "now() - interval '1 second'");
admit(future, "now() + interval '1 day'");
assert.ok((await client().auth.signUp({ email: 'public-' + randomUUID() + '@example.invalid', password })).error);
const probe = apiClient => apiClient.rpc('angel_beta_allowed');
const origin = 'https://beta.example.invalid';
const edge = betaGate({ url: api, key: publishable, origin });
const url = origin + '/__beta/session';
const entry = await edge(new Request(origin + '/__beta/ingresso'), () => assert.fail('L’ingresso deve essere autonomo'));
assert.equal(entry.status, 200);
assert.match(await entry.text(), /Accesso beta Angel/);
assert.match(entry.headers.get('content-security-policy'), /frame-ancestors 'none'/);
const next = () => new Response('fixture', { headers: { 'cache-control': 'public' } });
async function openSession(user, from = origin) {
  return edge(new Request(url, { method: 'POST', headers: {
    origin: from, authorization: 'Bearer ' + user.session.access_token,
  } }), next);
}
let admitted = false;
for (let i = 0; i < 20; i++) {
  const results = await Promise.all([probe(active.apiClient), probe(outsider.apiClient)]);
  if (results[0].data === true && results[1].error) { admitted = true; break; }
  await new Promise(resolve => setTimeout(resolve, 750));
}
assert.ok(admitted, 'PostgREST ha recepito la barriera beta');
for (const user of [outsider, expired, future]) {
  assert.ok((await probe(user.apiClient)).error);
  assert.equal((await openSession(user)).status, 403);
}
assert.ok((await probe(client())).error);
assert.equal((await openSession(active, 'https://other.example.invalid')).status, 403);
const session = await openSession(active);
assert.equal(session.status, 204);
const header = session.headers.get('set-cookie');
assert.match(header, /Secure; HttpOnly; SameSite=Lax/);
const cookie = header.split(';')[0];
for (const path of ['/', '/index.html', '/foto.png']) {
  assert.equal((await edge(new Request(origin + path), next)).status, 403);
  const response = await edge(new Request(origin + path, { headers: { cookie } }), next);
  assert.equal(await response.text(), 'fixture');
  assert.equal(response.headers.get('cache-control'), 'private, no-store');
}
assert.equal((await edge(new Request(origin + '/service-worker.js', { headers: { cookie } }), next)).status, 404);
const unavailable = betaGate({ url: api, key: publishable, origin, requestSupabase: async () => { throw new Error('offline'); } });
assert.equal((await unavailable(new Request(origin, { headers: { cookie } }), next)).status, 403);

const photo = revoked.id + '/fixture.png';
const png = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9Y9om14AAAAASUVORK5CYII=', 'base64');
const bucket = revoked.apiClient.storage.from('foto-animali');
ok(await bucket.upload(photo, png, { contentType: 'image/png' }), 'foto fittizia con accesso attivo');
ok(await bucket.download(photo), 'lettura foto prima della revoca');

const revokedSession = await openSession(revoked);
assert.equal(revokedSession.status, 204);
const revokedCookie = revokedSession.headers.get('set-cookie').split(';')[0];
sql("UPDATE private.beta_admission SET revoked_at = now() WHERE user_id = '" + revoked.id + "'");
assert.ok((await bucket.download(photo)).error, 'foto negata con JWT preesistente');
ok(await admin.auth.admin.signOut(revoked.session.access_token, 'global'), 'revoca dei rinnovi');
ok(await admin.auth.admin.updateUserById(revoked.id, { ban_duration: '240h' }), 'blocco di nuovi login');
assert.ok((await probe(revoked.apiClient)).error);
assert.equal((await edge(new Request(origin, { headers: { cookie: revokedCookie } }), next)).status, 403);
assert.ok((await client().auth.signInWithPassword({ email: revoked.email, password })).error);
assert.ok((await client().auth.refreshSession({ refresh_token: revoked.session.refresh_token })).error);

const recovery = ok(await admin.auth.admin.generateLink({
  type: 'recovery', email: active.email, options: { redirectTo: site + '/__beta/ingresso' },
}), 'generazione link amministrativo senza invio');
const link = new URL(recovery.properties.action_link);
assert.equal(link.origin, api);
assert.equal(link.pathname, '/auth/v1/verify');
const verified = await fetch(link, { redirect: 'manual' });
assert.ok([302, 303, 307].includes(verified.status));
const target = new URL(verified.headers.get('location'));
assert.equal(target.origin, site);
assert.equal(target.pathname, '/__beta/ingresso');
const tokens = new URLSearchParams(target.hash.slice(1));
assert.ok(tokens.get('access_token') && tokens.get('refresh_token'));
const reset = client();
ok(await reset.auth.setSession({ access_token: tokens.get('access_token'), refresh_token: tokens.get('refresh_token') }), 'sessione recupero');
const replacement = randomUUID() + 'Bb2!';
ok(await reset.auth.updateUser({ password: replacement }), 'nuova password');
assert.ok((await client().auth.signInWithPassword({ email: active.email, password })).error);
ok(await client().auth.signInWithPassword({ email: active.email, password: replacement }), 'login con nuova password');
const replay = await fetch(link, { redirect: 'manual' });
assert.ok(!(replay.headers.get('location') ?? '').includes('access_token='));
console.log('PASS accessi individuali, scadenza, revoca, percorsi Edge e recupero amministrativo senza invio');
