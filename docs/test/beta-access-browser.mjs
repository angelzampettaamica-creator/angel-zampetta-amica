import assert from 'node:assert/strict';
import { chromium } from 'playwright';
import { betaGate } from './beta-edge.mjs';

const origin = 'https://beta.example.invalid';
const backend = 'https://test.supabase.co';
const gate = betaGate({ url: backend, origin, key: 'public-fixture',
  requestSupabase: async () => Response.json(true) });
const browser = await chromium.launch({
  ...(process.env.CHROMIUM_PATH ? { executablePath: process.env.CHROMIUM_PATH } : {}),
  args: ['--no-sandbox'],
});
try {
  const page = await browser.newPage();
  let changed = false;
  await page.route(backend + '/**', async route => {
    const req = route.request();
    const cors = { 'access-control-allow-origin': origin,
      'access-control-allow-headers': 'apikey, content-type, authorization',
      'access-control-allow-methods': 'POST, PUT, OPTIONS' };
    if (req.method() === 'OPTIONS') return route.fulfill({ status: 204, headers: cors });
    if (req.method() === 'PUT') changed = req.postDataJSON().password === 'FakePassword2!';
    await route.fulfill({ json: { access_token: 'fixture.jwt.token', refresh_token: 'fixture', expires_in: 3600 }, headers: cors });
  });
  await page.route(origin + '/**', async route => {
    const req = route.request();
    const headers = await req.allHeaders();
    if (!headers.cookie) {
      const cookies = await page.context().cookies(origin);
      headers.cookie = cookies.map(cookie => cookie.name + '=' + cookie.value).join('; ');
    }
    const response = await gate(new Request(req.url(), { method: req.method(), headers }),
      () => new Response('pagina riservata'));
    await route.fulfill({ status: response.status, headers: Object.fromEntries(response.headers), body: await response.text() });
  });
  assert.equal((await page.goto(origin)).status(), 403);
  await page.goto(origin + '/__beta/ingresso');
  await page.getByLabel('Email').fill('angel@example.invalid');
  await page.getByLabel('Password').fill('FakePassword1!');
  await page.getByRole('button', { name: 'Accedi' }).click();
  await page.waitForURL(origin + '/');
  assert.match(await page.locator('body').innerText(), /pagina riservata/);
  const cookie = (await page.context().cookies(origin)).find(x => x.name === '__Host-angel-beta');
  assert.ok(cookie?.httpOnly && cookie.secure);
  assert.ok(await page.evaluate(() => localStorage.getItem('sb-test-auth-token')));
  await page.goto(origin + '/__beta/ingresso#type=recovery&access_token=fixture.jwt.token');
  await page.getByLabel('Password').fill('FakePassword2!');
  await page.getByRole('button', { name: 'Salva nuova password' }).click();
  await page.waitForURL(origin + '/__beta/ingresso?recuperato=1');
  assert.ok(changed);
  assert.ok(!(await page.context().cookies(origin)).some(x => x.name === '__Host-angel-beta'));
  console.log('PASS Chromium isolato: ingresso, cookie, pagina protetta e schermata di recupero');
} finally {
  await browser.close();
}
