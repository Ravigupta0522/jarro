import 'package:get_storage/get_storage.dart';

class StorageService {
  final String _accessTokenKey = '_accessTokenKey';
  final String _credentialsKey = '_credentialsKey';
  final storage = GetStorage();

  String? get accessToken => storage.read(_accessTokenKey) as String?;

  void setAccessToken(String token) => storage.write(_accessTokenKey, token);

  void setCredentials(List<String> cred) =>
      storage.write(_credentialsKey, cred);

  List<String>? get credentials =>
      storage.read(_credentialsKey) as List<String>?;

  void clearStorage() => storage.erase();
}
