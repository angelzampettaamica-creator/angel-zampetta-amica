import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { chromium } from 'playwright';

const origin = 'http://127.0.0.1:8766';
const owner = '00000000-0000-4000-8000-000000000101';
const other = '00000000-0000-4000-8000-000000000102';
const server = spawn('python3', ['-m', 'http.server', '8766', '--bind', '127.0.0.1'], { stdio: 'ignore' });
let browser;

async function session(data, test) {
  const context = await browser.newContext({ serviceWorkers: 'block' });
  try {
    await context.route('**/*', route => route.request().url().startsWith(origin + '/') ? route.continue() : route.abort());
    await context.addInitScript(({ owner, other, data }) => {
      const now = new Date().toISOString();
      const tables = {
        profili_custodi: [], noti: [],
        nomi_chat: [{ utente_id: owner, nome: 'Persona prova' }, { utente_id: other, nome: 'Custode prova' }],
        messaggi: [], notifiche: [], prenotazioni: [], recensioni: [],
        ...data.tables
      };
      window.testWrites = [];
      function query(table) {
        const filters = [];
        let operation = '', payload, one = false, head = false;
        const chain = {
          select(_fields, options) { head = !!options?.head; return chain; },
          eq(key, value) { filters.push(row => row[key] === value); return chain; },
          in(key, values) { filters.push(row => values.includes(row[key])); return chain; },
          order() { return chain; }, range() { return chain; }, limit() { return chain; }, or() { return chain; },
          maybeSingle() { one = true; return chain; }, single() { one = true; return chain; },
          insert(value) { operation = 'insert'; payload = value; return chain; },
          upsert(value) { operation = 'upsert'; payload = value; return chain; },
          update(value) { operation = 'update'; payload = value; return chain; },
          then(resolve, reject) {
            return Promise.resolve().then(() => {
              const rows = tables[table] ??= [];
              let selected = rows.filter(row => filters.every(filter => filter(row)));
              if (operation) {
                window.testWrites.push({ table, operation, payload });
                if (operation === 'update') for (const row of selected) Object.assign(row, payload);
                else if (operation === 'upsert') {
                  const existing = rows.find(row => row.id === payload.id);
                  if (existing) Object.assign(existing, payload);
                  else rows.push(payload);
                  selected = [payload];
                } else {
                  const row = { id: 'fixture-' + rows.length, created_at: now, ...payload };
                  rows.unshift(row);
                  selected = [row];
                }
              }
              return { data: one ? selected[0] ?? null : head ? null : selected, error: null, count: selected.length };
            }).then(resolve, reject);
          }
        };
        return chain;
      }
      window.supabase = { createClient: () => ({
        auth: { getUser: async () => ({ data: { user: { id: owner } }, error: null }) },
        from: query,
        rpc: async name => ({ data: data.rpc?.[name] ?? [], error: null }),
        storage: { from: () => ({ createSignedUrl: async () => ({ data: null, error: true }) }) }
      }) };
    }, { owner, other, data });
    const page = await context.newPage();
    page.setDefaultTimeout(5000);
    page.on('dialog', dialog => dialog.accept());
    await test(page);
  } finally { await context.close(); }
}

try {
  for (let attempt = 0; attempt < 30; attempt++) {
    if (await fetch(origin).then(response => response.ok).catch(() => false)) break;
    await new Promise(resolve => setTimeout(resolve, 200));
  }
  browser = await chromium.launch();
  const go = (page, path) => page.goto(origin + '/' + path);
  const write = (page, table, operation, field, value) => page.waitForFunction(
    ([t,o,k,v]) => window.testWrites.some(row => row.table === t && row.operation === o && row.payload[k] === v), [table,operation,field,value]);
  await session({ tables: { profili_custodi: [{ id: owner, animali: 'Gatti', comune: 'Roma (RM)', servizio: 'Passeggiate', descrizione: 'Profilo prova' }] }, rpc: { verifica_comune_italiano: [{ nome: 'Roma', provincia: 'RM', comune: 'Roma (RM)', etichetta: 'Roma (RM)' }] } }, async page => {
    await go(page, 'profilo-custode.html');
    await page.waitForFunction(() => document.querySelector('#descrizione').value === 'Profilo prova');
    assert.equal(await page.locator('#comune').inputValue(), 'Roma (RM)');
    await page.locator('input[name="animali"][value="Gatti"]').uncheck();
    await page.locator('#cani').check();
    await page.locator('#taglie-cani').waitFor({ state: 'visible' });
  });
  const upcoming = { id: 'incoming', proprietario_id: other, custode_id: owner, data_inizio: '2099-01-03', data_fine: '2099-01-04', servizio: 'Passeggiata', stato: 'in_attesa' };
  const reviewed = { id: 'reviewed', proprietario_id: owner, custode_id: other, data_inizio: '2020-01-01', data_fine: '2020-01-02', servizio: 'Passeggiata', stato: 'completata' };
  await session({ tables: { prenotazioni: [upcoming, reviewed], recensioni: [{ prenotazione_id: 'reviewed', voto: 5, commento: 'Recensione prova' }] } }, async page => {
    await go(page, 'le-mie-prenotazioni.html');
    await page.getByRole('button', { name: /Accetta/ }).click();
    await write(page, 'prenotazioni', 'update', 'stato', 'accettata');
    await page.locator('#ricevute').getByText(/Accettata/).waitFor();
    await page.locator('#filtro').selectOption('storico');
    await page.locator('#inviate').getByText(/Recensione prova/).waitFor();
  });
  await session({}, async page => {
    await go(page, 'messaggi.html?destinatario=' + other);
    await page.locator('#testo').fill('Messaggio sintetico');
    await page.locator('#invia').click();
    await write(page, 'messaggi', 'insert', 'testo', 'Messaggio sintetico');
    await page.getByText('Messaggio sintetico', { exact: true }).waitFor();
  });
  await session({ tables: { notifiche: [{ id: 'n1', utente_id: owner, tipo: 'nuova_prenotazione', messaggio: 'Notifica prova', letta: false, created_at: '2026-01-01T10:00:00Z' }] } }, async page => {
    await go(page, 'notifiche.html');
    await page.getByText('Notifica prova', { exact: true }).waitFor();
    await page.locator('#leggi-tutte').click();
    await write(page, 'notifiche', 'update', 'letta', true);
    await page.locator('#filtro').selectOption('lette');
    await page.getByText('Notifica prova', { exact: true }).waitFor();
  });
  await session({ rpc: { cerca_annunci_solidali: { annunci: [{ id: 'a1', autore_id: other, categoria: 'smarrito', titolo: 'Annuncio prova', comune: 'Roma (RM)', descrizione: 'Descrizione di collaudo', stato: 'pubblicato', created_at: '2026-01-01T10:00:00Z', foto: false }], origine: 'Roma', altri: false } } }, async page => {
    await go(page, 'solidale.html');
    await page.getByRole('heading', { name: 'Annuncio prova' }).waitFor();
  });
  await session({}, async page => {
    await go(page, 'amministrazione.html');
    await page.getByText('Accesso riservato agli amministratori autorizzati.').waitFor();
  });
  await session({ tables: { amministratori: [{ utente_id: owner, ruolo: 'fondatore' }] } }, async page => {
    await go(page, 'amministrazione.html');
    await page.locator('#pannello').waitFor({ state: 'visible' });
    await page.locator('#risorseAdmin').waitFor({ state: 'visible' });
  });
  console.log('PASS UI: profilo, prenotazione, recensione, chat, notifica, Solidale e pannello (diniego e fondatore)');
} finally {
  await browser?.close();
  server.kill();
}
