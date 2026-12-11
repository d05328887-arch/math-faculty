// Сайт работает и без интернета: страницы и данные берутся из сохранённой копии.
// Личные данные (ответы сервера) лежат отдельно в 'mf-api' и стираются при выходе.
var STATIC = 'mf10', API = 'mf-api';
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
  // страницы, скрипты и стили сайта всегда сверяем с сервером — обновления видны сразу
  var fresh = !api && u.origin === self.location.origin && (q.mode === 'navigate' || /(\.html|\.js|\.css|\.webmanifest|\/)$/.test(u.pathname));
  var net = fresh ? fetch(new Request(q.url, { cache: 'no-cache', credentials: 'same-origin' })) : fetch(q);
  e.respondWith(net.then(function (r) {
    if (r.status === 200 || (!api && r.type === 'opaque')) { var c = r.clone(); caches.open(api ? API : STATIC).then(function (k) { k.put(q, c); }); }
    return r;
  }).catch(function () { return caches.match(q).then(function (m) { return m || Response.error(); }); }));
});

// Уведомления на телефон: показать и открыть нужную страницу по нажатию.
self.addEventListener('push', function (e) {
  var d = {};
  try { d = e.data ? e.data.json() : {}; } catch (x) { d = { body: e.data ? e.data.text() : '' }; }
  e.waitUntil(self.registration.showNotification(d.title || 'Факультет математики', {
    body: d.body || '', icon: 'icon-192.png', badge: 'icon-192.png', tag: d.tag || 'mf', renotify: true,
    data: { url: d.url || '#home' }
  }));
});
self.addEventListener('notificationclick', function (e) {
  e.notification.close();
  var h = (e.notification.data && e.notification.data.url) || '#home';
  var u = new URL('index.html' + h, self.registration.scope).href;
  e.waitUntil(self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(function (ws) {
    for (var i = 0; i < ws.length; i++) {
      var w = ws[i];
      if (w.url.indexOf(self.registration.scope) === 0 && 'focus' in w) {
        return w.focus().then(function (f) { return f && f.navigate ? f.navigate(u) : f; });
      }
    }
    return self.clients.openWindow(u);
  }));
});
