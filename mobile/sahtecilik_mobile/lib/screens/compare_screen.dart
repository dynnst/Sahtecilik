import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/forensic_region_model.dart';
import '../models/reference_models.dart';
import '../services/regional_analysis_service.dart';
import '../widgets/forensic_image_overlay.dart';
import 'reference_catalog_screen.dart';
import 'report_screen.dart';

enum CompareViewMode {
  sideBySide, // Yan yana (çift panel)
  vertical,   // Alt alta (dikey çift panel)
  curtainWipe // İnteraktif Perde / Kaydırıcı (Overlay Wipe)
}

class CompareScreen extends StatefulWidget {
  final File? submittedFile;
  final File? submittedVisFile;
  final File? submittedUvFile;
  final File? submittedIrFile;
  final File? submittedWatermarkFile;
  final File? submittedMicroFile;
  final String? submittedUrl;
  final ReferenceCatalogItem? referenceDoc;
  final ReferenceDocumentDetail? referenceDetail;

  const CompareScreen({
    this.submittedFile,
    this.submittedVisFile,
    this.submittedUvFile,
    this.submittedIrFile,
    this.submittedWatermarkFile,
    this.submittedMicroFile,
    this.submittedUrl,
    this.referenceDoc,
    this.referenceDetail,
    super.key,
  });

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final ImagePicker _picker = ImagePicker();

  String _activeLayer = 'VIS';
  CompareViewMode _viewMode = CompareViewMode.sideBySide;
  bool _isSyncZoom = true;
  double _curtainSlider = 0.5;

  File? _currentSubmittedFile;
  ReferenceCatalogItem? _currentReferenceDoc;

  final TransformationController _subController = TransformationController();
  final TransformationController _refController = TransformationController();

  bool _isUpdatingFromSub = false;
  bool _isUpdatingFromRef = false;

  String _selectedVerdict = 'Approved';

  // Bölgesel Adli Analiz Durumu
  List<ForensicRegion> _regions = [];
  ForensicRegion? _selectedRegion;
  bool _showRegions = true;
  bool _isAnalyzingRegions = false;

  final List<Map<String, dynamic>> _checklist = [
    {'title': 'Giyoş Çizgi Deseni', 'desc': 'Kopukluk, leke veya pikselleşme olmamalı.', 'checked': true},
    {'title': 'UV 365nm Kağıt Matlığı', 'desc': 'Substrat fotokopi gibi parlamamalı, mat kalmalı.', 'checked': true},
    {'title': 'Mikro Yazı Okunaklığı', 'desc': 'Harfler leke değil, net ve okunaklı olmalı.', 'checked': true},
    {'title': 'Filigran Ton Kademesi', 'desc': 'Arkadan ışıkta çok kademeli gölgeli ton geçişi.', 'checked': false},
    {'title': 'OVI / Hologram Dönüşümü', 'desc': 'Işık açısına göre dinamik renk ve motif dönüşümü.', 'checked': false},
  ];

