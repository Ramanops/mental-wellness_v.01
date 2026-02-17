import 'api_client.dart';

class MoodService {

  /// SAVE MOOD
  static Future<bool> saveMood(String mood) async {
    try {
      await ApiClient.attachToken();

      await ApiClient.dio.post(
        "/moods",   // <-- plural (recommended REST)
        data: {
          "mood": mood,
        },
      );

      return true;
    } catch (e) {
      print("Save mood error: $e");
      return false;
    }
  }

  /// FETCH MOOD HISTORY
  static Future<List<dynamic>> getMoodHistory() async {
    try {
      await ApiClient.attachToken();

      final res = await ApiClient.dio.get("/moods/history");

      return res.data;
    } catch (e) {
      print("Fetch mood history error: $e");
      return [];
    }
  }
}
