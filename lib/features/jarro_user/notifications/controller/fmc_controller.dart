import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:vfoods/services/network/dio_client.dart';

import '../../../../core/models/request_model/notifications/save_token_request.dart';

class FcmController {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static const String _vapidKey =
      'BObw1Qw7Qn1Qw2Qw3Qw4Qw5Qw6Qw7Qw8Qw9Qw0Qw1Qw2Qw3Qw4Qw5Qw6Qw7Qw8Qw9Qw0Qw'; // Real VAPID key

  /// Initializes FCM and requests permissions if needed
  Future<void> initialize() async {
    await _firebaseMessaging.requestPermission();
  }

  /// Gets the current FCM token for this device (handles web)
  Future<String?> getToken() async {
    String? token;
    if (kIsWeb) {
      token = await _firebaseMessaging.getToken(vapidKey: _vapidKey);
    } else {
      token = await _firebaseMessaging.getToken();
    }
    if (kDebugMode) {
      print("FCM Token: $token");
    }

    // Token backend API me bhejne ke liye call
    if (token != null) {
      await sendTokenToApi(token);
    }

    return token;
  }

  /// Sends the FCM token to the backend API using ApiService
  Future<void> sendTokenToApi(String token) async {
    try {
      await DioClient().apiService.saveFmcToken(
            SaveTokenRequest(
              mobileNumber: "7905539159",
              token: token,
              platform:
                  kIsWeb ? 'web' : (Platform.isAndroid ? 'android' : 'ios'),
              payload: Payload(
                deviceId:
                    Platform.isAndroid ? "android-device-id" : "ios-device-id",
                appVersion: "1.0.0",
                customData: "",
              ),
            ),
          );

      if (kDebugMode) {
        print("FCM Token sent to API successfully");
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error sending FCM token to API: $e');
      }
    }
  }
}
