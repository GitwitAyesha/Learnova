import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocalStorage {
  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

  // Save token
  static Future<void> saveToken(String token) async {
    await storage.write(
      key: 'access_token',
      value: token,
    );
  }

  // Read token
  static Future<String?> getToken() async {
    return await storage.read(
      key: 'access_token',
    );
  }

  // Delete token (Logout)
  static Future<void> deleteToken() async {
    await storage.delete(
      key: 'access_token',
    );
  }
}