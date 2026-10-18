import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'forensic_triage_service.dart';

class ApiService {
  // Varsayılan olarak yerel ağdaki PC sunucu portu (IIS Express veya Kestrel)
  static const String _defaultUrl = 'http://192.168.1.104:44324';

  static Future<String> getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('server_url') ?? _defaultUrl;
  }

  static Future<void> setServerUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_url', url.trim());
  }

  /// Sunucu bağlantısını test eder (Ping)
  static Future<bool> testConnection() async {
    try {
      final baseUrl = await getServerUrl();
      final uri = Uri.parse('$baseUrl/Inspection/Index');
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      return res.statusCode >= 200 && res.statusCode < 400;
    } catch (_) {
      return false;
    }
  }

  /// Belge görselini ve MRZ metnini inceler.
  /// Sunucuya erişilebilirse sunucudaki derin öğrenme modelini kullanır.
  /// Sunucuya ulaşılamazsa veya internet yoksa cihaz üzerindeki yerel adli motoru (ForensicTriageService) çalıştırır.
  static Future<Map<String, dynamic>> uploadAndAnalyze({
    File? visImage,
    String? manualMrz,
  }) async {
    // 1. Sunucuya Göndermeyi Dene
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

      final streamedResponse = await request.send().timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        data['source'] = 'Server';
        return data;
      }
    } catch (_) {
      // Sunucuya erişilemedi, sessizce cihaz içi adli motora geç
    }

    // 2. Çevrimdışı (On-Device) Yerel Adli Motor Fallback
    if (visImage != null && await visImage.exists()) {
      try {
        final localReport = await ForensicTriageService.analyzeImage(visImage);
        return {
          'success': true,
          'source': 'OnDevice',
          'isLocal': true,
          'message': 'Cihaz işlemcisi üzerinde çevrimdışı (offline) adli analiz tamamlandı.',
          'overallScore': localReport.overallScore,
          'verdict': localReport.verdict,
          'verdictTitle': localReport.verdictTitle,
          'verdictSummary': localReport.verdictSummary,
          'badgeColor': localReport.badgeColor,
          'sharpnessScore': localReport.sharpnessScore,
          'contrastScore': localReport.contrastScore,
          'uvLuminescenceScore': localReport.uvLuminescenceScore,
          'patternIntegrityScore': localReport.patternIntegrityScore,
          'ditherNoiseScore': localReport.ditherNoiseScore,
          'findings': localReport.findings,
          'localReport': localReport,
        };
      } catch (err) {
        return {
          'success': false,
          'message': 'Cihaz üzerinde analiz yapılırken hata oluştu: $err',
        };
      }
    }

    return {
      'success': false,
      'message': 'İncelenecek görsel bulunamadı.',
    };
  }
}
