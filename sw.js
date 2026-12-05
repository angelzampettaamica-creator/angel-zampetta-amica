/* Solo le risorse pubbliche necessarie alla pagina offline sono memorizzate. */
const scope = self.registration.scope;
const prefix = 'aza-offline:' + scope + ':';
const cacheName = prefix + 'v2';
const offline = new URL('offline.html', scope).href;
const icon = new URL('icon-192.png', scope).href;

self.addEventListener('install', event => {
  event.waitUntil(caches.open(cacheName).then(cache => cache.addAll([offline, icon])));
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(key => key.startsWith(prefix) && key !== cacheName).map(key => caches.delete(key)));
    const legacy = keys.includes('aza-offline-v1') && await caches.open('aza-offline-v1');
    if (legacy && await legacy.match(offline)) await caches.delete('aza-offline-v1');
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET' || !request.url.startsWith(scope)) return;

  if (request.mode === 'navigate') {
    event.respondWith(fetch(request, { cache: 'no-store' }).catch(async () => {
      const cache = await caches.open(cacheName);
      return await cache.match(offline) || new Response('Connessione non disponibile. Riprova quando sei online.', {
        status: 503,
        headers: { 'Content-Type': 'text/plain; charset=utf-8' }
      });
    }));
  } else if (request.url === icon) {
    event.respondWith(fetch(request).catch(async () => {
      const cache = await caches.open(cacheName);
      return await cache.match(icon) || Response.error();
    }));
  }
});
