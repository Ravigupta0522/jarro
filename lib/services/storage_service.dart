import 'dart:developer';

import 'package:get_storage/get_storage.dart';

import '../core/models/response_model/auth/login_response.dart';

class StorageService {
  final String _accessTokenKey = '_accessTokenKey';
  final String _credentialsKey = '_credentialsKey';
  final String _userMobileKey = '_userMobile';
  final String _userFullNameKey = '_userFullName';
  final String _subscriptionKey = '_subscriptionKey';
  final String _languageCodeKey = '_languageCodeKey';
  final String _ttsSoundEnabledKey = '_ttsSoundEnabledKey';
  final storage = GetStorage();

  String? get accessToken => storage.read(_accessTokenKey) as String?;

  void setAccessToken(String token) => storage.write(_accessTokenKey, token);

  String get languageCode => storage.read(_languageCodeKey) as String? ?? 'en';

  void setLanguageCode(String code) => storage.write(_languageCodeKey, code);

  bool get isTtsSoundEnabled =>
      storage.read(_ttsSoundEnabledKey) as bool? ?? true;

  void setTtsSoundEnabled(bool enabled) =>
      storage.write(_ttsSoundEnabledKey, enabled);

  void setCredentials(List<String> cred) =>
      storage.write(_credentialsKey, cred);

  void setUserInfo(List<String> userInfo) {
    storage.write(_userFullNameKey, userInfo[0]);
    storage.write(_userMobileKey, userInfo[1]);
    log("User Info Saved: $userInfo");
  }

  String? get userFullName => storage.read(_userFullNameKey) as String?;

  String? get userMobile => storage.read(_userMobileKey) as String?;

  void clearUserInfo() {
    storage.remove(_userFullNameKey);
    storage.remove(_userMobileKey);
  }

  void setSubscription(Subscription subscription) {
    storage.write(_subscriptionKey, subscription.toJson());
    log("Subscription Saved: ${subscription.toJson()}");
  }

  /// Get subscription object
  Subscription? get subscription {
    final data = storage.read(_subscriptionKey);
    if (data == null) return null;
    return Subscription.fromJson(Map<String, dynamic>.from(data));
  }

  /// Clear subscription data
  void clearSubscription() {
    storage.remove(_subscriptionKey);
    log("Subscription Cleared");
  }

  List<String>? get credentials {
    final result = storage.read(_credentialsKey);
    if (result == null) return null;
    return List<String>.from(result);
  }

  void clearStorage() => storage.erase();
}

class StorageKeys {
  static const lastShownOrderKey = "_lastShownOrderKey";
}

extension OrderStatusStorage on StorageService {
  void setLastShownOrder(String key) {
    storage.write(StorageKeys.lastShownOrderKey, key);
  }

  String? get lastShownOrder =>
      storage.read(StorageKeys.lastShownOrderKey) as String?;

  void clearLastShownOrder() {
    storage.remove(StorageKeys.lastShownOrderKey);
  }
}
