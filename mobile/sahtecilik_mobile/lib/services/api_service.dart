import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reference_models.dart';
import 'forensic_triage_service.dart';
import 'local_inspection_service.dart';

class ApiService {
  // Varsayılan olarak merkezi sunucu (10.7.202.76)
  static const String _defaultUrl = 'http://10.7.202.76:8080';
  static const String _defaultWorkstationIp = '10.7.202.138';

  // Bilinen ve sık kullanılan sunucu adresleri
  static const List<Map<String, String>> presetServers = [
    {
      'label': 'Merkezi Sunucu (10.7.202.76)',
      'url': 'http://10.7.202.76:8080',
      'desc': 'Merkezi Adli Veritabanı ve Web Sunucusu (Varsayılan)',
    },
    {
      'label': 'İnceleme İstasyonu (10.7.202.138)',
      'url': 'http://10.7.202.138:8080',
      'desc': 'İnceleme Masası & Donanım Portu (3M/Regula/Desko)',
    },
    {
      'label': 'Yedek Sunucu (10.7.202.75)',
      'url': 'http://10.7.202.75:8080',
      'desc': 'Yedek İnceleme Sunucusu',
    },
    {
      'label': 'Android Emülatör (10.0.2.2:8080)',
      'url': 'http://10.0.2.2:8080',
      'desc': 'Geliştirici Yerel Emülatör Portu',
    },
    {
      'label': 'Geliştirici PC (10.10.32.57:8080)',
      'url': 'http://10.10.32.57:8080',
      'desc': 'Yerel Geliştirici Sunucusu',
    },
    {
      'label': 'Localhost (8080)',
      'url': 'http://localhost:8080',
      'desc': 'Doğrudan Yerel Port',
    },
  ];

