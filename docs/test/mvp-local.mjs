import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { randomUUID } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { createClient } from '@supabase/supabase-js';
import { chromium } from 'playwright';

const config = JSON.parse(await readFile('.beta-local.json', 'utf8'));
const api = 'http://127.0.0.1:54321';
const site = 'http://127.0.0.1:3000';
assert.equal(config.API_URL, api);
const key = config.PUBLISHABLE_KEY || config.ANON_KEY;
const opts = { auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false } };
const client = () => createClient(api, key, opts);
const admin = createClient(api, config.SECRET_KEY || config.SERVICE_ROLE_KEY, opts);
const bucket = 'foto-animali';

function ok(result, label) {
  assert.ok(!result.error, label + ': ' + (result.error?.code || result.error?.name || ''));
  return result.data;
}

async function fixture() {
  const email = randomUUID() + '@example.invalid';
  const password = randomUUID() + 'Aa1!';
  const { user } = ok(await admin.auth.admin.createUser({ email, password, email_confirm: true }), 'identità fittizia');
  const account = client();
  const { session } = ok(await account.auth.signInWithPassword({ email, password }), 'sessione fixture');
  return { id: user.id, email, password, account, session };
}

function sql(query) {
  return execFileSync('docker', ['exec', '-i', 'supabase_db_angel-beta-ci', 'psql', '-XAtq', '-U', 'postgres', '-d', 'postgres', '-v', 'ON_ERROR_STOP=1'], { input: query, encoding: 'utf8' }).trim();
}

const owner = await fixture();
const other = await fixture();
const closing = await fixture();
const moderator = await fixture();
const completed = randomUUID();
const pending = randomUUID();
sql(`
  INSERT INTO public.amministratori (utente_id, ruolo) VALUES ('${moderator.id}', 'moderatore');
  INSERT INTO private.comuni_italiani (nome, provincia, nome_norm, lat, lon)
  VALUES ('Grumello del Monte', 'BG', 'grumello del monte', 45.64, 9.88) ON CONFLICT DO NOTHING;
  INSERT INTO public.profili (id, nome, comune)
  VALUES ('${owner.id}', 'Proprietario fittizio', 'Grumello del Monte (BG)'),
         ('${other.id}', 'Custode fittizio', 'Grumello del Monte (BG)')
  ON CONFLICT (id) DO UPDATE SET nome=excluded.nome, comune=excluded.comune;
  BEGIN;
  SELECT set_config('request.jwt.claim.sub', '${owner.id}', true);
  SELECT set_config('request.jwt.claims', json_build_object('sub', '${owner.id}')::text, true);
  INSERT INTO public.prenotazioni (id, proprietario_id, custode_id, data_inizio, data_fine, servizio, stato)
  VALUES ('${completed}', '${owner.id}', '${other.id}', current_date - 4, current_date - 3, 'custodia', 'completata'),
         ('${pending}', '${owner.id}', '${other.id}', current_date + 3, current_date + 4, 'custodia', 'in_attesa');
  COMMIT;
`);
const review = { prenotazione_id: completed, proprietario_id: owner.id, custode_id: other.id, voto: 5, commento: 'Collaudo fittizio' };
assert.ok((await closing.account.from('recensioni').insert(review)).error, 'scrittura recensione da estraneo');
assert.ok((await owner.account.from('recensioni').insert({ ...review, prenotazione_id: pending })).error, 'recensione prematura');
ok(await owner.account.from('recensioni').insert(review), 'recensione proprietario');
assert.equal(ok(await other.account.from('recensioni').select('voto').eq('prenotazione_id', completed).single(), 'recensione custode').voto, 5);
assert.deepEqual(ok(await closing.account.from('recensioni').select('voto').eq('prenotazione_id', completed), 'recensioni isolate'), []);

const announcement = { categoria: 'aiuto', titolo: 'Collaudo fittizio', comune: 'Grumello del Monte (BG)', descrizione: 'Annuncio sintetico di collaudo.' };
const { id: announcementId } = ok(await owner.account.from('annunci_solidali').insert(announcement).select('id').single(), 'annuncio Solidale in revisione');
assert.deepEqual(ok(await closing.account.from('annunci_solidali').update({ stato: 'pubblicato' }).eq('id', announcementId).select('id'), 'tentativo moderazione utente ordinario'), []);
assert.equal(ok(await moderator.account.from('annunci_solidali').update({ stato: 'pubblicato' }).eq('id', announcementId).select('stato').single(), 'moderazione autorizzata').stato, 'pubblicato');
assert.equal(ok(await closing.account.from('annunci_solidali').select('stato').eq('id', announcementId).single(), 'annuncio pubblicato visibile').stato, 'pubblicato');
assert.deepEqual(ok(await moderator.account.rpc('elenco_collaboratori'), 'moderatore senza privilegi fondatore'), []);
console.log('PASS API Angel: recensioni su custodia conclusa, isolamento e moderazione Solidale a privilegi limitati');

