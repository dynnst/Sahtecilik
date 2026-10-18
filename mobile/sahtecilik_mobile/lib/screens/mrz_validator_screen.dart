import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../models/mrz_models.dart';
import '../models/forensic_models.dart';
import '../services/mrz_calculator_service.dart';
import '../services/api_service.dart';
import '../widgets/forensic_result_sheet.dart';

class MrzValidatorScreen extends StatefulWidget {
  const MrzValidatorScreen({super.key});

  @override
  State<MrzValidatorScreen> createState() => _MrzValidatorScreenState();
}

class _MrzValidatorScreenState extends State<MrzValidatorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _mrzController = TextEditingController();
  final TextEditingController _tcknController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  MrzValidationResult? _mrzResult;
  MrzValidationResult? _tcknResult;
  bool _isLoading = false;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _mrzController.dispose();
    _tcknController.dispose();
    super.dispose();
  }

  void _validateMrz() {
    final text = _mrzController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _mrzResult = MrzCalculatorService.validateMrz(text);
    });
  }

  void _validateTckn() {
    final text = _tcknController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _tcknResult = MrzCalculatorService.validateTckn(text);
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source);
      if (picked == null) return;

      setState(() {
        _selectedImage = File(picked.path);
        _isLoading = true;
      });

      // Sunucuya gönderip MRZ ve analiz sonucunu almayı dene
      final res = await ApiService.uploadAndAnalyze(visImage: _selectedImage);

      setState(() => _isLoading = false);

      if (res['success'] == true) {
        if (res['mrz'] != null) {
          final mrzData = res['mrz'];
          if (mrzData['rawMrz'] != null && (mrzData['rawMrz'] as String).isNotEmpty) {
            _mrzController.text = mrzData['rawMrz'];
            _validateMrz();
          }
        }
        if (mounted) {
          if (res['localReport'] is ForensicAnalysisReport) {
            ForensicResultSheet.show(context, res['localReport'] as ForensicAnalysisReport, imageFile: _selectedImage);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Belge başarıyla tarandı ve analiz edildi.')),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res['message'] ?? 'Sunucu bağlantısı yok; manuel giriş yapabilirsiniz.')),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fotoğraf işlenirken hata: $e')),
        );
      }
    }
  }

  void _loadSamplePassport() {
    _mrzController.text =
        'P<TURKAHRAMAN<<MEHMET<<<<<<<<<<<<<<<<<<<<<<<\n'
        'U123456783TUR9001155M2901015<<<<<<<<<<<<<<02';
    _validateMrz();
  }

  void _loadSampleId() {
    _mrzController.text =
        'I<TUR123456784012345678901<<<<\n'
        '9205125M3001018TUR<<<<<<<<<<<4\n'
        'YILMAZ<<AHMET<<<<<<<<<<<<<<<<<';
    _validateMrz();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MRZ & Kimlik Doğrulama', style: TextStyle(fontWeight: FontWeight.bold)),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.qr_code_scanner), text: 'MRZ (ICAO 9303)'),
            Tab(icon: Icon(Icons.badge), text: 'T.C. Kimlik No'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMrzTab(theme),
          _buildTcknTab(theme),
        ],
      ),
    );
  }

  Widget _buildMrzTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Kamera & Galeri Hızlı Butonları
        Card(
          elevation: 0,
          color: theme.colorScheme.primaryContainer.withAlpha(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Fotoğraf Çek'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galeriden Seç'),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator()),
          ),

        const SizedBox(height: 12),

        // MRZ Giriş Alanı
        TextField(
          controller: _mrzController,
          maxLines: 4,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13, letterSpacing: 1.2),
          decoration: InputDecoration(
            labelText: 'MRZ Metnini Girin veya Yapıştırın (2 veya 3 satır)',
            hintText: 'P<TURDEMIR<<ALPEREN<<<<<<<<<<<<<<<<<<<<<<<\nU123456783TUR9001155M2901015<<<<<<<<<<<<<<02',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _mrzController.clear();
                setState(() => _mrzResult = null);
              },
            ),
          ),
          onChanged: (_) => _validateMrz(),
        ),

        const SizedBox(height: 8),

        // Örnek Yükle Butonları
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: _loadSamplePassport,
              icon: const Icon(Icons.flight_takeoff, size: 16),
              label: const Text('Örnek Pasaport (TD3)'),
            ),
            TextButton.icon(
              onPressed: _loadSampleId,
              icon: const Icon(Icons.credit_card, size: 16),
              label: const Text('Örnek Kimlik (TD1)'),
            ),
          ],
        ),

        const SizedBox(height: 12),

        ElevatedButton(
          onPressed: _validateMrz,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('HESAPLA VE DOĞRULA (7-3-1 ALGORİTMASI)', style: TextStyle(fontWeight: FontWeight.bold)),
        ),

        const SizedBox(height: 16),

        if (_mrzResult != null) _buildResultCard(_mrzResult!, theme),
      ],
    );
  }

  Widget _buildTcknTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _tcknController,
          keyboardType: TextInputType.number,
          maxLength: 11,
          style: const TextStyle(fontSize: 18, letterSpacing: 2, fontWeight: FontWeight.bold),
          decoration: InputDecoration(
            labelText: '11 Haneli T.C. Kimlik Numarası',
            hintText: '10000000146',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            prefixIcon: const Icon(Icons.numbers),
          ),
          onChanged: (_) => _validateTckn(),
        ),

        const SizedBox(height: 12),

        ElevatedButton(
          onPressed: _validateTckn,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('TCKN ALGORİTMASINI DOĞRULA', style: TextStyle(fontWeight: FontWeight.bold)),
        ),

        const SizedBox(height: 16),

        if (_tcknResult != null) _buildResultCard(_tcknResult!, theme),
      ],
    );
  }

  Widget _buildResultCard(MrzValidationResult res, ThemeData theme) {
    final isSuccess = res.badgeColor == 'green';
    final isWarning = res.badgeColor == 'yellow';
    final color = isSuccess ? Colors.green : (isWarning ? Colors.orange : Colors.red);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.withAlpha(120), width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Başlık ve Durum Rozeti
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    res.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                Chip(
                  label: Text(
                    res.statusLabel,
                    style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  backgroundColor: color.withAlpha(30),
                  side: BorderSide.none,
                ),
              ],
            ),

            const Divider(),

            // Belge Özeti
            if (res.documentNumber != null || res.country != null)
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    if (res.country != null)
                      Column(
                        children: [
                          const Text('Ülke', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(res.country!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    if (res.documentNumber != null)
                      Column(
                        children: [
                          const Text('Belge No', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(res.documentNumber!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    if (res.birthDate != null)
                      Column(
                        children: [
                          const Text('Doğum', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          Text(res.birthDate!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                  ],
                ),
              ),

            // Kontrol Haneleri Listesi
            if (res.checks.isNotEmpty) ...[
              const Text('Kontrol Hanesi Denetimleri:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 6),
              ...res.checks.map(
                (c) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: (c.isValid ? Colors.green : Colors.red).withAlpha(15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        c.isValid ? Icons.check_circle : Icons.cancel,
                        color: c.isValid ? Colors.green : Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            Text(
                              'Kaynak: "${c.sourceValue}" · Beklenen: ${c.expected} · Okunan: ${c.actual}',
                              style: const TextStyle(fontSize: 11, color: Colors.black87),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 8),

            // Bulgular
            if (res.findings.isNotEmpty) ...[
              const Text('Bulgular & Açıklama:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 4),
              ...res.findings.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text('• $f', style: const TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
