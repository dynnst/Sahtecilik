import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _serverUrlController = TextEditingController();
  final _nameController = TextEditingController();
  final _sicilController = TextEditingController();

  bool _isTesting = false;
  String? _testMessage;
  bool? _testSuccess;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final url = await ApiService.getServerUrl();
    String name = 'Adli İnceleme Uzmanı';
    String sicil = '123456';
    try {
      final prefs = await SharedPreferences.getInstance();
      name = prefs.getString('operator_name') ?? name;
      sicil = prefs.getString('operator_sicil') ?? sicil;
    } catch (_) {}
    if (mounted) {
      setState(() {
        _serverUrlController.text = url;
        _nameController.text = name;
        _sicilController.text = sicil;
      });
    }
  }

  Future<void> _saveSettings() async {
    await ApiService.setServerUrl(_serverUrlController.text.trim());
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('operator_name', _nameController.text.trim());
      await prefs.setString('operator_sicil', _sicilController.text.trim());
    } catch (_) {}

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ayarlar başarıyla kaydedildi.')),
      );
    }
  }

  Future<void> _testConnection() async {
    setState(() {
      _isTesting = true;
      _testMessage = null;
      _testSuccess = null;
    });

    await ApiService.setServerUrl(_serverUrlController.text.trim());
    final ok = await ApiService.testConnection();

    if (mounted) {
      setState(() {
        _isTesting = false;
        _testSuccess = ok;
        _testMessage = ok
            ? 'Sunucuya başarıyla bağlanıldı (Çevrimiçi Mod Aktif).'
            : 'Sunucuya ulaşılamadı. Uygulama telefon işlemcisinde %100 çevrimdışı çalışacaktır.';
      });
    }
  }

  @override
  void dispose() {
    _serverUrlController.dispose();
    _nameController.dispose();
    _sicilController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistem & Ağ Ayarları', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Sunucu Entegrasyonu Kartı
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.dns, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      const Text('Web Sunucusu Bağlantısı (API)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'İnceleme fotoğraflarını bilgisayardaki derin öğrenme ve spektral analiz motoruna göndermek için sunucu adresini girin.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _serverUrlController,
                    decoration: InputDecoration(
                      labelText: 'Sunucu URL',
                      hintText: 'http://192.168.1.104:44324',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.link),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Hızlı IP Kısayolları
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.computer, size: 16),
                        label: const Text('Yerel PC IP (192.168.1.104)'),
                        onPressed: () {
                          setState(() {
                            _serverUrlController.text = 'http://192.168.1.104:44324';
                          });
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.phone_android, size: 16),
                        label: const Text('Emülatör (10.0.2.2)'),
                        onPressed: () {
                          setState(() {
                            _serverUrlController.text = 'http://10.0.2.2:44324';
                          });
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.laptop, size: 16),
                        label: const Text('Localhost (44324)'),
                        onPressed: () {
                          setState(() {
                            _serverUrlController.text = 'https://localhost:44324';
                          });
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Bağlantı Test Butonu
                  OutlinedButton.icon(
                    onPressed: _isTesting ? null : _testConnection,
                    icon: _isTesting
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.network_check),
                    label: Text(_isTesting ? 'Test Ediliyor...' : 'Sunucu Bağlantısını Test Et'),
                  ),

                  if (_testMessage != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (_testSuccess == true ? Colors.green : Colors.orange).withAlpha(20),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _testSuccess == true ? Icons.check_circle : Icons.info,
                            color: _testSuccess == true ? Colors.green : Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _testMessage!,
                              style: TextStyle(
                                fontSize: 12,
                                color: _testSuccess == true ? Colors.green.shade800 : Colors.orange.shade900,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),
                  const Text(
                    'Not: İnternet veya sunucu erişimi olmadığında uygulama %100 yerel ve çevrimdışı (offline) çalışır.',
                    style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Operatör Profil Kartı
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.badge, color: theme.colorScheme.secondary),
                      const SizedBox(width: 8),
                      const Text('Operatör & Görevli Kimliği', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Adı Soyadı',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _sicilController,
                    decoration: InputDecoration(
                      labelText: 'Sicil / Görev Numarası',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.tag),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          ElevatedButton.icon(
            onPressed: _saveSettings,
            icon: const Icon(Icons.save),
            label: const Text('AYARLARI KAYDET', style: TextStyle(fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}
