import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

enum ForensicFilter {
  normal,
  uvSimulation,
  irSimulation,
  invert,
  highContrast,
}

class CameraInspectionScreen extends StatefulWidget {
  const CameraInspectionScreen({super.key});

  @override
  State<CameraInspectionScreen> createState() => _CameraInspectionScreenState();
}

class _CameraInspectionScreenState extends State<CameraInspectionScreen> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;
  ForensicFilter _activeFilter = ForensicFilter.normal;
  final TransformationController _transformController = TransformationController();

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
        _transformController.value = Matrix4.identity();
      });
    }
  }

  void _resetZoom() {
    setState(() {
      _transformController.value = Matrix4.identity();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Adli Mikroskop & Spektral Filtreler', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (_imageFile != null)
            IconButton(
              icon: const Icon(Icons.zoom_out_map),
              tooltip: 'Yakınlaştırmayı Sıfırla',
              onPressed: _resetZoom,
            ),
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
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Kamerayı Aç'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    )
                  : InteractiveViewer(
                      transformationController: _transformController,
                      minScale: 0.8,
                      maxScale: 8.0,
                      child: Center(
                        child: _applyFilter(_imageFile!),
                      ),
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
                        label: const Text('Fotoğraf Çek'),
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
    final img = Image.file(file, fit: BoxFit.contain);

    switch (_activeFilter) {
      case ForensicFilter.normal:
        return img;

      case ForensicFilter.uvSimulation:
        // UV Simülasyonu: Mavi ve mor tonları artır, parlaklığı yükselt
        return ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            0.5, 0.0, 0.5, 0.0, -20.0, // R
            0.2, 0.7, 0.3, 0.0, -10.0, // G
            0.0, 0.2, 2.0, 0.0, 30.0,  // B (Boost Blue)
            0.0, 0.0, 0.0, 1.0, 0.0,   // A
          ]),
          child: img,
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
          child: img,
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
          child: img,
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
          child: img,
        );
    }
  }
}
