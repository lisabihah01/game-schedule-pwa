const cacheName = 'gameschedule-pwa-v1';
const filesToCache = [
  '/',
  '/manifest.json',
  '/favicon.ico'
];

/* Install the service worker and cache shell contents */
self.addEventListener('install', (e) => {
  e.waitUntil(
    caches.open(cacheName).then((cache) => {
      return cache.addAll(filesToCache);
    })
  );
});

/* Fetch cached resources if offline, else retrieve from network */
self.addEventListener('fetch', (e) => {
  e.respondWith(
    caches.match(e.request).then((response) => {
      return response || fetch(e.request);
    })
  );
});
