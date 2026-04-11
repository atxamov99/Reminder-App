import api from './api';

function urlBase64ToUint8Array(base64String) {
  const padding = '='.repeat((4 - (base64String.length % 4)) % 4);
  const base64 = (base64String + padding).replace(/-/g, '+').replace(/_/g, '/');
  const rawData = atob(base64);
  return Uint8Array.from([...rawData].map((c) => c.charCodeAt(0)));
}

export async function initPushNotifications() {
  if (!('serviceWorker' in navigator) || !('PushManager' in window)) {
    console.warn('Push notifications are not supported in this browser.');
    return false;
  }

  try {
    // Service Worker ro'yxatdan o'tkazish
    const registration = await navigator.serviceWorker.register('/sw.js', { scope: '/' });
    await navigator.serviceWorker.ready;

    // VAPID public key olish
    const { data } = await api.get('/api/push/vapid-key');
    const convertedKey = urlBase64ToUint8Array(data.publicKey);

    // Ruxsat so'rash
    const permission = await Notification.requestPermission();
    if (permission !== 'granted') {
      console.warn('Notification permission denied.');
      return false;
    }

    // Mavjud subscription tekshirish
    let subscription = await registration.pushManager.getSubscription();

    if (!subscription) {
      subscription = await registration.pushManager.subscribe({
        userVisibleOnly: true,
        applicationServerKey: convertedKey,
      });
    }

    // Backendga yuborish
    await api.post('/api/push/subscribe', { subscription });
    console.log('Push notifications enabled.');
    return true;
  } catch (err) {
    console.error('Push notification setup failed:', err);
    return false;
  }
}

export async function unsubscribePush() {
  if (!('serviceWorker' in navigator)) return;
  try {
    const registration = await navigator.serviceWorker.getRegistration('/sw.js');
    if (!registration) return;
    const subscription = await registration.pushManager.getSubscription();
    if (!subscription) return;
    await api.delete('/api/push/unsubscribe', { data: { endpoint: subscription.endpoint } });
    await subscription.unsubscribe();
  } catch (err) {
    console.error('Unsubscribe failed:', err);
  }
}
