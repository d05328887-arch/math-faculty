// Сайт работает и без интернета: страницы и данные берутся из сохранённой копии.
// Личные данные (ответы сервера) лежат отдельно в 'mf-api' и стираются при выходе.
var STATIC = 'mf2', API = 'mf-api';
self.addEventListener('install', function () { self.skipWaiting(); });
self.addEventListener('activate', function (e) {
  e.waitUntil(caches.keys().then(function (ks) {
    return Promise.all(ks.filter(function (k) { return k !== STATIC && k !== API; }).map(function (k) { return caches.delete(k); }));
  }).then(function () { return self.clients.claim(); }));
});
self.addEventListener('fetch', function (e) {
  var q = e.request; if (q.method !== 'GET') return;
  var u = new URL(q.url); if (u.protocol !== 'https:' && u.protocol !== 'http:') return;
  var api = /\.supabase\.co$/.test(u.hostname);
  if (api && (u.pathname.indexOf('/storage/') === 0 || u.pathname.indexOf('/realtime/') === 0)) return;
  e.respondWith(fetch(q).then(function (r) {
    if (r.status === 200 || (!api && r.type === 'opaque')) { var c = r.clone(); caches.open(api ? API : STATIC).then(function (k) { k.put(q, c); }); }
    return r;
  }).catch(function () { return caches.match(q).then(function (m) { return m || Response.error(); }); }));
});
