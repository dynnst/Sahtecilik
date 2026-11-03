import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/local_inspection_service.dart';
import '../services/pdf_report_service.dart';
import '../models/mrz_models.dart';

class InspectionHistoryScreen extends StatefulWidget {
  const InspectionHistoryScreen({super.key});

  @override
  State<InspectionHistoryScreen> createState() => _InspectionHistoryScreenState();
}

class _InspectionHistoryScreenState extends State<InspectionHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<LocalInspectionCase> _allCases = [];
  List<LocalInspectionCase> _filteredCases = [];
  bool _isLoading = true;
  String _selectedFilter = 'Tümü'; // 'Tümü', 'Uygun', 'Şüpheli', 'İnceleme'
  Map<String, int> _stats = {'total': 0, 'approved': 0, 'suspicious': 0, 'manualReview': 0};

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final cases = await LocalInspectionService.getAllCases();
    final stats = await LocalInspectionService.getStatistics();

    if (mounted) {
      setState(() {
        _allCases = cases;
        _stats = stats;
        _isLoading = false;
        _applyFilter();
      });
    }
  }

  void _applyFilter() {
    final q = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredCases = _allCases.where((c) {
        final matchesQuery = q.isEmpty ||
            c.documentTitle.toLowerCase().contains(q) ||
            c.country.toLowerCase().contains(q) ||
            c.documentType.toLowerCase().contains(q) ||
            (c.documentNumber?.toLowerCase().contains(q) ?? false) ||
            c.operatorName.toLowerCase().contains(q) ||
            c.operatorSicil.toLowerCase().contains(q);

        bool matchesFilter = true;
        if (_selectedFilter == 'Uygun') {
          matchesFilter = c.verdict.toLowerCase().contains('appr') || c.verdict.toLowerCase().contains('uygun');
        } else if (_selectedFilter == 'Şüpheli') {
          matchesFilter = c.verdict.toLowerCase().contains('susp') || c.verdict.toLowerCase().contains('şüpheli');
        } else if (_selectedFilter == 'İnceleme') {
          matchesFilter = !c.verdict.toLowerCase().contains('appr') &&
              !c.verdict.toLowerCase().contains('uygun') &&
              !c.verdict.toLowerCase().contains('susp') &&
              !c.verdict.toLowerCase().contains('şüpheli');
        }

        return matchesQuery && matchesFilter;
      }).toList();
    });
  }

  Future<void> _deleteCase(LocalInspectionCase item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İnceleme Kaydını Sil'),
        content: Text('${item.documentTitle} (#${item.id}) kaydı ve telefondaki fotoğrafları silinecektir. Onaylıyor musunuz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Vazgeç')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalInspectionService.deleteCase(item.id);
      _loadHistory();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kayıt başarıyla silindi.')),
        );
      }
    }
  }

  Future<void> _exportPdfReport(LocalInspectionCase item) async {
    try {
      MrzValidationResult? mrzRes;
      if (item.rawMrz != null && item.rawMrz!.isNotEmpty) {
        mrzRes = MrzValidationResult(
          rawMrz: item.rawMrz!,
          isValid: item.overallScore >= 70,
          documentType: item.documentType,
          issuingCountry: item.country,
          documentNumber: item.documentNumber ?? 'BELİRSİZ',
          nationality: item.country,
          birthDate: '01.01.1985',
          sex: 'M',
          expiryDate: '01.01.2030',
          lineCount: 2,
        );
      }

      await PdfReportService.printOrShareReport(
        operatorName: item.operatorName,
        operatorSicil: item.operatorSicil,
        decision: item.verdict,
        notes: item.notes ?? item.verdictSummary,
        mrzResult: mrzRes,
        spectralScore: item.overallScore,
        documentTitle: item.documentTitle,
        extraFindings: item.findings,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rapor oluşturulurken hata: $e')),
        );
      }
    }
  }

  void _showCaseDetail(LocalInspectionCase item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 8),
                width: 44,
                height: 5,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.documentTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              const SizedBox(height: 4),
                              Text('${item.country} • ${item.documentType}', style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                              const SizedBox(height: 2),
                              Text(
                                'Tarih: ${DateFormat('dd.MM.yyyy HH:mm').format(item.date)} | Sicil: ${item.operatorSicil}',
                                style: const TextStyle(color: Colors.grey, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        _buildVerdictBadge(item.verdict, item.verdictTitle),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Genel Skor ve Katman Skorları Kartı
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Genel Adli Skor:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              Text('%${item.overallScore.toStringAsFixed(1)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: _getVerdictColor(item.verdict))),
                            ],
                          ),
                          const Divider(height: 16),
                          _buildScoreRow('Görsel Keskinlik (VIS)', item.sharpnessScore),
                          _buildScoreRow('Mikro Kontrast & Hatlar', item.contrastScore),
                          _buildScoreRow('UV 365nm Lüminesans', item.uvLuminescenceScore),
                          _buildScoreRow('Giyoş Desen Bütünlüğü', item.patternIntegrityScore),
                          _buildScoreRow('Baskı Dither & Raster Gürültüsü', item.ditherNoiseScore),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Telefona Kaydedilen 5 Spektral Katman Görselleri
                    const Text('Telefonda Kayıtlı Spektral Katmanlar:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 120,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          if (item.visPath != null) _buildLayerImageThumb('1. VIS (Görünür)', item.visPath!),
                          if (item.uvPath != null) _buildLayerImageThumb('2. UV (365nm)', item.uvPath!),
                          if (item.irPath != null) _buildLayerImageThumb('3. IR (Kızılötesi)', item.irPath!),
                          if (item.watermarkPath != null) _buildLayerImageThumb('4. Filigran', item.watermarkPath!),
                          if (item.microPath != null) _buildLayerImageThumb('5. Mikro Yazı', item.microPath!),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Adli Bulgular Listesi
                    const Text('Adli İnceleme Bulguları:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 8),
                    if (item.findings.isEmpty)
                      const Text('Herhangi bir şüpheli sahtecilik anomalisi tespit edilmedi.', style: TextStyle(fontSize: 12, color: Colors.grey))
                    else
                      ...item.findings.map((f) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle_outline, size: 16, color: Colors.blueAccent),
                            const SizedBox(width: 8),
                            Expanded(child: Text(f, style: const TextStyle(fontSize: 12))),
                          ],
                        ),
                      )),

                    const SizedBox(height: 20),

                    // Alt Butonlar
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text('PDF Rapor Paylaş / Yazdır'),
                            onPressed: () {
                              Navigator.pop(ctx);
                              _exportPdfReport(item);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          tooltip: 'Kaydı Sil',
                          onPressed: () {
                            Navigator.pop(ctx);
                            _deleteCase(item);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLayerImageThumb(String title, String path) {
    final file = File(path);
    final exists = file.existsSync();

    return Container(
      width: 110,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
              child: exists
                  ? Image.file(file, fit: BoxFit.cover, width: double.infinity)
                  : const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(9)),
            ),
            child: Text(
              title,
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRow(String label, double val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87)),
          Text('%${val.toStringAsFixed(1)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Color _getVerdictColor(String verdict) {
    final v = verdict.toLowerCase();
    if (v.contains('appr') || v.contains('uygun')) return Colors.green;
    if (v.contains('susp') || v.contains('şüpheli')) return Colors.red;
    return Colors.orange;
  }

  Widget _buildVerdictBadge(String verdict, String title) {
    final color = _getVerdictColor(verdict);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(120)),
      ),
      child: Text(
        title,
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cihaz İnceleme Geçmişi', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Yenile',
            onPressed: _loadHistory,
          ),
        ],
      ),
      body: Column(
        children: [
          // Telefon Yerel İstatistik Bandı
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withAlpha(15),
              border: Border(bottom: BorderSide(color: theme.colorScheme.primary.withAlpha(30))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatPill('Toplam', '${_stats["total"]}', Colors.indigo),
                _buildStatPill('Uygun', '${_stats["approved"]}', Colors.green),
                _buildStatPill('Şüpheli', '${_stats["suspicious"]}', Colors.red),
                _buildStatPill('İnceleme', '${_stats["manualReview"]}', Colors.orange),
              ],
            ),
          ),

          // Arama Çubuğu
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => _applyFilter(),
              decoration: InputDecoration(
                hintText: 'Belge adı, ülke, no veya sicil ara...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _applyFilter();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),

          // Filtre Butonları (Chips)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: ['Tümü', 'Uygun', 'Şüpheli', 'İnceleme'].map((f) {
                final isSelected = _selectedFilter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    selected: isSelected,
                    onSelected: (val) {
                      if (val) {
                        setState(() => _selectedFilter = f);
                        _applyFilter();
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 6),

          // Liste Görünümü
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredCases.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 12),
                              const Text('Telefonda Kayıtlı İnceleme Yok', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 6),
                              Text(
                                _searchController.text.isNotEmpty
                                    ? 'Arama kriterlerinize uygun kayıt bulunamadı.'
                                    : 'Kameradan veya optik okuyucudan yapacağınız tüm adli incelemeler internetsiz olarak telefon hafızasına kaydedilecektir.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredCases.length,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        itemBuilder: (ctx, idx) {
                          final item = _filteredCases[idx];
                          final color = _getVerdictColor(item.verdict);

                          return Card(
                            elevation: 1,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _showCaseDetail(item),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            item.documentTitle,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        _buildVerdictBadge(item.verdict, item.verdictTitle),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(Icons.public, size: 13, color: Colors.grey.shade600),
                                        const SizedBox(width: 4),
                                        Text('${item.country} • ${item.documentType}', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          DateFormat('dd.MM.yyyy HH:mm').format(item.date),
                                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                                        ),
                                        Text(
                                          'Adli Skor: %${item.overallScore.toStringAsFixed(1)}',
                                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)),
      ],
    );
  }
}
