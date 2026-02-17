import 'api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const String _tokenKey = "auth_token";

  /// SAVE TOKEN
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// GET TOKEN
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// LOGOUT
  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    ApiClient.dio.options.headers.remove('Authorization');
  }

  /// LOGIN USER
  static Future<bool> login(String email, String password) async {
    try {
      final res = await ApiClient.dio.post(
        "/auth/login",
        data: {
          "email": email.trim(),
          "password": password.trim(),
        },
      );

      print("LOGIN RESPONSE: ${res.data}");

      // safe parsing
      if (res.data == null || res.data['access_token'] == null) {
        print("Token missing in response");
        return false;
      }

      String token = res.data['access_token'];

      await saveToken(token);
      await ApiClient.attachToken();

      return true;
    } on DioException catch (e) {
      print("LOGIN FAILED STATUS: ${e.response?.statusCode}");
      print("LOGIN FAILED DATA: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Unexpected login error: $e");
      return false;
    }
  }

  /// REGISTER USER
  static Future<bool> register(String name, String email, String password) async {
    try {
      final res = await ApiClient.dio.post(
        "/auth/register",
        data: {
          "name": name.trim(),
          "email": email.trim(),
          "password": password.trim(),
        },
      );

      print("REGISTER RESPONSE: ${res.data}");
      return true;

    } on DioException catch (e) {
      print("REGISTER FAILED: ${e.response?.data}");
      return false;
    } catch (e) {
      print("Unexpected register error: $e");
      return false;
    }
  }
}
