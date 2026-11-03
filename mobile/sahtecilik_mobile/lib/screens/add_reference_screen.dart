import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/local_reference_service.dart';

class AddReferenceScreen extends StatefulWidget {
  const AddReferenceScreen({super.key});

  @override
  State<AddReferenceScreen> createState() => _AddReferenceScreenState();
}

class _AddReferenceScreenState extends State<AddReferenceScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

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

  final List<String> _quickCountries = [
    'Türkiye', 'Almanya', 'Fransa', 'İngiltere', 'ABD',
    'Azerbaycan', 'Gürcistan', 'Rusya', 'İran', 'Irak',
    'Suriye', 'Afganistan', 'Bulgaristan', 'Yunanistan',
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
  void dispose() {
    _countryController.dispose();
    _documentTypeController.dispose();
    _seriesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source, String layerKey) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 90);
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Görsel seçilirken hata oluştu: $e')),
      );
    }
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
        title: const Text('Yeni Referans Belge Ekle', style: TextStyle(fontWeight: FontWeight.bold)),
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
            // Bilgilendirme Kartı
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withAlpha(50),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.colorScheme.primary.withAlpha(80)),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified, color: theme.colorScheme.primary, size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Kaydedilen bu orijinal belge, sahada şüpheli belgelerle mikrometre düzeyinde karşılaştırma yapmak için Altın Standart olarak kullanılacaktır.',
                      style: TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Ülke Bilgisi
            const Text('1. Belge Ülkesi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _countryController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.flag),
                hintText: 'Ülke adı girin (örn. Türkiye, Almanya)',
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

            const SizedBox(height: 20),

            // Belge Türü
            const Text('2. Belge / Pasaport Türü', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _documentTypeController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.badge),
                hintText: 'Belge türü (örn. Umuma Mahsus Bordo Pasaport)',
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

            const SizedBox(height: 20),

            // Seri / Versiyon / Basım Yılı
            const Text('3. Seri / Versiyon / Basım Yılı', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _seriesController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.history_toggle_off),
                hintText: 'Örn: 2024 Çipli Polikarbon V2 (Opsiyonel)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 24),

            // 5 Spektral Katman Görselleri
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
            const SizedBox(height: 6),
            const Text(
              'Karşılaştırma masasında her dalga boyunu test edebilmek için fotoğrafları çekin veya galeriden seçin.',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 12),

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

            const SizedBox(height: 24),

            // Güvenlik Unsurları Kontrol Listesi
            const Text('5. Orijinal Güvenlik Unsurları Kriterleri', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            const Text(
              'Bu referans belgeye ait kontrol edilecek güvenlik unsurlarını işaretleyin:',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 10),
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

            const SizedBox(height: 24),

            // Açıklama & Adli Notlar
            const Text('6. Adli Karakteristik & İnceleme Notları', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Örn: Sayfa 2 polikarbon veri sayfası, UV altında sol üstte ay-yıldız yeşil parlar, pasaport numarası lazer deliklidir...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 30),

            // Kaydet Butonu
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _handleSave,
                icon: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Icon(Icons.save_alt, size: 22),
                label: Text(
                  _isSaving ? 'KAYDEDİLİYOR...' : 'REFERANS BELGEYİ CİHAZA KAYDET',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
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
                      icon: const Icon(Icons.camera_alt, size: 14),
                      label: const Text('Görsel Ekle', style: TextStyle(fontSize: 11)),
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
