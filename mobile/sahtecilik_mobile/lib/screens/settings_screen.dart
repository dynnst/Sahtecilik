import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _serverUrlController = TextEditingController();
  final _workstationIpController = TextEditingController();
  final _ssoTokenController = TextEditingController();
  final _nameController = TextEditingController();
  final _sicilController = TextEditingController();

  bool _offlineMode = true;

  bool _isTesting = false;
  String? _testMessage;
  bool? _testSuccess;
  int? _testLatencyMs;

  bool _isCheckingReader = false;
  Map<String, dynamic>? _readerStatus;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final url = await ApiService.getServerUrl();
    final wsIp = await ApiService.getWorkstationIp();
    final ssoToken = await ApiService.getSsoToken();
    final offline = await ApiService.isOfflineMode();
    String name = 'Adli İnceleme Uzmanı';
    String sicil = '123456';
    try {
      final prefs = await SharedPreferences.getInstance();
      name = prefs.getString('operator_name') ?? name;
      sicil = prefs.getString('operator_sicil') ?? sicil;
    } catch (_) {}
    if (mounted) {
      setState(() {
        _offlineMode = offline;
        _serverUrlController.text = url;
        _workstationIpController.text = wsIp;
        _ssoTokenController.text = ssoToken;
        _nameController.text = name;
        _sicilController.text = sicil;
      });
    }
  }

  Future<void> _saveSettings() async {
    await ApiService.setServerUrl(_serverUrlController.text.trim());
    await ApiService.setWorkstationIp(_workstationIpController.text.trim());
    await ApiService.setSsoToken(_ssoTokenController.text.trim());
    await ApiService.setOfflineMode(_offlineMode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('operator_name', _nameController.text.trim());
      await prefs.setString('operator_sicil', _sicilController.text.trim());
    } catch (_) {}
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
      _testLatencyMs = null;
    });

    await ApiService.setServerUrl(_serverUrlController.text.trim());
    final res = await ApiService.testConnectionWithDetails();

    if (mounted) {
      setState(() {
        _isTesting = false;
        _testSuccess = res['success'] == true;
        _testLatencyMs = res['latencyMs'] as int?;
        _testMessage = res['message'] as String?;
      });
    }
  }

  Future<void> _checkReaderStatus() async {
    setState(() {
      _isCheckingReader = true;
      _readerStatus = null;
    });

    final status = await ApiService.getOpticalReaderStatus();

    if (mounted) {
      setState(() {
        _isCheckingReader = false;
        _readerStatus = status;
      });
    }
  }

  @override
  void dispose() {
    _serverUrlController.dispose();
    _workstationIpController.dispose();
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
          // Çevrimdışı / İnternetsiz Mod Kartı (Varsayılan ve Öncelikli)
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            color: _offlineMode ? Colors.blue.shade50 : Colors.grey.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SwitchListTile(
                value: _offlineMode,
                activeColor: Colors.blueAccent,
                title: const Row(
                  children: [
                    Icon(Icons.wifi_off, color: Colors.blueAccent, size: 22),
                    SizedBox(width: 8),
                    Text('Çevrimdışı Çalışma Modu (%100 İnternetsiz)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ],
                ),
                subtitle: const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'Aktif olduğunda tüm sunucular boşta tutulur, hiçbir internet/ağ isteği gönderilmez. İncelenen tüm pasaportlar, fotoğraflar ve adli kararlar doğrudan telefonun kendi güvenli belleğine kaydedilir.',
                    style: TextStyle(fontSize: 12, color: Colors.black87),
                  ),
                ),
                onChanged: (val) {
                  setState(() => _offlineMode = val);
                  ApiService.setOfflineMode(val);
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Sunucu Entegrasyonu Kartı (Opsiyonel / İsteğe Bağlı)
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
                    'İnceleme fotoğraflarını sunucudaki derin öğrenme ve 5 spektral analiz motoruna göndermek için sunucu adresini seçin veya girin.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _serverUrlController,
                    decoration: InputDecoration(
                      labelText: 'Sunucu URL',
                      hintText: 'http://10.7.202.138:8080',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.link),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Hızlı Sunucu Kısayolları (Presets)
                  const Text('Sık Kullanılan Sunucu Adresleri:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: ApiService.presetServers.map((p) {
                      final isSelected = _serverUrlController.text.trim() == p['url'];
                      return ChoiceChip(
                        selected: isSelected,
                        label: Text(p['label']!, style: const TextStyle(fontSize: 11)),
                        avatar: Icon(
                          p['url']!.contains('138') ? Icons.computer : (p['url']!.contains('76') ? Icons.dns : Icons.cell_tower),
                          size: 14,
                        ),
                        onSelected: (val) {
                          if (val) {
                            setState(() {
                              _serverUrlController.text = p['url']!;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 14),

                  // Bağlantı Test Butonu
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isTesting ? null : _testConnection,
                          icon: _isTesting
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.network_check),
                          label: Text(_isTesting ? 'Test Ediliyor...' : 'Sunucu Bağlantısını Test Et'),
                        ),
                      ),
                    ],
                  ),

                  if (_testMessage != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (_testSuccess == true ? Colors.green : Colors.orange).withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: (_testSuccess == true ? Colors.green : Colors.orange).withAlpha(80)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _testSuccess == true ? Icons.check_circle : Icons.warning_amber,
                            color: _testSuccess == true ? Colors.green : Colors.orange,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _testSuccess == true ? 'Bağlantı Başarılı' : 'Bağlantı Sağlanamadı',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: _testSuccess == true ? Colors.green.shade800 : Colors.orange.shade900,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _testMessage!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _testSuccess == true ? Colors.green.shade800 : Colors.orange.shade900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 8),
                  const Text(
                    'Bilgi: Sunucuya ulaşılamadığında mobil uygulama %100 yerel ve çevrimdışı (offline) adli motor moduna otomatik geçer.',
                    style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Merkezi SSO Oturum Entegrasyonu Kartı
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
                      Icon(Icons.vpn_key, color: Colors.amber.shade800),
                      const SizedBox(width: 8),
                      const Text('SSO Oturum Belirteci (Token)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'GZPCEZA ve Sahtecilik Web Portalı ile şifresiz ve otomatik senkronizasyon için geçerli SSO yetki belirtecinizi (Token) yapıştırın.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ssoTokenController,
                    decoration: InputDecoration(
                      labelText: 'SSO Yetki Token (ssoToken)',
                      hintText: 'Örn: c488cb62-8bfd-4689-a2a4-57353f295b95',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.key),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.content_paste),
                        tooltip: 'Panodan Yapıştır',
                        onPressed: () async {
                          final data = await Clipboard.getData('text/plain');
                          if (data?.text != null && data!.text!.isNotEmpty) {
                            setState(() {
                              _ssoTokenController.text = data.text!.trim();
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Belirteç girildiğinde merkezi sunucu istekleri otomatik doğrulanır ve web portalı ile kesintisiz veri aktarımı sağlanır.',
                    style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Donanımsal Optik Okuyucu (3M / Regula / Desko) Durumu Kartı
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
                      const Icon(Icons.scanner, color: Colors.indigo),
                      const SizedBox(width: 8),
                      const Text('Donanımsal Optik Okuyucu Durumu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'İnceleme masasındaki USB optik okuyucunun (3M Cogent/Gemalto, Regula 70X4, Desko Pentech) bağlantı durumunu sorgulayın.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _workstationIpController,
                    decoration: InputDecoration(
                      labelText: 'İnceleme Masası / Cihaz IP Adresi',
                      hintText: '10.7.202.138',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      prefixIcon: const Icon(Icons.computer),
                      helperText: 'Okuyucunun bağlı olduğu bilgisayarın IP adresi (örn: 10.7.202.138)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ActionChip(
                        avatar: const Icon(Icons.desktop_windows, size: 14),
                        label: const Text('Masaüstü (10.7.202.138)', style: TextStyle(fontSize: 11)),
                        onPressed: () => setState(() => _workstationIpController.text = '10.7.202.138'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.dns, size: 14),
                        label: const Text('Sunucu (10.7.202.76)', style: TextStyle(fontSize: 11)),
                        onPressed: () => setState(() => _workstationIpController.text = '10.7.202.76'),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.home, size: 14),
                        label: const Text('Yerel (127.0.0.1)', style: TextStyle(fontSize: 11)),
                        onPressed: () => setState(() => _workstationIpController.text = '127.0.0.1'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isCheckingReader ? null : _checkReaderStatus,
                    icon: _isCheckingReader
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.refresh),
                    label: Text(_isCheckingReader ? 'Sorgulanıyor...' : 'Okuyucu Durumunu Kontrol Et'),
                  ),
                  if (_readerStatus != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (_readerStatus!['isConnected'] == true ? Colors.green : Colors.grey).withAlpha(20),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: (_readerStatus!['isConnected'] == true ? Colors.green : Colors.grey).withAlpha(80),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _readerStatus!['isConnected'] == true ? Icons.check_circle : Icons.info_outline,
                                color: _readerStatus!['isConnected'] == true ? Colors.green : Colors.grey.shade700,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _readerStatus!['isConnected'] == true
                                    ? 'Cihaz Bağlı ve Hazır'
                                    : 'Cihaz Bağlantısı Bekleniyor',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: _readerStatus!['isConnected'] == true ? Colors.green.shade800 : Colors.grey.shade800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Aktif Cihaz: ${_readerStatus!["activeDevice"] ?? _readerStatus!["deviceType"] ?? "Algılanıyor..."}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                          if (_readerStatus!['message'] != null)
                            Text(
                              '${_readerStatus!["message"]}',
                              style: const TextStyle(fontSize: 10, color: Colors.black54),
                            ),
                        ],
                      ),
                    ),
                  ],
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
