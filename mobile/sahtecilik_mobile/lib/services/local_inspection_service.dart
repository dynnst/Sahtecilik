import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class LocalInspectionCase {
  final String id;
  final DateTime date;
  final String operatorName;
  final String operatorSicil;
  final String documentTitle;
  final String country;
  final String documentType;
  final String? rawMrz;
  final String? documentNumber;
  final double overallScore;
  final String verdict; // 'Approved', 'Suspicious', 'ManualReview'
  final String verdictTitle;
  final String verdictSummary;
  final double sharpnessScore;
  final double contrastScore;
  final double uvLuminescenceScore;
  final double patternIntegrityScore;
  final double ditherNoiseScore;
  final List<String> findings;
  final String? visPath;
  final String? uvPath;
  final String? irPath;
  final String? watermarkPath;
  final String? microPath;
  final String? notes;

  LocalInspectionCase({
    required this.id,
    required this.date,
    required this.operatorName,
    required this.operatorSicil,
    required this.documentTitle,
    required this.country,
    required this.documentType,
    this.rawMrz,
    this.documentNumber,
    required this.overallScore,
    required this.verdict,
    required this.verdictTitle,
    required this.verdictSummary,
    required this.sharpnessScore,
    required this.contrastScore,
    required this.uvLuminescenceScore,
    required this.patternIntegrityScore,
    required this.ditherNoiseScore,
    required this.findings,
    this.visPath,
    this.uvPath,
    this.irPath,
    this.watermarkPath,
    this.microPath,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'operatorName': operatorName,
    'operatorSicil': operatorSicil,
    'documentTitle': documentTitle,
    'country': country,
    'documentType': documentType,
    'rawMrz': rawMrz,
    'documentNumber': documentNumber,
    'overallScore': overallScore,
    'verdict': verdict,
    'verdictTitle': verdictTitle,
    'verdictSummary': verdictSummary,
    'sharpnessScore': sharpnessScore,
    'contrastScore': contrastScore,
    'uvLuminescenceScore': uvLuminescenceScore,
    'patternIntegrityScore': patternIntegrityScore,
    'ditherNoiseScore': ditherNoiseScore,
    'findings': findings,
    'visPath': visPath,
    'uvPath': uvPath,
    'irPath': irPath,
    'watermarkPath': watermarkPath,
    'microPath': microPath,
    'notes': notes,
  };

  factory LocalInspectionCase.fromJson(Map<String, dynamic> json) => LocalInspectionCase(
    id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
    date: json['date'] != null ? DateTime.parse(json['date'] as String) : DateTime.now(),
    operatorName: json['operatorName'] as String? ?? 'Adli İnceleme Uzmanı',
    operatorSicil: json['operatorSicil'] as String? ?? '123456',
    documentTitle: json['documentTitle'] as String? ?? 'Pasaport İnceleme Dosyası',
    country: json['country'] as String? ?? 'Belirsiz',
    documentType: json['documentType'] as String? ?? 'Pasaport / Kimlik',
    rawMrz: json['rawMrz'] as String?,
    documentNumber: json['documentNumber'] as String?,
    overallScore: (json['overallScore'] as num?)?.toDouble() ?? 85.0,
    verdict: json['verdict'] as String? ?? 'Approved',
    verdictTitle: json['verdictTitle'] as String? ?? 'Adli İnceleme Tamamlandı',
    verdictSummary: json['verdictSummary'] as String? ?? 'Belge güvenli biçimde kaydedildi.',
    sharpnessScore: (json['sharpnessScore'] as num?)?.toDouble() ?? 80.0,
    contrastScore: (json['contrastScore'] as num?)?.toDouble() ?? 80.0,
    uvLuminescenceScore: (json['uvLuminescenceScore'] as num?)?.toDouble() ?? 80.0,
    patternIntegrityScore: (json['patternIntegrityScore'] as num?)?.toDouble() ?? 80.0,
    ditherNoiseScore: (json['ditherNoiseScore'] as num?)?.toDouble() ?? 80.0,
    findings: (json['findings'] as List?)?.map((e) => e.toString()).toList() ?? [],
    visPath: json['visPath'] as String?,
    uvPath: json['uvPath'] as String?,
    irPath: json['irPath'] as String?,
    watermarkPath: json['watermarkPath'] as String?,
    microPath: json['microPath'] as String?,
    notes: json['notes'] as String?,
  );
}

class LocalInspectionService {
  static const String _storageKey = 'local_offline_inspections_v1';

  /// Telefonda kayıtlı tüm adli incelemeleri getirir (en yeniden eskiye sıralı)
  static Future<List<LocalInspectionCase>> getAllCases() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.trim().isEmpty) return [];

      final list = json.decode(raw) as List;
      final cases = list.map((item) => LocalInspectionCase.fromJson(item as Map<String, dynamic>)).toList();
      cases.sort((a, b) => b.date.compareTo(a.date));
      return cases;
    } catch (_) {
      return [];
    }
  }

  /// Belirli bir ID'ye sahip incelemeyi telefondan getirir
  static Future<LocalInspectionCase?> getCaseById(String id) async {
    final all = await getAllCases();
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Yeni bir incelemeyi ve görsellerini telefon hafızasına kaydeder
  static Future<LocalInspectionCase> saveCase({
    required String operatorName,
    required String operatorSicil,
    required String documentTitle,
    required String country,
    required String documentType,
    String? rawMrz,
    String? documentNumber,
    required double overallScore,
    required String verdict,
    required String verdictTitle,
    required String verdictSummary,
    required double sharpnessScore,
    required double contrastScore,
    required double uvLuminescenceScore,
    required double patternIntegrityScore,
    required double ditherNoiseScore,
    required List<String> findings,
    File? visImage,
    File? uvImage,
    File? irImage,
    File? watermarkImage,
    File? microImage,
    String? notes,
  }) async {
    final caseId = 'INSP-${DateTime.now().millisecondsSinceEpoch}';
    final storageDir = Directory.systemTemp;

    // Görselleri yerel kalıcı klasöre kopyala
    String? savedVis = await _copyFileToLocalStorage(visImage, '${caseId}_vis.jpg', storageDir);
    String? savedUv = await _copyFileToLocalStorage(uvImage, '${caseId}_uv.jpg', storageDir);
    String? savedIr = await _copyFileToLocalStorage(irImage, '${caseId}_ir.jpg', storageDir);
    String? savedWm = await _copyFileToLocalStorage(watermarkImage, '${caseId}_wm.jpg', storageDir);
    String? savedMicro = await _copyFileToLocalStorage(microImage, '${caseId}_micro.jpg', storageDir);

    final newCase = LocalInspectionCase(
      id: caseId,
      date: DateTime.now(),
      operatorName: operatorName,
      operatorSicil: operatorSicil,
      documentTitle: documentTitle,
      country: country,
      documentType: documentType,
      rawMrz: rawMrz,
      documentNumber: documentNumber,
      overallScore: overallScore,
      verdict: verdict,
      verdictTitle: verdictTitle,
      verdictSummary: verdictSummary,
      sharpnessScore: sharpnessScore,
      contrastScore: contrastScore,
      uvLuminescenceScore: uvLuminescenceScore,
      patternIntegrityScore: patternIntegrityScore,
      ditherNoiseScore: ditherNoiseScore,
      findings: findings,
      visPath: savedVis,
      uvPath: savedUv,
      irPath: savedIr,
      watermarkPath: savedWm,
      microPath: savedMicro,
      notes: notes,
    );

    final all = await getAllCases();
    all.insert(0, newCase);

    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = json.encode(all.map((c) => c.toJson()).toList());
      await prefs.setString(_storageKey, jsonString);
    } catch (_) {}

    return newCase;
  }

  /// Bir inceleme kaydını ve telefonundaki dosyalarını siler
  static Future<bool> deleteCase(String id) async {
    try {
      final all = await getAllCases();
      final target = all.firstWhere((c) => c.id == id, orElse: () => throw Exception('Kayıt bulunamadı'));

      // Fiziksel görselleri sil
      _safeDeleteFile(target.visPath);
      _safeDeleteFile(target.uvPath);
      _safeDeleteFile(target.irPath);
      _safeDeleteFile(target.watermarkPath);
      _safeDeleteFile(target.microPath);

      all.removeWhere((c) => c.id == id);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, json.encode(all.map((c) => c.toJson()).toList()));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Tüm incelemeleri temizler
  static Future<void> clearAll() async {
    final all = await getAllCases();
    for (final c in all) {
      _safeDeleteFile(c.visPath);
      _safeDeleteFile(c.uvPath);
      _safeDeleteFile(c.irPath);
      _safeDeleteFile(c.watermarkPath);
      _safeDeleteFile(c.microPath);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
    } catch (_) {}
  }

  /// Telefon belleğindeki istatistikleri çeker
  static Future<Map<String, int>> getStatistics() async {
    final all = await getAllCases();
    int total = all.length;
    int approved = 0;
    int suspicious = 0;
    int manualReview = 0;

    for (final c in all) {
      if (c.verdict.toLowerCase().contains('appr') || c.verdict.toLowerCase().contains('uygun')) {
        approved++;
      } else if (c.verdict.toLowerCase().contains('susp') || c.verdict.toLowerCase().contains('şüpheli')) {
        suspicious++;
      } else {
        manualReview++;
      }
    }

    return {
      'total': total,
      'approved': approved,
      'suspicious': suspicious,
      'manualReview': manualReview,
    };
  }

  static Future<String?> _copyFileToLocalStorage(File? file, String filename, Directory targetDir) async {
    if (file == null || !await file.exists()) return null;
    try {
      final destPath = '${targetDir.path}/$filename';
      final destFile = await file.copy(destPath);
      return destFile.path;
    } catch (_) {
      return file.path;
    }
  }

  static void _safeDeleteFile(String? path) {
    if (path == null || path.isEmpty) return;
    try {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
    } catch (_) {}
  }
}
