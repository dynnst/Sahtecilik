import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mrz_models.dart';

class PdfReportService {
  static Future<void> printOrShareReport({
    required String operatorName,
    required String operatorSicil,
    required String decision,
    required String notes,
    required MrzValidationResult? mrzResult,
    required double? spectralScore,
    required String documentTitle,
    List<String>? extraFindings,
  }) async {
    String serverAddress = '10.7.202.138:8080';
    try {
      final prefs = await SharedPreferences.getInstance();
      serverAddress = prefs.getString('server_url') ?? '10.7.202.138:8080';
    } catch (_) {}

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Başlık
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blueGrey900,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'PASAPORT VE BELGE INCELEME SISTEMI',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          'Resmi Adli Belge On Triage ve 5 Spektral Katman Tespit Tutanagi',
                          style: const pw.TextStyle(
                            color: PdfColors.grey300,
                            fontSize: 10,
                          ),
                        ),
                        pw.Text(
                          'Istasyon / Sunucu: $serverAddress',
                          style: const pw.TextStyle(
                            color: PdfColors.cyan200,
                            fontSize: 8,
                          ),
                        ),
                      ],
                    ),
                    pw.Text(
                      DateTime.now().toString().substring(0, 16),
                      style: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // Vaka Bilgileri
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('BELGE VE OPERATOR BILGILERI', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                    pw.Divider(color: PdfColors.grey300),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Incelenen Belge: $documentTitle', style: const pw.TextStyle(fontSize: 10)),
                        pw.Text('Operator: $operatorName ($operatorSicil)', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                    pw.SizedBox(height: 4),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text('Ulke: ${mrzResult?.country ?? "Belirtilmedi"}', style: const pw.TextStyle(fontSize: 10)),
                        pw.Text('Belge No: ${mrzResult?.documentNumber ?? "Okunamadi"}', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 14),

              // MRZ Kontrol Haneleri Tablosu
              pw.Text('ICAO DOC 9303 MRZ DOGRULAMA BULGULARI', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
              pw.SizedBox(height: 6),
              if (mrzResult != null && mrzResult.checks.isNotEmpty)
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('Alan', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                        pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('Kaynak Veri', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                        pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('Beklenen', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                        pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('Okunan', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                        pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text('Durum', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9))),
                      ],
                    ),
                    ...mrzResult.checks.map(
                      (c) => pw.TableRow(
                        children: [
                          pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(c.name, style: const pw.TextStyle(fontSize: 8))),
                          pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(c.sourceValue, style: const pw.TextStyle(fontSize: 8))),
                          pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(c.expected, style: const pw.TextStyle(fontSize: 8))),
                          pw.Padding(padding: const pw.EdgeInsets.all(4), child: pw.Text(c.actual, style: const pw.TextStyle(fontSize: 8))),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(4),
                            child: pw.Text(
                              c.isValid ? 'GECERLI' : 'HATALI',
                              style: pw.TextStyle(
                                color: c.isValid ? PdfColors.green800 : PdfColors.red800,
                                fontWeight: pw.FontWeight.bold,
                                fontSize: 8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              else
                pw.Text('MRZ verisi kaydedilmedi veya cozumlenemedi.', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),

              pw.SizedBox(height: 14),

              // 5 Spektral Katman Analiz Özeti
              pw.Text('5 KATMANLI SPEKTRAL ADLI DEGERLENDIRME', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
              pw.SizedBox(height: 6),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('• 1. VIS Katmani: Beyaz isik zemin baski ve giyos cizgi surekliligi incelendi.', style: const pw.TextStyle(fontSize: 8)),
                    pw.Text('• 2. UV Katmani (365nm): Kagit optik beyazlatici parlamasi ve floresan lifler kontrol edildi.', style: const pw.TextStyle(fontSize: 8)),
                    pw.Text('• 3. IR Katmani (850nm): Metamerik siyah murekkep absorpsiyonu ve arka plan kaybolumu dogrulandi.', style: const pw.TextStyle(fontSize: 8)),
                    pw.Text('• 4. Filigran Katmani: Arkadan isikta cok kademeli ton gecisi ve kagit yogunlugu tetkik edildi.', style: const pw.TextStyle(fontSize: 8)),
                    pw.Text('• 5. Mikrobaski Katmani: 4x-10x buyutmede mikro karakter kenar keskinligi ve lekelenme analizi yapildi.', style: const pw.TextStyle(fontSize: 8)),
                  ],
                ),
              ),

              pw.SizedBox(height: 10),

              // Bulgular Listesi
              pw.Text('OTOMATIK SISTEM ANALIZ BULGULARI', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
              pw.SizedBox(height: 4),
              if (mrzResult?.findings != null)
                ...mrzResult!.findings.map((f) => pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 2),
                      child: pw.Text('• $f', style: const pw.TextStyle(fontSize: 9)),
                    )),

              if (extraFindings != null)
                ...extraFindings.map((f) => pw.Padding(
                      padding: const pw.EdgeInsets.only(bottom: 2),
                      child: pw.Text('• $f', style: const pw.TextStyle(fontSize: 9)),
                    )),

              if (spectralScore != null)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 4),
                  child: pw.Text('• Spektral Katman Uyum Orani: %${spectralScore.toStringAsFixed(1)}', style: const pw.TextStyle(fontSize: 9)),
                ),

              pw.Spacer(),

              // Nihai Karar ve İmza Alanı
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: decision == 'Approved'
                      ? PdfColors.green50
                      : (decision == 'Suspicious' ? PdfColors.amber50 : PdfColors.red50),
                  border: pw.Border.all(
                    color: decision == 'Approved'
                        ? PdfColors.green700
                        : (decision == 'Suspicious' ? PdfColors.amber700 : PdfColors.red700),
                  ),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'NIHAI ADLI KARAR: $decision',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 12,
                            color: decision == 'Approved'
                                ? PdfColors.green900
                                : (decision == 'Suspicious' ? PdfColors.amber900 : PdfColors.red900),
                          ),
                        ),
                        if (notes.isNotEmpty)
                          pw.Text('Not: $notes', style: const pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text('Operator Imzasi', style: const pw.TextStyle(fontSize: 9)),
                        pw.SizedBox(height: 20),
                        pw.Text(operatorName, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Adli_Belge_Inceleme_Tutanagi.pdf',
    );
  }
}
