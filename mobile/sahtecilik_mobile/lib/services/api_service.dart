import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _defaultUrl = 'https://10.0.2.2:44324';

  static Future<String> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('server_url') ?? _defaultUrl;
  }

  static Future<void> setServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_url', url.trim());
  }

  static Future<Map<String, dynamic>?> uploadAndAnalyze({
    File? visImage,
    String? manualMrz,
  }) async {
    try {
      final baseUrl = await getServerUrl();
      final uri = Uri.parse('$baseUrl/Inspection/RunUnifiedAnalysis');

      final request = http.MultipartRequest('POST', uri);
      if (manualMrz != null && manualMrz.isNotEmpty) {
        request.fields['manualMrz'] = manualMrz;
      }

      if (visImage != null && await visImage.exists()) {
        final stream = http.ByteStream(visImage.openRead());
        final length = await visImage.length();
        final multipartFile = http.MultipartFile(
          'visImage',
          stream,
          length,
          filename: 'mobile_doc.jpg',
        );
        request.files.add(multipartFile);
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        return {
          'success': false,
          'message': 'Sunucu hatası: HTTP ${response.statusCode}',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Sunucuya bağlanılamadı ($e). Çevrimdışı yerel mod kullanılıyor.',
      };
    }
  }
}
