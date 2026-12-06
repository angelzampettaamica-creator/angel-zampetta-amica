import assert from 'node:assert/strict';
import { randomUUID, createHash } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { createServer } from 'node:https';
import { request as upstream } from 'node:http';
import { execFile, execFileSync } from 'node:child_process';
import { promisify } from 'node:util';
import { chromium } from 'playwright';

const host = '127.0.0.1';
const port = 8443;
const origin = 'https://' + host + ':' + port;
const mail = 'http://127.0.0.1:54324';
const config = JSON.parse(await readFile('.beta-local.json', 'utf8'));
const upstreamURL = new URL(config.API_URL);
assert.equal(upstreamURL.protocol, 'http:');
assert.ok(['localhost','127.0.0.1'].includes(upstreamURL.hostname));
assert.equal(upstreamURL.port, '54321');
const publishable = config.PUBLISHABLE_KEY || config.ANON_KEY;
assert.ok(publishable);
const sdk = await readFile('.beta-sdk.js');
assert.equal(createHash('sha384').update(sdk).digest('base64'), 'A97u3Qnt9GZHURO9YJZRe7VQgGUeFzcv6I1oIGnUTxQrCxnpQMwR0/G8F2zt9abZ');
const files = new Set(execFileSync('git',['ls-files','-z'],{ encoding:'utf8' }).split('\0').filter(f => /^[a-z0-9._-]+\.(?:html|css|js|webmanifest|png|jpg|webp)$/i.test(f)));
const mime = { '.html':'text/html; charset=utf-8','.css':'text/css','.js':'text/javascript','.webmanifest':'application/manifest+json','.png':'image/png','.jpg':'image/jpeg','.webp':'image/webp' };

const server = createServer({cert:await readFile('.beta-cert.pem'),key:await readFile('.beta-key.pem')}, async (req, res) => {
  const url = new URL(req.url, origin);
  if (/^\/(auth|rest|storage)\/v1\//.test(url.pathname)) {
    const headers = { ...req.headers, host: upstreamURL.host };
    const proxy = upstream(new URL(url.pathname + url.search, upstreamURL), {method:req.method,headers}, response => {
      res.writeHead(response.statusCode, response.headers);
      response.pipe(res);
    });
    proxy.on('error', () => res.writeHead(502).end());
    req.pipe(proxy);
    return;
  }
  const file = url.pathname === '/' ? 'index.html' : url.pathname.slice(1);
  if (!files.has(file)) { res.writeHead(404).end(); return; }
  let bytes = await readFile(file);
  if (file.endsWith('.html') || file.endsWith('.js')) {
    const content = bytes.toString()
      .replace(/https:\/\/angelzampettaamica-creator\.github\.io\/angel-zampetta-amica\/(accesso|nuova-password)\.html/g, (_, name) => origin + '/' + name + '.html')
      .replace(/https:\/\/[a-z0-9]+\.supabase\.co\b/g, origin)
      .replace(/sb_publishable_[a-z0-9_-]+/gi, publishable);
    if (/https:\/\/[a-z0-9]+\.supabase\.co\b|\bsb_secret_/i.test(content)) { res.writeHead(500).end(); return; }
    bytes = content;
  }
  res.writeHead(200, {
    'Content-Type':mime[file.slice(file.lastIndexOf('.'))],
    'Referrer-Policy':'no-referrer',
    'Cache-Control':'no-store'
  }).end(bytes);
});
await new Promise(resolve => server.listen(port, host, resolve));

