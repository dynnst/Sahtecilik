using System;
using System.Collections.Generic;
using System.IO;
using System.Reflection;
using System.Text;

namespace Sahtecilik.Services
{
    /// <summary>
    /// PDF metadata ve internal forensics sonuçlarýný tutar.
    /// </summary>
    public class PdfForensicReport
    {
        // Temel metadata
        public string Producer { get; set; }
        public string Creator { get; set; }
        public string Author { get; set; }
        public string Title { get; set; }
        public string CreationDate { get; set; }
        public string ModifyDate { get; set; }
        public int PageCount { get; set; }
        public long FileSizeBytes { get; set; }
        public string PdfVersion { get; set; }

        // Forensic bulgular
        public bool HasIncrementalSave { get; set; }
        public bool HasJavaScript { get; set; }
        public bool HasEncryption { get; set; }
        public bool HasEmbeddedFiles { get; set; }
        public int EmbeddedImageCount { get; set; }
        public int FontCount { get; set; }

        // Risk
        public double ForensicRiskScore { get; set; }
        public string RiskBadge { get; set; }
        public List<string> Findings { get; set; } = new List<string>();
        public List<string> Warnings { get; set; } = new List<string>();

        // Zaman uyumsuzluklarý
        public bool TimestampMismatch { get; set; }
        public string TimestampNote { get; set; }
    }

    /// <summary>
    /// PdfiumViewer reflection üzerinden PDF iç yapýsýný forensic olarak analiz eder.
    /// PdfDocument nesnesi üzerinde binary pattern matching ve metadata okuma yapar.
    /// </summary>
    public class PdfForensicsService
    {
        /// <summary>
        /// PDF byte dizisini analiz eder ve forensic rapor döndürür.
        /// </summary>
        public PdfForensicReport Analyze(byte[] pdfBytes)
        {
            if (pdfBytes == null || pdfBytes.Length < 5)
                throw new ArgumentException("PDF verisi geçersiz veya boþ.");

            var report = new PdfForensicReport
            {
                FileSizeBytes = pdfBytes.Length
            };

            // 1. Binary header analizi (PdfiumViewer gerektirmez)
            AnalyzeBinaryStructure(pdfBytes, report);

            // 2. PdfiumViewer reflection üzerinden metadata
            try
            {
                AnalyzeViaReflection(pdfBytes, report);
            }
            catch
            {
                // Reflection baþarýsýz olursa binary analizi yeterlidir, sessizce devam et
            }

            // 3. Risk skoru hesapla
            ComputeRisk(report);

            return report;
        }

        #region Binary Analiz

        private void AnalyzeBinaryStructure(byte[] data, PdfForensicReport report)
        {
            // PDF versiyonu (header'dan)
            string header = Encoding.ASCII.GetString(data, 0, Math.Min(16, data.Length));
            if (header.StartsWith("%PDF-") && header.Length >= 8)
                report.PdfVersion = header.Substring(5, Math.Min(3, header.Length - 5)).Trim();

            string text = TryGetAscii(data, Math.Min(data.Length, 1_500_000));

            // Incremental Save: birden fazla %%EOF iþareti = üzerine yazýlmýþ
            int eofCount = CountOccurrences(text, "%%EOF");
            report.HasIncrementalSave = eofCount > 1;
            if (report.HasIncrementalSave)
                report.Warnings.Add($"Artýmlý kaydetme tespit edildi ({eofCount} %%EOF). Belge deðiþtirilmiþ olabilir.");

            // JavaScript
            report.HasJavaScript = text.Contains("/JavaScript") || text.Contains("/JS ");
            if (report.HasJavaScript)
                report.Warnings.Add("PDF içinde JavaScript kodu bulundu.");

            // Encryption
            report.HasEncryption = text.Contains("/Encrypt");
            if (report.HasEncryption)
                report.Warnings.Add("PDF þifrelenmiþ. Ýçerik tam incelenemedi.");

            // Embedded files
            report.HasEmbeddedFiles = text.Contains("/EmbeddedFile");
            if (report.HasEmbeddedFiles)
                report.Warnings.Add("Gömülü dosya nesnesi tespit edildi.");

            // Metadata okuma (XMP veya Info dict'ten)
            report.Producer = ExtractPdfString(text, "/Producer");
            report.Creator = ExtractPdfString(text, "/Creator");
            report.Author = ExtractPdfString(text, "/Author");
            report.Title = ExtractPdfString(text, "/Title");
            report.CreationDate = ExtractPdfString(text, "/CreationDate");
            report.ModifyDate = ExtractPdfString(text, "/ModDate");

            // Timestamp mismatch
            if (!string.IsNullOrEmpty(report.CreationDate) && !string.IsNullOrEmpty(report.ModifyDate)
                && report.CreationDate != report.ModifyDate)
            {
                report.TimestampMismatch = true;
                report.TimestampNote = $"Oluþturma: {report.CreationDate} | Deðiþtirme: {report.ModifyDate}";
                report.Warnings.Add("Oluþturma ve deðiþtirme tarihleri farklý — düzenlenmiþ olabilir.");
            }

            // Font sayýsý
            report.FontCount = CountOccurrences(text, "/Font");

            // Gömülü görüntü sayýsý (image xobject)
            report.EmbeddedImageCount = CountOccurrences(text, "/Subtype /Image");

            // Þüpheli pattern'lar
            if (text.Contains("/OpenAction"))
                report.Warnings.Add("OpenAction nesnesi bulundu — otomatik tetiklenen eylem.");
            if (text.Contains("/Launch"))
                report.Warnings.Add("/Launch eylemi tespit edildi — kötü amaçlý kullaným riski.");
            if (text.Contains("/AcroForm"))
                report.Findings.Add("Doldurulabilir form alanlarý (AcroForm) mevcut.");
            if (text.Contains("/XFA"))
                report.Warnings.Add("XFA form yapýsý bulundu — dinamik form manipülasyon riski.");
        }

