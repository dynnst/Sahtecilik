import 'dart:io';
import 'package:flutter/material.dart';
import '../models/forensic_models.dart';
import '../models/forensic_region_model.dart';
import '../screens/compare_screen.dart';
import '../screens/report_screen.dart';
import '../services/regional_analysis_service.dart';
import 'forensic_image_overlay.dart';

class ForensicResultSheet extends StatefulWidget {
  final ForensicAnalysisReport report;
  final File? imageFile;

  const ForensicResultSheet({
    super.key,
    required this.report,
    this.imageFile,
  });

  static void show(BuildContext context, ForensicAnalysisReport report, {File? imageFile}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ForensicResultSheet(report: report, imageFile: imageFile),
    );
  }

  @override
  State<ForensicResultSheet> createState() => _ForensicResultSheetState();
}

class _ForensicResultSheetState extends State<ForensicResultSheet> {
  List<ForensicRegion> _regions = [];
  ForensicRegion? _selectedRegion;
  bool _isLoadingRegions = false;
  bool _showOverlay = true;

  @override
  void initState() {
    super.initState();
    if (widget.imageFile != null) {
      _loadRegions();
    }
  }

  Future<void> _loadRegions() async {
    setState(() => _isLoadingRegions = true);
    try {
      final res = await RegionalAnalysisService.analyzeRegions(suspectFile: widget.imageFile);
      if (mounted) {
        setState(() {
          _regions = res;
          _isLoadingRegions = false;
          if (_regions.isNotEmpty) {
            _selectedRegion = _regions.first;
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingRegions = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isApproved = widget.report.badgeColor == 'green';
    final isSuspicious = widget.report.badgeColor == 'yellow';
    final mainColor = isApproved
        ? Colors.green
        : (isSuspicious ? Colors.orange : Colors.red);

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 20, spreadRadius: 4),
        ],
      ),
      child: Column(
        children: [
          // Sürükleme Çubuğu
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.withAlpha(100),
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // Başlık
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: mainColor.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isApproved
                        ? Icons.verified_user
                        : (isSuspicious ? Icons.warning_amber : Icons.gpp_bad),
                    color: mainColor,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.report.verdictTitle,
                        style: TextStyle(
                          color: mainColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Motor: ${widget.report.source == "OnDevice" ? "Cihaz İçi Çevrimdışı Triage" : "Merkezi Adli Sunucu"}',
                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // İçerik
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // 1. GÖRSEL ADLİ İNCELEME & BÖLGESEL OVERLAY ALANI (Kullanıcı Talebi)
                if (widget.imageFile != null && widget.imageFile!.existsSync()) ...[
                  _buildVisualDocumentCard(mainColor),
                  const SizedBox(height: 16),
                ],

                // 2. Büyük Skor Göstergesi
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: mainColor.withAlpha(15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: mainColor.withAlpha(60)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: mainColor.withAlpha(25),
                          border: Border.all(color: mainColor, width: 3),
                        ),
                        child: Center(
                          child: Text(
                            '%${widget.report.overallScore.toStringAsFixed(0)}',
                            style: TextStyle(
                              color: mainColor,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bileşik Güvenlik Skoru',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.report.verdictSummary,
                              style: const TextStyle(fontSize: 12, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 3. 5 Boyutlu Güvenlik Analiz Metrikleri
                const Text(
                  '5 Boyutlu Adli Spektral Metrikler',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),

                _buildMetricBar(
                  title: '🔍 Baskı Keskinliği & Mikro Yazı',
                  score: widget.report.sharpnessScore,
                  hint: 'Laser/Gravür kenar netliği ve çözünürlük',
                ),
                _buildMetricBar(
                  title: '⚖ Kontrast & Dinamik Aralık',
                  score: widget.report.contrastScore,
                  hint: 'Ton geçişleri ve metin-zemin ayrımı',
                ),
                _buildMetricBar(
                  title: '💡 UV Floresans & Kağıt Substratı',
                  score: widget.report.uvLuminescenceScore,
                  hint: 'Optik parlatıcı (OBA) ve kağıt floresansı',
                ),
                _buildMetricBar(
                  title: '🛡 Giyoş / Güvenlik Deseni Sürekliliği',
                  score: widget.report.patternIntegrityScore,
                  hint: 'Arka plan giyoş çizgilerinde bütünlük',
                ),
                _buildMetricBar(
                  title: '🖨 Mürekkep Püskürtme (Inkjet) Direnci',
                  score: widget.report.ditherNoiseScore,
                  hint: 'Ev tipi yazıcı dithering ve nokta dokusu koruması',
                ),

                const SizedBox(height: 20),

                // 4. Adli Teşhis Bulguları
                const Text(
                  'Adli İnceleme Bulguları & Gözlemler',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.withAlpha(20),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: widget.report.findings.map((f) {
                      final isPositive = f.startsWith('✓') || f.contains('uyumlu') || f.contains('bulunmadı') || f.contains('yüksek');
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              isPositive ? Icons.check_circle : Icons.error_outline,
                              color: isPositive ? Colors.green : Colors.orange,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                f,
                                style: const TextStyle(fontSize: 12, height: 1.3),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 20),

                // 5. İki Resmi Yan Yana Karşılaştırma Butonu (Mukayese Masası)
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CompareScreen(
                            submittedFile: widget.imageFile,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.compare, color: Colors.white),
                    label: const Text(
                      'ADLİ MUKAYESE MASASINDA AÇ (İKİ RESMİ YAN YANA İNCELE)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Resmi PDF Tutanak Düzenle Butonu
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReportScreen(
                          initialSpectralScore: widget.report.overallScore,
                          initialFindings: widget.report.findings,
                          initialDecision: widget.report.verdict,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text(
                    'BU ANALİZ İLE RESMİ PDF TUTANAK DÜZENLE',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Kapat'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Görsel Belge İnceleme Kartı: Fotoğraf üzerinde bölgesel kutucuklar ve skorlar
  Widget _buildVisualDocumentCard(Color mainColor) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF13171F),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kart Başlığı ve Toggle
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.crop_free, size: 16, color: Colors.amber),
                    SizedBox(width: 6),
                    Text(
                      'Görsel Belge Analizi (6 Kritik Bölge)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _showOverlay = !_showOverlay),
                  icon: Icon(_showOverlay ? Icons.visibility : Icons.visibility_off, size: 14, color: Colors.amber),
                  label: Text(_showOverlay ? 'Gizle' : 'Göster', style: const TextStyle(fontSize: 11, color: Colors.amber)),
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                ),
              ],
            ),
          ),

          // Görsel Görüntüleyici (Pinch to zoom + Bounding Boxes)
          Container(
            height: 240,
            width: double.infinity,
            color: Colors.black,
            child: _isLoadingRegions
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Colors.amber),
                        SizedBox(height: 8),
                        Text('6 Adli Bölge Taranıyor...', style: TextStyle(color: Colors.white70, fontSize: 12)),
                      ],
                    ),
                  )
                : ForensicImageOverlay(
                    imageFile: widget.imageFile,
                    regions: _regions,
                    selectedRegion: _selectedRegion,
                    showRegions: _showOverlay,
                    onRegionTapped: (reg) => setState(() => _selectedRegion = reg),
                  ),
          ),

          // Seçili Bölge Detayı Rozeti
          if (_selectedRegion != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _selectedRegion!.color.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _selectedRegion!.color.withAlpha(100)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedRegion!.name,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: _selectedRegion!.color),
                        ),
                        Text(
                          '%${_selectedRegion!.similarityScore.toInt()} ${_selectedRegion!.statusLabel}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: _selectedRegion!.color),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedRegion!.findings.firstOrNull ?? _selectedRegion!.description,
                      style: const TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetricBar({
    required String title,
    required double score,
    required String hint,
  }) {
    final color = score >= 80 ? Colors.green : (score >= 60 ? Colors.orange : Colors.red);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              Text(
                '%${score.toStringAsFixed(0)}',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (score / 100.0).clamp(0.0, 1.0),
              backgroundColor: Colors.grey.withAlpha(30),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 2),
          Text(hint, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}