  @override
  void initState() {
    super.initState();
    _currentSubmittedFile = widget.submittedVisFile ?? widget.submittedFile;
    _currentReferenceDoc = widget.referenceDoc;

    _subController.addListener(_onSubControllerChanged);
    _refController.addListener(_onRefControllerChanged);

    // Açılışta otomatik bölgesel analiz başlat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _runRegionalAnalysis();
    });
  }

  void _onSubControllerChanged() {
    if (!_isSyncZoom || _isUpdatingFromRef) return;
    _isUpdatingFromSub = true;
    _refController.value = _subController.value;
    _isUpdatingFromSub = false;
  }

  void _onRefControllerChanged() {
    if (!_isSyncZoom || _isUpdatingFromSub) return;
    _isUpdatingFromRef = true;
    _subController.value = _refController.value;
    _isUpdatingFromRef = false;
  }

  @override
  void dispose() {
    _subController.removeListener(_onSubControllerChanged);
    _refController.removeListener(_onRefControllerChanged);
    _subController.dispose();
    _refController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    setState(() {
      _subController.value = Matrix4.identity();
      _refController.value = Matrix4.identity();
    });
  }

  /// 2 Resmi yan yana ICAO 9303'e göre 6 bölgede analiz eder
  Future<void> _runRegionalAnalysis() async {
    final subFile = _getSubmittedLayerFile();
    setState(() => _isAnalyzingRegions = true);

    try {
      final results = await RegionalAnalysisService.analyzeRegions(
        suspectFile: subFile,
        referenceDoc: _currentReferenceDoc,
      );

      if (mounted) {
        setState(() {
          _regions = results;
          _isAnalyzingRegions = false;
          if (_regions.isNotEmpty && _selectedRegion == null) {
            _selectedRegion = _regions.first;
          }
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isAnalyzingRegions = false);
      }
    }
  }

  File? _getSubmittedLayerFile() {
    final defaultFile = _currentSubmittedFile ?? widget.submittedVisFile ?? widget.submittedFile;
    if (_activeLayer == 'VIS') return defaultFile;
    if (_activeLayer == 'UV') return widget.submittedUvFile ?? defaultFile;
    if (_activeLayer == 'IR') return widget.submittedIrFile ?? defaultFile;
    if (_activeLayer == 'FILIGRAN') return widget.submittedWatermarkFile ?? defaultFile;
    if (_activeLayer == 'MIKRO') return widget.submittedMicroFile ?? defaultFile;
    return defaultFile;
  }

  String? _getReferenceLayerLocalPath() {
    final doc = _currentReferenceDoc;
    final detail = widget.referenceDetail;
    if (_activeLayer == 'VIS') return doc?.localVisPath ?? detail?.localVisPath;
    if (_activeLayer == 'UV') return doc?.localUvPath ?? detail?.localUvPath;
    if (_activeLayer == 'IR') return doc?.localIrPath ?? detail?.localIrPath;
    if (_activeLayer == 'FILIGRAN') return doc?.localWatermarkPath ?? detail?.localWatermarkPath;
    if (_activeLayer == 'MIKRO') return doc?.localMicroPath ?? detail?.localMicroPath;
    return doc?.localVisPath;
  }

  String? _getReferenceLayerUrl() {
    final detail = widget.referenceDetail;
    final doc = _currentReferenceDoc;
    if (_activeLayer == 'VIS') return detail?.visUrl ?? doc?.visUrl;
    if (_activeLayer == 'UV') return detail?.uvUrl ?? doc?.uvUrl;
    if (_activeLayer == 'IR') return detail?.irUrl ?? doc?.irUrl;
    if (_activeLayer == 'FILIGRAN') return detail?.watermarkUrl ?? doc?.watermarkUrl;
    if (_activeLayer == 'MIKRO') return detail?.microUrl ?? doc?.microUrl;
    return null;
  }

  Future<void> _pickNewSuspectImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 95);
      if (picked != null) {
        setState(() => _currentSubmittedFile = File(picked.path));
        _runRegionalAnalysis();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fotoğraf seçilemedi: $e')),
        );
      }
    }
  }

  Future<void> _chooseReferenceDocument() async {
    final selected = await Navigator.push<ReferenceCatalogItem>(
      context,
      MaterialPageRoute(builder: (_) => const ReferenceCatalogScreen(selectMode: true)),
    );
    if (selected != null) {
      setState(() => _currentReferenceDoc = selected);
      _runRegionalAnalysis();
    }
  }

  void _onRegionTapped(ForensicRegion region) {
    setState(() => _selectedRegion = region);
    _showRegionDetailModal(region);
  }

  void _showRegionDetailModal(ForensicRegion region) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1F26),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      region.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: region.color.withAlpha(40),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: region.color),
                    ),
                    child: Text(
                      '%${region.similarityScore.toInt()} ${region.statusLabel}',
                      style: TextStyle(
                        color: region.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                region.description,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const Divider(color: Colors.white12, height: 24),
              const Text(
                'Adli İnceleme Bulguları & Tutanak:',
                style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12),
              ),
              const SizedBox(height: 6),
              ...region.findings.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        region.similarityScore >= 80 ? Icons.check_circle : Icons.warning_amber_rounded,
                        size: 16,
                        color: region.color,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          f,
                          style: const TextStyle(color: Colors.white, fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Anladım, İncelemeye Devam Et'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subFile = _getSubmittedLayerFile();
    final refLocalPath = _getReferenceLayerLocalPath();
    final refUrl = _getReferenceLayerUrl();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adli Mukayese Masası', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          // Bölgesel Bounding Box'ları Göster / Gizle Toggle Butonu
          IconButton(
            icon: Icon(
              _showRegions ? Icons.visibility : Icons.visibility_off,
              color: _showRegions ? Colors.yellowAccent : Colors.grey,
            ),
            tooltip: _showRegions ? 'Bölge Kutularını Gizle' : 'Bölge Kutularını Göster',
            onPressed: () {
              setState(() => _showRegions = !_showRegions);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  duration: const Duration(milliseconds: 700),
                  content: Text(_showRegions ? '👁️ Bölgesel Adli Analiz Kutuları Açık' : 'Bölge Kutuları Gizlendi'),
                ),
              );
            },
          ),

          // Senkron Zoom Aç/Kapa
          IconButton(
            icon: Icon(
              _isSyncZoom ? Icons.link : Icons.link_off,
              color: _isSyncZoom ? Colors.blueAccent : Colors.grey,
            ),
            tooltip: _isSyncZoom ? '🔗 Senkron Zoom Aktif' : 'Bağımsız Zoom',
            onPressed: () {
              setState(() => _isSyncZoom = !_isSyncZoom);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  duration: const Duration(milliseconds: 700),
                  content: Text(_isSyncZoom ? '🔗 Senkron Yakınlaştırma Açık' : '🔓 Bağımsız Yakınlaştırma Açık'),
                ),
              );
            },
          ),

          // Görünüm Modu Seçici Dropdown
          PopupMenuButton<CompareViewMode>(
            icon: Icon(
              _viewMode == CompareViewMode.curtainWipe
                  ? Icons.tune
                  : (_viewMode == CompareViewMode.sideBySide ? Icons.view_column : Icons.view_agenda),
              color: Colors.white,
            ),
            tooltip: 'Karşılaştırma Modu',
            onSelected: (mode) => setState(() => _viewMode = mode),
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: CompareViewMode.sideBySide,
                child: Row(children: [Icon(Icons.view_column, size: 18), SizedBox(width: 8), Text('Yan Yana Çift Panel')]),
              ),
              const PopupMenuItem(
                value: CompareViewMode.vertical,
                child: Row(children: [Icon(Icons.view_agenda, size: 18), SizedBox(width: 8), Text('Alt Alta Çift Panel')]),
              ),
              const PopupMenuItem(
                value: CompareViewMode.curtainWipe,
                child: Row(children: [Icon(Icons.tune, color: Colors.amber, size: 18), SizedBox(width: 8), Text('🎚️ Perde / Kaydırıcı (Overlay)')]),
              ),
            ],
          ),

          // Zoom Sıfırla
          IconButton(
            icon: const Icon(Icons.zoom_out_map),
            tooltip: 'Büyütmeyi Sıfırla',
            onPressed: _resetZoom,
          ),
        ],
      ),
      body: Column(
        children: [
          // 5 Spektral Katman Seçici Çubuk
          Container(
            color: theme.colorScheme.surface,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildLayerChip('VIS', 'Görünür (VIS)', Icons.visibility, Colors.blue),
                  const SizedBox(width: 6),
                  _buildLayerChip('UV', 'UV Floresans (365nm)', Icons.flare, Colors.purple),
                  const SizedBox(width: 6),
                  _buildLayerChip('IR', 'IR Kızılötesi (850nm)', Icons.camera_alt, Colors.teal),
                  const SizedBox(width: 6),
                  _buildLayerChip('FILIGRAN', 'Filigran', Icons.opacity, Colors.orange),
                  const SizedBox(width: 6),
                  _buildLayerChip('MIKRO', 'Mikro Baskı (4x-10x)', Icons.zoom_in, Colors.brown),
                ],
              ),
            ),
          ),

          // Bölgesel Adli Analiz Çubuğu (6 Bölge Çipleri)
          _buildRegionalAnalysisBar(),

          // Karşılaştırma Alanı (Moda göre değişir)
          Expanded(
            child: _viewMode == CompareViewMode.curtainWipe
                ? _buildCurtainWipeView(subFile, refLocalPath, refUrl)
                : (_viewMode == CompareViewMode.sideBySide
                    ? Row(
                        children: [
                          Expanded(child: _buildSubmittedPanel(subFile)),
                          const VerticalDivider(width: 2, thickness: 2, color: Colors.blueAccent),
                          Expanded(child: _buildReferencePanel(refLocalPath, refUrl)),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(child: _buildSubmittedPanel(subFile)),
                          const Divider(height: 2, thickness: 2, color: Colors.blueAccent),
                          Expanded(child: _buildReferencePanel(refLocalPath, refUrl)),
                        ],
                      )),
          ),

          // Alt Adli Kontrol Paneli & Hızlı Karar & Rapor Butonu
          _buildBottomActionPanel(theme),
        ],
      ),
    );
  }

  Widget _buildLayerChip(String key, String label, IconData icon, Color color) {
    final isSelected = _activeLayer == key;
    return FilterChip(
      avatar: Icon(icon, size: 14, color: isSelected ? Colors.white : color),
      label: Text(label, style: TextStyle(fontSize: 11.5, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      selectedColor: color.withAlpha(200),
      onSelected: (val) {
        if (val) {
          setState(() => _activeLayer = key);
          _runRegionalAnalysis();
        }
      },
    );
  }

  /// 6 Bölge Çipleri ve "Yeniden Analiz Et" Butonu
  Widget _buildRegionalAnalysisBar() {
    return Container(
      color: const Color(0xFF13171F),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        children: [
          // Analiz Et / Yenile Butonu
          InkWell(
            onTap: _isAnalyzingRegions ? null : _runRegionalAnalysis,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.amber.shade800,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  _isAnalyzingRegions
                      ? const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.flash_on, size: 14, color: Colors.white),
                  const SizedBox(width: 4),
                  const Text('Bölgesel Analiz', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // 6 Bölge Çipi
          Expanded(
            child: _regions.isEmpty
                ? const Text('Bölgeler taranıyor...', style: TextStyle(color: Colors.white54, fontSize: 11))
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _regions.map((reg) {
                        final isSelected = _selectedRegion?.id == reg.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            avatar: Icon(
                              reg.similarityScore >= 80 ? Icons.check : (reg.similarityScore >= 55 ? Icons.warning : Icons.close),
                              size: 12,
                              color: reg.color,
                            ),
                            label: Text(
                              '${_getShortTitle(reg.name)} (%${reg.similarityScore.toInt()})',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? Colors.yellowAccent : Colors.white70,
                              ),
                            ),
                            backgroundColor: isSelected ? reg.color.withAlpha(50) : const Color(0xFF1E2430),
                            side: BorderSide(
                              color: isSelected ? Colors.yellowAccent : reg.color.withAlpha(120),
                              width: isSelected ? 1.5 : 1.0,
                            ),
                            onPressed: () => _onRegionTapped(reg),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // İnteraktif Perde / Kaydırıcı (Curtain Wipe)
  Widget _buildCurtainWipeView(File? subFile, String? refLocalPath, String? refUrl) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final totalHeight = constraints.maxHeight;
        final sliderX = (totalWidth * _curtainSlider).clamp(20.0, totalWidth - 20.0);

        return Stack(
          children: [
            // Arka Katman: Referans Numune
            Positioned.fill(
              child: _buildReferencePanel(refLocalPath, refUrl, showHeader: false),
            ),

            // Ön Katman: Şüpheli Belge (Kırpılmış / Clipped)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: sliderX,
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.centerLeft,
                  minWidth: totalWidth,
                  maxWidth: totalWidth,
                  minHeight: totalHeight,
                  maxHeight: totalHeight,
                  child: _buildSubmittedPanel(subFile, showHeader: false),
                ),
              ),
            ),

            // Kaydırıcı Çizgi & Tutamaç (Draggable Divider Line)
            Positioned(
              left: sliderX - 16,
              top: 0,
              bottom: 0,
              width: 32,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    _curtainSlider = (_curtainSlider + (details.delta.dx / totalWidth)).clamp(0.05, 0.95);
                  });
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(width: 3, color: Colors.amberAccent),
                    Container(
                      width: 28,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.amber.shade700,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withAlpha(150), blurRadius: 8, spreadRadius: 2),
                        ],
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.unfold_more, color: Colors.black, size: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sol Rozet (Şüpheli Belge)
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.red.withAlpha(210), borderRadius: BorderRadius.circular(6)),
                child: const Text('◀ ŞÜPHELİ BELGE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),

            // Sağ Rozet (Referans Belge)
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: Colors.green.withAlpha(210), borderRadius: BorderRadius.circular(6)),
                child: const Text('ALTIN STANDART REFERANS ▶', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSubmittedPanel(File? file, {bool showHeader = true}) {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          ForensicImageOverlay(
            imageFile: file,
            imageUrl: widget.submittedUrl,
            regions: _regions,
            selectedRegion: _selectedRegion,
            showRegions: _showRegions,
            onRegionTapped: _onRegionTapped,
            transformationController: _subController,
            placeholder: _buildNoImage(
              'İncelenen Şüpheli Belge Fotoğrafı Yok',
              onTap: () => _pickNewSuspectImage(ImageSource.gallery),
              buttonText: 'Fotoğraf Yükle / Çek',
            ),
          ),
          if (showHeader)
            Positioned(
              top: 8,
              left: 8,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.red.withAlpha(210), borderRadius: BorderRadius.circular(6)),
                    child: Text(
                      'İNCELENEN BELGE: $_activeLayer',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => _pickNewSuspectImage(ImageSource.gallery),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
                      child: const Icon(Icons.edit, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReferencePanel(String? localPath, String? refUrl, {bool showHeader = true}) {
    final hasLocal = localPath != null && localPath.isNotEmpty && File(localPath).existsSync();
    final hasUrl = refUrl != null && refUrl.isNotEmpty;
    final country = _currentReferenceDoc?.country ?? 'REFERANS';

    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          ForensicImageOverlay(
            imageFile: hasLocal ? File(localPath) : null,
            imageUrl: hasUrl ? refUrl : null,
            regions: _regions,
            selectedRegion: _selectedRegion,
            showRegions: _showRegions,
            onRegionTapped: _onRegionTapped,
            transformationController: _refController,
            isReference: true,
            placeholder: _buildNoImage(
              'Bu Katman İçin Referans Görseli Yok',
              onTap: _chooseReferenceDocument,
              buttonText: 'Referans Değiştir',
            ),
          ),
          if (showHeader)
            Positioned(
              top: 8,
              left: 8,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green.withAlpha(210), borderRadius: BorderRadius.circular(6)),
                    child: Text(
                      'ALTIN STANDART ($country - $_activeLayer)',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: _chooseReferenceDocument,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(6)),
                      child: const Icon(Icons.swap_horiz, size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNoImage(String text, {VoidCallback? onTap, String? buttonText}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.image_not_supported, size: 36, color: Colors.white38),
        const SizedBox(height: 6),
        Text(text, style: const TextStyle(color: Colors.white54, fontSize: 11)),
        if (onTap != null && buttonText != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.add_photo_alternate, size: 14),
            label: Text(buttonText, style: const TextStyle(fontSize: 11)),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white70),
          ),
        ],
      ],
    );
  }

  Widget _buildBottomActionPanel(ThemeData theme) {
    final verifiedCount = _checklist.where((c) => c['checked'] == true).length;
    final checklistScore = (verifiedCount / _checklist.length) * 100.0;

    // Bölgesel skor ortalaması
    final regionalAvg = _regions.isNotEmpty
        ? _regions.map((r) => r.similarityScore).reduce((a, b) => a + b) / _regions.length
        : checklistScore;

    final overallScore = (checklistScore * 0.4) + (regionalAvg * 0.6);

    return Container(
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Kriter Sayacı, Ortalama Adli Skor & Hızlı Karar Butonları
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Genel Güvenlik Skoru: %${overallScore.toInt()}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: overallScore >= 80 ? Colors.green : (overallScore >= 55 ? Colors.orange : Colors.red),
                    ),
                  ),
                  Text(
                    'Kriter: $verifiedCount/${_checklist.length} | 6 Bölge Ort: %${regionalAvg.toInt()}',
                    style: const TextStyle(color: Colors.white54, fontSize: 10),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildVerdictPill('Approved', 'Uygun', Colors.green),
                  const SizedBox(width: 4),
                  _buildVerdictPill('Suspicious', 'Şüpheli', Colors.orange),
                  const SizedBox(width: 4),
                  _buildVerdictPill('Rejected', 'Sahte', Colors.red),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Yatay Kriter Çipleri
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _checklist.length,
              itemBuilder: (ctx, i) {
                final item = _checklist[i];
                final isChecked = item['checked'] as bool;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    visualDensity: VisualDensity.compact,
                    avatar: Icon(isChecked ? Icons.check_circle : Icons.circle_outlined, size: 14, color: isChecked ? Colors.green : Colors.grey),
                    label: Text(item['title'] as String, style: const TextStyle(fontSize: 11)),
                    selected: isChecked,
                    onSelected: (val) => setState(() => item['checked'] = val),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Rapor Oluştur Butonu
          SizedBox(
            width: double.infinity,
            height: 42,
            child: ElevatedButton.icon(
              onPressed: () {
                final findingsList = <String>[];
                for (final item in _checklist.where((c) => c['checked'] == true)) {
                  findingsList.add('✓ ${item["title"]} - Altın standart numune ile tam uyumlu.');
                }
                for (final reg in _regions) {
                  findingsList.add('${reg.name}: %${reg.similarityScore.toInt()} - ${reg.statusLabel} (${reg.findings.firstOrNull ?? ""})');
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReportScreen(
                      initialSpectralScore: overallScore,
                      initialDecision: _selectedVerdict,
                      initialFindings: findingsList,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.picture_as_pdf, size: 18),
              label: const Text('RESMİ KARŞILAŞTIRMA RAPORU & TUTANAK OLUŞTUR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerdictPill(String key, String label, Color color) {
    final isSelected = _selectedVerdict == key;
    return InkWell(
      onTap: () => setState(() => _selectedVerdict = key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : color,
          ),
        ),
      ),
    );
  }

  String _getShortTitle(String name) {
    if (name.contains('.')) {
      final parts = name.split('.');
      return parts.length > 1 ? parts[1].trim() : name;
    }
    return name;
  }
}
