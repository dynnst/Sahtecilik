import 'dart:io';
import 'package:flutter/material.dart';
import '../models/forensic_models.dart';
import '../screens/report_screen.dart';

class ForensicResultSheet extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isApproved = report.badgeColor == 'green';
    final isSuspicious = report.badgeColor == 'yellow';
    final mainColor = isApproved
        ? Colors.green
        : (isSuspicious ? Colors.orange : Colors.red);

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 20, spreadRadius: 4),
        ],
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.withAlpha(100),
              borderRadius: BorderRadius.circular(10),
            ),
          ),

          // Header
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
                        report.verdictTitle,
                        style: TextStyle(
                          color: mainColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'Motor: ${report.source == "OnDevice" ? "Cihaz İçi Çevrimdışı Triage" : "Merkezi Adli Sunucu"}',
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
              padding: const EdgeInsets.all(20),
              children: [
                // Büyük Skor Göstergesi
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: mainColor.withAlpha(15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: mainColor.withAlpha(60)),
                  ),
                  child: Row(
                    children: [
                      // Dairesel veya Büyük Sayısal Skor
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
                            '%${report.overallScore.toStringAsFixed(0)}',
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
                              report.verdictSummary,
                              style: const TextStyle(fontSize: 12, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // 5 Boyutlu Güvenlik Analiz Metrikleri
                const Text(
                  '5 Boyutlu Adli Spektral Metrikler',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),

                _buildMetricBar(
                  title: '🔍 Baskı Keskinliği & Mikro Yazı',
                  score: report.sharpnessScore,
                  hint: 'Laser/Gravür kenar netliği ve çözünürlük',
                ),
                _buildMetricBar(
                  title: '⚖ Kontrast & Dinamik Aralık',
                  score: report.contrastScore,
                  hint: 'Ton geçişleri ve metin-zemin ayrımı',
                ),
                _buildMetricBar(
                  title: '💡 UV Floresans & Kağıt Substratı',
                  score: report.uvLuminescenceScore,
                  hint: 'Optik parlatıcı (OBA) ve kağıt floresansı',
                ),
                _buildMetricBar(
                  title: '🛡 Giyoş / Güvenlik Deseni Sürekliliği',
                  score: report.patternIntegrityScore,
                  hint: 'Arka plan giyoş çizgilerinde bütünlük',
                ),
                _buildMetricBar(
                  title: '🖨 Mürekkep Püskürtme (Inkjet) Direnci',
                  score: report.ditherNoiseScore,
                  hint: 'Ev tipi yazıcı dithering ve nokta dokusu koruması',
                ),

                const SizedBox(height: 20),

                // Adli Teşhis Bulguları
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
                    children: report.findings.map((f) {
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

                const SizedBox(height: 24),

                // Butonlar
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReportScreen(
                          initialSpectralScore: report.overallScore,
                          initialFindings: report.findings,
                          initialDecision: report.verdict,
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