async function mailCallback(email,type,pageName) {
  for (let i=0;i<35;i++) {
    const list = await fetch(mail+'/api/v1/messages').then(r=>r.json());
    for (const summary of (list.messages ?? []).filter(x=>x.To?.some(t=>t.Address===email))) {
      const row = await fetch(mail+'/api/v1/message/'+summary.ID).then(r=>r.json());
      const message = (row.HTML ?? '') + '\n' + (row.Text ?? '');
      for (const match of message.replaceAll('&amp;','&').matchAll(/https?:\/\/[^\s"'<>]+/g)) {
        const link = new URL(match[0]);
        if (!link.pathname.endsWith('/verify') || link.searchParams.get('type')!==type) continue;
        assert.ok(['localhost','127.0.0.1'].includes(link.hostname) && link.port==='54321');
        const res = await fetch(link, { redirect:'manual' });
        assert.ok([302,303,307].includes(res.status), 'redirect mail locale');
        const callback = new URL(res.headers.get('location'));
        assert.ok(callback.origin===origin && callback.pathname==='/'+pageName+'.html', 'callback HTTPS previsto');
        return callback.href;
      }
    }
    await new Promise(resolve=>setTimeout(resolve,300));
  }
  assert.fail('Messaggio fittizio non arrivato in Mailpit');
}

let browser;
try {
  const { stdout: status } = await promisify(execFile)('curl',['--max-time','10','--silent','--show-error','--fail','--cacert','.beta-cert.pem','--output','/dev/null','--write-out','%{http_code}',origin+'/accesso.html'],{encoding:'utf8'});
  assert.equal(status,'200');
  browser = await chromium.launch();
  const context = await browser.newContext({ignoreHTTPSErrors:true,serviceWorkers:'block'});
  let forbidden = 0;
  await context.route('**/*', route => {
    const url = route.request().url();
    if (url.startsWith(origin+'/')) return route.continue();
    if (url === 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.119.2/dist/umd/supabase.js') {
      return route.fulfill({body:sdk,headers:{ 'Content-Type':'text/javascript','Access-Control-Allow-Origin':origin }});
    }
    forbidden++;
    return route.abort();
  });
  const page = await context.newPage();
  const email = 'angel-ui-' + randomUUID() + '@example.invalid';
  const password = randomUUID() + 'aA1!';
  const next = randomUUID() + 'bB2!';
  const open = name => page.goto(origin+'/'+name+'.html');
  const login = async value => {
    await open('accesso');
    await page.locator('#email').fill(email);
    await page.locator('#password').fill(value);
    await page.locator('#accesso button[type=submit]').click();
  };
  await open('registrazione');
  await page.locator('#nome').fill('Persona fittizia');
  await page.locator('#email').fill(email);
  await page.locator('#password').fill(password);
  await page.locator('#registrazione button[type=submit]').click();
  await page.getByText('Controlla la tua email per confermare la registrazione!').waitFor();
  await page.goto(await mailCallback(email,'signup','accesso'));
  await login(password);
  await page.waitForURL('**/area-personale.html');
  await page.waitForFunction(() => document.getElementById('messaggio')?.textContent.includes('Benvenuto! Accesso effettuato'));
  console.log('PASS HTTPS locale e registrazione/conferma/login via interfaccia');

  await open('recupera-password');
  await page.locator('#email').fill(email);
  await page.locator('#recupero button[type=submit]').click();
  await page.getByText(/riceverai un’email con le istruzioni/).waitFor();
  await page.goto(await mailCallback(email,'recovery','nuova-password'));
  await page.locator('#password').fill(next);
  await page.locator('#conferma').fill(next);
  await page.locator('#nuovaPassword button[type=submit]').click();
  await page.getByText('Ora puoi accedere con la nuova password.').waitFor();
  await login(password);
  await page.getByText(/Email o password non corrette/).waitFor();
  await login(next);
  await page.waitForURL('**/area-personale.html');
  await page.waitForFunction(() => document.getElementById('messaggio')?.textContent.includes('Benvenuto! Accesso effettuato'));
  assert.equal(forbidden,0,'nessuna richiesta esterna dal frontend');
  console.log('PASS recupero via interfaccia, password vecchia respinta, nuova accettata');
} catch (error) {
  console.error(String(error.stack || error).replace(/([?#][^\s"'<>]*)(access_token|refresh_token|token|code)=[^\s"'<>]*/gi,'[parametri omessi]'));
  process.exitCode = 1;
} finally {
  await browser?.close();
  await new Promise(resolve=>server.close(resolve));
}
