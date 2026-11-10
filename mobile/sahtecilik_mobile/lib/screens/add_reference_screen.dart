import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../services/local_reference_service.dart';
import '../services/mobile_scraper_service.dart';

class AddReferenceScreen extends StatefulWidget {
  final String? initialUrl;

  const AddReferenceScreen({this.initialUrl, super.key});

  @override
  State<AddReferenceScreen> createState() => _AddReferenceScreenState();
}

class _AddReferenceScreenState extends State<AddReferenceScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _urlController = TextEditingController();
  final TextEditingController _countryController = TextEditingController(text: 'Türkiye');
  final TextEditingController _documentTypeController = TextEditingController(text: 'Umuma Mahsus Bordo Pasaport');
  final TextEditingController _seriesController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  File? _visImage;
  File? _uvImage;
  File? _irImage;
  File? _watermarkImage;
  File? _microImage;

  bool _isSaving = false;
  bool _isScraping = false;
  String? _scrapeStatusMessage;
  ScrapedReferenceResult? _scrapedResult;

  final List<String> _quickCountries = [
    'Türkiye', 'Almanya', 'Fransa', 'İngiltere', 'ABD',
    'Azerbaycan', 'Danimarka', 'Hollanda', 'Gürcistan', 'Rusya',
    'İran', 'Irak', 'Suriye', 'Afganistan', 'Bulgaristan', 'Yunanistan',
  ];

  final List<String> _quickDocTypes = [
    'Bordo Pasaport', 'Yeşil Hususi Pasaport', 'Diplomatik Pasaport',
    'Yeni Çipli Kimlik', 'Sürücü Belgesi', 'İkamet İzni', 'Vize',
  ];

  final Map<String, bool> _securityFeatures = {
    'Giyoş Çizgi Deseni (Guilloche)': true,
    'UV 365nm Parlamaz Mat Kağıt': true,
    'UV Floresan Güvenlik Lifleri': true,
    'Mikro Baskı / Mikro Yazı': true,
    'Filigran Gölge Kademesi': true,
    'OVI Değişken Renkli Mürekkep': false,
    'Hologram / Kinegram': false,
    'Lazer Gravür Biyometrik Fotoğraf': false,
    'Gökkuşağı (Rainbow) Baskı': false,
  };

  @override
  void initState() {
    super.initState();
    if (widget.initialUrl != null && widget.initialUrl!.isNotEmpty) {
      _urlController.text = widget.initialUrl!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runScraper(widget.initialUrl!);
      });
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _countryController.dispose();
    _documentTypeController.dispose();
    _seriesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  /// Web/PRADO/EdisonTD/Regula URL'sini Tarar
  Future<void> _runScraper(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen geçerli bir web adresi (URL) girin.')),
      );
      return;
    }

    setState(() {
      _isScraping = true;
      _scrapeStatusMessage = 'Web sayfası taranıyor ve adli katmanlar çözümleniyor...';
      _scrapedResult = null;
    });

    try {
      final res = await MobileReferenceScraperService.scrapeUrl(trimmed);

      if (mounted) {
        setState(() {
          _isScraping = false;
          _scrapedResult = res;
          _scrapeStatusMessage = null;

          if (res.detectedCountry != null && res.detectedCountry!.isNotEmpty) {
            _countryController.text = res.detectedCountry!;
          }
          if (res.detectedDocType != null && res.detectedDocType!.isNotEmpty) {
            _documentTypeController.text = res.detectedDocType!;
          }
          if (res.detectedDocCode != null && res.detectedDocCode!.isNotEmpty) {
            _seriesController.text = res.detectedDocCode!;
          }
          if (res.detectedDescription != null && res.detectedDescription!.isNotEmpty) {
            _descriptionController.text = res.detectedDescription!;
          }
        });

        if (res.images.isNotEmpty) {
          _autoAssignScrapedLayers();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: res.success ? Colors.green.shade700 : Colors.deepOrange,
            content: Text(res.message),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isScraping = false;
          _scrapeStatusMessage = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('URL taranırken hata: $e')),
        );
      }
    }
  }

  /// Çıkarılan görselleri akıllı önceliklendirme ile 5 spektral katmana dağıtır
  void _autoAssignScrapedLayers() {
    if (_scrapedResult == null || _scrapedResult!.images.isEmpty) return;

    int assignedCount = 0;
    setState(() {
      // 1. VIS İçin En Uygun Biyometrik / Kişiselleştirme Sayfasını Seç
      final validImages = _scrapedResult!.images
          .where((img) => img.localFile != null && img.localFile!.existsSync())
          .toList();

      if (validImages.isEmpty) return;

      if (_visImage == null) {
        // Öncelik: Personalisation / Identity / Biodata > Diğer VIS
        ScrapedImageItem? bestVis;
        for (final item in validImages) {
          final t = item.title.toLowerCase();
          if (t.contains('personalisation') ||
              t.contains('identity') ||
              t.contains('biodata') ||
              t.contains('biyometri') ||
              t.contains('bearer')) {
            bestVis = item;
            break;
          }
        }
        bestVis ??= validImages.firstWhere(
          (img) => img.suggestedLayer == 'VIS',
          orElse: () => validImages.first,
        );

        _visImage = bestVis.localFile;
        assignedCount++;
      }

      // 2. UV, IR, FILIGRAN, MIKRO katmanlarını tara ve ata
      for (final item in validImages) {
        if (item.localFile == _visImage) continue;

        if (item.suggestedLayer == 'UV' && _uvImage == null) {
          _uvImage = item.localFile;
          assignedCount++;
        } else if (item.suggestedLayer == 'IR' && _irImage == null) {
          _irImage = item.localFile;
          assignedCount++;
        } else if (item.suggestedLayer == 'FILIGRAN' && _watermarkImage == null) {
          _watermarkImage = item.localFile;
          assignedCount++;
        } else if (item.suggestedLayer == 'MIKRO' && _microImage == null) {
          _microImage = item.localFile;
          assignedCount++;
        }
      }

      // 3. Hala boşta kalan katman varsa ve atanmamış görsel varsa, yedek eşleştirme yap
      for (final item in validImages) {
        if (item.localFile == _visImage ||
            item.localFile == _uvImage ||
            item.localFile == _irImage ||
            item.localFile == _watermarkImage ||
            item.localFile == _microImage) {
          continue;
        }

        final t = item.title.toLowerCase();
        if (_uvImage == null && (t.contains('uv') || t.contains('floresan'))) {
          _uvImage = item.localFile;
          assignedCount++;
        } else if (_watermarkImage == null && (t.contains('watermark') || t.contains('filigran'))) {
          _watermarkImage = item.localFile;
          assignedCount++;
        } else if (_microImage == null && (t.contains('micro') || t.contains('mikro') || t.contains('substrate') || t.contains('polymer'))) {
          _microImage = item.localFile;
          assignedCount++;
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.teal.shade700,
        content: Text('$assignedCount adet görsel adli katmanlara (VIS, UV, IR...) otomatik atandı.'),
      ),
    );
  }

  /// Tek bir görseli belirli bir katmana atar
  void _assignSingleImageToLayer(ScrapedImageItem item, String layerKey) {
    if (item.localFile == null || !item.localFile!.existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu görsel henüz indirilemedi veya geçersiz.')),
      );
      return;
    }

    setState(() {
      if (layerKey == 'VIS') _visImage = item.localFile;
      if (layerKey == 'UV') _uvImage = item.localFile;
      if (layerKey == 'IR') _irImage = item.localFile;
      if (layerKey == 'FILIGRAN') _watermarkImage = item.localFile;
      if (layerKey == 'MIKRO') _microImage = item.localFile;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 900),
        content: Text('${item.title} -> $layerKey katmanına atandı.'),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source, String layerKey) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 92);
      if (picked == null) return;

      setState(() {
        final f = File(picked.path);
        if (layerKey == 'VIS') _visImage = f;
        if (layerKey == 'UV') _uvImage = f;
        if (layerKey == 'IR') _irImage = f;
        if (layerKey == 'FILIGRAN') _watermarkImage = f;
        if (layerKey == 'MIKRO') _microImage = f;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Görsel seçilirken hata: $e')),
        );
      }
    }
  }

  /// Doğrudan bir URL'den tek görsel indirme diyaloğu
  void _showDirectUrlPrompt(String layerKey, String layerTitle) {
    final directUrlCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$layerTitle İçin Görsel URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Doğrudan görsel bağlantısı (.jpg, .png) veya EdisonTD/PRADO sayfa adresi yapıştırın:',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: directUrlCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'https://...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () async {
              final targetUrl = directUrlCtrl.text.trim();
              Navigator.pop(ctx);
              if (targetUrl.isNotEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Görsel indiriliyor...')),
                );
                final res = await MobileReferenceScraperService.scrapeUrl(targetUrl);
                if (res.images.isNotEmpty && res.images.first.localFile != null) {
                  _assignSingleImageToLayer(res.images.first, layerKey);
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Görsel indirilemedi: ${res.message}')),
                    );
                  }
                }
              }
            },
            child: const Text('İndir ve Ata'),
          ),
        ],
      ),
    );
  }

  void _showImageSourceSheet(String layerKey, String title) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$title Görseli Ekle', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.blueAccent, child: Icon(Icons.camera_alt, color: Colors.white)),
                title: const Text('Kamera İle Çek'),
                subtitle: const Text('Doğrudan telefonun kamerasını açın'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera, layerKey);
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.teal, child: Icon(Icons.photo_library, color: Colors.white)),
                title: const Text('Galeriden / Dosyadan Seç'),
                subtitle: const Text('Telefon hafızasındaki fotoğrafı yükleyin'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery, layerKey);
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Colors.purple, child: Icon(Icons.link, color: Colors.white)),
                title: const Text('Web / Veritabanı URL\'sinden İndir'),
                subtitle: const Text('EdisonTD, PRADO veya web görsel adresi yapıştırın'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showDirectUrlPrompt(layerKey, title);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_visImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.deepOrange,
          content: Text('Lütfen en azından temel "Görünür Işık (VIS)" görselini ekleyin.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final selectedFeatures = _securityFeatures.entries
        .where((e) => e.value == true)
        .map((e) => e.key)
        .toList();

    try {
      final saved = await LocalReferenceService.saveReference(
        country: _countryController.text,
        documentType: _documentTypeController.text,
        seriesYear: _seriesController.text.trim().isNotEmpty ? _seriesController.text.trim() : null,
        description: _descriptionController.text.trim().isNotEmpty ? _descriptionController.text.trim() : null,
        securityFeatures: selectedFeatures,
        visImage: _visImage,
        uvImage: _uvImage,
        irImage: _irImage,
        watermarkImage: _watermarkImage,
        microImage: _microImage,
      );

      setState(() => _isSaving = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green.shade700,
            content: Text('${saved.country} - ${saved.documentType} referans numunesi cihaz belleğine kaydedildi.'),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Referans kaydedilirken hata: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Referans Belge Ekle', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _handleSave,
            icon: _isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.check, color: Colors.white),
            label: const Text('KAYDET', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. ULUSLARARASI VERİTABANI & WEB URL ÇEKİCİ (EDISON TD / PRADO / REGULA)
            _buildWebScraperHeaderCard(theme),

            const SizedBox(height: 18),

            // 2. ÜLKE SEÇİMİ
            const Text('1. Belge Ülkesi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _countryController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.flag),
                hintText: 'Ülke adı girin (örn. Türkiye, Danimarka, Hollanda)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Lütfen ülke giriniz' : null,
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _quickCountries.map((c) {
                  final isSelected = _countryController.text.trim().toLowerCase() == c.toLowerCase();
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(c),
                      backgroundColor: isSelected ? theme.colorScheme.primaryContainer : null,
                      onPressed: () => setState(() => _countryController.text = c),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 18),

            // 3. BELGE TÜRÜ
            const Text('2. Belge / Pasaport Türü', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _documentTypeController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.badge),
                hintText: 'Belge türü (örn. Umuma Mahsus Pasaport)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'Lütfen belge türü giriniz' : null,
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _quickDocTypes.map((dt) {
                  final isSelected = _documentTypeController.text.contains(dt);
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(
                      label: Text(dt),
                      backgroundColor: isSelected ? theme.colorScheme.secondaryContainer : null,
                      onPressed: () => setState(() => _documentTypeController.text = dt),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 18),

            // 4. SERİ / VERSİYON / BELGE KODU
            const Text('3. Seri / Versiyon / Belge Kodu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _seriesController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.history_toggle_off),
                hintText: 'Örn: DNK-AO-01001 veya 2024 V2',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 22),

            // 5. 5 SPEKTRAL ADLİ KATMAN FOTOĞRAFLARI
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('4. 5 Spektral Adli Katman Fotoğrafları', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(
                  '${[_visImage, _uvImage, _irImage, _watermarkImage, _microImage].where((f) => f != null).length}/5 Eklendi',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Kamera ile çekebilir, galeriden seçebilir veya yukarıdaki web aracından aktarabilirsiniz.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 10),

            // Görünür Işık (VIS) [Zorunlu]
            _buildLayerImageCard(
              title: 'Görünür Işık (VIS)',
              subtitle: 'Temel beyaz ışık fotoğrafı (Zorunlu)',
              layerKey: 'VIS',
              color: Colors.blue,
              file: _visImage,
              isRequired: true,
            ),

            // UV Floresans (365nm)
            _buildLayerImageCard(
              title: 'UV Floresans (365nm)',
              subtitle: 'Morötesi el feneri / cihaz altındaki parlamayan zemin ve lifler',
              layerKey: 'UV',
              color: Colors.purple,
              file: _uvImage,
            ),

            // IR Kızılötesi (850nm)
            _buildLayerImageCard(
              title: 'IR Kızılötesi (850nm)',
              subtitle: 'Kızılötesinde kaybolan ve kalan mürekkepler',
              layerKey: 'IR',
              color: Colors.teal,
              file: _irImage,
            ),

            // Filigran
            _buildLayerImageCard(
              title: 'Filigran (Arkadan Işık)',
              subtitle: 'Işığa tutularak çekilen çok tonlu gölge filigranı',
              layerKey: 'FILIGRAN',
              color: Colors.orange,
              file: _watermarkImage,
            ),

            // Mikro Baskı
            _buildLayerImageCard(
              title: 'Mikro Baskı / Büyüteç Detayı',
              subtitle: 'Büyüteç veya makro lens ile çekilmiş mikro yazı şeritleri',
              layerKey: 'MIKRO',
              color: Colors.brown,
              file: _microImage,
            ),

            const SizedBox(height: 22),

            // 6. GÜVENLİK UNSURLARI KONTROL LİSTESİ
            const Text('5. Orijinal Güvenlik Unsurları Kriterleri', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _securityFeatures.keys.map((feat) {
                final isChecked = _securityFeatures[feat] == true;
                return FilterChip(
                  avatar: Icon(isChecked ? Icons.check_circle : Icons.circle_outlined, size: 16),
                  label: Text(feat, style: const TextStyle(fontSize: 12)),
                  selected: isChecked,
                  onSelected: (val) => setState(() => _securityFeatures[feat] = val),
                );
              }).toList(),
            ),

            const SizedBox(height: 22),

            // 7. AÇIKLAMA & ADLİ NOTLAR
            const Text('6. Adli Karakteristik & İnceleme Notları', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Örn: Sayfa 2 polikarbon veri sayfası, UV altında sol üstte ay-yıldız yeşil parlar...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 26),

            // KAYDET BUTONU
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _handleSave,
                icon: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.save_alt, size: 22),
                label: Text(
                  _isSaving ? 'KAYDEDİLİYOR...' : 'REFERANS BELGEYİ CİHAZA KAYDET',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  /// ULUSLARARASI VERİTABANI ÇEKİCİ (EDISON TD / PRADO / REGULA / WEB)
  Widget _buildWebScraperHeaderCard(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF131924),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueAccent.withAlpha(120), width: 1.5),
        boxShadow: [
          BoxShadow(color: Colors.blue.withAlpha(20), blurRadius: 10, spreadRadius: 1),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.blueAccent.withAlpha(30), shape: BoxShape.circle),
                child: const Icon(Icons.language, color: Colors.blueAccent, size: 20),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Uluslararası Veritabanından İçe Aktar',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.amber.withAlpha(40), borderRadius: BorderRadius.circular(4)),
                child: const Text('PRADO / Edison / Regula', style: TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'EdisonTD, Avrupa PRADO veya Regula sayfa linki yapıştırarak tüm orijinal adli fotoğrafları ve meta verileri tek tıkla çekin:',
            style: TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.3),
          ),
          const SizedBox(height: 10),

          // URL Giriş Alanı & Getir Butonu
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _urlController,
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'https://www.edisontd.nl/document-type-browser/558...',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                    isDense: true,
                    filled: true,
                    fillColor: Colors.black38,
                    prefixIcon: const Icon(Icons.link, size: 16, color: Colors.blueAccent),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.content_paste, size: 16, color: Colors.amberAccent),
                      tooltip: 'Panodan Yapıştır',
                      onPressed: () async {
                        final data = await Clipboard.getData(Clipboard.kTextPlain);
                        if (data?.text != null && data!.text!.trim().isNotEmpty) {
                          _urlController.text = data.text!.trim();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(duration: Duration(milliseconds: 700), content: Text('Panodaki bağlantı yapıştırıldı.')),
                          );
                        }
                      },
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _isScraping ? null : () => _runScraper(_urlController.text),
                icon: _isScraping
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.cloud_download, size: 16),
                label: const Text('Getir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Hızlı Örnek / Kısayol Çipleri
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPresetChip('🇩🇰 Danimarka Pasaportu', 'https://www.edisontd.nl/document-details/9397'),
                const SizedBox(width: 6),
                _buildPresetChip('🇲🇹 Malta Pasaportu', 'https://www.edisontd.nl/document-details/9136'),
                const SizedBox(width: 6),
                _buildPresetChip('🇧🇷 Brezilya Pasaportu', 'https://www.edisontd.nl/document-details/9842'),
                const SizedBox(width: 6),
                _buildPresetChip('🇧🇬 Bulgaristan Pasaportu', 'https://www.edisontd.nl/document-details/10322'),
                const SizedBox(width: 6),
                _buildPresetChip('🇩🇰 PRADO Danimarka (Köprü)', 'https://www.consilium.europa.eu/prado/en/DNK-AO-06001/index.html'),
              ],
            ),
          ),

          // İlerleme Çubuğu
          if (_isScraping) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(color: Colors.blueAccent, backgroundColor: Colors.blueAccent.withAlpha(30)),
            const SizedBox(height: 6),
            Text(
              _scrapeStatusMessage ?? 'Taranıyor...',
              style: const TextStyle(color: Colors.amberAccent, fontSize: 11),
            ),
          ],

          // PRADO Akamai Bot Koruması Bilgilendirme Kutusu
          if (_scrapedResult != null && _scrapedResult!.isCloudflareProtected) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.shade900.withAlpha(35),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade700, width: 1),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.shield_outlined, color: Colors.amberAccent, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PRADO Otomatik Bot Koruması (Akamai 403)',
                          style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 11.5),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Avrupa Konseyi PRADO web sitesi otomatik bot erişimini kısıtladığı için görseller doğrudan çekilemedi. Belge kodu (${_scrapedResult!.detectedDocCode}) ve ülke (${_scrapedResult!.detectedCountry}) tanımlanarak 5 adli katman referans numunesi hazırlandı. Dilerseniz galeriden veya kameradan gerçek fotoğrafları yükleyebilirsiniz.',
                          style: const TextStyle(color: Colors.white70, fontSize: 10.5, height: 1.3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Başarılı Tarama Sonucu & Görsel Galerisi
          if (_scrapedResult != null && _scrapedResult!.images.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(color: Colors.white12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.photo_library, size: 16, color: Colors.greenAccent),
                    const SizedBox(width: 6),
                    Text(
                      'Çıkarılan Görseller (${_scrapedResult!.images.length})',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12.5),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _autoAssignScrapedLayers,
                  icon: const Icon(Icons.auto_awesome, size: 13, color: Colors.black),
                  label: const Text('✨ Katmanlara Otomatik Dağıt', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Görsel Kartları Yatay Listesi
            SizedBox(
              height: 170,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _scrapedResult!.images.length,
                itemBuilder: (ctx, i) {
                  final item = _scrapedResult!.images[i];
                  return _buildScrapedImageCard(item);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPresetChip(String label, String url) {
    return ActionChip(
      visualDensity: VisualDensity.compact,
      label: Text(label, style: const TextStyle(fontSize: 11, color: Colors.white)),
      backgroundColor: const Color(0xFF1E2638),
      side: const BorderSide(color: Colors.white24),
      onPressed: () {
        _urlController.text = url;
        _runScraper(url);
      },
    );
  }

  Widget _buildScrapedImageCard(ScrapedImageItem item) {
    final hasLocal = item.localFile != null && item.localFile!.existsSync();

    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2230),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Görsel Önizleme
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
            child: Container(
              height: 85,
              width: double.infinity,
              color: Colors.black,
              child: hasLocal
                  ? Image.file(item.localFile!, fit: BoxFit.cover)
                  : Image.network(
                      item.url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image, color: Colors.white24)),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                // Katman Atama Çipleri
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildAssignMiniChip(item, 'VIS', Colors.blue),
                      const SizedBox(width: 2),
                      _buildAssignMiniChip(item, 'UV', Colors.purple),
                      const SizedBox(width: 2),
                      _buildAssignMiniChip(item, 'IR', Colors.teal),
                      const SizedBox(width: 2),
                      _buildAssignMiniChip(item, 'FILIGRAN', Colors.orange),
                      const SizedBox(width: 2),
                      _buildAssignMiniChip(item, 'MIKRO', Colors.brown),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignMiniChip(ScrapedImageItem item, String layerKey, Color color) {
    return InkWell(
      onTap: () => _assignSingleImageToLayer(item, layerKey),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        decoration: BoxDecoration(
          color: color.withAlpha(40),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: color, width: 0.8),
        ),
        child: Text(
          layerKey == 'FILIGRAN' ? 'FIL' : (layerKey == 'MIKRO' ? 'MIK' : layerKey),
          style: TextStyle(color: color, fontSize: 8.5, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildLayerImageCard({
    required String title,
    required String subtitle,
    required String layerKey,
    required Color color,
    File? file,
    bool isRequired = false,
  }) {
    final hasFile = file != null && file.existsSync();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: hasFile ? color : Colors.grey.withAlpha(60),
          width: hasFile ? 1.5 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Görsel Önizleme
            GestureDetector(
              onTap: () => _showImageSourceSheet(layerKey, title),
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: color.withAlpha(80)),
                ),
                child: hasFile
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(9),
                        child: Image.file(file, fit: BoxFit.cover),
                      )
                    : Icon(Icons.add_a_photo, color: color, size: 28),
              ),
            ),
            const SizedBox(width: 14),

            // Başlık & Açıklama
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      if (isRequired)
                        const Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 2),
                  const SizedBox(height: 6),
                  if (hasFile)
                    Row(
                      children: [
                        const Icon(Icons.check_circle, size: 14, color: Colors.green),
                        const SizedBox(width: 4),
                        const Text('Görsel Yüklendi', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                        const Spacer(),
                        InkWell(
                          onTap: () => setState(() {
                            if (layerKey == 'VIS') _visImage = null;
                            if (layerKey == 'UV') _uvImage = null;
                            if (layerKey == 'IR') _irImage = null;
                            if (layerKey == 'FILIGRAN') _watermarkImage = null;
                            if (layerKey == 'MIKRO') _microImage = null;
                          }),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Text('Kaldır', style: TextStyle(fontSize: 11, color: Colors.redAccent)),
                          ),
                        ),
                      ],
                    )
                  else
                    OutlinedButton.icon(
                      onPressed: () => _showImageSourceSheet(layerKey, title),
                      icon: const Icon(Icons.add_photo_alternate, size: 14),
                      label: const Text('Görsel Ekle / URL', style: TextStyle(fontSize: 11)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
