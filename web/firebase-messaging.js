// Import the functions you need from the SDKs you need
import { initializeApp } from "https://www.gstatic.com/firebasejs/9.6.10/firebase-app.js";
import { getMessaging, getToken, onMessage } from "https://www.gstatic.com/firebasejs/9.6.10/firebase-messaging.js";

// Your web app's Firebase configuration
const firebaseConfig = {
  apiKey: "AIzaSyBX1riQl4eDpjiKYhvNlZF3PZ65MzgxH7s",
  appId: "1:61140707727:web:a24dd185aec99b886f03fa",
  messagingSenderId: "61140707727",
  projectId: "vfoods88",
  authDomain: "vfoods88.firebaseapp.com",
  storageBucket: "vfoods88.firebasestorage.app"
};

// Initialize Firebase
const app = initializeApp(firebaseConfig);
const messaging = getMessaging(app);

// Request permission and get token
export function requestNotificationPermission() {
  Notification.requestPermission().then((permission) => {
    if (permission === "granted") {
      // Replace below with your actual VAPID key from Firebase Console > Project Settings > Cloud Messaging > Web Push certificates
      getToken(messaging, { vapidKey: "BPtewm7f_7pvU2XjA89oyXj7IJyPBM4c6a3dr6jOIY2wMigvyb6BoxycPmx7yx2J7K-Al6Phf7PYyeG2aF-AIhU" }).then((currentToken) => {
        if (currentToken) {
          console.log("FCM Token:", currentToken);
          // Send token to API (same as mobile)
          fetch("/api/save-fcm-token", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({
              mobileNumber: "7905539159", // Replace with dynamic value if needed
              token: currentToken,
              platform: "web",
              payload: {
                deviceId: "web-device-id",
                appVersion: "1.0.0",
                customData: ""
              }
            })
          }).then(res => res.json()).then(data => {
            console.log("FCM Token sent to API:", data);
          }).catch(err => {
            console.error("Error sending FCM token to API:", err);
          });
        } else {
          console.warn("No registration token available. Request permission to generate one.");
        }
      }).catch((err) => {
        console.error("An error occurred while retrieving token. ", err);
      });
    }
  });
}

// Listen for foreground messages
onMessage(messaging, (payload) => {
  console.log("Message received. ", payload);
  // Customize notification here
  if (payload.notification) {
    new Notification(payload.notification.title, {
      body: payload.notification.body,
      icon: "/icons/Icon-192.png"
    });
  }
});
