import 'dart:io';
import 'package:flutter/material.dart';
import '../models/reference_models.dart';
import '../services/api_service.dart';
import '../services/local_reference_service.dart';

enum SpectralLayer { vis, uv, ir, watermark, micro }

class ReferenceViewerScreen extends StatefulWidget {
  final int documentId;
  final String documentTitle;

  const ReferenceViewerScreen({
    required this.documentId,
    required this.documentTitle,
    super.key,
  });

  @override
  State<ReferenceViewerScreen> createState() => _ReferenceViewerScreenState();
}

class _ReferenceViewerScreenState extends State<ReferenceViewerScreen> {
  ReferenceDocumentDetail? _detail;
  bool _isLoading = true;
  String? _errorMessage;
  SpectralLayer _selectedLayer = SpectralLayer.vis;
  bool _showRegions = true;
  final TransformationController _transformController = TransformationController();

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  @override
  void dispose() {
    _transformController.dispose();
    super.dispose();
  }

  Future<void> _fetchDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // 1. Önce cihazdaki yerel özel referanslarda var mı kontrol et
    final localDetail = await LocalReferenceService.getDetail(widget.documentId);
    if (localDetail != null) {
      setState(() {
        _detail = localDetail;
        _isLoading = false;
        _errorMessage = null;
      });
      return;
    }

