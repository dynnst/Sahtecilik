import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reference_models.dart';

class LocalReferenceService {
  static const String _storageKey = 'local_custom_user_references_v1';
  static final List<ReferenceCatalogItem> _memoryCache = [];

  /// Kullanıcının kendi eklediği tüm yerel referans belgeleri getirir
  static Future<List<ReferenceCatalogItem>> getAllCustomReferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.trim().isEmpty) {
        return List.from(_memoryCache);
      }

      final list = json.decode(raw) as List;
      final items = list.map((item) => _itemFromJson(item as Map<String, dynamic>)).toList();
      _memoryCache.clear();
      _memoryCache.addAll(items);
      return items;
    } catch (_) {
      return List.from(_memoryCache);
    }
  }

  /// Yeni bir referans belgeyi telefon belleğine kaydeder
  static Future<ReferenceCatalogItem> saveReference({
    required String country,
    required String documentType,
    String? seriesYear,
    String? description,
    List<String> securityFeatures = const [],
    File? visImage,
    File? uvImage,
    File? irImage,
    File? watermarkImage,
    File? microImage,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final customId = 'CREF-$timestamp';
    final numericId = (timestamp % 1000000) + 10000;
    final storageDir = Directory.systemTemp;

    // Görselleri yerel kalıcı hafızaya kopyala
    String? savedVis = await _copyFile(visImage, '${customId}_vis.jpg', storageDir);
    String? savedUv = await _copyFile(uvImage, '${customId}_uv.jpg', storageDir);
    String? savedIr = await _copyFile(irImage, '${customId}_ir.jpg', storageDir);
    String? savedWm = await _copyFile(watermarkImage, '${customId}_wm.jpg', storageDir);
    String? savedMicro = await _copyFile(microImage, '${customId}_micro.jpg', storageDir);

    final titleWithSeries = seriesYear != null && seriesYear.trim().isNotEmpty
        ? '$documentType ($seriesYear)'
        : documentType;

    final newItem = ReferenceCatalogItem(
      id: numericId,
      country: country.trim().isNotEmpty ? country.trim() : 'Genel',
      documentType: titleWithSeries,
      description: description,
      hasVis: savedVis != null,
      hasUv: savedUv != null,
      hasIr: savedIr != null,
      hasWatermark: savedWm != null,
      hasMicro: savedMicro != null,
      localVisPath: savedVis,
      localUvPath: savedUv,
      localIrPath: savedIr,
      localWatermarkPath: savedWm,
      localMicroPath: savedMicro,
      isUserCreated: true,
      customRefId: customId,
      regionCount: securityFeatures.length,
    );

    final all = await getAllCustomReferences();
    all.insert(0, newItem);
    _memoryCache.clear();
    _memoryCache.addAll(all);

    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = all.map((i) => _itemToJson(i)).toList();
      await prefs.setString(_storageKey, json.encode(jsonList));
    } catch (_) {}

    return newItem;
  }

  /// Kullanıcının eklediği bir referansı siler
  static Future<bool> deleteReference(int id) async {
    try {
      final all = await getAllCustomReferences();
      final target = all.firstWhere((i) => i.id == id, orElse: () => throw Exception('Bulunamadı'));

      // Fiziksel görselleri sil
      _safeDeleteFile(target.localVisPath);
      _safeDeleteFile(target.localUvPath);
      _safeDeleteFile(target.localIrPath);
      _safeDeleteFile(target.localWatermarkPath);
      _safeDeleteFile(target.localMicroPath);

      all.removeWhere((i) => i.id == id);
      _memoryCache.clear();
      _memoryCache.addAll(all);

      final prefs = await SharedPreferences.getInstance();
      final jsonList = all.map((i) => _itemToJson(i)).toList();
      await prefs.setString(_storageKey, json.encode(jsonList));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Belirli bir ID için detay nesnesi üretir
  static Future<ReferenceDocumentDetail?> getDetail(int id) async {
    final all = await getAllCustomReferences();
    for (final item in all) {
      if (item.id == id) {
        return ReferenceDocumentDetail(
          id: item.id,
          country: item.country,
          documentType: item.documentType,
          description: item.description,
          localVisPath: item.localVisPath,
          localUvPath: item.localUvPath,
          localIrPath: item.localIrPath,
          localWatermarkPath: item.localWatermarkPath,
          localMicroPath: item.localMicroPath,
          isUserCreated: true,
          regions: const [],
        );
      }
    }
    return null;
  }

  static Map<String, dynamic> _itemToJson(ReferenceCatalogItem item) {
    return {
      'id': item.id,
      'country': item.country,
      'documentType': item.documentType,
      'description': item.description,
      'hasVis': item.hasVis,
      'hasUv': item.hasUv,
      'hasIr': item.hasIr,
      'hasWatermark': item.hasWatermark,
      'hasMicro': item.hasMicro,
      'localVisPath': item.localVisPath,
      'localUvPath': item.localUvPath,
      'localIrPath': item.localIrPath,
      'localWatermarkPath': item.localWatermarkPath,
      'localMicroPath': item.localMicroPath,
      'isUserCreated': true,
      'customRefId': item.customRefId,
      'regionCount': item.regionCount,
    };
  }

  static ReferenceCatalogItem _itemFromJson(Map<String, dynamic> json) {
    return ReferenceCatalogItem(
      id: json['id'] as int? ?? 0,
      country: json['country'] as String? ?? 'Genel',
      documentType: json['documentType'] as String? ?? 'Özel Belge',
      description: json['description'] as String?,
      hasVis: json['hasVis'] as bool? ?? false,
      hasUv: json['hasUv'] as bool? ?? false,
      hasIr: json['hasIr'] as bool? ?? false,
      hasWatermark: json['hasWatermark'] as bool? ?? false,
      hasMicro: json['hasMicro'] as bool? ?? false,
      localVisPath: json['localVisPath'] as String?,
      localUvPath: json['localUvPath'] as String?,
      localIrPath: json['localIrPath'] as String?,
      localWatermarkPath: json['localWatermarkPath'] as String?,
      localMicroPath: json['localMicroPath'] as String?,
      isUserCreated: true,
      customRefId: json['customRefId'] as String?,
      regionCount: json['regionCount'] as int? ?? 0,
    );
  }

  static Future<String?> _copyFile(File? file, String filename, Directory targetDir) async {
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