const path = owner.id + '/fixture.png';
const image = Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9Y9om14AAAAASUVORK5CYII=', 'base64');
const ownerStorage = owner.account.storage.from(bucket);
const otherStorage = other.account.storage.from(bucket);
ok(await ownerStorage.upload(path, image, { contentType: 'image/png' }), 'foto fittizia');
const blob = ok(await ownerStorage.download(path), 'lettura proprietario');
assert.deepEqual(Buffer.from(await blob.arrayBuffer()), image);
assert.ok((await otherStorage.download(path)).error, 'lettura estraneo');
assert.ok((await otherStorage.createSignedUrl(path, 60)).error, 'firma estraneo');
assert.ok((await client().storage.from(bucket).download(path)).error, 'lettura anonima');
await otherStorage.remove([path]);
ok(await ownerStorage.download(path), 'tentata rimozione non ha effetto');
console.log('PASS Storage Angel: proprietario autorizzato; estraneo e anonimo bloccati');

const browser = await chromium.launch();
try {
  const context = await browser.newContext({ serviceWorkers: 'block' });
  await context.route('**/*', async route => {
    const url = new URL(route.request().url());
    if (url.origin === site && /^\/(auth|rest|storage)\/v1\//.test(url.pathname)) {
      const response = await route.fetch({ url: api + url.pathname + url.search, maxRedirects: 0 });
      return route.fulfill({ response });
    }
    if (url.hostname === 'cdn.jsdelivr.net' && url.pathname === '/npm/@supabase/supabase-js@2.119.2/dist/umd/supabase.js') {
      return route.fulfill({ path: 'node_modules/@supabase/supabase-js/dist/umd/supabase.js', headers: { 'access-control-allow-origin': '*' }, contentType: 'application/javascript' });
    }
    const filename = url.pathname.slice(1);
    if (url.origin !== site || !/^[a-z0-9._-]+\.(?:html|js|css|json|png|jpg|webmanifest)$/i.test(filename)) return route.abort();
    let data;
    try { data = await readFile(filename); }
    catch (error) { if (error.code !== 'ENOENT') throw error; return route.fulfill({ status: 404 }); }
    if (filename.endsWith('.html')) {
      const html = data.toString().replace(/https:\/\/[a-z0-9]+\.supabase\.co\b/g, site).replace(/sb_publishable_[a-z0-9_-]+/gi, () => key);
      return route.fulfill({ body: html, contentType: 'text/html; charset=utf-8' });
    }
    if (filename === 'richiesta-chiusura-account.js') {
      return route.fulfill({ body: data.toString().replace('endearing-capybara-2a31b9.netlify.app', '127.0.0.1'), contentType: 'application/javascript' });
    }
    return route.fulfill({ path: filename });
  });
  const page = await context.newPage();
  await page.goto(site + '/accesso.html');
  await page.getByLabel('Email', { exact: true }).fill(closing.email);
  await page.getByLabel('Password', { exact: true }).fill(closing.password);
  await page.getByRole('button', { name: 'Accedi', exact: true }).click();
  await page.waitForURL(site + '/area-personale.html', { timeout: 15000 });
  const panel = page.getByRole('region', { name: 'Richiedi la chiusura dell’account' });
  await panel.getByRole('checkbox').check();
  await panel.getByRole('button', { name: 'Invia richiesta' }).click();
  const status = panel.getByRole('status');
  await page.getByText(/Richiesta ricevuta/).waitFor();
  const receipt = (await status.innerText()).match(/[0-9a-f-]{36}$/i)?.[0];
  assert.match(receipt ?? '', /^[0-9a-f-]{36}$/i);
  assert.match(closing.id, /^[0-9a-f-]{36}$/i);
  assert.equal(sql(`select count(*) from private.richieste_chiusura_account where id='${receipt}'::uuid and utente_id='${closing.id}'::uuid;`), '1');
  sql(`select private.avvia_chiusura_account('${closing.id}'::uuid,now()+interval '1 day');`);
  const blocked = await fetch(api + '/rest/v1/profili?select=id', { headers: { apikey: key, Authorization: 'Bearer ' + closing.session.access_token } });
  assert.equal(blocked.status, 403);
  assert.equal((await blocked.json()).code, '42501');
  assert.equal(sql(`select private.finalizza_chiusura_account('${closing.id}'::uuid);`), 't');
  assert.ok((await admin.auth.admin.getUserById(closing.id)).error, 'account rimosso');
  assert.ok((await client().auth.signInWithPassword({ email: closing.email, password: closing.password })).error, 'login dopo chiusura negato');
  ok(await ownerStorage.download(path), 'foto del proprietario distinta e preservata');
  console.log('PASS UI Angel: richiesta registrata, token precedente respinto e account finalizzato');
} finally {
  await browser.close();
}