        #endregion

        #region Reflection ile Metadata Analizi

        private void AnalyzeViaReflection(byte[] data, PdfForensicReport report)
        {
            Assembly asm = Assembly.Load("PdfiumViewer");
            Type docType = asm.GetType("PdfiumViewer.PdfDocument");
            var loadMethod = docType.GetMethod("Load", new[] { typeof(Stream) });

            using (var ms = new MemoryStream(data))
            {
                object doc = null;
                try
                {
                    doc = loadMethod.Invoke(null, new object[] { ms });
                    var pageProp = docType.GetProperty("PageCount");
                    if (pageProp != null)
                        report.PageCount = (int)(pageProp.GetValue(doc) ?? 0);
                }
                finally
                {
                    docType.GetMethod("Dispose")?.Invoke(doc, null);
                }
            }
        }

        #endregion

        #region Risk Skoru Hesaplama

        private void ComputeRisk(PdfForensicReport r)
        {
            double risk = 0;
            if (r.HasIncrementalSave) risk += 35;
            if (r.HasJavaScript) risk += 25;
            if (r.HasEmbeddedFiles) risk += 15;
            if (r.TimestampMismatch) risk += 20;
            if (r.HasEncryption) risk += 5;

            // Üretici imzasýz = þüpheli
            if (string.IsNullOrWhiteSpace(r.Producer))
            {
                risk += 10;
                r.Warnings.Add("PDF üreticisi (Producer) tanýmsýz.");
            }

            r.ForensicRiskScore = Math.Min(100, risk);
            r.RiskBadge = risk >= 50 ? "danger" : risk >= 20 ? "warning" : "success";

            if (r.Findings.Count == 0 && r.Warnings.Count == 0)
                r.Findings.Add("PDF iç yapýsý incelendi — belirgin anomali tespit edilmedi.");
        }

        #endregion

        #region Yardýmcý Metotlar

        private static string TryGetAscii(byte[] data, int maxLen)
        {
            try
            {
                return Encoding.GetEncoding("iso-8859-1").GetString(data, 0, Math.Min(data.Length, maxLen));
            }
            catch
            {
                return string.Empty;
            }
        }

        private static int CountOccurrences(string text, string pattern)
        {
            int count = 0, idx = 0;
            while ((idx = text.IndexOf(pattern, idx, StringComparison.OrdinalIgnoreCase)) >= 0)
            {
                count++;
                idx += pattern.Length;
            }
            return count;
        }

        private static string ExtractPdfString(string text, string key)
        {
            int pos = text.IndexOf(key, StringComparison.Ordinal);
            if (pos < 0) return null;
            pos += key.Length;
            // Skip whitespace / parenthesis
            while (pos < text.Length && (text[pos] == ' ' || text[pos] == '\t')) pos++;
            if (pos >= text.Length) return null;
            if (text[pos] == '(')
            {
                int end = text.IndexOf(')', pos + 1);
                if (end < 0) return null;
                return text.Substring(pos + 1, end - pos - 1).Trim();
            }
            // Angle-bracket encoded string
            if (text[pos] == '<')
            {
                int end = text.IndexOf('>', pos + 1);
                if (end < 0) return null;
                return text.Substring(pos + 1, end - pos - 1).Trim();
            }
            return null;
        }

        #endregion
    }
}