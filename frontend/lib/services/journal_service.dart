import 'package:dio/dio.dart';
import '../config/api_config.dart';
import 'auth_service.dart';

class JournalService {
  // Dio is created once with interceptor already attached
  static final Dio dio = _createDio();

  // Private factory method that creates Dio with interceptor pre-attached
  static Dio _createDio() {
    final dio = Dio(BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ));

    // Interceptor added at creation time - guaranteed to be present for all requests
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await AuthService.getToken();

          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else {
            options.headers.remove('Authorization');
          }

          handler.next(options);
        },

        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final hasToken = error.requestOptions.headers['Authorization'] != null;

          // Only logout on confirmed auth failure (not network errors)
          if (statusCode == 401 && hasToken) {
            await AuthService.logout();
          }

          handler.next(error);
        },
      ),
    );

    return dio;
  }

  // FIXED: Safe response parsing with type checking
  static Future<List<Map<String, dynamic>>> getEntries() async {
    try {
      final response = await dio.get('/journal');

      // Check if response is valid and data is a List
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      print('Get entries error: $e');
      // Throw exception so UI can show error message
      throw Exception("Failed to load entries");
    }
  }

  // EXACT MATCH - DO NOT CHANGE
  static Future<bool> addEntry(String content, {required String mood}) async {
    try {
      final response = await dio.post(
        '/journal',
        data: {
          "content": content,
          "mood": mood,
        },
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Add entry error: $e");
      throw Exception("Failed to add entry");
    }
  }

  // EXACT MATCH - DO NOT CHANGE
  static Future<bool> updateEntry(int id, String content, {required String mood}) async {
    try {
      final response = await dio.put(
        '/journal/$id',
        data: {
          "content": content,
          "mood": mood,
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print("Update entry error: $e");
      throw Exception("Failed to update entry");
    }
  }

  // FIXED: Better error handling
  static Future<bool> deleteEntry(int id) async {
    try {
      final response = await dio.delete('/journal/$id');

      return response.statusCode == 200;
    } catch (e) {
      print('Delete entry error: $e');
      throw Exception("Failed to delete entry");
    }
  }
}
