import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:odoosaleapp/helpers/SessionManager.dart';

class SettingService {
  final String _baseUrl = '${SessionManager().baseUrl}api/Setting';

  Future<String?> fetchSetting(String settingKey) async {
    try {
      final sessionId = SessionManager().sessionId;
      if (sessionId == null) return null;

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'sessionId': sessionId,
          'settingKey': settingKey,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['Control'] == 1) {
          return data['Data']?.toString();
        }
      }
      return null;
    } catch (e) {
      print('Error fetching setting $settingKey: $e');
      return null;
    }
  }


}

// Singleton instance
final settingService = SettingService();
