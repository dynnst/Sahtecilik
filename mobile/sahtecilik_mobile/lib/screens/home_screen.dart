import 'package:flutter/material.dart';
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

class _HomeDashboardView extends StatelessWidget {
  const _HomeDashboardView();

  @override
  Widget build(BuildContext context) {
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
      body: ListView(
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
                          Icon(Icons.wifi_off, size: 14, color: Colors.greenAccent),
                          SizedBox(width: 4),
                          Text('%100 Çevrimdışı Hazır', style: TextStyle(color: Colors.greenAccent, fontSize: 11, fontWeight: FontWeight.bold)),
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