  static Future<String> getServerUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('server_url');
      if (saved != null && saved.trim().isNotEmpty) {
        return saved.trim();
      }
      return _defaultUrl;
    } catch (_) {
      return _defaultUrl;
    }
  }

  static Future<void> setServerUrl(String url) async {
    try {
      final clean = url.trim().replaceAll(RegExp(r'/+$'), '');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('server_url', clean);
    } catch (_) {}
  }

  static Future<String> getWorkstationIp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString('workstation_ip');
      if (saved != null && saved.trim().isNotEmpty) {
        return saved.trim();
      }
      return _defaultWorkstationIp;
    } catch (_) {
      return _defaultWorkstationIp;
    }
  }

  static Future<void> setWorkstationIp(String ip) async {
    try {
      final clean = ip.trim().replaceAll(RegExp(r'/+$'), '');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('workstation_ip', clean);
    } catch (_) {}
  }

  /// SSO Oturum Yetki Belirteci (GZPCEZA / Sahtecilik Web Portalı Entegrasyonu)
  static Future<String> getSsoToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('sso_token') ?? '';
    } catch (_) {
      return '';
    }
  }

  static Future<void> setSsoToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sso_token', token.trim());
    } catch (_) {}
  }

  /// Çevrimdışı mod durumu (%100 yerel adli motor & telefona kayıt, sunucular boşta)
  static Future<bool> isOfflineMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('offline_mode') ?? true; // Varsayılan olarak Çevrimdışı Mod AKTİF
    } catch (_) {
      return true;
    }
  }

  static Future<void> setOfflineMode(bool enabled) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('offline_mode', enabled);
    } catch (_) {}
  }

  /// Sunucu bağlantısını test eder (Ping)
  static Future<bool> testConnection() async {
    if (await isOfflineMode()) return false;
    try {
      final baseUrl = await getServerUrl();
      final uri = Uri.parse('$baseUrl/Inspection/GetReferenceCatalog');
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      return res.statusCode >= 200 && res.statusCode < 400;
    } catch (_) {
      return false;
    }
  }

  /// Ayrıntılı gecikme (ms) ve bağlantı testi
  static Future<Map<String, dynamic>> testConnectionWithDetails() async {
    final offline = await isOfflineMode();
    if (offline) {
      return {
        'success': true,
        'latencyMs': 0,
        'statusCode': 200,
        'isOffline': true,
        'url': 'Yerel Cihaz Depolaması',
        'message': 'Cihaz %100 Çevrimdışı / Bağımsız Modda. İnternet ve sunucu sorgusu yok; tüm incelemeler telefon belleğine kaydedilir.',
      };
    }

    final sw = Stopwatch()..start();
    try {
      final baseUrl = await getServerUrl();
      final uri = Uri.parse('$baseUrl/Inspection/GetReferenceCatalog');
      final res = await http.get(uri).timeout(const Duration(seconds: 5));
      sw.stop();
      final ok = res.statusCode >= 200 && res.statusCode < 400;
      return {
        'success': ok,
        'latencyMs': sw.elapsedMilliseconds,
        'statusCode': res.statusCode,
        'url': baseUrl,
        'message': ok
            ? 'Sunucu çevrimiçi (${sw.elapsedMilliseconds} ms) - $baseUrl'
            : 'Sunucu yanıt verdi ancak durum kodu: ${res.statusCode}',
      };
    } catch (e) {
      sw.stop();
      return {
        'success': false,
        'latencyMs': sw.elapsedMilliseconds,
        'message': 'Sunucuya ulaşılamadı (${e.toString()})',
      };
    }
  }

  /// Sunucuya veya masaya bağlı optik okuyucu donanım durumunu çeker (3M, Regula, Desko)
  static Future<Map<String, dynamic>> getOpticalReaderStatus() async {
    // 1. Önce masadaki optik okuyucu donanım köprüsünü doğrudan kontrol et
    try {
      final wsIp = await getWorkstationIp();
      final cleanWs = wsIp.replaceAll(RegExp(r'/+$'), '');
      final bridgeUrl = cleanWs.startsWith('http') ? '$cleanWs/status' : 'http://$cleanWs:41102/status';
      final bridgeUri = Uri.parse(bridgeUrl);
      final bridgeRes = await http.get(bridgeUri).timeout(const Duration(seconds: 3));
      if (bridgeRes.statusCode == 200) {
        final data = json.decode(bridgeRes.body) as Map<String, dynamic>;
        data['source'] = 'Masaüstü Donanım Köprüsü ($cleanWs)';
        return data;
      }
    } catch (_) {}

    // 2. Sunucu donanım durumunu sorgula
    try {
      final baseUrl = await getServerUrl();
      final ssoToken = await getSsoToken();
      final uri = Uri.parse('$baseUrl/Inspection/GetOpticalReaderStatus')
          .replace(queryParameters: ssoToken.isNotEmpty ? {'ssoToken': ssoToken} : null);
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        return json.decode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      return {'success': false, 'message': 'Optik okuyucu durumuna erişilemedi: $e'};
    }
    return {'success': false, 'message': 'Okuyucu durumu sorgulanamadı.'};
  }

  /// Masadaki veya sunucudaki optik okuyucudan (3M / Regula / Desko) tarama başlatır ve 5 spektral katmanı alır
  static Future<Map<String, dynamic>> scanFromWorkstationOpticalReader({String deviceType = 'auto'}) async {
    // 1. Önce masadaki optik okuyucu donanım köprüsünü (10.7.202.138:41102 vb.) doğrudan sorgula
    try {
      final wsIp = await getWorkstationIp();
      final cleanWs = wsIp.replaceAll(RegExp(r'/+$'), '');
      final bridgeUrl = cleanWs.startsWith('http') ? '$cleanWs/scan' : 'http://$cleanWs:41102/scan';
      final bridgeUri = Uri.parse(bridgeUrl);
      final bridgeRes = await http.get(bridgeUri).timeout(const Duration(seconds: 15));
      if (bridgeRes.statusCode == 200) {
        final data = json.decode(bridgeRes.body) as Map<String, dynamic>;
        if (data['success'] == true) {
          data['source'] = 'Masaüstü Donanım Köprüsü ($cleanWs)';
          return data;
        }
      }
    } catch (_) {
      // Masadaki köprü doğrudan yanıt vermediyse sunucu üzerinden devam et
    }

    // 2. Sunucu üzerinden taramayı dene
    try {
      final baseUrl = await getServerUrl();
      final ssoToken = await getSsoToken();
      final uri = Uri.parse('$baseUrl/Inspection/ScanOpticalReaderWithImages')
          .replace(queryParameters: ssoToken.isNotEmpty ? {'ssoToken': ssoToken} : null);
      final res = await http.post(
        uri,
        body: {'deviceType': deviceType},
      ).timeout(const Duration(seconds: 25));

      if (res.statusCode == 200) {
        return json.decode(res.body) as Map<String, dynamic>;
      }
    } catch (e) {
      return {'success': false, 'message': 'Masaüstü optik tarama hatası: $e'};
    }
    return {'success': false, 'message': 'Cihazdan tarama verisi alınamadı. Pasaportun yerleştirildiğinden emin olunuz.'};
  }

  /// Sunucudaki Altın Standart Referans Belgeleri listeler
  static Future<List<ReferenceCatalogItem>> fetchReferenceCatalog({
    String? search,
    String? country,
  }) async {
    try {
      final baseUrl = await getServerUrl();
      final ssoToken = await getSsoToken();
      final queryParams = <String, String>{};
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }
      if (country != null && country.trim().isNotEmpty) {
        queryParams['country'] = country.trim();
      }
      if (ssoToken.isNotEmpty) {
        queryParams['ssoToken'] = ssoToken;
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
      final ssoToken = await getSsoToken();
      final url = ssoToken.isNotEmpty
          ? '$baseUrl/Inspection/GetReferenceDetails?id=$id&ssoToken=$ssoToken'
          : '$baseUrl/Inspection/GetReferenceDetails?id=$id';
      final uri = Uri.parse(url);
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
      final ssoToken = await getSsoToken();
      final uri = Uri.parse('$baseUrl/Inspection/AutoDetectDocument')
          .replace(queryParameters: ssoToken.isNotEmpty ? {'ssoToken': ssoToken} : null);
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

    // 1. Çevrimdışı mod kapalıysa ve kullanıcı sunucuya bağlanmak istiyorsa sunucuyu dene
    final offlineOnly = await isOfflineMode();
    if (!offlineOnly) {
      try {
        final baseUrl = await getServerUrl();
        final ssoToken = await getSsoToken();
        final url = ssoToken.isNotEmpty
            ? '$baseUrl/Inspection/RunUnifiedAnalysis?ssoToken=$ssoToken'
            : '$baseUrl/Inspection/RunUnifiedAnalysis';
        final uri = Uri.parse(url);

        final request = http.MultipartRequest('POST', uri);

        if (ssoToken.isNotEmpty) {
          request.fields['ssoToken'] = ssoToken;
        }
        if (manualMrz != null && manualMrz.isNotEmpty) {
          request.fields['manualMrz'] = manualMrz;
        }
        if (referenceDocumentId != null && referenceDocumentId > 0) {
          request.fields['referenceDocumentId'] = referenceDocumentId.toString();
        }
        request.fields['operatorName'] = opName;
        request.fields['operatorSicil'] = opSicil;

        // 5 Spektral Adli Katman Dosyalarını ekle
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

        final streamedResponse = await request.send().timeout(const Duration(seconds: 22));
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

          // Sunucu sonucunu da güvenle yerel telefon belleğine kaydet
          try {
            await LocalInspectionService.saveCase(
              operatorName: opName,
              operatorSicil: opSicil,
              documentTitle: data['documentType'] ?? 'Pasaport İnceleme Dosyası',
              country: data['country'] ?? 'Belirsiz',
              documentType: data['documentType'] ?? 'Pasaport',
              rawMrz: manualMrz,
              overallScore: (data['overallScore'] as num?)?.toDouble() ?? 85.0,
              verdict: data['verdict'] ?? 'Approved',
              verdictTitle: data['verdictTitle'] ?? 'İnceleme Tamamlandı',
              verdictSummary: data['verdictSummary'] ?? 'Sunucu analizi kaydedildi.',
              sharpnessScore: (data['sharpnessScore'] as num?)?.toDouble() ?? 80.0,
              contrastScore: (data['contrastScore'] as num?)?.toDouble() ?? 80.0,
              uvLuminescenceScore: (data['uvLuminescenceScore'] as num?)?.toDouble() ?? 80.0,
              patternIntegrityScore: (data['patternIntegrityScore'] as num?)?.toDouble() ?? 80.0,
              ditherNoiseScore: (data['ditherNoiseScore'] as num?)?.toDouble() ?? 80.0,
              findings: (data['findings'] as List?)?.map((e) => e.toString()).toList() ?? [],
              visImage: visImage,
              uvImage: uvImage,
              irImage: irImage,
              watermarkImage: watermarkImage,
              microImage: microImage,
            );
          } catch (_) {}

          return data;
        }
      } catch (_) {
        // Sunucuya erişilemedi, sessizce cihaz içi yerel adli motora geç
      }
    }

    // 2. Çevrimdışı (On-Device) Yerel Adli Motor & %100 Telefona Kayıt
    if (visImage != null && await visImage.exists()) {
      try {
        final localReport = await ForensicTriageService.analyzeImage(visImage);

        // İnceleme sonucunu ve fotoğrafları doğrudan telefon belleğine kaydet
        LocalInspectionCase? savedLocalCase;
        try {
          savedLocalCase = await LocalInspectionService.saveCase(
            operatorName: opName,
            operatorSicil: opSicil,
            documentTitle: 'Adli Belge İncelemesi',
            country: 'T.C. / Uluslararası',
            documentType: 'Pasaport / Kimlik',
            rawMrz: manualMrz,
            overallScore: localReport.overallScore,
            verdict: localReport.verdict,
            verdictTitle: localReport.verdictTitle,
            verdictSummary: localReport.verdictSummary,
            sharpnessScore: localReport.sharpnessScore,
            contrastScore: localReport.contrastScore,
            uvLuminescenceScore: localReport.uvLuminescenceScore,
            patternIntegrityScore: localReport.patternIntegrityScore,
            ditherNoiseScore: localReport.ditherNoiseScore,
            findings: localReport.findings,
            visImage: visImage,
            uvImage: uvImage,
            irImage: irImage,
            watermarkImage: watermarkImage,
            microImage: microImage,
          );
        } catch (_) {}

        return {
          'success': true,
          'source': 'OnDevice',
          'isLocal': true,
          'message': 'Cihaz işlemcisi üzerinde %100 çevrimdışı adli analiz tamamlandı ve telefon hafızasına kaydedildi.',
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
          'savedCaseId': savedLocalCase?.id,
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
