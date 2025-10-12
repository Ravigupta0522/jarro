// import 'dart:io';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
// import 'package:vfoods/services/network/dio_client.dart';
// import '../../../../core/models/request_model/notifications/save_token_request.dart';

// class FcmController {
//   final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

//   static const String _vapidKey =
//       'BAFcgUhfJLai04mkKRigx2I122dsaM569IMmpRzBN_A7phM0ow-d2QZP_prgJXUNc1NT43C_nKbRJExWha1ksak';
//   final apiService = DioClient().apiService;

//   /// Initializes FCM and sets up listeners
//   Future<void> initialize() async {
//     // Request notification permission
//     final settings = await _firebaseMessaging.requestPermission();
//     if (kDebugMode) {
//       print('User granted permission: ${settings.authorizationStatus}');
//     }

//     // Token fetch + send to API
//     final token = await getToken();
//     if (kDebugMode) print("Initial Token: $token");

//     // Token refresh listener
//     FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
//       if (kDebugMode) print("FCM Token Refreshed: $newToken");
//       await sendTokenToApi(newToken);
//     });

//     // Foreground message handler
//     FirebaseMessaging.onMessage.listen((message) {
//       if (kDebugMode) {
//         print("FCM Foreground Message: ${message.data}");
//       }
//     });

//     // Background/terminated state message handler (Mobile/Desktop)
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
//   }

//   /// Get current token (Web, Android, iOS, Desktop)
//   Future<String?> getToken() async {
//     try {
//       String? token;
//       if (kIsWeb) {
//         token = await _firebaseMessaging.getToken(vapidKey: _vapidKey);
//       } else {
//         token = await _firebaseMessaging.getToken();
//       }

//       if (token == null) {
//         if (kDebugMode) print("FCM Token is null");
//       } else {
//         await sendTokenToApi(token);
//       }

//       return token;
//     } catch (e, st) {
//       if (kDebugMode) print("Error getting FCM token: $e\n$st");
//       return null;
//     }
//   }

//   /// Send token to backend
//   Future<void> sendTokenToApi(String token) async {
//     try {
//       await apiService.saveFmcToken(
//         SaveTokenRequest(
//           mobileNumber: "7905539159",
//           token: token,
//           platform: kIsWeb
//               ? 'web'
//               : (Platform.isAndroid
//                   ? 'android'
//                   : (Platform.isIOS ? 'ios' : 'desktop')),
//           payload: Payload(
//             deviceId: Platform.isAndroid
//                 ? "android-device-id"
//                 : (Platform.isIOS ? "ios-device-id" : "desktop-device-id"),
//             appVersion: "1.0.0",
//             customData: "",
//           ),
//         ),
//       );

//       if (kDebugMode) print("FCM Token sent to API successfully");
//     } catch (e) {
//       if (kDebugMode) print("Error sending FCM token to API: $e");
//     }
//   }
// }

// /// Background handler (required for Android/iOS/Desktop)
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   if (kDebugMode) {
//     print("FCM Background Message: ${message.messageId}");
//   }
// }
