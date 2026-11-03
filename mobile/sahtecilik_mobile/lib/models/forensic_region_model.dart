import 'package:flutter/material.dart';

class ForensicRegion {
  final String id;
  final String type; // 'photo', 'passportNumber', 'mrz', 'coatOfArms', 'hologram', 'signature'
  final String name;
  final String description;
  final double leftPercent;
  final double topPercent;
  final double widthPercent;
  final double heightPercent;
  final double similarityScore;
  final String status; // 'Approved', 'Suspicious', 'Rejected'
  final String statusLabel;
  final Color color;
  final List<String> findings;
  final String? anomalyDetails;

  const ForensicRegion({
    required this.id,
    required this.type,
    required this.name,
    required this.description,
    required this.leftPercent,
    required this.topPercent,
    required this.widthPercent,
    required this.heightPercent,
    required this.similarityScore,
    required this.status,
    required this.statusLabel,
    required this.color,
    required this.findings,
    this.anomalyDetails,
  });

  Rect getRelativeRect(Size size) {
    return Rect.fromLTWH(
      size.width * leftPercent,
      size.height * topPercent,
      size.width * widthPercent,
      size.height * heightPercent,
    );
  }

  factory ForensicRegion.fromJson(Map<String, dynamic> json) {
    final score = (json['similarityScore'] as num?)?.toDouble() ?? 85.0;
    final status = score >= 80 ? 'Approved' : (score >= 55 ? 'Suspicious' : 'Rejected');
    final color = score >= 80 ? Colors.green : (score >= 55 ? Colors.orange : Colors.red);
    final statusLabel = score >= 80 ? 'Uyumlu / Orijinal' : (score >= 55 ? 'Şüpheli / İnceleme' : 'Tahrifat / Uyumsuz');

    return ForensicRegion(
      id: json['id'] as String? ?? 'reg-${DateTime.now().millisecondsSinceEpoch}',
      type: json['type'] as String? ?? 'custom',
      name: json['name'] as String? ?? 'Adli Bölge',
      description: json['description'] as String? ?? 'Güvenlik unsuru alanı',
      leftPercent: (json['leftPercent'] as num?)?.toDouble() ?? 0.1,
      topPercent: (json['topPercent'] as num?)?.toDouble() ?? 0.1,
      widthPercent: (json['widthPercent'] as num?)?.toDouble() ?? 0.3,
      heightPercent: (json['heightPercent'] as num?)?.toDouble() ?? 0.3,
      similarityScore: score,
      status: status,
      statusLabel: statusLabel,
      color: color,
      findings: (json['findings'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      anomalyDetails: json['anomalyDetails'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'description': description,
      'leftPercent': leftPercent,
      'topPercent': topPercent,
      'widthPercent': widthPercent,
      'heightPercent': heightPercent,
      'similarityScore': similarityScore,
      'status': status,
      'statusLabel': statusLabel,
      'findings': findings,
      'anomalyDetails': anomalyDetails,
    };
  }
}
