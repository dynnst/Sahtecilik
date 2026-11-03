import 'dart:io';
import 'package:flutter/material.dart';
import '../models/reference_models.dart';
import 'report_screen.dart';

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
  String _activeLayer = 'VIS';
  bool _isSplitVertical = true;

  final TransformationController _subController = TransformationController();
  final TransformationController _refController = TransformationController();

  final List<Map<String, dynamic>> _checklist = [
    {'title': 'Giyoş Deseni Çizgi Bütünlüğü', 'desc': 'Kopukluk, lekelenme veya pikselleşme var mı?', 'checked': false},
    {'title': 'UV 365nm Kağıt Matlığı', 'desc': 'Kağıt substratı fotokopi kağıdı gibi parlamamalı, mat kalmalı.', 'checked': false},
    {'title': 'Mikro Yazı Okunaklığı', 'desc': 'Harfler leke şeklinde değil, tek tek net okunmalı.', 'checked': false},
    {'title': 'Filigran Ton Kademesi', 'desc': 'Arkadan ışıkta çok kademeli gölgeli ton geçişi görülmeli.', 'checked': false},
    {'title': 'OVI / Hologram Renk Değişimi', 'desc': 'Işığın geliş açısına göre dinamik renk ve motif dönüşümü.', 'checked': false},
  ];

  @override
  void dispose() {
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

  String? _getReferenceLayerUrl() {
    final detail = widget.referenceDetail;
    final doc = widget.referenceDoc;
    if (_activeLayer == 'VIS') return detail?.visUrl ?? doc?.visUrl;
    if (_activeLayer == 'UV') return detail?.uvUrl ?? doc?.uvUrl;
    if (_activeLayer == 'IR') return detail?.irUrl ?? doc?.irUrl;
    if (_activeLayer == 'FILIGRAN') return detail?.watermarkUrl ?? doc?.watermarkUrl;
    if (_activeLayer == 'MIKRO') return detail?.microUrl ?? doc?.microUrl;
    return null;
  }

  File? _getSubmittedLayerFile() {
    final defaultFile = widget.submittedVisFile ?? widget.submittedFile;
    if (_activeLayer == 'VIS') return defaultFile;
    if (_activeLayer == 'UV') return widget.submittedUvFile ?? defaultFile;
    if (_activeLayer == 'IR') return widget.submittedIrFile ?? defaultFile;
    if (_activeLayer == 'FILIGRAN') return widget.submittedWatermarkFile ?? defaultFile;
    if (_activeLayer == 'MIKRO') return widget.submittedMicroFile ?? defaultFile;
    return defaultFile;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final refUrl = _getReferenceLayerUrl();
    final subFile = _getSubmittedLayerFile();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adli Karşılaştırma Masası', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          IconButton(
            icon: Icon(_isSplitVertical ? Icons.view_agenda : Icons.view_column),
            tooltip: _isSplitVertical ? 'Yatay Bölünme' : 'Dikey Bölünme',
            onPressed: () => setState(() => _isSplitVertical = !_isSplitVertical),
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out_map),
            tooltip: 'Yakınlaştırmayı Sıfırla',
            onPressed: _resetZoom,
          ),
        ],
      ),
      body: Column(
        children: [
          // Katman Seçici
          Container(
            color: theme.colorScheme.surface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildLayerChip('VIS', 'Görünür (VIS)', Icons.visibility),
                  const SizedBox(width: 6),
                  _buildLayerChip('UV', 'UV Floresans (365nm)', Icons.flare),
                  const SizedBox(width: 6),
                  _buildLayerChip('IR', 'IR Kızılötesi (850nm)', Icons.camera_alt),
                  const SizedBox(width: 6),
                  _buildLayerChip('FILIGRAN', 'Filigran (Arkadan Işık)', Icons.opacity),
                  const SizedBox(width: 6),
                  _buildLayerChip('MIKRO', 'Mikro Baskı (4x-10x)', Icons.zoom_in),
                ],
              ),
            ),
          ),

          // Karşılaştırma Panelleri
          Expanded(
            child: _isSplitVertical
                ? Column(
                    children: [
                      Expanded(child: _buildSubmittedPanel(subFile)),
                      const Divider(height: 2, thickness: 2, color: Colors.blueAccent),
                      Expanded(child: _buildReferencePanel(refUrl)),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: _buildSubmittedPanel(subFile)),
                      const VerticalDivider(width: 2, thickness: 2, color: Colors.blueAccent),
                      Expanded(child: _buildReferencePanel(refUrl)),
                    ],
                  ),
          ),

          // Alt Adli Kontrol Listesi & Rapor Butonu
          Container(
            color: theme.colorScheme.surface,
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Adli Karşılaştırma Kontrol Kriterleri', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    Text(
                      '${_checklist.where((c) => c['checked'] == true).length}/${_checklist.length} Doğrulandı',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: theme.colorScheme.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _checklist.length,
                    itemBuilder: (ctx, i) {
                      final item = _checklist[i];
                      final isChecked = item['checked'] as bool;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(isChecked ? Icons.check_circle : Icons.circle_outlined, size: 16),
                          label: Text(item['title'] as String),
                          selected: isChecked,
                          onSelected: (val) {
                            setState(() => item['checked'] = val);
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final verifiedCount = _checklist.where((c) => c['checked'] == true).length;
                      final score = (verifiedCount / _checklist.length) * 100.0;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReportScreen(
                            initialSpectralScore: score,
                            initialDecision: score >= 80 ? 'Approved' : (score >= 50 ? 'Suspicious' : 'Rejected'),
                            initialFindings: _checklist
                                .where((c) => c['checked'] == true)
                                .map((c) => '✓ ${c["title"]} - referans numune ile uyumlu bulundu.')
                                .toList(),
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('KARŞILAŞTIRMA İLE RESMİ RAPOR OLUŞTUR'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLayerChip(String key, String label, IconData icon) {
    final isSelected = _activeLayer == key;
    return ChoiceChip(
      avatar: Icon(icon, size: 14),
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if (val) setState(() => _activeLayer = key);
      },
    );
  }

  Widget _buildSubmittedPanel(File? file) {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          InteractiveViewer(
            transformationController: _subController,
            minScale: 0.8,
            maxScale: 6.0,
            child: Center(
              child: file != null && file.existsSync()
                  ? Image.file(file, fit: BoxFit.contain)
                  : (widget.submittedUrl != null && widget.submittedUrl!.isNotEmpty
                      ? Image.network(widget.submittedUrl!, fit: BoxFit.contain)
                      : _buildNoImage('İncelenen Şüpheli Belge Görseli Yok')),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.red.withAlpha(200), borderRadius: BorderRadius.circular(6)),
              child: Text(
                'İNCELENEN BELGE: $_activeLayer',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReferencePanel(String? refUrl) {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          InteractiveViewer(
            transformationController: _refController,
            minScale: 0.8,
            maxScale: 6.0,
            child: Center(
              child: refUrl != null && refUrl.isNotEmpty
                  ? Image.network(
                      refUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (ctx, err, stack) => _buildNoImage('Referans Görseline Ulaşılamadı'),
                    )
                  : _buildNoImage('Bu Katman İçin Referans Görsel Yok'),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.green.withAlpha(200), borderRadius: BorderRadius.circular(6)),
              child: Text(
                'REFERANS NUMUNE (${widget.referenceDoc?.country ?? "ALTIN STANDART"} - $_activeLayer)',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoImage(String text) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.image_not_supported, size: 40, color: Colors.white38),
        const SizedBox(height: 8),
        Text(text, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ],
    );
  }
}
