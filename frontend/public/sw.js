self.addEventListener('push', (event) => {
  if (!event.data) return;

  let data;
  try {
    data = event.data.json();
  } catch {
    data = { title: 'Eslatma', body: event.data.text() };
  }

  event.waitUntil(
    self.registration.showNotification(data.title || 'Eslatma', {
      body: data.body || 'Eslatma vaqti keldi!',
      icon: '/favicon.svg',
      badge: '/favicon.svg',
      tag: `reminder-${data.reminderId || Date.now()}`,
      requireInteraction: true,
      vibrate: [200, 100, 200, 100, 200],
      data: { reminderId: data.reminderId, url: '/' },
    })
  );
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  event.waitUntil(
    clients.matchAll({ type: 'window', includeUncontrolled: true }).then((clientList) => {
      for (const client of clientList) {
        if (client.url.includes(self.location.origin) && 'focus' in client) {
          return client.focus();
        }
      }
      if (clients.openWindow) {
        return clients.openWindow('/');
      }
    })
  );
});
