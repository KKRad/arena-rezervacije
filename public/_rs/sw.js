// Minimalan service worker — samo da ispuni uslov za instalaciju na Android (Chrome).
// Namjerno ne kešira ništa (uvijek svježi podaci o terminima); samo prosljeđuje mrežne zahtjeve.
self.addEventListener('install', (e) => self.skipWaiting());
self.addEventListener('activate', (e) => self.clients.claim());
self.addEventListener('fetch', (e) => e.respondWith(fetch(e.request)));
