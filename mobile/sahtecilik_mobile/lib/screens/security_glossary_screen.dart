import 'package:flutter/material.dart';
import '../models/security_term.dart';
import '../services/security_glossary_service.dart';

class SecurityGlossaryScreen extends StatefulWidget {
  const SecurityGlossaryScreen({super.key});

  @override
  State<SecurityGlossaryScreen> createState() => _SecurityGlossaryScreenState();
}

class _SecurityGlossaryScreenState extends State<SecurityGlossaryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<SecurityTerm> _filteredTerms = SecurityGlossaryService.allTerms;

  void _onSearchChanged(String query) {
    setState(() {
      _filteredTerms = SecurityGlossaryService.search(query);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Güvenlik Unsurları Ansiklopedisi', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Arama Çubuğu
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Güvenlik unsuru ara (Örn: Giyoş, Hologram, OVI...)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: _onSearchChanged,
            ),
          ),

          // Liste
          Expanded(
            child: _filteredTerms.isEmpty
                ? const Center(child: Text('Aradığınız kriterlere uygun güvenlik unsuru bulunamadı.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    itemCount: _filteredTerms.length,
                    itemBuilder: (context, index) {
                      final term = _filteredTerms[index];
                      return _buildTermCard(term, theme);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermCard(SecurityTerm term, ThemeData theme) {
    Color layerColor;
    String layerName;
    switch (term.layer) {
      case 'uv':
        layerColor = Colors.purple;
        layerName = 'UV Morötesi';
        break;
      case 'ir':
        layerColor = Colors.red;
        layerName = 'IR Kızılötesi';
        break;
      case 'micro':
        layerColor = Colors.teal;
        layerName = 'Mikro Büyütme';
        break;
      default:
        layerColor = Colors.blue;
        layerName = 'Görünür (VIS)';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: layerColor.withAlpha(30),
          child: Icon(Icons.shield, color: layerColor),
        ),
        title: Text(
          term.title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Row(
          children: [
            Text(term.category, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: layerColor.withAlpha(20),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                layerName,
                style: TextStyle(color: layerColor, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const Text('Tanım & Nitelik:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 2),
                Text(term.description, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.withAlpha(15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blue.withAlpha(40)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.search, size: 16, color: Colors.blue),
                          SizedBox(width: 4),
                          Text('Nasıl İncelenir?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(term.howToInspect, style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withAlpha(15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.withAlpha(40)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 16, color: Colors.red),
                          SizedBox(width: 4),
                          Text('Sahtecilik İpuçları (Forgery Indicators):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(term.forgeryIndicators, style: const TextStyle(fontSize: 12)),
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
}
