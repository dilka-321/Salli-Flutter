// Salli offline support: keeps the app files on the device so it opens without internet.
const CACHE = 'salli-b0f8420883fd';
const CORE = ["./.last_build_id", "./assets/AssetManifest.bin", "./assets/AssetManifest.bin.json", "./assets/FontManifest.json", "./assets/NOTICES", "./assets/fonts/MaterialIcons-Regular.otf", "./assets/packages/flutter_local_notifications_web/web/notifications_service_worker.js", "./assets/shaders/ink_sparkle.frag", "./assets/shaders/stretch_effect.frag", "./canvaskit/canvaskit.js", "./canvaskit/canvaskit.js.symbols", "./canvaskit/canvaskit.wasm", "./canvaskit/webparagraph/canvaskit.js", "./canvaskit/webparagraph/canvaskit.js.symbols", "./canvaskit/webparagraph/canvaskit.wasm", "./canvaskit/wimp.js", "./canvaskit/wimp.js.symbols", "./canvaskit/wimp.wasm", "./favicon.png", "./flutter.js", "./flutter_bootstrap.js", "./icons/Icon-192.png", "./icons/Icon-512.png", "./icons/Icon-maskable-192.png", "./icons/Icon-maskable-512.png", "./icons/apple-touch-icon.png", "./index.html", "./main.dart.js", "./manifest.json", "./version.json"];
const CDN = ['www.gstatic.com', 'fonts.gstatic.com', 'fonts.googleapis.com'];
self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(CORE.map((u) => new Request(u, { cache: 'reload' })))).then(() => self.skipWaiting()));
});
self.addEventListener('activate', (e) => {
  e.waitUntil(caches.keys().then((ks) => Promise.all(ks.filter((k) => k.startsWith('salli-') && k !== CACHE).map((k) => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  const same = url.origin === self.location.origin;
  if (req.mode === 'navigate') {
    // newest page when online, saved page when offline
    e.respondWith(fetch(req).then((r) => { const c = r.clone(); caches.open(CACHE).then((x) => x.put('./index.html', c)); return r; })
      .catch(() => caches.match('./index.html').then((r) => r || caches.match('./'))));
    return;
  }
  if (!same && !CDN.includes(url.hostname)) return; // live data (Supabase, exchange rates) is never cached
  e.respondWith(caches.match(req, { ignoreSearch: same }).then((hit) => hit || fetch(req).then((res) => {
    if (res.ok || res.type === 'opaque') { const c = res.clone(); caches.open(CACHE).then((x) => x.put(req, c)); }
    return res;
  })));
});
