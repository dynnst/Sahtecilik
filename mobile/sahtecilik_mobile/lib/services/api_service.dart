import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reference_models.dart';
import 'forensic_triage_service.dart';

class ApiService {
  // Varsayılan olarak yerel ağdaki PC sunucu portu (IIS Express veya Kestrel)
  static const String _defaultUrl = 'http://192.168.1.104:44324';

  static Future<String> getServerUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('server_url') ?? _defaultUrl;
    } catch (_) {
      return _defaultUrl;
    }
  }

  static Future<void> setServerUrl(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('server_url', url.trim());
    } catch (_) {}
  }

  /// Sunucu bağlantısını test eder (Ping)
  static Future<bool> testConnection() async {
    try {
      final baseUrl = await getServerUrl();
      final uri = Uri.parse('$baseUrl/Inspection/GetReferenceCatalog');
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      return res.statusCode >= 200 && res.statusCode < 400;
    } catch (_) {
      return false;
    }
  }

  /// Sunucudaki Altın Standart Referans Belgeleri listeler
  static Future<List<ReferenceCatalogItem>> fetchReferenceCatalog({
    String? search,
    String? country,
  }) async {
    try {
      final baseUrl = await getServerUrl();
      final queryParams = <String, String>{};
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (country != null && country.trim().isNotEmpty) {
        queryParams['country'] = country.trim();
      }

      final uri = Uri.parse('$baseUrl/Inspection/GetReferenceCatalog')
          .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        if (body['success'] == true && body['data'] is List) {
          final list = body['data'] as List;
          return list.map((item) {
            final map = item as Map<String, dynamic>;
            _normalizeUrls(map, baseUrl);
            return ReferenceCatalogItem.fromJson(map);
          }).toList();
        }
      }
    } catch (_) {
      // Ağ hatası durumunda boş liste döner
    }
    return [];
  }

  /// Belirli bir referans belgenin 5 katmanlı spektral görsellerini ve bölgelerini çeker
  static Future<ReferenceDocumentDetail?> fetchReferenceDetails(int id) async {
    try {
      final baseUrl = await getServerUrl();
      final uri = Uri.parse('$baseUrl/Inspection/GetReferenceDetails?id=$id');
      final res = await http.get(uri).timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        if (body['success'] == true) {
          _normalizeUrls(body, baseUrl);
          return ReferenceDocumentDetail.fromJson(body);
        }
      }
    } catch (_) {
      // Ağ hatası
    }
    return null;
  }

  /// Belge görselinden veya MRZ satırından belgeyi otomatik tespit eder
  static Future<Map<String, dynamic>> autoDetectDocument({
    File? image,
    String? rawMrz,
  }) async {
    try {
      final baseUrl = await getServerUrl();
      final uri = Uri.parse('$baseUrl/Inspection/AutoDetectDocument');
      final request = http.MultipartRequest('POST', uri);

      if (rawMrz != null && rawMrz.trim().isNotEmpty) {
        request.fields['rawMrz'] = rawMrz.trim();
      }

      if (image != null && await image.exists()) {
        final stream = http.ByteStream(image.openRead());
        final length = await image.length();
        request.files.add(http.MultipartFile(
          'image',
          stream,
          length,
          filename: 'autodetect_doc.jpg',
        ));
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 12));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      }
    } catch (e) {
      return {'success': false, 'message': 'Otomatik tespit sunucusuna ulaşılamadı: $e'};
    }
    return {'success': false, 'message': 'Tespit başarısız oldu.'};
  }

  /// Belge görselini (VIS, UV, IR, Filigran, Mikro) ve MRZ metnini inceler.
  /// Sunucuya erişilebilirse sunucudaki derin öğrenme ve 5 spektral katman motorunu çalıştırır.
  /// Sunucuya ulaşılamazsa cihaz üzerindeki yerel adli motoru (ForensicTriageService) çalıştırır.
  static Future<Map<String, dynamic>> uploadAndAnalyze({
    File? visImage,
    File? uvImage,
    File? irImage,
    File? watermarkImage,
    File? microImage,
    String? manualMrz,
    int? referenceDocumentId,
    String? operatorName,
    String? operatorSicil,
  }) async {
    String opName = operatorName ?? 'Adli İnceleme Uzmanı';
    String opSicil = operatorSicil ?? '123456';
    try {
      final prefs = await SharedPreferences.getInstance();
      opName = operatorName ?? prefs.getString('operator_name') ?? 'Adli İnceleme Uzmanı';
      opSicil = operatorSicil ?? prefs.getString('operator_sicil') ?? '123456';
    } catch (_) {}

    // 1. Sunucuya Göndermeyi Dene
    try {
      final baseUrl = await getServerUrl();
      final uri = Uri.parse('$baseUrl/Inspection/RunUnifiedAnalysis');

      final request = http.MultipartRequest('POST', uri);

      if (manualMrz != null && manualMrz.isNotEmpty) {
        request.fields['manualMrz'] = manualMrz;
      }
      if (referenceDocumentId != null && referenceDocumentId > 0) {
        request.fields['referenceDocumentId'] = referenceDocumentId.toString();
      }
      request.fields['operatorName'] = opName;
      request.fields['operatorSicil'] = opSicil;

      // Dosyaları ekle
      if (visImage != null && await visImage.exists()) {
        request.files.add(await http.MultipartFile.fromPath('visImage', visImage.path));
      }
      if (uvImage != null && await uvImage.exists()) {
        request.files.add(await http.MultipartFile.fromPath('uvImage', uvImage.path));
      }
      if (irImage != null && await irImage.exists()) {
        request.files.add(await http.MultipartFile.fromPath('irImage', irImage.path));
      }
      if (watermarkImage != null && await watermarkImage.exists()) {
        request.files.add(await http.MultipartFile.fromPath('watermarkImage', watermarkImage.path));
      }
      if (microImage != null && await microImage.exists()) {
        request.files.add(await http.MultipartFile.fromPath('microImage', microImage.path));
      }

      final streamedResponse = await request.send().timeout(const Duration(seconds: 18));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        data['source'] = 'Server';

        // URL normalizasyonu
        if (data['reference'] is Map) {
          _normalizeUrls(data['reference'] as Map<String, dynamic>, baseUrl);
        }
        if (data['submitted'] is Map) {
          _normalizeUrls(data['submitted'] as Map<String, dynamic>, baseUrl);
        }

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

  static void _normalizeUrls(Map<String, dynamic> map, String baseUrl) {
    const keys = ['visUrl', 'uvUrl', 'irUrl', 'watermarkUrl', 'microUrl'];
    for (final k in keys) {
      if (map[k] is String) {
        final val = map[k] as String;
        if (val.startsWith('/')) {
          map[k] = '$baseUrl$val';
        }
      }
    }
  }
}
