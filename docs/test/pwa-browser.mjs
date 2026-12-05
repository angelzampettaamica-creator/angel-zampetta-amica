import assert from 'node:assert/strict';
import { createServer } from 'node:http';
import fs from 'node:fs/promises';
import { chromium, webkit } from 'playwright';

const port = 8768;
const origin = 'http://127.0.0.1:' + port;
const base = origin + '/angel/';
const mime = { '.html':'text/html; charset=utf-8', '.js':'text/javascript', '.css':'text/css', '.png':'image/png', '.webmanifest':'application/manifest+json' };
let version = 'v2';
let disconnectOrigin = false;
const server = createServer(async (req,res) => {
  if (disconnectOrigin) { req.socket.destroy(); return; }
  const match = new URL(req.url, origin).pathname.match(/^\/angel\/([a-z0-9._-]*)$/i);
  if (!match) { res.writeHead(404).end(); return; }
  const file = match[1] || 'index.html';
  try {
    let content = await fs.readFile(file);
    if (file === 'sw.js') content = content.toString().replace("prefix + 'v2'", "prefix + '" + version + "'");
    res.writeHead(200, { 'Content-Type': mime[file.slice(file.lastIndexOf('.'))] || 'application/octet-stream', 'Cache-Control':'no-store' }).end(content);
  } catch { res.writeHead(404).end(); }
});
await new Promise(resolve => server.listen(port, '127.0.0.1', resolve));

try {
  const manifest = await fetch(base + 'manifest.webmanifest').then(r => r.json());
  assert.equal(manifest.display, 'standalone');
  assert.equal(new URL(manifest.start_url, base).href, base + 'area-personale.html');
  assert.equal(new URL(manifest.scope, base).href, base);
  assert.equal(manifest.background_color, '#fffdf1');
  for (const [file,w,h] of [
    ['icon-192.png',192,192],['icon-512.png',512,512],['icon-180.png',180,180],
    ['startup-750x1334.png',750,1334],['startup-1170x2532.png',1170,2532],
    ['startup-1179x2556.png',1179,2556],['startup-1290x2796.png',1290,2796]
  ]) {
    const bytes=await fs.readFile(file);
    assert.deepEqual([bytes.readUInt32BE(16),bytes.readUInt32BE(20)],[w,h],file);
  }

  for (const engine of [chromium, webkit]) {
    version = 'v2';
    const browser = await engine.launch();
    try {
      const context = await browser.newContext({ viewport: { width:390, height:844 }, deviceScaleFactor:3, isMobile:true, hasTouch:true });
      await context.route('**/*', route => route.request().url().startsWith(base) ? route.continue() : route.abort());
      let page = await context.newPage();
      await page.goto(base);
      await page.waitForFunction(() => !!navigator.serviceWorker.controller);
      assert.equal(await page.locator('link[rel="apple-touch-startup-image"]').count(), 4);
      assert.equal(await page.locator('link[rel="apple-touch-icon"]').getAttribute('href'), 'icon-180.png');

      if (engine === chromium) {
        const cdp = await context.newCDPSession(page);
        const info = await cdp.send('Page.getAppManifest');
        assert.equal(info.url, base + 'manifest.webmanifest');
        const result = await cdp.send('Page.getInstallabilityErrors');
        assert.deepEqual(result.installabilityErrors, []);
        const inMask = await page.evaluate(async () => {
          const image = new Image();
          image.src = 'icon-512.png';
          await image.decode();
          const canvas = document.createElement('canvas');
          canvas.width = canvas.height = 512;
          const ctx = canvas.getContext('2d');
          ctx.drawImage(image, 0, 0);
          const pixels = ctx.getImageData(0,0,512,512).data;
          let mark = 0;
          for(let index=0;index<pixels.length;index+=4) {
            if(pixels[index+3]!==255) return false;
            if(pixels[index]<220 || pixels[index+1]<220 || pixels[index+2]<180) continue;
            mark++;
            const x=index/4%512, y=Math.floor(index/4/512);
            if(Math.hypot(x-256,y-256)>204.8) return false;
          }
          return mark>100;
        });
        assert.ok(inMask, 'segno ufficiale nell’area maskable');
      }

      await page.evaluate(async () => {
        const cache = await caches.open('cache-indipendente');
        await cache.put('indipendente',new Response('probe'));
      });
      const stored = await page.evaluate(async () => {
        const cache = await caches.open((await caches.keys()).find(key => key.includes('aza-offline:') && key.endsWith(':v2')));
        return (await cache.keys()).map(request => new URL(request.url).pathname).sort();
      });
      assert.deepEqual(stored, ['/angel/icon-192.png','/angel/offline.html']);
      if (engine === chromium) await context.setOffline(true);
      else disconnectOrigin = true;
      await page.goto(base + 'le-mie-prenotazioni.html');
      await page.getByRole('heading', { name:'Connessione non disponibile' }).waitFor();
      await page.waitForFunction(() => document.querySelector('main img').naturalWidth > 0);
      if (engine === chromium) await context.setOffline(false);
      else disconnectOrigin = false;
      await page.getByRole('button', { name:'Riprova' }).click();
      await page.getByRole('heading', { name:/Le mie prenotazioni/ }).waitFor();
      await page.goto(base);
      await page.getByRole('heading', { level:1, name:/Oggi aiuti tu/ }).waitFor();

      version = 'v3';
      await page.evaluate(async () => (await navigator.serviceWorker.getRegistration()).update());
      await page.locator('#aza-pwa-update').waitFor();
      assert.equal(page.url(),base);
      assert.ok(await page.evaluate(async () => !!(await navigator.serviceWorker.getRegistration()).waiting));
      await page.close();
      page = await context.newPage();
      await page.goto(base);
      await page.waitForFunction(async () => {
        const names = await caches.keys();
        const pwa = names.filter(key => key.startsWith('aza-offline:'));
        return pwa.length === 1 && pwa[0].endsWith(':v3') && names.includes('cache-indipendente');
      });
      console.log(engine.name() + ': PASS offline, ritorno online, aggiornamento in attesa, nuova attivazione, cache isolate');
      await context.close();
    } finally { await browser.close(); }
  }
  console.log('PASS manifest e 7 immagini; Chromium idoneità manifest e safe zone dell’icona');
} finally { await new Promise(resolve => server.close(resolve)); }
