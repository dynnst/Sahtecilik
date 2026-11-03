import 'dart:io';
import 'package:flutter/material.dart';
import '../models/forensic_region_model.dart';

class ForensicImageOverlay extends StatefulWidget {
  final File? imageFile;
  final String? imageUrl;
  final List<ForensicRegion> regions;
  final ForensicRegion? selectedRegion;
  final ValueChanged<ForensicRegion>? onRegionTapped;
  final bool showRegions;
  final TransformationController? transformationController;
  final Widget? placeholder;
  final bool isReference;

  const ForensicImageOverlay({
    this.imageFile,
    this.imageUrl,
    this.regions = const [],
    this.selectedRegion,
    this.onRegionTapped,
    this.showRegions = true,
    this.transformationController,
    this.placeholder,
    this.isReference = false,
    super.key,
  });

  @override
  State<ForensicImageOverlay> createState() => _ForensicImageOverlayState();
}

class _ForensicImageOverlayState extends State<ForensicImageOverlay> {
  Size? _naturalImageSize;

  @override
  void initState() {
    super.initState();
    _resolveImageDimensions();
  }

  @override
  void didUpdateWidget(covariant ForensicImageOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageFile?.path != oldWidget.imageFile?.path || widget.imageUrl != oldWidget.imageUrl) {
      _naturalImageSize = null;
      _resolveImageDimensions();
    }
  }

  void _resolveImageDimensions() {
    ImageProvider? provider;
    if (widget.imageFile != null && widget.imageFile!.existsSync()) {
      provider = FileImage(widget.imageFile!);
    } else if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) {
      provider = NetworkImage(widget.imageUrl!);
    }

    if (provider == null) return;

    final config = const ImageConfiguration();
    provider.resolve(config).addListener(
      ImageStreamListener(
        (ImageInfo info, bool _) {
          if (mounted) {
            setState(() {
              _naturalImageSize = Size(
                info.image.width.toDouble(),
                info.image.height.toDouble(),
              );
            });
          }
        },
        onError: (_, __) {},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasLocal = widget.imageFile != null && widget.imageFile!.existsSync();
    final hasUrl = widget.imageUrl != null && widget.imageUrl!.isNotEmpty;

    if (!hasLocal && !hasUrl) {
      return widget.placeholder ??
          const Center(
            child: Text(
              'Görsel Bulunamadı',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          );
    }

    final imageWidget = hasLocal
        ? Image.file(widget.imageFile!, fit: BoxFit.contain)
        : Image.network(
            widget.imageUrl!,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => widget.placeholder ?? const Center(child: Icon(Icons.broken_image, color: Colors.white38)),
          );

    return InteractiveViewer(
      transformationController: widget.transformationController,
      minScale: 0.8,
      maxScale: 6.0,
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final containerSize = Size(constraints.maxWidth, constraints.maxHeight);
            final naturalSize = _naturalImageSize ?? const Size(800, 560); // Varsayılan pasaport ID-3 oranı 1.42

            final fitted = applyBoxFit(BoxFit.contain, naturalSize, containerSize);
            final destRect = Alignment.center.inscribe(
              fitted.destination,
              Rect.fromLTWH(0, 0, containerSize.width, containerSize.height),
            );

            return Stack(
              children: [
                // Arka plan: Belge Görseli
                Positioned.fromRect(
                  rect: destRect,
                  child: imageWidget,
                ),

                // Ön Plan: Adli Bounding Box'lar ve Bölgesel Skor Rozetleri
                if (widget.showRegions && widget.regions.isNotEmpty)
                  Positioned.fromRect(
                    rect: destRect,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: widget.regions.map((region) {
                        return _buildRegionBox(region, destRect.size);
                      }).toList(),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRegionBox(ForensicRegion region, Size displaySize) {
    final isSelected = widget.selectedRegion?.id == region.id;
    final left = region.leftPercent * displaySize.width;
    final top = region.topPercent * displaySize.height;
    final width = (region.widthPercent * displaySize.width).clamp(30.0, displaySize.width);
    final height = (region.heightPercent * displaySize.height).clamp(20.0, displaySize.height);

    final boxColor = region.color;

    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (widget.onRegionTapped != null) {
            widget.onRegionTapped!(region);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected ? boxColor.withAlpha(55) : boxColor.withAlpha(20),
            border: Border.all(
              color: isSelected ? Colors.yellowAccent : boxColor,
              width: isSelected ? 2.5 : 1.5,
            ),
            borderRadius: BorderRadius.circular(4),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.yellowAccent.withAlpha(160),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Köşe Vizör Çizgileri (Forensic Reticle View)
              _buildCornerMarker(Alignment.topLeft, isSelected ? Colors.yellowAccent : boxColor),
              _buildCornerMarker(Alignment.topRight, isSelected ? Colors.yellowAccent : boxColor),
              _buildCornerMarker(Alignment.bottomLeft, isSelected ? Colors.yellowAccent : boxColor),
              _buildCornerMarker(Alignment.bottomRight, isSelected ? Colors.yellowAccent : boxColor),

              // Üst-Sol Başlık Rozeti (Örn: "📷 Foto: %94")
              Positioned(
                left: 2,
                top: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(210),
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: isSelected ? Colors.yellowAccent : boxColor.withAlpha(180),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _getIconForType(region.type),
                        size: 9,
                        color: isSelected ? Colors.yellowAccent : boxColor,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${_getShortTitle(region.name)}: %${region.similarityScore.toInt()}',
                        style: TextStyle(
                          color: isSelected ? Colors.yellowAccent : Colors.white,
                          fontSize: 8.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCornerMarker(Alignment alignment, Color color) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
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

  IconData _getIconForType(String type) {
    switch (type) {
      case 'photo':
        return Icons.portrait;
      case 'passportNumber':
        return Icons.pin;
      case 'mrz':
        return Icons.subtitles;
      case 'coatOfArms':
        return Icons.shield;
      case 'hologram':
        return Icons.motion_photos_on;
      case 'signature':
        return Icons.draw;
      default:
        return Icons.crop_free;
    }
  }
}
