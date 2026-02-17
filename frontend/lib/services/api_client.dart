import 'package:dio/dio.dart';
import '../config/api_config.dart';
import 'auth_service.dart';

class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        "Content-Type": "application/json",
      },
      validateStatus: (status) {
        return status != null && status < 500;
      },
    ),
  );

  static bool _initialized = false;
  static String? _cachedToken;

  /// Call ONCE in main.dart
  static void initialize() {
    if (_initialized) return;
    _initialized = true;

    dio.interceptors.clear();

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _getToken();

          // Do NOT attach token to login/register endpoints
          if (token != null && token.isNotEmpty && !_isAuthRoute(options.path)) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },

        onResponse: (response, handler) async {
          // Check for 401 Unauthorized (e.g., expired token)
          if (response.statusCode == 401) {
            final hadToken = response.requestOptions.headers.containsKey('Authorization');
            if (hadToken) {
              await AuthService.logout();
              _cachedToken = null;
            }
          }
          handler.next(response);
        },

        onError: (error, handler) async {
          handler.next(error);
        },
      ),
    );
  }

  /// Checks if the path is an authentication endpoint
  static bool _isAuthRoute(String path) {
    return path.contains('/auth/login') || path.contains('/auth/register');
  }

  /// Retrieves the token from cache or secure storage
  static Future<String?> _getToken() async {
    return _cachedToken ??= await AuthService.getToken();
  }

  /// Call after login to immediately attach the token to future requests
  static Future<void> attachToken() async {
    final token = await AuthService.getToken();
    if (token != null && token.isNotEmpty) {
      _cachedToken = token;
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  /// Remove token from memory and headers (used during logout)
  static void clearToken() {
    _cachedToken = null;
    dio.options.headers.remove('Authorization');
  }
}