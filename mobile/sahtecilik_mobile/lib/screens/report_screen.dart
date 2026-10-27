import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/pdf_report_service.dart';
import '../models/mrz_models.dart';

class ReportScreen extends StatefulWidget {
  final MrzValidationResult? initialMrzResult;
  final double? initialSpectralScore;
  final List<String>? initialFindings;
  final String? initialDecision;

  const ReportScreen({
    this.initialMrzResult,
    this.initialSpectralScore,
    this.initialFindings,
    this.initialDecision,
    super.key,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _operatorNameController = TextEditingController();
  final _operatorSicilController = TextEditingController();
  final _documentTitleController = TextEditingController(text: 'Pasaport İnceleme Dosyası');
  final _notesController = TextEditingController();

  late String _decision;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _decision = widget.initialDecision ?? 'Approved';
    if (widget.initialFindings != null && widget.initialFindings!.isNotEmpty) {
      _notesController.text = widget.initialFindings!.take(2).join('; ');
    }
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    String name = 'Adli İnceleme Uzmanı';
    String sicil = '123456';
    try {
      final prefs = await SharedPreferences.getInstance();
      name = prefs.getString('operator_name') ?? name;
      sicil = prefs.getString('operator_sicil') ?? sicil;
    } catch (_) {}
    if (mounted) {
      setState(() {
        _operatorNameController.text = name;
        _operatorSicilController.text = sicil;
      });
    }
  }

  Future<void> _saveProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('operator_name', _operatorNameController.text.trim());
      await prefs.setString('operator_sicil', _operatorSicilController.text.trim());
    } catch (_) {}
  }

  @override
  void dispose() {
    _operatorNameController.dispose();
    _operatorSicilController.dispose();
    _documentTitleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _generatePdf() async {
    setState(() => _isGenerating = true);
    await _saveProfile();

    try {
      await PdfReportService.printOrShareReport(
        operatorName: _operatorNameController.text.trim(),
        operatorSicil: _operatorSicilController.text.trim(),
        decision: _decision,
        notes: _notesController.text.trim(),
        mrzResult: widget.initialMrzResult,
        spectralScore: widget.initialSpectralScore ?? 88.5,
        documentTitle: _documentTitleController.text.trim(),
        extraFindings: widget.initialFindings,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rapor oluşturulurken hata: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resmi Adli Rapor & Tutanak', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Bilgi Kartı
          Card(
            elevation: 0,
            color: theme.colorScheme.primaryContainer.withAlpha(50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.picture_as_pdf, size: 36, color: Colors.red),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Resmi Adli Belge İnceleme Tutanağı', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('PDF olarak üretilir, doğrudan kablosuz yazıcıya veya paylaşım menüsüne aktarılabilir.', style: TextStyle(fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Belge Başlığı
          TextField(
            controller: _documentTitleController,
            decoration: InputDecoration(
              labelText: 'İncelenen Belge / Pasaport Tanımı',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixIcon: const Icon(Icons.description),
            ),
          ),

          const SizedBox(height: 12),

          // Operatör Bilgileri
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _operatorNameController,
                  decoration: InputDecoration(
                    labelText: 'Operatör Adı Soyadı',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.person),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _operatorSicilController,
                  decoration: InputDecoration(
                    labelText: 'Sicil No',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Karar Seçimi
          const Text('Nihai Adli Karar:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  avatar: const Icon(Icons.check_circle, color: Colors.green, size: 18),
                  label: const Text('UYGUN / ONAY'),
                  selected: _decision == 'Approved',
                  onSelected: (val) {
                    if (val) setState(() => _decision = 'Approved');
                  },
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ChoiceChip(
                  avatar: const Icon(Icons.warning, color: Colors.orange, size: 18),
                  label: const Text('ŞÜPHELİ'),
                  selected: _decision == 'Suspicious',
                  onSelected: (val) {
                    if (val) setState(() => _decision = 'Suspicious');
                  },
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ChoiceChip(
                  avatar: const Icon(Icons.cancel, color: Colors.red, size: 18),
                  label: const Text('MANUEL'),
                  selected: _decision == 'ManualReview',
                  onSelected: (val) {
                    if (val) setState(() => _decision = 'ManualReview');
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Notlar
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Operatör İnceleme Notu / Şüphe Gerekçeleri',
              hintText: 'MRZ kontrol haneleri geçerli; UV katmanında optik parazit görülmedi...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),

          const SizedBox(height: 24),

          // PDF Üret Butonu
          ElevatedButton.icon(
            onPressed: _isGenerating ? null : _generatePdf,
            icon: _isGenerating
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.print),
            label: Text(_isGenerating ? 'Tutanak Hazırlanıyor...' : 'RESMİ ADLİ TUTANAĞI OLUŞTUR VE YAZDIR / PAYLAŞ', style: const TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}
