import assert from 'node:assert/strict';
import fs from 'node:fs';
import vm from 'node:vm';
import { createHash } from 'node:crypto';

const bytes = fs.readFileSync(process.argv[2]);
assert.deepEqual(bytes, fs.readFileSync(process.argv[3]));
const requests = [];
const fetchMock = async (input, options) => {
  const request = new Request(input, options);
  const url = new URL(request.url);
  assert.equal(url.origin, 'https://angel.invalid');
  requests.push([request.method, url.pathname]);
  let body = {};
  let status = 200;
  if (url.pathname === '/auth/v1/token') {
    body = { message: 'Invalid login credentials', error_code: 'invalid_credentials' };
    status = 400;
  } else if (url.pathname === '/rest/v1/animali') body = [{ id: 'fixture' }];
  else if (url.pathname === '/rest/v1/rpc/stato_test') body = true;
  else if (request.method === 'POST' && url.pathname === '/storage/v1/object/foto-animali/fixture.jpg') body = { Key: 'foto-animali/fixture.jpg' };
  else if (url.pathname === '/storage/v1/object/sign/foto-animali/fixture.jpg') body = { signedURL: '/object/sign/foto-animali/fixture.jpg?token=fixture' };
  else if (request.method === 'GET' && url.pathname.endsWith('/fixture.jpg')) return new Response('fixture', { headers: { 'Content-Type': 'image/jpeg' } });
  else if (request.method === 'DELETE') body = [{ name: 'fixture.jpg' }];
  return Response.json(body, { status });
};
const context = { console, URL, URLSearchParams, fetch: fetchMock, Request, Response, Headers, AbortController, setTimeout, clearTimeout, setInterval, clearInterval, Blob, FormData, TextEncoder, TextDecoder, crypto: globalThis.crypto, WebSocket: globalThis.WebSocket, atob, btoa };
context.window = context;
context.self = context;
vm.runInNewContext(bytes.toString('utf8'), context, { filename: 'supabase.js', timeout: 5000 });
const client = context.supabase.createClient('https://angel.invalid', 'sb_publishable_fixture', { global: { fetch: fetchMock }, auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false } });
assert.equal((await client.auth.getSession()).data.session, null);
assert.equal((await client.auth.signInWithPassword({ email: 'fixture@example.invalid', password: 'fixture' })).error?.status, 400);
assert.equal((await client.auth.resetPasswordForEmail('fixture@example.invalid')).error, null);
assert.equal((await client.from('animali').select('id')).data?.[0]?.id, 'fixture');
assert.equal((await client.rpc('stato_test')).data, true);
const bucket = client.storage.from('foto-animali');
assert.equal((await bucket.upload('fixture.jpg', new Blob(['fixture'], { type: 'image/jpeg' }))).error, null);
assert.match((await bucket.createSignedUrl('fixture.jpg', 60)).data?.signedUrl ?? '', /token=fixture/);
assert.equal(await (await bucket.download('fixture.jpg')).data?.text(), 'fixture');
assert.equal((await bucket.remove(['fixture.jpg'])).error, null);
assert.equal(requests.length, 8);
console.log('Supabase JS 2.119.2: 9/9 verifiche SDK con trasporto simulato');
console.log('sha384-' + createHash('sha384').update(bytes).digest('base64'));

const pages = ["area-personale.html","accesso.html","registrazione.html","recupera-password.html","nuova-password.html","profilo-custode.html","i-miei-animali.html","le-mie-prenotazioni.html","i-miei-messaggi.html","messaggi.html","notifiche.html","amministrazione.html","solidale.html","assistenza.html","cerca-custodi.html","richiedi-prenotazione.html","segnala.html"];
const expected = 'sha384-' + createHash('sha384').update(bytes).digest('base64');
for (const page of pages) {
  const html = fs.readFileSync(page, 'utf8');
  assert.ok(html.includes('src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.119.2/dist/umd/supabase.js" integrity="' + expected + '" crossorigin="anonymous"'), page);
}
console.log('17/17 pagine con URL immutabile e SRI corrispondente');
