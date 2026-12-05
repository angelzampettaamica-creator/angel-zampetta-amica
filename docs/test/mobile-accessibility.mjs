import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { chromium } from 'playwright';

const origin = 'http://127.0.0.1:8765';
const files = ["index.html","area-personale.html","accesso.html","cerca-custodi.html","le-mie-prenotazioni.html","notifiche.html"];
const server = spawn('python3', ['-m', 'http.server', '8765', '--bind', '127.0.0.1'], { stdio: 'ignore' });
let browser;
try {
  for (let attempt = 0; attempt < 30; attempt++) {
    if (await fetch(origin).then(response => response.ok).catch(() => false)) break;
    await new Promise(resolve => setTimeout(resolve, 200));
  }
  browser = await chromium.launch();
  const context = await browser.newContext({ serviceWorkers: 'block' });
  await context.route('**/*', route => {
    return route.request().url().startsWith(origin + '/') ? route.continue() : route.abort();
  });
  const page = await context.newPage();
  for (const width of [320, 360, 390, 768]) {
    await page.setViewportSize({ width, height: 800 });
    for (const file of files) {
      await page.goto(origin + '/' + file);
      assert.equal(await page.locator('main#contenuto-principale').count(), 1, file);
      assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth + 1), file + ': overflow ' + width);
      await page.keyboard.press('Tab');
      assert.equal(await page.locator(':focus').getAttribute('href'), '#contenuto-principale', file);
      await page.keyboard.press('Enter');
      assert.equal(await page.locator(':focus').getAttribute('id'), 'contenuto-principale', file);
      for (const item of await page.locator('.aza-nav a, .bottom-nav a').all()) {
        const rect = await item.boundingBox();
        assert.ok(rect && rect.height >= 44 && rect.width >= 24, file + ': bersaglio navigazione');
      }
    }
  }
  await page.goto(origin + '/accesso.html');
  await page.getByRole('button', { name: 'Mostra password' }).click();
  assert.equal(await page.getByLabel('Password', { exact: true }).getAttribute('type'), 'text');
  await page.getByRole('button', { name: 'Nascondi password' }).click();
  assert.equal(await page.getByLabel('Password', { exact: true }).getAttribute('type'), 'password');
  console.log('24/24 combinazioni pagina/viewport: larghezza, tastiera e navigazione verificate');
  console.log('2/2 cambi di visibilità della password');
} finally {
  await browser?.close();
  server.kill();
}
