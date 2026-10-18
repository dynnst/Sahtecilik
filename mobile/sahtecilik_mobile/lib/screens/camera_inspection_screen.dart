import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/forensic_triage_service.dart';
import '../widgets/forensic_result_sheet.dart';

enum ForensicFilter {
  normal,
  uvSimulation,
  irSimulation,
  invert,
  highContrast,
}

class CameraInspectionScreen extends StatefulWidget {
  final File? initialImage;

  const CameraInspectionScreen({this.initialImage, super.key});

  @override
  State<CameraInspectionScreen> createState() => _CameraInspectionScreenState();
}

class _CameraInspectionScreenState extends State<CameraInspectionScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  ForensicFilter _activeFilter = ForensicFilter.normal;
  final TransformationController _transformController = TransformationController();
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialImage != null) {
      _imageFile = widget.initialImage;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
        _transformController.value = Matrix4.identity();
      });
      // Fotoğraf çekilir çekilmez otomatik analiz başlat
      _runForensicAnalysis();
    }
  }

  void _resetZoom() {
    setState(() {
      _transformController.value = Matrix4.identity();
    });
  }

  Future<void> _runForensicAnalysis() async {
    if (_imageFile == null) return;

    setState(() => _isAnalyzing = true);

    try {
      final report = await ForensicTriageService.analyzeImage(_imageFile!);
      if (mounted) {
        ForensicResultSheet.show(context, report, imageFile: _imageFile);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Adli analiz çalışırken hata: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adli Mikroskop & Spektral Filtreler', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (_imageFile != null) ...[
            IconButton(
              icon: _isAnalyzing
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blueAccent))
                  : const Icon(Icons.psychology, color: Colors.blueAccent),
              tooltip: 'Adli Analizi Başlat',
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
          // Görüntüleme Alanı
          Expanded(
            child: Container(
              color: Colors.black,
              width: double.infinity,
              child: _imageFile == null
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_enhance_outlined, size: 64, color: Colors.white.withAlpha(100)),
                          const SizedBox(height: 16),
                          const Text(
                            'İncelenecek belge görseli seçilmedi',
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Fotoğraf çekildiğinde adli teşhis otomatik çalışır.',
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
                            child: _applyFilter(_imageFile!),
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
                                    'Cihaz Üzerinde Adli Analiz Yapılıyor...\n(Keskinlik, Kontrast, UV Floresans, Giyoş Deseni)',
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

          // Alt Panel: Filtre Seçici & Kamera Butonları
          Container(
            color: theme.colorScheme.surface,
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Adli Teşhis Butonu (Görsel Varsa)
                if (_imageFile != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isAnalyzing ? null : _runForensicAnalysis,
                        icon: _isAnalyzing
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.psychology),
                        label: Text(
                          _isAnalyzing ? 'Adli Analiz Hesaplanıyor...' : '⚡ FOTOĞRAFI ADLİ ANALİZ ET (TEŞHİS RAPORU)',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ),

                // Filtre Butonları
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(ForensicFilter.normal, 'Orijinal (VIS)', Icons.visibility),
                      const SizedBox(width: 8),
                      _buildFilterChip(ForensicFilter.uvSimulation, 'UV Simülasyonu', Icons.fluorescent),
                      const SizedBox(width: 8),
                      _buildFilterChip(ForensicFilter.irSimulation, 'IR / Siyah-Beyaz', Icons.camera),
                      const SizedBox(width: 8),
                      _buildFilterChip(ForensicFilter.invert, 'Negatif / Ters', Icons.invert_colors),
                      const SizedBox(width: 8),
                      _buildFilterChip(ForensicFilter.highContrast, 'Yüksek Kontrast', Icons.contrast),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Alt Hızlı Çekim / Seçim Butonları
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Yeni Fotoğraf Çek'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickImage(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Galeriden Seç'),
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
        // UV Simülasyonu: Mavi ve mor tonları artır, parlaklığı yükselt
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            0.5, 0.0, 0.5, 0.0, -20.0, // R
            0.2, 0.7, 0.3, 0.0, -10.0, // G
            0.0, 0.2, 2.0, 0.0, 30.0,  // B (Boost Blue)
            0.0, 0.0, 0.0, 1.0, 0.0,   // A
          ]),
          child: imgWidget,
        );

      case ForensicFilter.irSimulation:
        // IR Simülasyonu: Gri tonlama ve yüksek kontrast
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            0.33, 0.33, 0.33, 0.0, 0.0,
            0.33, 0.33, 0.33, 0.0, 0.0,
            0.33, 0.33, 0.33, 0.0, 0.0,
            0.0, 0.0, 0.0, 1.0, 0.0,
          ]),
          child: imgWidget,
        );

      case ForensicFilter.invert:
        // Negatif: Renkleri ters çevir (baskı kırılmalarını ve giyoş hatalarını gösterir)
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
