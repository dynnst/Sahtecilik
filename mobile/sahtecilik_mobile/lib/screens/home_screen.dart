import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/forensic_triage_service.dart';
import '../widgets/forensic_result_sheet.dart';
import 'mrz_validator_screen.dart';
import 'camera_inspection_screen.dart';
import 'security_glossary_screen.dart';
import 'report_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const _HomeDashboardView(),
    const MrzValidatorScreen(),
    const CameraInspectionScreen(),
    const SecurityGlossaryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) => setState(() => _currentIndex = idx),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Ana Panel'),
          NavigationDestination(icon: Icon(Icons.qr_code_scanner), label: 'MRZ Kontrol'),
          NavigationDestination(icon: Icon(Icons.camera_enhance), label: 'Adli Kamera'),
          NavigationDestination(icon: Icon(Icons.shield), label: 'Güvenlik'),
        ],
      ),
    );
  }
}

class _HomeDashboardView extends StatefulWidget {
  const _HomeDashboardView();

  @override
  State<_HomeDashboardView> createState() => _HomeDashboardViewState();
}

class _HomeDashboardViewState extends State<_HomeDashboardView> {
  final ImagePicker _picker = ImagePicker();
  bool _isAnalyzing = false;

  Future<void> _startFastAnalysis(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source);
      if (picked == null) return;

      setState(() => _isAnalyzing = true);

      final file = File(picked.path);
      final report = await ForensicTriageService.analyzeImage(file);

      setState(() => _isAnalyzing = false);

      if (mounted) {
        ForensicResultSheet.show(context, report, imageFile: file);
      }
    } catch (e) {
      setState(() => _isAnalyzing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analiz sırasında hata oluştu: $e')),
        );
      }
    }
  }

  void _showFastAnalysisModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Hızlı Adli Teşhis & Belge Analizi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            const Text('İncelenecek pasaport veya kimliğin fotoğrafını çekin veya galeriden yükleyin.', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 20),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.blueAccent, child: Icon(Icons.camera_alt, color: Colors.white)),
              title: const Text('Kamera İle Fotoğraf Çek', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Doğrudan kamera ile yüksek çözünürlüklü belge fotoğrafı alın'),
              onTap: () {
                Navigator.pop(ctx);
                _startFastAnalysis(ImageSource.camera);
              },
            ),
            const Divider(),
            ListTile(
              leading: const CircleAvatar(backgroundColor: Colors.indigo, child: Icon(Icons.photo_library, color: Colors.white)),
              title: const Text('Galeriden Belge Görseli Seç', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Cihaz hafızasındaki mevcut bir belge fotoğrafını yükleyin'),
              onTap: () {
                Navigator.pop(ctx);
                _startFastAnalysis(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: Colors.blueAccent),
            SizedBox(width: 8),
            Text('Pasaport İnceleme', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Ayarlar',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Hoş Geldiniz & Triage Bannerı
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(40),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withAlpha(50),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.green.withAlpha(100)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.bolt, size: 14, color: Colors.greenAccent),
                              SizedBox(width: 4),
                              Text('Cihaz İçi Adli Motor Aktif', style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        const Icon(Icons.verified_user, color: Colors.blueAccent, size: 28),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Mobil Adli Triage Masası',
                      style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Havalimanı, sınır kapısı ve saha operasyonlarında sahte belge tespiti ve kontrol hanesi doğrulaması.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Öne Çıkan Hızlı Analiz Butonu (Hero Action)
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                color: theme.colorScheme.primary,
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => _showFastAnalysisModal(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(40),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.flash_on, color: Colors.amberAccent, size: 28),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '⚡ FOTOĞRAF ÇEK & ADLİ ANALİZ ET',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Tek tıkla on-device keskinlik, kontrast, UV ve giyoş adli teşhisi',
                                style: TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 14),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text('Hızlı Adli İnceleme Modülleri', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),

              // 1. Kart: MRZ Doğrulama
              _buildActionCard(
                context: context,
                title: '1. MRZ & Kimlik Verisi Doğrulama',
                subtitle: 'ICAO Doc 9303 pasaport sağlama haneleri (7-3-1 formülü) ve TCKN algoritması.',
                icon: Icons.qr_code_scanner,
                color: Colors.green,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MrzValidatorScreen()),
                  );
                },
              ),

              // 2. Kart: Adli Kamera
              _buildActionCard(
                context: context,
                title: '2. Adli Mikroskop & Spektral Kamera',
                subtitle: 'Fotoğraf çekin; UV floresans, IR siyah-beyaz, negatif ve yüksek kontrast filtreleriyle inceleyin.',
                icon: Icons.camera_enhance,
                color: Colors.blue,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CameraInspectionScreen()),
                  );
                },
              ),

              // 3. Kart: Güvenlik Ansiklopedisi
              _buildActionCard(
                context: context,
                title: '3. Güvenlik Unsurları Ansiklopedisi',
                subtitle: 'Giyoş, Hologram, OVI, Mikro Yazı, Filigran için adli kriterler ve sahtecilik ipuçları.',
                icon: Icons.shield,
                color: Colors.indigo,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SecurityGlossaryScreen()),
                  );
                },
              ),

              // 4. Kart: Resmi Rapor & PDF
              _buildActionCard(
                context: context,
                title: '4. Resmi Adli İnceleme Tutanağı (PDF)',
                subtitle: 'İnceleme kararını kaydedin, imzalanabilir resmi tutanak oluşturup yazdırın veya paylaşın.',
                icon: Icons.picture_as_pdf,
                color: Colors.redAccent,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ReportScreen()),
                  );
                },
              ),
            ],
          ),

          if (_isAnalyzing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'Belge İşlemcide İnceleniyor...',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Spektral katmanlar, keskinlik ve floresans hesaplanıyor.',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
