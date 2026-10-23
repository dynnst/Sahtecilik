using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Belge görsellerini adli analize hazırlayan ön işleme servisi:
    /// 1. Otomatik eğiklik tespiti ve düzeltme (Deskewing / Rotasyon)
    /// 2. Kenar boşluklarını kırpma (Border / Background Trimming)
    /// 3. Işık ve kontrast dengeleme (Illumination Normalization)
    /// </summary>
    public static class DocumentPreprocessingService
    {
        /// <summary>
        /// Görsel dosyasını okuyup eğikliği düzeltilmiş, kenarları temizlenmiş ve 
        /// ışığı dengelenmiş yeni bir optimize görsel olarak kaydeder.
        /// </summary>
        public static string PreprocessAndSave(string inputPath, string outputDir, string prefix)
        {
            if (string.IsNullOrEmpty(inputPath) || !File.Exists(inputPath))
                return inputPath;

            try
            {
                using (var src = ProtectedReferenceImageService.LoadBitmapSafe(inputPath))
                {
                    if (src == null) return inputPath;
                    // 1. Eğiklik açısını hesapla (-8 ile +8 derece arası)
                    double skewAngle = DetectSkewAngle(src);

                    // 2. Eğer açı 0.4 dereceden büyükse döndür
                    Bitmap deskewed = Math.Abs(skewAngle) >= 0.4
                        ? RotateImage(src, -skewAngle)
                        : (Bitmap)src.Clone();

                    using (deskewed)
                    {
                    
                        // 3. Siyah/beyaz dış kenar boşluklarını tespit et ve kırp
                        var cropRect = DetectDocumentBounds(deskewed);
                        Bitmap cropped = cropRect.Width > 100 && cropRect.Height > 100
                            && (cropRect.Width < deskewed.Width || cropRect.Height < deskewed.Height)
                            ? Crop(deskewed, cropRect)
                            : (Bitmap)deskewed.Clone();

                        using (cropped)
                        {
                    
                            // 4. Işık ve kontrast normalizasyonu
                            var normalized = NormalizeIllumination(cropped);
                            using (normalized)
                            {
                    
                                if (!Directory.Exists(outputDir))
                                    Directory.CreateDirectory(outputDir);

                                string outputPath = Path.Combine(outputDir, $"{prefix}_{Guid.NewGuid():N}.jpg");
                                SaveHighQualityJpeg(normalized, outputPath, 95);
                                return outputPath;
                            }
                        }
                    }
                }
            }
            catch
            {
                // Ön işlemede hata oluşursa orijinal görseli koru
                return inputPath;
            }
        }

        /// <summary>
        /// Yatay projeksiyon varyansı yöntemi ile belgenin eğiklik açısını (derece) tespit eder.
        /// </summary>
        public static double DetectSkewAngle(Bitmap src)
        {
            // Hızlı hesaplama için görseli ölçekle
            int targetWidth = 600;
            int targetHeight = (int)((double)src.Height / src.Width * targetWidth);
            if (targetHeight <= 0) targetHeight = 400;

            using (var thumb = new Bitmap(targetWidth, targetHeight, PixelFormat.Format24bppRgb))
            {
                using (var g = Graphics.FromImage(thumb))
                {
                    
                    g.InterpolationMode = InterpolationMode.Bilinear;
                    g.DrawImage(src, 0, 0, targetWidth, targetHeight);
                }

                int w = thumb.Width, h = thumb.Height;
                byte[] gray = new byte[w * h];
                var d = thumb.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
                try
                {
                    
                    unsafe
                    {
                    
                        byte* p0 = (byte*)d.Scan0;
                        int idx = 0;
                        for (int y = 0; y < h; y++)
                        {
                    
                            byte* row = p0 + y * d.Stride;
                            for (int x = 0; x < w; x++)
                            {
                    
                                byte* p = row + x * 3;
                                gray[idx++] = (byte)((p[2] * 299 + p[1] * 587 + p[0] * 114) / 1000);
                            }
                        }
                    }
                }
                finally
                {
                    
                    thumb.UnlockBits(d);
                }

                // Yatay kenarları Sobel ile bul
                byte[] edges = new byte[w * h];
                for (int y = 1; y < h - 1; y++)
                {
                    
                    int yw = y * w;
                    for (int x = 1; x < w - 1; x++)
                    {
                    
                        int gy = (gray[(y + 1) * w + x - 1] + 2 * gray[(y + 1) * w + x] + gray[(y + 1) * w + x + 1])
                               - (gray[(y - 1) * w + x - 1] + 2 * gray[(y - 1) * w + x] + gray[(y - 1) * w + x + 1]);
                        edges[yw + x] = Math.Abs(gy) > 40 ? (byte)255 : (byte)0;
                    }
                }

                double bestAngle = 0.0;
                double maxVariance = -1;

                // -8 ile +8 derece arasında 0.5 derece adımlarla ara
                for (double angle = -8.0; angle <= 8.0; angle += 0.5)
                {
                    
                    double rad = angle * Math.PI / 180.0;
                    double cos = Math.Cos(rad);
                    double sin = Math.Sin(rad);

                    int[] proj = new int[h];
                    int cx = w / 2;
                    int cy = h / 2;

                    for (int y = 10; y < h - 10; y += 2)
                    {
                    
                        int yw = y * w;
                        for (int x = 10; x < w - 10; x += 2)
                        {
                    
                            if (edges[yw + x] == 255)
                            {
                    
                                int rotY = (int)(-(x - cx) * sin + (y - cy) * cos + cy);
                                if (rotY >= 0 && rotY < h)
                                    proj[rotY]++;
                            }
                        }
                    }

                    // Projeksiyon profilinin varyansını hesapla (yüksek varyans = doğru açı)
                    double mean = 0;
                    for (int i = 0; i < h; i++) mean += proj[i];
                    mean /= h;

                    double variance = 0;
                    for (int i = 0; i < h; i++)
                    {
                    
                        double diff = proj[i] - mean;
                        variance += diff * diff;
                    }

                    if (variance > maxVariance)
                    {
                    
                        maxVariance = variance;
                        bestAngle = angle;
                    }
                }

                return bestAngle;
            }
        }

        /// <summary>
        /// Görseli verilen açı kadar yüksek kaliteli bikübik filtre ile döndürür.
        /// </summary>
        public static Bitmap RotateImage(Bitmap src, double angleDegrees)
        {
            double rad = angleDegrees * Math.PI / 180.0;
            double cos = Math.Abs(Math.Cos(rad));
            double sin = Math.Abs(Math.Sin(rad));

            int newW = (int)Math.Round(src.Width * cos + src.Height * sin);
            int newH = (int)Math.Round(src.Width * sin + src.Height * cos);

            var rotated = new Bitmap(newW, newH, PixelFormat.Format24bppRgb);
            using (var g = Graphics.FromImage(rotated))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.Clear(Color.White);

                g.TranslateTransform(newW / 2.0f, newH / 2.0f);
                g.RotateTransform((float)angleDegrees);
                g.TranslateTransform(-src.Width / 2.0f, -src.Height / 2.0f);
                g.DrawImage(src, 0, 0);
            }
            return rotated;
        }

        /// <summary>
        /// Belgenin dışındaki siyah/koyu veya aşırı parlak zemin sınırlarını tespit eder.
        /// </summary>
        public static Rectangle DetectDocumentBounds(Bitmap src)
        {
            int w = src.Width, h = src.Height;
            int stepX = Math.Max(1, w / 200);
            int stepY = Math.Max(1, h / 200);

            int minX = 0, maxX = w - 1, minY = 0, maxY = h - 1;

            var d = src.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
            try
            {
                unsafe
                {
                    
                    byte* p0 = (byte*)d.Scan0;

                    // Üstten tara
                    for (int y = 0; y < h / 3; y += stepY)
                    {
                    
                        byte* row = p0 + y * d.Stride;
                        int contentPixels = 0;
                        for (int x = 0; x < w; x += stepX)
                        {
                    
                            byte* p = row + x * 3;
                            int b = p[0], g = p[1], r = p[2];
                            int lum = (r * 299 + g * 587 + b * 114) / 1000;
                            if (lum > 30 && lum < 240) contentPixels++;
                        }
                        if (contentPixels > (w / stepX) * 0.4)
                        {
                    
                            minY = Math.Max(0, y - stepY);
                            break;
                        }
                    }

                    // Alttan tara
                    for (int y = h - 1; y > h * 2 / 3; y -= stepY)
                    {
                    
                        byte* row = p0 + y * d.Stride;
                        int contentPixels = 0;
                        for (int x = 0; x < w; x += stepX)
                        {
                    
                            byte* p = row + x * 3;
                            int b = p[0], g = p[1], r = p[2];
                            int lum = (r * 299 + g * 587 + b * 114) / 1000;
                            if (lum > 30 && lum < 240) contentPixels++;
                        }
                        if (contentPixels > (w / stepX) * 0.4)
                        {
                    
                            maxY = Math.Min(h - 1, y + stepY);
                            break;
                        }
                    }

                    // Soldan tara
                    for (int x = 0; x < w / 3; x += stepX)
                    {
                    
                        int contentPixels = 0;
                        for (int y = minY; y < maxY; y += stepY)
                        {
                    
                            byte* p = p0 + y * d.Stride + x * 3;
                            int b = p[0], g = p[1], r = p[2];
                            int lum = (r * 299 + g * 587 + b * 114) / 1000;
                            if (lum > 30 && lum < 240) contentPixels++;
                        }
                        if (contentPixels > ((maxY - minY) / stepY) * 0.4)
                        {
                    
                            minX = Math.Max(0, x - stepX);
                            break;
                        }
                    }

                    // Sağdan tara
                    for (int x = w - 1; x > w * 2 / 3; x -= stepX)
                    {
                    
                        int contentPixels = 0;
                        for (int y = minY; y < maxY; y += stepY)
                        {
                    
                            byte* p = p0 + y * d.Stride + x * 3;
                            int b = p[0], g = p[1], r = p[2];
                            int lum = (r * 299 + g * 587 + b * 114) / 1000;
                            if (lum > 30 && lum < 240) contentPixels++;
                        }
                        if (contentPixels > ((maxY - minY) / stepY) * 0.4)
                        {
                    
                            maxX = Math.Min(w - 1, x + stepX);
                            break;
                        }
                    }
                }
            }
            finally
            {
                src.UnlockBits(d);
            }

            int cw = maxX - minX + 1;
            int ch = maxY - minY + 1;
            if (cw < w * 0.6 || ch < h * 0.6)
                return new Rectangle(0, 0, w, h); // Çok fazla kesiliyorsa orijinali koru

            return new Rectangle(minX, minY, cw, ch);
        }

        /// <summary>
        /// Işık dağılımını dengeler (Contrast Stretching & Gray World White Balance).
        /// </summary>
        public static Bitmap NormalizeIllumination(Bitmap src)
        {
            int w = src.Width, h = src.Height;
            var normalized = new Bitmap(w, h, PixelFormat.Format24bppRgb);

            var sData = src.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
            var dData = normalized.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format24bppRgb);

            try
            {
                unsafe
                {
                    
                    byte* sP0 = (byte*)sData.Scan0;
                    byte* dP0 = (byte*)dData.Scan0;

                    // 1. Kanal ortalamalarını hesapla
                    double sumR = 0, sumG = 0, sumB = 0;
                    int count = 0;
                    int step = Math.Max(1, (w * h) / 10000);

                    for (int y = 0; y < h; y += 3)
                    {
                    
                        byte* row = sP0 + y * sData.Stride;
                        for (int x = 0; x < w; x += 3)
                        {
                    
                            byte* p = row + x * 3;
                            sumB += p[0];
                            sumG += p[1];
                            sumR += p[2];
                            count++;
                        }
                    }

                    double avgB = sumB / count;
                    double avgG = sumG / count;
                    double avgR = sumR / count;
                    double avgGray = (avgB + avgG + avgR) / 3.0;

                    double scaleB = avgB > 10 ? avgGray / avgB : 1.0;
                    double scaleG = avgG > 10 ? avgGray / avgG : 1.0;
                    double scaleR = avgR > 10 ? avgGray / avgR : 1.0;

                    // Çok uçucu çarpanları sınırla (0.75 - 1.35)
                    scaleB = Math.Max(0.75, Math.Min(1.35, scaleB));
                    scaleG = Math.Max(0.75, Math.Min(1.35, scaleG));
                    scaleR = Math.Max(0.75, Math.Min(1.35, scaleR));

                    // 2. Beyaz dengesini ve kontrastı uygula
                    for (int y = 0; y < h; y++)
                    {
                    
                        byte* sRow = sP0 + y * sData.Stride;
                        byte* dRow = dP0 + y * dData.Stride;

                        for (int x = 0; x < w; x++)
                        {
                    
                            byte* sp = sRow + x * 3;
                            byte* dp = dRow + x * 3;

                            dp[0] = (byte)Math.Max(0, Math.Min(255, sp[0] * scaleB));
                            dp[1] = (byte)Math.Max(0, Math.Min(255, sp[1] * scaleG));
                            dp[2] = (byte)Math.Max(0, Math.Min(255, sp[2] * scaleR));
                        }
                    }
                }
            }
            finally
            {
                src.UnlockBits(sData);
                normalized.UnlockBits(dData);
            }

            return normalized;
        }

        private static Bitmap Crop(Bitmap src, Rectangle rect)
        {
            var cropped = new Bitmap(rect.Width, rect.Height, PixelFormat.Format24bppRgb);
            using (var g = Graphics.FromImage(cropped))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.DrawImage(src, new Rectangle(0, 0, rect.Width, rect.Height), rect, GraphicsUnit.Pixel);
            }
            return cropped;
        }

        private static void SaveHighQualityJpeg(Bitmap bmp, string path, long quality)
        {
            var encoder = GetEncoder(ImageFormat.Jpeg);
            using (var encParams = new EncoderParameters(1))
            {
                encParams.Param[0] = new EncoderParameter(Encoder.Quality, quality);
                bmp.Save(path, encoder, encParams);
            }
        }

        private static ImageCodecInfo GetEncoder(ImageFormat format)
        {
            var codecs = ImageCodecInfo.GetImageDecoders();
            foreach (var codec in codecs)
            {
                if (codec.FormatID == format.Guid)
                    return codec;
            }
            return null;
        }
    }
}