    final detail = await ApiService.fetchReferenceDetails(widget.documentId);
    if (detail != null) {
      setState(() {
        _detail = detail;
        _isLoading = false;
      });
    } else {
      // Mock / Offline Detay
      setState(() {
        _detail = ReferenceDocumentDetail(
          id: widget.documentId,
          documentType: widget.documentTitle,
          country: 'Altın Standart',
          description: 'ICAO Doc 9303 standardında referans numune. 5 spektral katman ve adli güvenlik unsurları kayıtlıdır.',
          visUrl: null,
          uvUrl: null,
          irUrl: null,
          watermarkUrl: null,
          microUrl: null,
          regions: const [
            ReferenceRegionItem(id: 1, regionType: 'Photo', customName: 'Biyometrik Fotoğraf', x: 50, y: 120, width: 220, height: 280),
            ReferenceRegionItem(id: 2, regionType: 'PassportNumber', customName: 'Pasaport Numarası (Delikli / Lazer)', x: 400, y: 80, width: 250, height: 60),
            ReferenceRegionItem(id: 3, regionType: 'MrzLine', customName: 'ICAO Doc 9303 MRZ Satırı', x: 40, y: 550, width: 700, height: 110),
            ReferenceRegionItem(id: 4, regionType: 'SewingThread', customName: 'Fluoresan Dikiş İpliği', x: 20, y: 20, width: 30, height: 650),
          ],
        );
        _isLoading = false;
        _errorMessage = 'Sunucuya bağlanılamadı. Çevrimdışı numune yapısı gösteriliyor.';
      });
    }
  }

  String? _getCurrentLayerUrl() {
    if (_detail == null) return null;
    switch (_selectedLayer) {
      case SpectralLayer.vis:
        return _detail!.visUrl;
      case SpectralLayer.uv:
        return _detail!.uvUrl;
      case SpectralLayer.ir:
        return _detail!.irUrl;
      case SpectralLayer.watermark:
        return _detail!.watermarkUrl;
      case SpectralLayer.micro:
        return _detail!.microUrl;
    }
  }

  String? _getCurrentLayerLocalPath() {
    if (_detail == null) return null;
    switch (_selectedLayer) {
      case SpectralLayer.vis:
        return _detail!.localVisPath;
      case SpectralLayer.uv:
        return _detail!.localUvPath;
      case SpectralLayer.ir:
        return _detail!.localIrPath;
      case SpectralLayer.watermark:
        return _detail!.localWatermarkPath;
      case SpectralLayer.micro:
        return _detail!.localMicroPath;
    }
  }

  String _getLayerName(SpectralLayer layer) {
    switch (layer) {
      case SpectralLayer.vis:
        return 'VIS (Görünür Işık)';
      case SpectralLayer.uv:
        return 'UV (365 nm Floresans)';
      case SpectralLayer.ir:
        return 'IR (850 nm Kızılötesi)';
      case SpectralLayer.watermark:
        return 'Filigran (Arkadan Işık)';
      case SpectralLayer.micro:
        return 'Mikro Baskı (Büyüteç)';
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
    final currentUrl = _getCurrentLayerUrl();
    final localPath = _getCurrentLayerLocalPath();
    final hasLocal = localPath != null && localPath.isNotEmpty && File(localPath).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.documentTitle,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showRegions ? Icons.layers : Icons.layers_clear,
              color: _showRegions ? Colors.blueAccent : Colors.grey,
            ),
            tooltip: _showRegions ? 'Bölgeleri Gizle' : 'Adli Bölgeleri Göster',
            onPressed: () => setState(() => _showRegions = !_showRegions),
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out_map),
            tooltip: 'Yakınlaştırmayı Sıfırla',
            onPressed: _resetZoom,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 5 Katmanlı Spektral Seçici
                Container(
                  color: theme.colorScheme.surface,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildLayerButton(SpectralLayer.vis, 'VIS', Icons.wb_sunny, Colors.blue),
                        const SizedBox(width: 8),
                        _buildLayerButton(SpectralLayer.uv, 'UV Floresans', Icons.flare, Colors.purple),
                        const SizedBox(width: 8),
                        _buildLayerButton(SpectralLayer.ir, 'IR Kızılötesi', Icons.camera_alt, Colors.teal),
                        const SizedBox(width: 8),
                        _buildLayerButton(SpectralLayer.watermark, 'Filigran', Icons.opacity, Colors.orange),
                        const SizedBox(width: 8),
                        _buildLayerButton(SpectralLayer.micro, 'Mikro Yazı', Icons.zoom_in, Colors.brown),
                      ],
                    ),
                  ),
                ),

                if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    color: Colors.orange.withAlpha(20),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(fontSize: 11, color: Colors.deepOrange),
                    ),
                  ),

                // Görsel Alanı & Büyüteç
                Expanded(
                  child: Container(
                    color: Colors.black,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        InteractiveViewer(
                          transformationController: _transformController,
                          minScale: 0.8,
                          maxScale: 6.0,
                          child: Center(
                            child: hasLocal
                                ? Image.file(File(localPath), fit: BoxFit.contain)
                                : (currentUrl != null && currentUrl.isNotEmpty
                                    ? Image.network(
                                        currentUrl,
                                        fit: BoxFit.contain,
                                        loadingBuilder: (ctx, child, progress) {
                                          if (progress == null) return child;
                                          return Center(
                                            child: CircularProgressIndicator(
                                              value: progress.expectedTotalBytes != null
                                                  ? progress.cumulativeBytesLoaded /
                                                      progress.expectedTotalBytes!
                                                  : null,
                                            ),
                                          );
                                        },
                                        errorBuilder: (ctx, err, stack) => _buildPlaceholder(),
                                      )
                                    : _buildPlaceholder()),
                          ),
                        ),

                        // Bilgi Şeridi
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(180),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.filter_vintage, color: Colors.amberAccent, size: 14),
                                const SizedBox(width: 6),
                                Text(
                                  'Aktif Katman: ${_getLayerName(_selectedLayer)}',
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Alt Panel: Tanım & Bölgeler Listesi
                Container(
                  color: theme.colorScheme.surface,
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Kayıtlı Adli İnceleme Bölgeleri',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Text(
                            '${_detail?.regions.length ?? 0} Bölge',
                            style: TextStyle(fontSize: 12, color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_detail != null && _detail!.regions.isNotEmpty)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _detail!.regions.map((r) {
                              return Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withAlpha(20),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.blue.withAlpha(60)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.crop, size: 12, color: Colors.blueAccent),
                                    const SizedBox(width: 4),
                                    Text(
                                      r.displayName,
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        )
                      else
                        const Text(
                          'Bu referans belgeye tanımlanmış özel adli bölge bulunmuyor.',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildLayerButton(SpectralLayer layer, String label, IconData icon, Color color) {
    final isSelected = _selectedLayer == layer;
    return ChoiceChip(
      avatar: Icon(icon, size: 14, color: isSelected ? Colors.white : color),
      label: Text(label),
      selected: isSelected,
      selectedColor: color,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: (val) {
        if (val) setState(() => _selectedLayer = layer);
      },
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 320,
      height: 440,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported_outlined, size: 54, color: Colors.white.withAlpha(120)),
          const SizedBox(height: 12),
          Text(
            _getLayerName(_selectedLayer),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Bu spektral katman henüz sunucuya yüklenmemiş veya sunucu bağlantısı kapalı.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
