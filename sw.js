/* Cache limitata alla schermata offline e all'icona pubblica. */
const CACHE='aza-offline-v1';
const offline=new URL('offline.html',self.registration.scope).href;
const icon=new URL('icon-192.png',self.registration.scope).href;
self.addEventListener('install',event=>{event.waitUntil(caches.open(CACHE).then(cache=>cache.addAll([offline,icon])).then(()=>self.skipWaiting()));});
self.addEventListener('activate',event=>{event.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k.startsWith('aza-offline-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim()));});
self.addEventListener('fetch',event=>{
  const req=event.request,u=new URL(req.url);
  if(req.method!=='GET'||u.origin!==self.location.origin||!u.href.startsWith(self.registration.scope))return;
  if(req.mode==='navigate'){event.respondWith(fetch(req,{cache:'no-store'}).catch(async()=>await caches.match(offline)||new Response('Connessione non disponibile. Riprova quando sei online.',{status:503,headers:{'Content-Type':'text/plain; charset=utf-8'}})));return;}
  if(u.href===icon)event.respondWith(fetch(req).catch(async()=>await caches.match(icon)||Response.error()));
});