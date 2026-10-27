import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sahtecilik_mobile/models/reference_models.dart';
import 'package:sahtecilik_mobile/services/forensic_triage_service.dart';
import 'package:sahtecilik_mobile/services/mrz_calculator_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ForensicTriageService & MRZ Tests', () {
    test('MrzCalculatorService validates TD3 Turkish passport with 7-3-1 check digits', () {
      const docNum = 'A12345678';
      final docCheck = MrzCalculatorService.computeCheckDigit(docNum).toString();
      const birth = '950101';
      final birthCheck = MrzCalculatorService.computeCheckDigit(birth).toString();
      const expiry = '280101';
      final expiryCheck = MrzCalculatorService.computeCheckDigit(expiry).toString();
      const optional = '<<<<<<<<<<<<<<0';
      final compSource = '$docNum$docCheck$birth$birthCheck$expiry$expiryCheck$optional';
      final compCheck = MrzCalculatorService.computeCheckDigit(compSource).toString();

      const line1 = 'P<TURDEMIR<<ALPEREN<<<<<<<<<<<<<<<<<<<<<<<<<';
      final line2 = '$docNum$docCheck'
          'TUR'
          '$birth$birthCheck'
          'M'
          '$expiry$expiryCheck'
          '$optional'
          '$compCheck';

      final res = MrzCalculatorService.validateMrz('$line1\n$line2');
      expect(res.isValid, isTrue);
      expect(res.badgeColor, equals('green'));
      expect(res.documentNumber, equals('A12345678'));
    });

    test('MrzCalculatorService validates official TCKN algorithm', () {
      final validTckn = MrzCalculatorService.validateTckn('10000000146');
      expect(validTckn.isValid, isTrue);
      expect(validTckn.badgeColor, equals('green'));

      final invalidTckn = MrzCalculatorService.validateTckn('10000000147');
      expect(invalidTckn.isValid, isFalse);
      expect(invalidTckn.badgeColor, equals('red'));
    });

    test('MrzCalculatorService detects corrupted check digit', () {
      const corruptMrz =
          'P<TURKAHRAMAN<<MEHMET<<<<<<<<<<<<<<<<<<<<<<<\n'
          'U123456789TUR9001155M2901015<<<<<<<<<<<<<<02';

      final res = MrzCalculatorService.validateMrz(corruptMrz);
      expect(res.isValid, isFalse);
      expect(res.badgeColor, equals('red'));
    });

    test('ForensicTriageService analyzes synthesized test document', () async {
      // Create a test synthetic bitmap image
      final testImage = img.Image(width: 100, height: 100);
      for (int y = 0; y < 100; y++) {
        for (int x = 0; x < 100; x++) {
          testImage.setPixelRgb(x, y, (x * 2) % 255, (y * 2) % 255, 120);
        }
      }
      final tempFile = File('${Directory.systemTemp.path}/test_forensic.png');
      await tempFile.writeAsBytes(img.encodePng(testImage));

      final report = await ForensicTriageService.analyzeImage(tempFile);
      expect(report.overallScore, isNotNull);
      expect(report.findings, isNotEmpty);
      expect(report.sharpnessScore, greaterThan(0));

      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    });

    test('ReferenceCatalogItem parses JSON with 5 spectral layers and region counts', () {
      final json = {
        'id': 42,
        'documentType': 'Diplomatik Pasaport',
        'country': 'Türkiye',
        'description': 'Resmi diplomatik pasaport',
        'hasVis': true,
        'hasUv': true,
        'hasIr': true,
        'hasWatermark': true,
        'hasMicro': true,
        'visUrl': '/Uploads/vis.jpg',
        'uvUrl': '/Uploads/uv.jpg',
        'irUrl': '/Uploads/ir.jpg',
        'watermarkUrl': '/Uploads/wm.jpg',
        'microUrl': '/Uploads/micro.jpg',
        'regionCount': 7
      };

      final item = ReferenceCatalogItem.fromJson(json);
      expect(item.id, equals(42));
      expect(item.country, equals('Türkiye'));
      expect(item.fullTitle, equals('Türkiye – Diplomatik Pasaport'));
      expect(item.layerCount, equals(5));
      expect(item.hasWatermark, isTrue);
      expect(item.hasMicro, isTrue);
      expect(item.regionCount, equals(7));
    });
  });
}
