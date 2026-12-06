import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs/promises';
import path from 'node:path';

const origin = 'https://endearing-capybara-2a31b9.netlify.app';
const testApi = 'https://fhlommbvycoqxcxfyjrf.supabase.co';
const publishable = process.env.ANGEL_STAGING_PUBLISHABLE_KEY ?? '';
assert.match(publishable, /^sb_publishable_[a-zA-Z0-9_-]+$/, 'Serve la chiave pubblicabile del progetto di prova');
const target = 'dist-angel-staging';
await fs.mkdir(target);
const files = execFileSync('git',['ls-files','-z'],{encoding:'utf8'}).split('\0')
  .filter(name => /^[a-z0-9._-]+\.(?:html|css|js|webmanifest|json|png|jpe?g|webp|svg|ico)$/i.test(name));
for (const name of files) {
  const output = path.join(target,name);
  if (!/\.(?:html|js|webmanifest|json)$/i.test(name)) {
    await fs.copyFile(name,output);
    continue;
  }
  const input = await fs.readFile(name,'utf8');
  const content = input
    .replace(/https:\/\/angelzampettaamica-creator\.github\.io\/angel-zampetta-amica\/(accesso|nuova-password)\.html/g,(_,route)=>origin+'/'+route+'.html')
    .replace(/https:\/\/[a-z0-9]+\.supabase\.co\b/g,testApi)
    .replace(/sb_publishable_[a-z0-9_-]+/gi,publishable);
  assert.doesNotMatch(content,/sb_secret_|svudedpkugiehiezfupd\.supabase\.co|github\.io\/angel-zampetta-amica\/(?:accesso|nuova-password)\.html/i);
  await fs.writeFile(output,content);
}
await fs.writeFile(path.join(target,'_headers'),'/*\n  X-Robots-Tag: noindex, nofollow\n  Referrer-Policy: no-referrer\n  X-Content-Type-Options: nosniff\n/accesso.html\n  Cache-Control: no-store\n/nuova-password.html\n  Cache-Control: no-store\n/accesso\n  Cache-Control: no-store\n/nuova-password\n  Cache-Control: no-store\n');
for(const [file,route] of [['registrazione.html','accesso.html'],['recupera-password.html','nuova-password.html']]) {
  const html=await fs.readFile(path.join(target,file),'utf8');
  assert.ok(html.includes(origin+'/'+route));
  assert.ok(html.includes(testApi) && html.includes(publishable));
}
console.log('Pacchetto preparato: '+files.length+' file, endpoint di prova e 2 callback verificate.');
