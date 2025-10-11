// Import Firebase scripts
importScripts("https://www.gstatic.com/firebasejs/9.6.10/firebase-app.js");
importScripts("https://www.gstatic.com/firebasejs/9.6.10/firebase-messaging.js");

// Firebase config (copied from firebase_options.dart)
firebase.initializeApp({
  apiKey: "AIzaSyBX1riQl4eDpjiKYhvNlZF3PZ65MzgxH7s",
  appId: "1:61140707727:web:a24dd185aec99b886f03fa",
  messagingSenderId: "61140707727",
  projectId: "vfoods88",
  authDomain: "vfoods88.firebaseapp.com",
  storageBucket: "vfoods88.firebasestorage.app",
});

// Retrieve messaging
const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage(function(payload) {
  console.log('[firebase-messaging-sw.js] Received background message ', payload);

  const notificationTitle = payload.notification?.title || "Background Message Title";
  const notificationOptions = {
    body: payload.notification?.body || "Background Message body",
    icon: '/icons/Icon-192.png',
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
