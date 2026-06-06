using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;

namespace Sahtecilik.Services
{
    public static class ProtectedReferenceImageService
    {
        public static byte[] BuildWatermarkedJpeg(string physicalPath, string userLabel, string documentLabel, string layerLabel)
        {
            using (var source = Image.FromFile(physicalPath))
            using (var canvas = new Bitmap(source.Width, source.Height, PixelFormat.Format24bppRgb))
            using (var graphics = Graphics.FromImage(canvas))
            {
                graphics.CompositingQuality = CompositingQuality.HighQuality;
                graphics.InterpolationMode = InterpolationMode.HighQualityBicubic;
                graphics.SmoothingMode = SmoothingMode.AntiAlias;
                graphics.PixelOffsetMode = PixelOffsetMode.HighQuality;
                graphics.DrawImage(source, 0, 0, source.Width, source.Height);

                DrawWatermark(graphics, canvas.Width, canvas.Height, userLabel, documentLabel, layerLabel);

                using (var ms = new MemoryStream())
                {
                    var encoder = ImageCodecInfo.GetImageDecoders().FirstOrDefault(c => c.FormatID == ImageFormat.Jpeg.Guid);
                    if (encoder == null)
                    {
                        canvas.Save(ms, ImageFormat.Jpeg);
                    }
                    else
                    {
                        using (var parameters = new EncoderParameters(1))
                        {
                            parameters.Param[0] = new EncoderParameter(Encoder.Quality, 92L);
                            canvas.Save(ms, encoder, parameters);
                        }
                    }

                    return ms.ToArray();
                }
            }
        }

        public static void LogAccess(string userLabel, string documentLabel, string layerLabel, string sourcePath)
        {
            try
            {
                var dir = UploadStorage.GetAppDataDirectory("ReferenceAccessLogs");
                var path = Path.Combine(dir, DateTime.Now.ToString("yyyyMMdd") + ".log");
                var line = string.Join("\t", new[]
                {
                    DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"),
                    CleanLogValue(userLabel),
                    CleanLogValue(documentLabel),
                    CleanLogValue(layerLabel),
                    CleanLogValue(sourcePath)
                });

                File.AppendAllText(path, line + Environment.NewLine);
            }
            catch
            {
                // Logging must never block document inspection.
            }
        }

        private static void DrawWatermark(Graphics graphics, int width, int height, string userLabel, string documentLabel, string layerLabel)
        {
            var now = DateTime.Now.ToString("dd.MM.yyyy HH:mm");
            var text = string.Join("  |  ", new[]
            {
                "KORUMALI REFERANS",
                string.IsNullOrWhiteSpace(userLabel) ? "Kullanici bilinmiyor" : userLabel,
                string.IsNullOrWhiteSpace(documentLabel) ? "Belge" : documentLabel,
                string.IsNullOrWhiteSpace(layerLabel) ? "Katman" : layerLabel,
                now
            });

            var baseSize = Math.Max(14f, Math.Min(34f, width / 42f));
            using (var font = new Font("Segoe UI", baseSize, FontStyle.Bold, GraphicsUnit.Pixel))
            using (var smallFont = new Font("Segoe UI", Math.Max(11f, baseSize * .62f), FontStyle.Bold, GraphicsUnit.Pixel))
            using (var textBrush = new SolidBrush(Color.FromArgb(84, 255, 255, 255)))
            using (var shadowBrush = new SolidBrush(Color.FromArgb(58, 0, 0, 0)))
            using (var bandBrush = new SolidBrush(Color.FromArgb(70, 8, 12, 18)))
            using (var linePen = new Pen(Color.FromArgb(62, 255, 255, 255), Math.Max(1f, width / 900f)))
            {
                graphics.TranslateTransform(width / 2f, height / 2f);
                graphics.RotateTransform(-28f);

                var measured = graphics.MeasureString(text, font);
                var stepX = Math.Max(measured.Width + width * .08f, width * .55f);
                var stepY = Math.Max(measured.Height + height * .09f, height * .20f);

                for (var y = -height * 1f; y <= height; y += stepY)
                {
                    for (var x = -width * 1f; x <= width; x += stepX)
                    {
                        graphics.DrawString(text, font, shadowBrush, x + 2, y + 2);
                        graphics.DrawString(text, font, textBrush, x, y);
                    }
                }

                graphics.ResetTransform();

                var footer = "Korumali referans belge - kopyalama/kaydetme yetkisizdir - " + now;
                var footerHeight = Math.Max(34f, height * .045f);
                graphics.FillRectangle(bandBrush, 0, height - footerHeight, width, footerHeight);
                graphics.DrawLine(linePen, 0, height - footerHeight, width, height - footerHeight);
                graphics.DrawString(footer, smallFont, Brushes.White, Math.Max(10f, width * .012f), height - footerHeight + Math.Max(8f, footerHeight * .22f));
            }
        }

        private static string CleanLogValue(string value)
        {
            return (value ?? string.Empty)
                .Replace("\r", " ")
                .Replace("\n", " ")
                .Replace("\t", " ")
                .Trim();
        }
    }
}
