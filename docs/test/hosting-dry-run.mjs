import assert from 'node:assert/strict';
import { execFileSync, spawn } from 'node:child_process';
import fs from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';

const origin = 'http://127.0.0.1:8787';
const temp = await fs.mkdtemp(path.join(os.tmpdir(), 'angel-static-'));
const assets = path.join(temp, 'dist');
const tracked = execFileSync('git', ['ls-files', '-z'], { encoding: 'utf8' }).split('\0');
const publicAssets = tracked.filter(file => !file.includes('/') && /\.(html|css|js|png|jpe?g|svg|ico|webp|avif|webmanifest|woff2)$/i.test(file));
assert.ok(publicAssets.filter(file => file.endsWith('.html')).length >= 24);
let child;
try {
  await fs.mkdir(assets);
  for (const file of publicAssets) {
    if (!/\.(html|js|webmanifest)$/i.test(file)) {
      await fs.copyFile(file, path.join(assets, file));
      continue;
    }
    const original = await fs.readFile(file, 'utf8');
    const copy = original
      .replace(/https:\/\/angelzampettaamica-creator\.github\.io\/angel-zampetta-amica\/(accesso|nuova-password)\.html/g, (_, route) => origin + '/' + route)
      .replace(/https:\/\/[a-z0-9]+\.supabase\.co\b/g, 'https://angel-staging.invalid')
      .replace(/sb_publishable_[a-z0-9_-]+/gi, 'sb_publishable_fixture_only');
    assert.doesNotMatch(copy, /https:\/\/[a-z0-9]+\.supabase\.co\b|sb_secret_|https:\/\/angelzampettaamica-creator\.github\.io\/angel-zampetta-amica\/(?:accesso|nuova-password)\.html/i);
    await fs.writeFile(path.join(assets, file), copy);
  }
  await fs.writeFile(path.join(assets, '404.html'), '<!doctype html><html lang="it"><title>Pagina non trovata</title><h1>Pagina non trovata</h1></html>');
  await fs.writeFile(path.join(assets, '_headers'), '/*\n  Referrer-Policy: no-referrer\n  X-Content-Type-Options: nosniff\n/accesso\n  Cache-Control: no-store\n/nuova-password\n  Cache-Control: no-store\n');
  await fs.writeFile(path.join(temp, 'wrangler.json'), JSON.stringify({
    name: 'angel-local-dry-run',
    compatibility_date: '2026-12-05',
    assets: { directory: './dist', html_handling: 'auto-trailing-slash', not_found_handling: '404-page' }
  }));
  child = spawn(path.resolve('node_modules/.bin/wrangler'), ['dev','--local','--ip','127.0.0.1','--port','8787','--config',path.join(temp,'wrangler.json')], {
    env: { ...process.env, WRANGLER_SEND_METRICS: 'false' }, stdio: 'inherit'
  });
  for (let i=0; i<80; i++) {
    if (child.exitCode !== null) throw Error('Wrangler locale si è chiuso');
    if (await fetch(origin).then(response => response.ok).catch(() => false)) break;
    await new Promise(resolve => setTimeout(resolve,250));
  }
  for (const route of ['/', '/accesso', '/registrazione', '/nuova-password', '/area-personale', '/solidale', '/offline', '/sw.js', '/manifest.webmanifest', '/icon-192.png']) {
    assert.equal((await fetch(origin + route)).status, 200, route);
  }
  for (const route of ['accesso','nuova-password']) {
    const response = await fetch(origin + '/' + route + '.html?code=fittizio');
    assert.equal(response.status, 200);
    assert.equal(new URL(response.url).pathname, '/' + route);
    assert.equal(new URL(response.url).searchParams.get('code'), 'fittizio');
    assert.match(response.headers.get('cache-control') ?? '', /no-store/);
    assert.equal(response.headers.get('referrer-policy'), 'no-referrer');
  }
  for (const [page, callback] of [['registrazione','accesso'],['recupera-password','nuova-password']]) {
    const html = await fetch(origin + '/' + page).then(response => response.text());
    assert.ok(html.includes(origin + '/' + callback));
  }
  const manifest = await fetch(origin + '/manifest.webmanifest').then(response => response.json());
  assert.equal(new URL(manifest.start_url, origin + '/manifest.webmanifest').origin, origin);
  assert.equal((await fetch(origin + '/rotta-fittizia-assente')).status, 404);
  console.log('PASS Workers locale: 10 risorse, 2 callback con query e no-store, 2 URL Auth, manifest e 404');
} finally {
  if (child && child.exitCode === null) {
    const closed = new Promise(resolve => child.once('close', resolve));
    child.kill();
    await closed;
  }
  await fs.rm(temp, { recursive:true, force:true });
}
