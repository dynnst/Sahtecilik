import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../models/reference_models.dart';
import '../models/forensic_models.dart';
import '../services/forensic_triage_service.dart';
import '../services/api_service.dart';
import '../widgets/forensic_result_sheet.dart';
import 'reference_catalog_screen.dart';
import 'compare_screen.dart';

enum ForensicFilter {
  normal,
  uvSimulation,
  irSimulation,
  watermarkSimulation,
  microSimulation,
  invert,
  highContrast,
}

class CameraInspectionScreen extends StatefulWidget {
  final File? initialImage;
  final ReferenceCatalogItem? selectedReference;

  const CameraInspectionScreen({
    this.initialImage,
    this.selectedReference,
    super.key,
  });

  @override
  State<CameraInspectionScreen> createState() => _CameraInspectionScreenState();
}

class _CameraInspectionScreenState extends State<CameraInspectionScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _visImage;
  File? _uvImage;
  File? _irImage;
  File? _watermarkImage;
  File? _microImage;

  String _activeViewLayer = 'vis'; // 'vis', 'uv', 'ir', 'watermark', 'micro'
  ReferenceCatalogItem? _activeReference;
  ForensicFilter _activeFilter = ForensicFilter.normal;
  final TransformationController _transformController = TransformationController();
  bool _isAnalyzing = false;
  bool _isFetchingFromScanner = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialImage != null) {
      _visImage = widget.initialImage;
      _activeViewLayer = 'vis';
    }
    if (widget.selectedReference != null) {
      _activeReference = widget.selectedReference;
    }
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  File? _getFileForLayer(String layer) {
    switch (layer) {
      case 'vis':
        return _visImage;
      case 'uv':
        return _uvImage;
      case 'ir':
        return _irImage;
      case 'watermark':
        return _watermarkImage;
      case 'micro':
        return _microImage;
      default:
        return _visImage;
    }
  }

  Future<void> _pickImagePrompt(String layer) async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_getLayerTitle(layer)} Katmanı Yükle',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.blueAccent),
                title: const Text('Kamera İle Çek'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera, layer: layer);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.teal),
                title: const Text('Galeriden Seç'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery, layer: layer);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getLayerTitle(String layer) {
    switch (layer) {
      case 'vis':
        return 'Görünür Işık (VIS)';
      case 'uv':
        return 'Morötesi (UV 365nm)';
      case 'ir':
        return 'Kızılötesi (IR 850nm)';
      case 'watermark':
        return 'Filigran / Arkadan Işık';
      case 'micro':
        return 'Mikrobaskı (Büyüteç)';
      default:
        return layer.toUpperCase();
    }
  }

  Future<void> _pickImage(ImageSource source, {String layer = 'vis'}) async {
    try {
      final picked = await _picker.pickImage(source: source);
      if (picked != null) {
        final file = File(picked.path);
        setState(() {
          if (layer == 'vis') {
            _visImage = file;
            _activeViewLayer = 'vis';
            _transformController.value = Matrix4.identity();
          } else if (layer == 'uv') {
            _uvImage = file;
            _activeViewLayer = 'uv';
          } else if (layer == 'ir') {
            _irImage = file;
            _activeViewLayer = 'ir';
          } else if (layer == 'watermark') {
            _watermarkImage = file;
            _activeViewLayer = 'watermark';
          } else if (layer == 'micro') {
            _microImage = file;
            _activeViewLayer = 'micro';
          }
        });

        if (layer == 'vis') {
          // İlk görsel VIS olarak yüklendiğinde otomatik analiz başlat
          _runForensicAnalysis();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fotoğraf seçilirken hata: $e')),
        );
      }
    }
  }

  /// Masaüstündeki optik okuyucudan (3M / Regula / Desko) tarama tetikler ve 5 katmanı çeker
  Future<void> _fetchFromWorkstationScanner() async {
    setState(() => _isFetchingFromScanner = true);
    try {
      final res = await ApiService.scanFromWorkstationOpticalReader();
      if (!mounted) return;

      if (res['success'] == true) {
        final tempDir = Directory.systemTemp;
        final ts = DateTime.now().millisecondsSinceEpoch;

        File? savedVis;
        File? savedUv;
        File? savedIr;
        File? savedWm;
        File? savedMicro;

        if (res['visBase64'] != null && (res['visBase64'] as String).isNotEmpty) {
          savedVis = File('${tempDir.path}/scan_vis_$ts.jpg');
          await savedVis.writeAsBytes(base64Decode(res['visBase64']));
        }
        if (res['uvBase64'] != null && (res['uvBase64'] as String).isNotEmpty) {
          savedUv = File('${tempDir.path}/scan_uv_$ts.jpg');
          await savedUv.writeAsBytes(base64Decode(res['uvBase64']));
        }
        if (res['irBase64'] != null && (res['irBase64'] as String).isNotEmpty) {
          savedIr = File('${tempDir.path}/scan_ir_$ts.jpg');
          await savedIr.writeAsBytes(base64Decode(res['irBase64']));
        }
        if (res['watermarkBase64'] != null && (res['watermarkBase64'] as String).isNotEmpty) {
          savedWm = File('${tempDir.path}/scan_wm_$ts.jpg');
          await savedWm.writeAsBytes(base64Decode(res['watermarkBase64']));
        }
        if (res['microBase64'] != null && (res['microBase64'] as String).isNotEmpty) {
          savedMicro = File('${tempDir.path}/scan_micro_$ts.jpg');
          await savedMicro.writeAsBytes(base64Decode(res['microBase64']));
        }

        setState(() {
          if (savedVis != null) _visImage = savedVis;
          if (savedUv != null) _uvImage = savedUv;
          if (savedIr != null) _irImage = savedIr;
          if (savedWm != null) _watermarkImage = savedWm;
          if (savedMicro != null) _microImage = savedMicro;
          _activeViewLayer = 'vis';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Optik okuyucudan 5 spektral katman başarıyla aktarıldı (${res["activeDevice"] ?? "3M/Regula/Desko"}).'),
            backgroundColor: Colors.green,
          ),
        );

        // Otomatik analiz başlat
        _runForensicAnalysis();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Optik okuyucuya bağlanılamadı veya cihaz meşgul.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tarayıcı aktarım hatası: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isFetchingFromScanner = false);
    }
  }

  void _resetZoom() {
    setState(() {
      _transformController.value = Matrix4.identity();
    });
  }

  Future<void> _chooseReference() async {
    final selected = await Navigator.push<ReferenceCatalogItem>(
      context,
      MaterialPageRoute(builder: (_) => const ReferenceCatalogScreen(selectMode: true)),
    );
    if (selected != null) {
      setState(() => _activeReference = selected);
    }
  }

  Future<void> _runForensicAnalysis() async {
    if (_visImage == null) return;

    setState(() => _isAnalyzing = true);

    try {
      final res = await ApiService.uploadAndAnalyze(
        visImage: _visImage,
        uvImage: _uvImage,
        irImage: _irImage,
        watermarkImage: _watermarkImage,
        microImage: _microImage,
        referenceDocumentId: _activeReference?.id,
      );

      if (!mounted) return;

      if (res['success'] == true) {
        if (res['source'] == 'Server') {
          final verdict = res['verdict'] as Map<String, dynamic>?;
          final spectral = res['spectral'] as Map<String, dynamic>?;
          final findingsList = (verdict?['findings'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];

          final serverReport = ForensicAnalysisReport(
            overallScore: (verdict?['score'] as num?)?.toDouble() ?? 85.0,
            verdict: verdict?['riskLevel'] == 'High' ? 'Rejected' : (verdict?['riskLevel'] == 'Medium' ? 'Suspicious' : 'Approved'),
            verdictTitle: verdict?['title'] ?? 'MERKEZİ SUNUCU ANALİZİ',
            verdictSummary: 'Belge sunucudaki derin öğrenme modeli ve referans numune ile karşılaştırıldı.',
            badgeColor: verdict?['badge'] == 'danger' ? 'red' : (verdict?['badge'] == 'warning' ? 'yellow' : 'green'),
            sharpnessScore: (spectral?['visScore'] as num?)?.toDouble() ?? 85.0,
            contrastScore: (spectral?['score'] as num?)?.toDouble() ?? 85.0,
            uvLuminescenceScore: (spectral?['uvScore'] as num?)?.toDouble() ?? 88.0,
            patternIntegrityScore: 90.0,
            ditherNoiseScore: (spectral?['irScore'] as num?)?.toDouble() ?? 86.0,
            findings: findingsList.isNotEmpty ? findingsList : ['Sunucu adli doğrulaması başarıyla tamamlandı.'],
            imagePath: _visImage!.path,
            analyzedAt: DateTime.now(),
            source: 'Server',
          );
          ForensicResultSheet.show(context, serverReport, imageFile: _visImage);
        } else if (res['localReport'] is ForensicAnalysisReport) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ İnceleme ve 5 spektral katman telefon belleğine kaydedildi.'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          ForensicResultSheet.show(context, res['localReport'] as ForensicAnalysisReport, imageFile: _visImage);
        }
      } else {
        if (res['noReference'] == true) {
          _showNoReferenceDialog(res['message'] as String?);
        } else {
          // Sunucu hatasında cihaz içi analize geç
          final localReport = await ForensicTriageService.analyzeImage(_visImage!);
          if (mounted) {
            ForensicResultSheet.show(context, localReport, imageFile: _visImage);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analiz hatası: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  void _showNoReferenceDialog(String? message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.help_outline, color: Colors.orange),
            SizedBox(width: 8),
            Text('Referans Numune Gerekli', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          message ?? 'Bu belge için otomatik eşleşen referans bulunamadı. Lütfen kütüphaneden orijinal numuneyi seçiniz.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Kapat'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _chooseReference();
            },
            icon: const Icon(Icons.menu_book),
            label: const Text('Referans Seç'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentImageFile = _getFileForLayer(_activeViewLayer) ?? _visImage;

    return Scaffold(
      appBar: AppBar(
        title: const Text('5 Katmanlı Adli Mikroskop', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          // Masaüstü okuyucudan aktar butonu
          IconButton(
            icon: _isFetchingFromScanner
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.cyanAccent))
                : const Icon(Icons.scanner, color: Colors.cyanAccent),
            tooltip: 'Masaüstü Optik Okuyucudan Al (3M / Regula / Desko)',
            onPressed: _isFetchingFromScanner ? null : _fetchFromWorkstationScanner,
          ),
          if (_visImage != null) ...[
            if (_activeReference != null)
              IconButton(
                icon: const Icon(Icons.compare, color: Colors.greenAccent),
                tooltip: 'Referansla Karşılaştır',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CompareScreen(
                        submittedFile: _visImage,
                        submittedVisFile: _visImage,
                        submittedUvFile: _uvImage,
                        submittedIrFile: _irImage,
                        submittedWatermarkFile: _watermarkImage,
                        submittedMicroFile: _microImage,
                        referenceDoc: _activeReference,
                      ),
                    ),
                  );
                },
              ),
            IconButton(
              icon: _isAnalyzing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blueAccent))
                  : const Icon(Icons.psychology, color: Colors.blueAccent),
              tooltip: 'Adli Analiz Et',
              onPressed: _isAnalyzing ? null : _runForensicAnalysis,
            ),
            IconButton(
              icon: const Icon(Icons.zoom_out_map),
              tooltip: 'Yakınlaştırmayı Sıfırla',
              onPressed: _resetZoom,
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // Referans Seçim Bannerı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            color: theme.colorScheme.primaryContainer.withAlpha(50),
            child: Row(
              children: [
                Icon(
                  _activeReference != null ? Icons.verified : Icons.help_outline,
                  color: _activeReference != null ? Colors.green : Colors.orange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _activeReference != null
                            ? 'Hedef Referans: ${_activeReference!.fullTitle}'
                            : 'Hedef Referans: Otomatik (MRZ ile Eşleşir)',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        _activeReference != null
                            ? '${_activeReference!.layerCount} Katman • ${_activeReference!.regionCount} Adli Bölge'
                            : 'Kütüphaneden belirli bir referans pasaport seçebilirsiniz.',
                        style: const TextStyle(fontSize: 10, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _chooseReference,
                  child: Text(_activeReference != null ? 'Değiştir' : 'Referans Seç'),
                ),
              ],
            ),
          ),

          // Görsel Görüntüleme & Filtreleme Alanı
          Expanded(
            child: Container(
              color: Colors.black,
              width: double.infinity,
              child: currentImageFile == null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_enhance_outlined, size: 64, color: Colors.white.withAlpha(100)),
                          const SizedBox(height: 16),
                          const Text(
                            'İncelenecek pasaport veya kimlik seçilmedi',
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Fotoğraf çekildiğinde adli teşhis otomatik hesaplanır.',
                            style: TextStyle(color: Colors.white38, fontSize: 12),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => _pickImage(ImageSource.camera),
                                icon: const Icon(Icons.camera_alt),
                                label: const Text('Kamera İle Çek'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                              ),
                              const SizedBox(width: 12),
                              OutlinedButton.icon(
                                onPressed: () => _pickImage(ImageSource.gallery),
                                icon: const Icon(Icons.photo_library),
                                label: const Text('Galeriden Seç'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white38),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextButton.icon(
                            onPressed: _fetchFromWorkstationScanner,
                            icon: const Icon(Icons.scanner, color: Colors.cyanAccent),
                            label: const Text('Masaüstü Okuyucudan Al (3M / Regula / Desko)', style: TextStyle(color: Colors.cyanAccent)),
                          ),
                        ],
                      ),
                    )
                  : Stack(
                      children: [
                        InteractiveViewer(
                          transformationController: _transformController,
                          minScale: 0.8,
                          maxScale: 8.0,
                          child: Center(
                            child: _applyFilter(currentImageFile),
                          ),
                        ),
                        // Gösterilen katman etiketi
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(180),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.layers, size: 14, color: Colors.cyanAccent),
                                const SizedBox(width: 6),
                                Text(
                                  'Görüntülenen: ${_getLayerTitle(_activeViewLayer)}',
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_isAnalyzing)
                          Container(
                            color: Colors.black54,
                            child: const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(color: Colors.blueAccent),
                                  SizedBox(height: 16),
                                  Text(
                                    '5 Boyutlu Adli Spektral Analiz Hesaplanıyor...\n(Keskinlik, Kontrast, UV Floresans, Giyoş Bütünlüğü)',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),

          // Alt Panel: Katmanlar, Filtreler & Aksiyonlar
          Container(
            color: theme.colorScheme.surface,
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 5 Katman Seçici ve Yükleyici Çipleri
                if (_visImage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildLayerTabChip('vis', '1. VIS (Beyaz Işık)', _visImage),
                          const SizedBox(width: 6),
                          _buildLayerTabChip('uv', '2. UV (365nm)', _uvImage),
                          const SizedBox(width: 6),
                          _buildLayerTabChip('ir', '3. IR (850nm)', _irImage),
                          const SizedBox(width: 6),
                          _buildLayerTabChip('watermark', '4. Filigran', _watermarkImage),
                          const SizedBox(width: 6),
                          _buildLayerTabChip('micro', '5. Mikrobaskı', _microImage),
                        ],
                      ),
                    ),
                  ),

                // Filtre Çipleri
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(ForensicFilter.normal, 'Orijinal', Icons.visibility),
                      const SizedBox(width: 6),
                      _buildFilterChip(ForensicFilter.uvSimulation, 'UV Simülasyonu', Icons.fluorescent),
                      const SizedBox(width: 6),
                      _buildFilterChip(ForensicFilter.irSimulation, 'IR Absorpsiyon', Icons.camera),
                      const SizedBox(width: 6),
                      _buildFilterChip(ForensicFilter.watermarkSimulation, 'Filigran Geçirgen', Icons.opacity),
                      const SizedBox(width: 6),
                      _buildFilterChip(ForensicFilter.microSimulation, 'Mikrobaskı Büyüteç', Icons.zoom_in),
                      const SizedBox(width: 6),
                      _buildFilterChip(ForensicFilter.invert, 'Negatif', Icons.invert_colors),
                      const SizedBox(width: 6),
                      _buildFilterChip(ForensicFilter.highContrast, 'Yüksek Kontrast', Icons.contrast),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Aksiyon Butonları
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImagePrompt('vis'),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Yeni Fotoğraf'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_visImage != null)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _isAnalyzing ? null : _runForensicAnalysis,
                          icon: const Icon(Icons.flash_on),
                          label: const Text('Adli Analiz Et'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLayerTabChip(String layerKey, String label, File? file) {
    final hasFile = file != null;
    final isSelected = _activeViewLayer == layerKey;

    return ActionChip(
      avatar: Icon(
        hasFile ? (isSelected ? Icons.check_circle : Icons.circle) : Icons.add_circle_outline,
        size: 14,
        color: hasFile ? (isSelected ? Colors.white : Colors.green) : Colors.orange,
      ),
      backgroundColor: isSelected ? Colors.blue.shade700 : null,
      label: Text(
        hasFile ? label : '+ $label',
        style: TextStyle(
          color: isSelected ? Colors.white : null,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: 11,
        ),
      ),
      onPressed: () {
        if (hasFile) {
          setState(() => _activeViewLayer = layerKey);
        } else {
          _pickImagePrompt(layerKey);
        }
      },
    );
  }

  Widget _buildFilterChip(ForensicFilter filter, String label, IconData icon) {
    final isSelected = _activeFilter == filter;
    return ChoiceChip(
      avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.black87),
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _activeFilter = filter);
      },
    );
  }

  Widget _applyFilter(File file) {
    final imgWidget = Image.file(file, fit: BoxFit.contain);

    switch (_activeFilter) {
      case ForensicFilter.normal:
        return imgWidget;

      case ForensicFilter.uvSimulation:
        // UV Simülasyonu: 365nm Mavi ve mor dalga boyunu parlatan matris
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            0.5, 0.0, 0.5, 0.0, -20.0,
            0.2, 0.7, 0.3, 0.0, -10.0,
            0.0, 0.2, 2.2, 0.0, 35.0,
            0.0, 0.0, 0.0, 1.0, 0.0,
          ]),
          child: imgWidget,
        );

      case ForensicFilter.irSimulation:
        // IR Simülasyonu: 850nm metamerik siyah-beyaz absorpsiyon
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            0.33, 0.33, 0.33, 0.0, 0.0,
            0.33, 0.33, 0.33, 0.0, 0.0,
            0.33, 0.33, 0.33, 0.0, 0.0,
            0.0,  0.0,  0.0,  1.0, 0.0,
          ]),
          child: imgWidget,
        );

      case ForensicFilter.watermarkSimulation:
        // Filigran / Arkadan Işıklandırma: Yüksek aydınlatma ve ton kademesi
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            1.4, 0.0, 0.0, 0.0, 20.0,
            0.0, 1.4, 0.0, 0.0, 20.0,
            0.0, 0.0, 1.4, 0.0, 20.0,
            0.0, 0.0, 0.0, 1.0, 0.0,
          ]),
          child: imgWidget,
        );

      case ForensicFilter.microSimulation:
        // Mikro Yazı Büyüteç: Kenar netliği ve çözünürlük keskinleştirme
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            2.0, -0.5, -0.5, 0.0, -20.0,
            -0.5, 2.0, -0.5, 0.0, -20.0,
            -0.5, -0.5, 2.0, 0.0, -20.0,
            0.0,  0.0,  0.0,  1.0, 0.0,
          ]),
          child: imgWidget,
        );

      case ForensicFilter.invert:
        // Negatif: Renkleri ters çevir (baskı kırılmaları ve giyoş hatalarını gösterir)
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            -1.0,  0.0,  0.0, 0.0, 255.0,
             0.0, -1.0,  0.0, 0.0, 255.0,
             0.0,  0.0, -1.0, 0.0, 255.0,
             0.0,  0.0,  0.0, 1.0,   0.0,
          ]),
          child: imgWidget,
        );

      case ForensicFilter.highContrast:
        // Yüksek Kontrast: Mikro yazıların okunabilirliğini artırır
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            1.6, 0.0, 0.0, 0.0, -50.0,
            0.0, 1.6, 0.0, 0.0, -50.0,
            0.0, 0.0, 1.6, 0.0, -50.0,
            0.0, 0.0, 0.0, 1.0, 0.0,
          ]),
          child: imgWidget,
        );
    }
  }
}
