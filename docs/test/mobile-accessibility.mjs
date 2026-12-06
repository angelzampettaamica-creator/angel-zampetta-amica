import assert from 'node:assert/strict';
import { spawn, execFileSync } from 'node:child_process';
import fs from 'node:fs';
import { chromium, firefox, webkit } from 'playwright';
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);

const origin = 'http://127.0.0.1:8765';
const files = ["index.html","area-personale.html","accesso.html","registrazione.html","recupera-password.html","nuova-password.html","profilo-custode.html","i-miei-animali.html","le-mie-prenotazioni.html","i-miei-messaggi.html","messaggi.html","notifiche.html","amministrazione.html","solidale.html","assistenza.html","offline.html","cerca-custodi.html","privacy.html","condizioni.html","community.html","richiedi-prenotazione.html","segnala.html"];
const redirects = { 'admin-demo.html': '/index.html', 'admin.html': '/amministrazione.html#segnalazioniProfili' };
const tracked = execFileSync('git', ['ls-files', ':(top,glob)*.html'], { encoding: 'utf8' }).trim().split('\n').sort();
assert.deepEqual([...files, ...Object.keys(redirects)].sort(), tracked);
for (const file of files) {
  const scriptTags = html => (html.match(/<script\b[^>]*>[\s\S]*?<\/script>/gi) ?? []).filter(tag => !tag.includes('src="pwa.js?') && tag !== '<script src="storico-custodie-minimo.js" defer></script>' && tag !== '<script src="richiesta-chiusura-account.js" defer></script>');
  const previous = execFileSync('git', ['show', 'd01581931d96dada80d910a27b93d1b9d28734c8:' + file], { encoding: 'utf8' });
  assert.deepEqual(scriptTags(fs.readFileSync(file, 'utf8')), scriptTags(previous), file + ': script applicativi');
}
console.log('24/24 file HTML inventariati; script applicativi escluso il client PWA identici sulle 22 schermate');
const server = spawn('python3', ['-m', 'http.server', '8765', '--bind', '127.0.0.1'], { stdio: 'ignore' });
let browser;
try {
  for (let attempt = 0; attempt < 30; attempt++) {
    if (await fetch(origin).then(response => response.ok).catch(() => false)) break;
    await new Promise(resolve => setTimeout(resolve, 200));
  }
  const engines = [chromium, firefox, webkit];
  for (const engine of engines) {
  browser = await engine.launch();
  const context = await browser.newContext({ serviceWorkers: 'block' });
  await context.route('**/*', route => {
    return route.request().url().startsWith(origin + '/') ? route.continue() : route.abort();
  });
  const page = await context.newPage();
  for (const width of [320, 390, 768, 1280]) {
    await page.setViewportSize({ width, height: 800 });
    for (const file of files) {
      await page.goto(origin + '/' + file);
      assert.equal(await page.locator('main#contenuto-principale').count(), 1, file);
      assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth + 1), file + ': overflow ' + width);
      await page.keyboard.press('Tab');
      assert.equal(await page.locator(':focus').getAttribute('href'), '#contenuto-principale', file);
      await page.keyboard.press('Enter');
      assert.equal(await page.locator(':focus').getAttribute('id'), 'contenuto-principale', file);
      for (const item of await page.locator('.aza-nav a, .bottom-nav a, .aza-context-nav a').all()) {
        const rect = await item.boundingBox();
        assert.ok(rect && rect.height >= 44 && rect.width >= 24, file + ': bersaglio navigazione');
      }
    }
  }
  for (const [file, target] of Object.entries(redirects)) {
    await page.goto(origin + '/' + file);
    await page.waitForURL(origin + target);
  }
  await page.setViewportSize({ width: 390, height: 800 });
  let findings = 0;
  for (const file of files) {
    await page.goto(origin + '/' + file);
    await page.addScriptTag({ path: require.resolve('axe-core/axe.min.js') });
    const violations = await page.evaluate(async () => (await axe.run({
      runOnly: { type: 'tag', values: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa'] }
    })).violations.map(item => ({ id: item.id, nodes: item.nodes.map(node => node.target.join(' ')) })));
    findings += violations.length;
    if (violations.length) console.log(file + ' AXE ' + JSON.stringify(violations));
  }
  assert.equal(findings, 0, engine.name() + ': segnalazioni axe');
  await page.goto(origin + '/accesso.html');
  await page.getByRole('button', { name: 'Mostra password' }).click();
  assert.equal(await page.getByLabel('Password', { exact: true }).getAttribute('type'), 'text');
  await page.getByRole('button', { name: 'Nascondi password' }).click();
  assert.equal(await page.getByLabel('Password', { exact: true }).getAttribute('type'), 'password');
  console.log(engine.name() + ': 88/88 combinazioni, 2/2 redirect e zero segnalazioni axe nel campione statico');
  console.log('2/2 cambi di visibilità della password');
  await browser.close();
  browser = undefined;
  }
} finally {
  await browser?.close();
  server.kill();
}
