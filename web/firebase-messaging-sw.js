// Firebase Cloud Messaging service worker (web background notifications).
// Must live at the web root so the browser can register it.
importScripts(
  'https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js',
);
importScripts(
  'https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js',
);

firebase.initializeApp({
  apiKey: 'AIzaSyAjtGczEJkqf-OL0uItqAWtjxgGS9C7d-I',
  authDomain: 'stockbirch-5aacc.firebaseapp.com',
  projectId: 'stockbirch-5aacc',
  storageBucket: 'stockbirch-5aacc.firebasestorage.app',
  messagingSenderId: '636814091455',
  appId: '1:636814091455:web:cbb3adbe99372f4a99120a',
  measurementId: 'G-HRV4VYG40T',
});

const messaging = firebase.messaging();

// Show a notification when a background message arrives.
messaging.onBackgroundMessage((payload) => {
  const title = (payload.notification && payload.notification.title) || 'StockBirch';
  const options = {
    body: (payload.notification && payload.notification.body) || '',
    icon: '/icons/Icon-192.png',
    data: payload.data || {},
  };
  self.registration.showNotification(title, options);
});
