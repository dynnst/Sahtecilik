using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Web;

namespace Sahtecilik.Services
{
    // ???????????????????????????????????????????????????????
    //  EXPORT MODELS
    // ???????????????????????????????????????????????????????

    public class ForensicExportPackage
    {
        public string       SessionId       { get; set; }
        public DateTime     ExportedAt      { get; set; } = DateTime.UtcNow;
        public string       ExportedBy      { get; set; }
        public string       DocumentRef     { get; set; }

        // Analiz sonu�lar�
        public PageAnalysisResult       PageAnalysis      { get; set; }
        public PdfForensicReport        PdfForensics      { get; set; }
        public IReadOnlyList<AnnotationRecord> Annotations { get; set; }
        public IReadOnlyList<AuditEvent> Timeline         { get; set; }

        // �zet
        public double  OverallRisk          { get; set; }
        public string  Verdict              { get; set; }
        public string  Notes                { get; set; }
    }

    /// <summary>
    /// Adli inceleme export paketi �retir (JSON rapor).
    /// PDF raporu i�in iste�e ba�l� geni�letilir.
    /// </summary>
    public class ForensicExportService
    {
        public string BuildJsonReport(ForensicExportPackage pkg)
        {
            if (pkg == null) throw new ArgumentNullException(nameof(pkg));

            // Newtonsoft.Json zaten projede var (mevcut kodda kullan�l�yor)
            return Newtonsoft.Json.JsonConvert.SerializeObject(pkg,
                Newtonsoft.Json.Formatting.Indented);
        }

        /// <summary>
        /// Annotated Base64 g�rsel �retir: g�rsel �zerine annotation kutular�n� �izer.
        /// </summary>
        public string BuildAnnotatedImage(string base64Jpeg,
                                          IEnumerable<AnnotationRecord> annotations,
                                          int imageWidth, int imageHeight)
        {
            if (string.IsNullOrEmpty(base64Jpeg)) return base64Jpeg;

            byte[] imgBytes = Convert.FromBase64String(
                base64Jpeg.Replace("data:image/jpeg;base64,", ""));

            using (var bmp = ProtectedReferenceImageService.LoadBitmapSafe(imgBytes))
            {
                if (bmp == null) return base64Jpeg;
                using (var g = Graphics.FromImage(bmp))
                {
                var riskColors = new Dictionary<string, Color>
                {
                    ["high"]   = Color.FromArgb(200, 239, 68, 68),
                    ["medium"] = Color.FromArgb(180, 234, 179, 8),
                    ["low"]    = Color.FromArgb(160, 34, 197, 94),
                };

                foreach (var ann in annotations)
                {
                    Color c = riskColors.TryGetValue(ann.RiskLevel ?? "medium", out var rc)
                        ? rc : Color.Yellow;

                    int ax = (int)(ann.NX * bmp.Width);
                    int ay = (int)(ann.NY * bmp.Height);
                    int aw = (int)(ann.NW * bmp.Width);
                    int ah = (int)(ann.NH * bmp.Height);

                    using (var pen = new Pen(c, 2))
                    {
                        g.DrawRectangle(pen, ax, ay, aw, ah);
                    }

                    // Etiket
                    if (!string.IsNullOrEmpty(ann.Label))
                    {
                        using (var brush = new SolidBrush(Color.FromArgb(200, 0, 0, 0)))
                            g.FillRectangle(brush, ax, ay, Math.Min(aw, 200), 16);
                        g.DrawString(ann.Label, SystemFonts.SmallCaptionFont,
                            Brushes.White, ax + 2, ay + 2);
                    }
                }

                using (var outMs = new MemoryStream())
                {
                    bmp.Save(outMs, ImageFormat.Jpeg);
                    return "data:image/jpeg;base64," + Convert.ToBase64String(outMs.ToArray());
                }
            }
        }
        }
    }
}
