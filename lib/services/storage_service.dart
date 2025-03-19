import 'package:get_storage/get_storage.dart';

class StorageService {
  final String _accessTokenKey = '_accessTokenKey';
  final storage = GetStorage();
  String? get accessToken => storage.read(_accessTokenKey) as String?;
  void setAccessToken(String token) => storage.write(_accessTokenKey, token);

  void clearStorage() => storage.erase();
}
