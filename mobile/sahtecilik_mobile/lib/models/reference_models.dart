class ReferenceCatalogItem {
  final int id;
  final String documentType;
  final String country;
  final String? description;
  final bool hasVis;
  final bool hasUv;
  final bool hasIr;
  final bool hasWatermark;
  final bool hasMicro;
  final String? visUrl;
  final String? uvUrl;
  final String? irUrl;
  final String? watermarkUrl;
  final String? microUrl;
  final int regionCount;
  final bool isUserCreated;
  final String? localVisPath;
  final String? localUvPath;
  final String? localIrPath;
  final String? localWatermarkPath;
  final String? localMicroPath;
  final String? customRefId;

  const ReferenceCatalogItem({
    required this.id,
    required this.documentType,
    required this.country,
    this.description,
    required this.hasVis,
    required this.hasUv,
    required this.hasIr,
    required this.hasWatermark,
    required this.hasMicro,
    this.visUrl,
    this.uvUrl,
    this.irUrl,
    this.watermarkUrl,
    this.microUrl,
    this.regionCount = 0,
    this.isUserCreated = false,
    this.localVisPath,
    this.localUvPath,
    this.localIrPath,
    this.localWatermarkPath,
    this.localMicroPath,
    this.customRefId,
  });

  String get fullTitle => '$country – $documentType';

  int get layerCount {
    int count = 0;
    if (hasVis) count++;
    if (hasUv) count++;
    if (hasIr) count++;
    if (hasWatermark) count++;
    if (hasMicro) count++;
    return count;
  }

  factory ReferenceCatalogItem.fromJson(Map<String, dynamic> json) {
    return ReferenceCatalogItem(
      id: json['id'] as int? ?? 0,
      documentType: json['documentType'] as String? ?? 'Bilinmeyen Belge',
      country: json['country'] as String? ?? 'Genel',
      description: json['description'] as String?,
      hasVis: json['hasVis'] as bool? ?? false,
      hasUv: json['hasUv'] as bool? ?? false,
      hasIr: json['hasIr'] as bool? ?? false,
      hasWatermark: json['hasWatermark'] as bool? ?? false,
      hasMicro: json['hasMicro'] as bool? ?? false,
      visUrl: json['visUrl'] as String?,
      uvUrl: json['uvUrl'] as String?,
      irUrl: json['irUrl'] as String?,
      watermarkUrl: json['watermarkUrl'] as String?,
      microUrl: json['microUrl'] as String?,
      regionCount: json['regionCount'] as int? ?? 0,
    );
  }
}

class ReferenceRegionItem {
  final int id;
  final String regionType;
  final String? customName;
  final int x;
  final int y;
  final int width;
  final int height;

  const ReferenceRegionItem({
    required this.id,
    required this.regionType,
    this.customName,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  String get displayName {
    if (customName != null && customName!.trim().isNotEmpty) {
      return customName!;
    }
    switch (regionType) {
      case 'Photo':
        return 'Biyometrik Fotoğraf';
      case 'PassportNumber':
        return 'Belge / Pasaport No';
      case 'BirthDate':
        return 'Doğum Tarihi';
      case 'ExpiryDate':
        return 'Son Geçerlilik';
      case 'SewingThread':
        return 'Dikiş İpliği & Cilt';
      case 'MrzLine':
        return 'MRZ Okuma Alanı';
      case 'FullPage':
        return 'Tüm Sayfa / Substrat';
      default:
        return regionType;
    }
  }

  factory ReferenceRegionItem.fromJson(Map<String, dynamic> json) {
    return ReferenceRegionItem(
      id: json['id'] as int? ?? 0,
      regionType: json['regionType'] as String? ?? 'Custom',
      customName: json['customName'] as String?,
      x: json['x'] as int? ?? 0,
      y: json['y'] as int? ?? 0,
      width: json['width'] as int? ?? 0,
      height: json['height'] as int? ?? 0,
    );
  }
}

class ReferenceDocumentDetail {
  final int id;
  final String documentType;
  final String country;
  final String? description;
  final String? visUrl;
  final String? uvUrl;
  final String? irUrl;
  final String? watermarkUrl;
  final String? microUrl;
  final List<ReferenceRegionItem> regions;
  final String? localVisPath;
  final String? localUvPath;
  final String? localIrPath;
  final String? localWatermarkPath;
  final String? localMicroPath;
  final bool isUserCreated;

  const ReferenceDocumentDetail({
    required this.id,
    required this.documentType,
    required this.country,
    this.description,
    this.visUrl,
    this.uvUrl,
    this.irUrl,
    this.watermarkUrl,
    this.microUrl,
    required this.regions,
    this.localVisPath,
    this.localUvPath,
    this.localIrPath,
    this.localWatermarkPath,
    this.localMicroPath,
    this.isUserCreated = false,
  });

  String get fullTitle => '$country – $documentType';

  factory ReferenceDocumentDetail.fromJson(Map<String, dynamic> json) {
    var rawRegions = json['regions'] as List<dynamic>? ?? [];
    var regionList = rawRegions
        .map((r) => ReferenceRegionItem.fromJson(r as Map<String, dynamic>))
        .toList();

    return ReferenceDocumentDetail(
      id: json['id'] as int? ?? 0,
      documentType: json['documentType'] as String? ?? 'Bilinmeyen Belge',
      country: json['country'] as String? ?? 'Genel',
      description: json['description'] as String?,
      visUrl: json['visUrl'] as String?,
      uvUrl: json['uvUrl'] as String?,
      irUrl: json['irUrl'] as String?,
      watermarkUrl: json['watermarkUrl'] as String?,
      microUrl: json['microUrl'] as String?,
      regions: regionList,
    );
  }
}
