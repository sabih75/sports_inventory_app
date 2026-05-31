importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js');

// Initialize Firebase
firebase.initializeApp({
  apiKey: "AIzaSyB4XRtUl1m_b6Q926fwdIbP42xbqt129Vo",
  authDomain: "sports-database-91629.firebaseapp.com",
  projectId: "sports-database-91629",
  storageBucket: "sports-database-91629.firebasestorage.app",
  messagingSenderId: "177176798662",
  appId: "1:177176798662:web:7437b56e8dd62447cf3ec7",
  measurementId: "G-7DYNJS7LWS"
});

// Retrieve Firebase Messaging
const messaging = firebase.messaging();
