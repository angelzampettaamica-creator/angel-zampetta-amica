import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { randomUUID } from 'node:crypto';
import { createClient } from '@supabase/supabase-js';

const config = JSON.parse(await readFile('.beta-local.json', 'utf8'));
const api = 'http://127.0.0.1:54321';
const mail = 'http://127.0.0.1:54324';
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
async function emailLink(email, type) {
  for (let attempt=0; attempt<35; attempt++) {
    const list = await fetch(mail + '/api/v1/messages').then(response => response.json());
    const messages = list.messages ?? [];
    for (const summary of messages.filter(item => item.To?.some(to => to.Address === email))) {
      const row = await fetch(mail + '/api/v1/message/' + summary.ID).then(response => response.json());
      const content = ((row.HTML ?? '') + '\n' + (row.Text ?? '')).replaceAll('&amp;', '&');
      const urls = content.match(/https?:\/\/[^\s"'<>]+/g) ?? [];
      for (const value of urls) {
        const link = new URL(value);
        if (!link.pathname.endsWith('/verify') || link.searchParams.get('type') !== type) continue;
        assert.ok(['127.0.0.1','localhost'].includes(link.hostname));
        assert.equal(link.port, '54321');
        const response = await fetch(link, { redirect: 'manual' });
        assert.ok([302,303,307].includes(response.status), 'redirect locale di conferma');
        const location = new URL(response.headers.get('location'));
        assert.equal(location.origin, site);
        return location;
      }
    }
    await new Promise(resolve => setTimeout(resolve,300));
  }
  assert.fail('Mailpit non ha ricevuto il messaggio locale: ' + type);
}

const password = randomUUID() + 'aA1!';
async function register(role) {
  const account = client();
  const email = 'angel-' + role + '-' + randomUUID() + '@example.invalid';
  const registration = ok(await account.auth.signUp({ email,password,options:{emailRedirectTo:site+'/accesso'} }), 'registrazione');
  assert.equal(registration.session, null, 'conferma necessaria');
  const redirect = await emailLink(email,'signup');
  assert.equal(redirect.pathname,'/accesso');
  const result = ok(await account.auth.signInWithPassword({email,password}), 'login');
  assert.ok(result.session && result.user?.id, 'sessione reale locale');
  return { account,email,id:result.user.id };
}

const owner = await register('proprietario');
const sitter = await register('custode');
const admin = client(privileged);
ok(await admin.storage.createBucket('beta-foto',{public:false,fileSizeLimit:5242880,allowedMimeTypes:['image/png']}), 'bucket fittizio');
const path = owner.id + '/fixture.png';
const png = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9Y9om14AAAAASUVORK5CYII=', 'base64');
const ownerBucket = owner.account.storage.from('beta-foto');
const sitterBucket = sitter.account.storage.from('beta-foto');
ok(await ownerBucket.upload(path,png,{contentType:'image/png'}), 'upload proprietario');
assert.deepEqual(Buffer.from(await ok(await ownerBucket.download(path),'download proprietario').arrayBuffer()),png);
assert.ok((await sitterBucket.download(path)).error, 'download negato a estraneo');
assert.ok((await client().storage.from('beta-foto').download(path)).error, 'download anonimo negato');
assert.ok((await sitterBucket.createSignedUrl(path,60)).error, 'firma negata a estraneo');
assert.ok((await sitterBucket.upload(owner.id+'/intruso.png',png,{contentType:'image/png'})).error,'scrittura negata sul percorso altrui');
const signed = new URL(ok(await ownerBucket.createSignedUrl(path,60),'firma proprietario').signedUrl);
assert.ok(['127.0.0.1','localhost'].includes(signed.hostname));
assert.equal(signed.port,'54321');
assert.deepEqual(Buffer.from(await fetch(signed).then(r=>r.arrayBuffer())),png);
await sitterBucket.remove([path]);
ok(await ownerBucket.download(path),'rimozione da estraneo inefficace');
ok(await ownerBucket.remove([path]),'rimozione autorizzata');
assert.ok((await ownerBucket.download(path)).error,'file rimosso');

const recovery = client();
ok(await recovery.auth.resetPasswordForEmail(owner.email,{redirectTo:site+'/nuova-password'}),'richiesta recupero');
const redirect = await emailLink(owner.email,'recovery');
assert.equal(redirect.pathname,'/nuova-password');
const tokens = new URLSearchParams(redirect.hash.slice(1));
assert.ok(tokens.has('access_token') && tokens.has('refresh_token'),'sessione recupero locale');
ok(await recovery.auth.setSession({access_token:tokens.get('access_token'),refresh_token:tokens.get('refresh_token')}),'sessione recupero');
const next = randomUUID() + 'Bb2!';
ok(await recovery.auth.updateUser({password:next}),'aggiornamento password');
assert.ok((await client().auth.signInWithPassword({email:owner.email,password})).error,'password precedente respinta');
ok(await client().auth.signInWithPassword({email:owner.email,password:next}),'nuova password accettata');

console.log('PASS Auth locale: 2 conferme Mailpit, login, recupero e nuova password');
console.log('PASS Storage API locale: upload, download, URL firmato, isolamento e rimozione');
