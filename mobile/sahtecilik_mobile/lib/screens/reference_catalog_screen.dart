import 'package:flutter/material.dart';
import '../models/reference_models.dart';
import '../services/api_service.dart';
import 'reference_viewer_screen.dart';
import 'camera_inspection_screen.dart';

class ReferenceCatalogScreen extends StatefulWidget {
  final bool selectMode;

  const ReferenceCatalogScreen({this.selectMode = false, super.key});

  @override
  State<ReferenceCatalogScreen> createState() => _ReferenceCatalogScreenState();
}

class _ReferenceCatalogScreenState extends State<ReferenceCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<ReferenceCatalogItem> _allDocs = [];
  List<ReferenceCatalogItem> _filteredDocs = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedCountry = 'Tümü';

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final isOffline = await ApiService.isOfflineMode();
    if (isOffline) {
      setState(() {
        _allDocs = _sampleOfflineDocuments;
        _filteredDocs = _sampleOfflineDocuments;
        _isLoading = false;
        _errorMessage = null;
      });
      return;
    }

    try {
      final items = await ApiService.fetchReferenceCatalog();
      if (items.isNotEmpty) {
        setState(() {
          _allDocs = items;
          _filteredDocs = items;
          _isLoading = false;
        });
      } else {
        setState(() {
          _allDocs = _sampleOfflineDocuments;
          _filteredDocs = _sampleOfflineDocuments;
          _isLoading = false;
          _errorMessage = null;
        });
      }
    } catch (_) {
      setState(() {
        _allDocs = _sampleOfflineDocuments;
        _filteredDocs = _sampleOfflineDocuments;
        _isLoading = false;
        _errorMessage = null;
      });
    }
  }

  void _filter() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredDocs = _allDocs.where((doc) {
        final matchQuery = query.isEmpty ||
            doc.documentType.toLowerCase().contains(query) ||
            doc.country.toLowerCase().contains(query) ||
            (doc.description?.toLowerCase().contains(query) ?? false);

        final matchCountry = _selectedCountry == 'Tümü' ||
            doc.country.toLowerCase() == _selectedCountry.toLowerCase();

        return matchQuery && matchCountry;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.selectMode ? 'Referans Belge Seçimi' : 'Altın Standart Belge Kataloğu',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Yenile',
            onPressed: _loadCatalog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Arama & Filtreleme Çubuğu
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Ülke, pasaport veya kimlik adı ara...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filter();
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (_) => _filter(),
            ),
          ),

          // Ülke Filtre Çipleri
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                _buildCountryChip('Tümü'),
                const SizedBox(width: 6),
                _buildCountryChip('Türkiye'),
                const SizedBox(width: 6),
                _buildCountryChip('Afganistan'),
                const SizedBox(width: 6),
                _buildCountryChip('Almanya'),
                const SizedBox(width: 6),
                _buildCountryChip('Fransa'),
                const SizedBox(width: 6),
                _buildCountryChip('İran'),
                const SizedBox(width: 6),
                _buildCountryChip('Irak'),
                const SizedBox(width: 6),
                _buildCountryChip('Suriye'),
              ],
            ),
          ),

          if (_errorMessage != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.withAlpha(20),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withAlpha(60)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.cloud_off, color: Colors.orange, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_errorMessage!, style: const TextStyle(fontSize: 11, color: Colors.deepOrange)),
                  ),
                ],
              ),
            ),

          // Liste Görünümü
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredDocs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.menu_book, size: 48, color: Colors.grey),
                            const SizedBox(height: 12),
                            const Text('Kriterlere uygun referans belge bulunamadı.'),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _selectedCountry = 'Tümü');
                                _filter();
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Filtreleri Temizle'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredDocs.length,
                        itemBuilder: (context, index) {
                          final doc = _filteredDocs[index];
                          return _buildDocumentCard(doc, theme);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryChip(String country) {
    final isSelected = _selectedCountry == country;
    return ChoiceChip(
      label: Text(country),
      selected: isSelected,
      onSelected: (val) {
        if (val) {
          setState(() => _selectedCountry = country);
          _filter();
        }
      },
    );
  }

  Widget _buildDocumentCard(ReferenceCatalogItem doc, ThemeData theme) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Üst Başlık & Ülke
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.primary,
                  child: const Icon(Icons.menu_book),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.country,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        doc.documentType,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                if (doc.regionCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.withAlpha(20),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.withAlpha(80)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.crop_free, size: 12, color: Colors.blueAccent),
                        const SizedBox(width: 4),
                        Text(
                          '${doc.regionCount} Bölge',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            if (doc.description != null && doc.description!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                doc.description!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.black87),
              ),
            ],

            const SizedBox(height: 12),

            // 5 Spektral Katman Rozetleri
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                _buildLayerPill('VIS (Görünür)', doc.hasVis, Colors.blue),
                _buildLayerPill('UV Floresans', doc.hasUv, Colors.purple),
                _buildLayerPill('IR Kızılötesi', doc.hasIr, Colors.teal),
                _buildLayerPill('Filigran', doc.hasWatermark, Colors.orange),
                _buildLayerPill('Mikro Baskı', doc.hasMicro, Colors.brown),
              ],
            ),

            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // Aksiyon Butonları
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReferenceViewerScreen(documentId: doc.id, documentTitle: doc.fullTitle),
                      ),
                    );
                  },
                  icon: const Icon(Icons.remove_red_eye, size: 16),
                  label: const Text('Katmanları İncele'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    if (widget.selectMode) {
                      Navigator.pop(context, doc);
                    } else {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CameraInspectionScreen(selectedReference: doc),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check, size: 16),
                  label: Text(widget.selectMode ? 'Bu Belgeyi Seç' : 'İncelemede Kullan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayerPill(String label, bool isAvailable, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isAvailable ? color.withAlpha(25) : Colors.grey.withAlpha(20),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isAvailable ? color.withAlpha(120) : Colors.grey.withAlpha(50),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAvailable ? Icons.check_circle : Icons.remove_circle_outline,
            size: 11,
            color: isAvailable ? color : Colors.grey,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: isAvailable ? FontWeight.bold : FontWeight.normal,
              color: isAvailable ? color : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  static const List<ReferenceCatalogItem> _sampleOfflineDocuments = [
    ReferenceCatalogItem(
      id: 1,
      country: 'Türkiye',
      documentType: 'TC Umuma Mahsus Bordo Pasaport (EPasaport)',
      description: 'ICAO Doc 9303 standardında Türk Pasaportu. Sayfa 2 polikarbonat veri sayfası, UV floresan hilal-yıldız ve giyoş deseni.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 7,
    ),
    ReferenceCatalogItem(
      id: 2,
      country: 'Türkiye',
      documentType: 'TC Hususi Damgalı Yeşil Pasaport (EPasaport)',
      description: 'Devlet memurları ve ihracatçılara verilen yeşil kapaklı elektronik pasaport. Lazer gravür veri sayfası ve mikro yazı şeridi.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 7,
    ),
    ReferenceCatalogItem(
      id: 3,
      country: 'Türkiye',
      documentType: 'T.C. Yeni Kimlik Kartı (Çipli)',
      description: 'Polikarbon zemin üzerine lazer gravür fotoğraf, kinegram optik değişken desen ve temaslı/temassız yonga.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: false,
      hasMicro: true,
      regionCount: 5,
    ),
    ReferenceCatalogItem(
      id: 4,
      country: 'Türkiye',
      documentType: 'T.C. Yeni Sürücü Belgesi (Polikarbon)',
      description: 'ISO/IEC 18013 standardında polikarbonat sürücü kartı. MLI (Multiple Laser Image) değişken açı fotoğrafı.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: false,
      hasMicro: true,
      regionCount: 5,
    ),
    ReferenceCatalogItem(
      id: 5,
      country: 'Almanya',
      documentType: 'Reisepass (Elektronik Pasaport)',
      description: 'Bundesrepublik Deutschland pasaportu. Holografik güvenlik şeridi (Identigram) ve UV 365nm altında kırmızı kartal motifi.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 8,
    ),
    ReferenceCatalogItem(
      id: 6,
      country: 'Fransa',
      documentType: 'Passeport Français (Biométrique)',
      description: 'République Française biyometrik pasaportu. UV altında Marianne simgesi, gökkuşağı giyoş ve optik değişken mürekkep.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 7,
    ),
    ReferenceCatalogItem(
      id: 7,
      country: 'Birleşik Krallık',
      documentType: 'British Passport (United Kingdom)',
      description: 'HM Passport Office polikarbonat veri sayfası. UV altında aslan ve tek boynuzlu at motifi ve 3D hologram şerit.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 8,
    ),
    ReferenceCatalogItem(
      id: 8,
      country: 'Amerika Birleşik Devletleri',
      documentType: 'United States of America Passport',
      description: 'US Department of State e-Passport. 5 spektral güvenlik katmanı, çok renkli UV 365nm desenleri ve optik değişken portre.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 8,
    ),
    ReferenceCatalogItem(
      id: 9,
      country: 'Azerbaycan',
      documentType: 'Azərbaycan Respublikası Ümumvətəndaş Pasportu',
      description: 'Biyometrik çipli Azerbaycan pasaportu. Alev Kuleleri UV deseni, filigran ay-yıldız ve mikrometinler.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 6,
    ),
    ReferenceCatalogItem(
      id: 10,
      country: 'Gürcistan',
      documentType: 'Sakartvelo Passport (Georgia)',
      description: 'Gürcistan biyometrik pasaportu. ICAO Doc 9303 standart polikarbon veri sayfası ve optik değişken hologram.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 6,
    ),
    ReferenceCatalogItem(
      id: 11,
      country: 'Rusya',
      documentType: 'Russian Federation Biometric Passport',
      description: '10 yıllık biyometrik pasaport. Metalize güvenlik şeridi, UV altında çift başlı kartal ve lazer delikli numara.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 7,
    ),
    ReferenceCatalogItem(
      id: 12,
      country: 'İran',
      documentType: 'Islamic Republic of Iran Passport',
      description: 'Biyometrik çipli İran pasaportu. Farsça hat giyoş desenleri, IR soğurucu siyah mürekkep ve floresan lifler.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 6,
    ),
    ReferenceCatalogItem(
      id: 13,
      country: 'Irak',
      documentType: 'Republic of Iraq Passport (Series A)',
      description: 'Irak Cumhuriyeti A Serisi uluslararası pasaportu. Asimetrik giyoş, UV altın kartal ve mikro baskı satırları.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 6,
    ),
    ReferenceCatalogItem(
      id: 14,
      country: 'Suriye',
      documentType: 'Syrian Arab Republic Passport',
      description: 'Suriye Arap Cumhuriyeti standart pasaportu. UV 365nm altında parlayan şahin arması ve filigran geçişleri.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 5,
    ),
    ReferenceCatalogItem(
      id: 15,
      country: 'Afganistan',
      documentType: 'Umuma Mahsus Pasaport (Pashtun / Dari)',
      description: 'Afganistan İslam Cumhuriyeti standart uluslararası pasaportu. 5 spektral katman, asimetrik mikro guilloche ve OVI mürekkep.',
      hasVis: true,
      hasUv: true,
      hasIr: true,
      hasWatermark: true,
      hasMicro: true,
      regionCount: 6,
    ),
  ];
}
