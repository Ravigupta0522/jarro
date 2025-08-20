import 'dart:developer';

import 'package:get_storage/get_storage.dart';

class StorageService {
  final String _accessTokenKey = '_accessTokenKey';
  final String _credentialsKey = '_credentialsKey';
  final String _userMobileKey = '_userMobile';
  final String _userFullNameKey = '_userFullName';
  final storage = GetStorage();

  String? get accessToken => storage.read(_accessTokenKey) as String?;

  void setAccessToken(String token) => storage.write(_accessTokenKey, token);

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

  List<String>? get credentials {
    final result = storage.read(_credentialsKey);
    if (result == null) return null;
    return List<String>.from(result);
  }

  void clearStorage() => storage.erase();
}
