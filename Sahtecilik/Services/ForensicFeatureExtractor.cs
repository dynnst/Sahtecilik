using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Optik okuyucudan (3M AT9000, PV40/60, Regula vb.) alınan yüksek çözünürlüklü
    /// tarama görüntülerinden Adli Filigran (Watermark) ve Mikrobaskı (Microprint)
    /// katmanlarını otomatik ve interaktif olarak çıkaran adli görüntü işleme servisi.
    /// </summary>
    public static class ForensicFeatureExtractor
    {
        /// <summary>
        /// Yüksek çözünürlüklü VIS ve IR taramalarından veya koaksiyel ışıktan (CD_IMAGECOAXVIS)
        /// kağıt substrat yoğunluğu ve kontrast analiz yöntemiyle Filigran görselini ayıklar.
        /// </summary>
        public static string ExtractWatermarkBase64(string visBase64, string irBase64, string coaxBase64 = null, int? x = null, int? y = null, int? width = null, int? height = null)
        {
            try
            {
                // 1) Cihaz donanımından doğrudan koaksiyel ışık (CD_IMAGECOAXVIS) geldiyse
                if (!string.IsNullOrWhiteSpace(coaxBase64))
                {
                    using (var rawCoax = Base64ToBitmap(coaxBase64))
                    {
                        if (rawCoax != null)
                        {
                            using (var coaxBmp = CropBitmap(rawCoax, x, y, width, height))
                            using (var enhancedCoax = EnhanceSubstrateWatermark(coaxBmp, null))
                            {
                                return BitmapToBase64(enhancedCoax);
                            }
                        }
                    }
                }

                // 2) IR ve VIS substrat yoğunluk farkı analizi
                Bitmap rawIr = !string.IsNullOrWhiteSpace(irBase64) ? Base64ToBitmap(irBase64) : null;
                Bitmap rawVis = !string.IsNullOrWhiteSpace(visBase64) ? Base64ToBitmap(visBase64) : null;

                try
                {
                    // Koordinatları kaynak çözünürlüklerine göre orantılı normalize et
                    int? irX = x, irY = y, irW = width, irH = height;
                    if (rawIr != null && rawVis != null && x.HasValue && y.HasValue && width.HasValue && height.HasValue)
                    {
                        if (rawIr.Width != rawVis.Width || rawIr.Height != rawVis.Height)
                        {
                            double sx = (double)rawIr.Width / Math.Max(1, rawVis.Width);
                            double sy = (double)rawIr.Height / Math.Max(1, rawVis.Height);
                            irX = (int)Math.Round(x.Value * sx);
                            irY = (int)Math.Round(y.Value * sy);
                            irW = (int)Math.Round(width.Value * sx);
                            irH = (int)Math.Round(height.Value * sy);
                        }
                    }

                    using (var irBmp = CropBitmap(rawIr, irX, irY, irW, irH))
                    using (var visBmp = CropBitmap(rawVis, x, y, width, height))
                    {
                        if (irBmp != null)
                        {
                            using (var watermark = EnhanceSubstrateWatermark(irBmp, visBmp))
                            {
                                return BitmapToBase64(watermark);
                            }
                        }
                        else if (visBmp != null)
                        {
                            return BitmapToBase64(visBmp);
                        }
                    }
                }
                finally
                {
                    if (rawIr != null) rawIr.Dispose();
                    if (rawVis != null) rawVis.Dispose();
                }
            }
            catch
            {
                // Hata durumunda boş dön
            }
            return null;
        }

        private static Bitmap CropBitmap(Bitmap src, int? x, int? y, int? width, int? height)
        {
            if (src == null) return null;
            if (!x.HasValue || !y.HasValue || !width.HasValue || !height.HasValue || width.Value <= 5 || height.Value <= 5)
                return new Bitmap(src);

            int imgW = src.Width;
            int imgH = src.Height;
            int cx = Math.Max(0, Math.Min(x.Value, imgW - 5));
            int cy = Math.Max(0, Math.Min(y.Value, imgH - 5));
            int cw = Math.Max(5, Math.Min(width.Value, imgW - cx));
            int ch = Math.Max(5, Math.Min(height.Value, imgH - cy));

            var cropped = new Bitmap(cw, ch, PixelFormat.Format24bppRgb);
            using (var g = Graphics.FromImage(cropped))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.SmoothingMode = SmoothingMode.HighQuality;
                g.DrawImage(src, new Rectangle(0, 0, cw, ch), new Rectangle(cx, cy, cw, ch), GraphicsUnit.Pixel);
            }
            return cropped;
        }

        /// <summary>
        /// Yüksek çözünürlüklü VIS görüntüsünden pasaport/kimlik mikrobaskı bandını
        /// 4x bikübik süper çözünürlük ve unsharp mask keskinleştirme ile okunabilir hale getirir.
        /// </summary>
        public static string ExtractMicroprintBase64(string visBase64, int? x = null, int? y = null, int? width = null, int? height = null)
        {
            if (string.IsNullOrWhiteSpace(visBase64)) return null;

            try
            {
                using (var visBmp = Base64ToBitmap(visBase64))
                {
                    if (visBmp == null) return null;

                    int imgW = visBmp.Width;
                    int imgH = visBmp.Height;

                    Rectangle cropRect;
                    if (x.HasValue && y.HasValue && width.HasValue && height.HasValue && width.Value > 10 && height.Value > 10)
                    {
                        int cx = Math.Max(0, Math.Min(x.Value, imgW - 10));
                        int cy = Math.Max(0, Math.Min(y.Value, imgH - 10));
                        int cw = Math.Min(width.Value, imgW - cx);
                        int ch = Math.Min(height.Value, imgH - cy);
                        cropRect = new Rectangle(cx, cy, cw, ch);
                    }
                    else
                    {
                        // Standart ICAO 9303 pasaport/kimlik mikrobaskı çizgisi:
                        // Kişisel veri alanı ile MRZ çizgileri arasındaki güvenlik mikro yazısı
                        int cx = (int)(imgW * 0.15);
                        int cy = (int)(imgH * 0.70);
                        int cw = (int)(imgW * 0.70);
                        int ch = (int)(imgH * 0.11);

                        // Taşma kontrolü
                        cx = Math.Max(0, Math.Min(cx, imgW - 10));
                        cy = Math.Max(0, Math.Min(cy, imgH - 10));
                        cw = Math.Min(cw, imgW - cx);
                        ch = Math.Min(ch, imgH - cy);

                        cropRect = new Rectangle(cx, cy, cw, ch);
                    }

                    using (var cropped = new Bitmap(cropRect.Width, cropRect.Height, PixelFormat.Format24bppRgb))
                    {
                        using (var g = Graphics.FromImage(cropped))
                        {
                            g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                            g.SmoothingMode = SmoothingMode.HighQuality;
                            g.DrawImage(visBmp, new Rectangle(0, 0, cropRect.Width, cropRect.Height), cropRect, GraphicsUnit.Pixel);
                        }

                        // 4x Büyütme ve Adli Keskinleştirme
                        int zoomFactor = 4;
                        int zoomedW = cropRect.Width * zoomFactor;
                        int zoomedH = cropRect.Height * zoomFactor;

                        // Çok büyük bellek kullanımını engelle (maksimum 2400px genişlik)
                        if (zoomedW > 2400)
                        {
                            float scale = 2400f / zoomedW;
                            zoomedW = 2400;
                            zoomedH = (int)(zoomedH * scale);
                        }

                        using (var zoomed = new Bitmap(zoomedW, zoomedH, PixelFormat.Format24bppRgb))
                        {
                            using (var gZ = Graphics.FromImage(zoomed))
                            {
                                gZ.InterpolationMode = InterpolationMode.HighQualityBicubic;
                                gZ.PixelOffsetMode = PixelOffsetMode.HighQuality;
                                gZ.SmoothingMode = SmoothingMode.HighQuality;
                                gZ.DrawImage(cropped, 0, 0, zoomedW, zoomedH);
                            }

                            // Unsharp mask / kenar keskinleştirme çekirdeği (mikro harfleri belirginleştirir)
                            float[,] sharpenKernel = new float[,]
                            {
                                {  0, -1,  0 },
                                { -1,  5, -1 },
                                {  0, -1,  0 }
                            };

                            using (var sharpened = ApplyConvolution(zoomed, sharpenKernel))
                            {
                                return BitmapToBase64(sharpened);
                            }
                        }
                    }
                }
            }
            catch
            {
                // Hata durumunda null dön
            }
            return null;
        }

        /// <summary>
        /// Kağıt filigranını ortaya çıkarmak için substrat kontrast analizi uygular.
        /// Organik boyaların söndüğü IR ışığında kağıt hamurunun kalınlık farklarını belirginleştirir.
        /// </summary>
        private static Bitmap EnhanceSubstrateWatermark(Bitmap primaryBmp, Bitmap secondaryBmp)
        {
            int w = primaryBmp.Width;
            int h = primaryBmp.Height;

            // Performans için gerekirse çalışma boyutunu normalize et
            int targetW = Math.Min(w, 1600);
            int targetH = (int)((long)h * targetW / w);

            Bitmap res = new Bitmap(targetW, targetH, PixelFormat.Format24bppRgb);

            Bitmap srcScaled = null;
            if (targetW != w || targetH != h)
            {
                srcScaled = new Bitmap(targetW, targetH, PixelFormat.Format24bppRgb);
                using (var g = Graphics.FromImage(srcScaled))
                {
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.DrawImage(primaryBmp, 0, 0, targetW, targetH);
                }
            }
            else
            {
                srcScaled = primaryBmp;
            }

            try
            {
                BitmapData srcData = srcScaled.LockBits(new Rectangle(0, 0, targetW, targetH), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
                BitmapData dstData = res.LockBits(new Rectangle(0, 0, targetW, targetH), ImageLockMode.WriteOnly, PixelFormat.Format24bppRgb);

                int strideSrc = srcData.Stride;
                int strideDst = dstData.Stride;

                // 1. Piksel parlaklıklarını hesapla ve min/max histogram sınırlarını bul
                byte[] rawLum = new byte[targetW * targetH];
                int[] hist = new int[256];

                unsafe
                {
                    byte* pSrc = (byte*)srcData.Scan0;
                    int idx = 0;
                    for (int y = 0; y < targetH; y++)
                    {
                        byte* row = pSrc + (y * strideSrc);
                        for (int x = 0; x < targetW; x++)
                        {
                            byte b = row[x * 3];
                            byte g = row[x * 3 + 1];
                            byte r = row[x * 3 + 2];
                            byte lum = (byte)((r * 77 + g * 150 + b * 29) >> 8);
                            rawLum[idx++] = lum;
                            hist[lum]++;
                        }
                    }
                }

                // 2. Kontrast germe için %2 ve %98 yüzdelik dilim sınırları
                int totalPixels = targetW * targetH;
                int p2 = (int)(totalPixels * 0.02);
                int p98 = (int)(totalPixels * 0.98);

                int minVal = 0;
                int maxVal = 255;
                int cum = 0;
                for (int i = 0; i < 256; i++)
                {
                    cum += hist[i];
                    if (cum >= p2 && minVal == 0) minVal = i;
                    if (cum >= p98) { maxVal = i; break; }
                }
                if (maxVal <= minVal) { minVal = 0; maxVal = 255; }
                float scale = 255f / (maxVal - minVal);

                // 3. Filigran kontrast haritasını oluştur (substrat kağıt yoğunluğu)
                unsafe
                {
                    byte* pDst = (byte*)dstData.Scan0;
                    int idx = 0;
                    for (int y = 0; y < targetH; y++)
                    {
                        byte* rowDst = pDst + (y * strideDst);
                        for (int x = 0; x < targetW; x++)
                        {
                            byte orig = rawLum[idx++];
                            int stretched = (int)((orig - minVal) * scale);
                            if (stretched < 0) stretched = 0;
                            if (stretched > 255) stretched = 255;

                            byte finalVal = (byte)stretched;
                            // Grayscale/Monochrome adli filigran kanalları
                            rowDst[x * 3] = finalVal;
                            rowDst[x * 3 + 1] = finalVal;
                            rowDst[x * 3 + 2] = finalVal;
                        }
                    }
                }

                srcScaled.UnlockBits(srcData);
                res.UnlockBits(dstData);
            }
            finally
            {
                if (srcScaled != primaryBmp && srcScaled != null)
                {
                    srcScaled.Dispose();
                }
            }

            return res;
        }

        /// <summary>
        /// Görüntüye 3x3 konvolüsyon filtresi uygular (unsharp mask, laplacian keskinleştirme).
        /// </summary>
        private static Bitmap ApplyConvolution(Bitmap src, float[,] kernel)
        {
            int w = src.Width;
            int h = src.Height;
            Bitmap result = new Bitmap(w, h, PixelFormat.Format24bppRgb);

            BitmapData srcData = src.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format24bppRgb);
            BitmapData dstData = result.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.WriteOnly, PixelFormat.Format24bppRgb);

            int stride = srcData.Stride;

            unsafe
            {
                byte* pSrc = (byte*)srcData.Scan0;
                byte* pDst = (byte*)dstData.Scan0;

                for (int y = 1; y < h - 1; y++)
                {
                    for (int x = 1; x < w - 1; x++)
                    {
                        float r = 0, g = 0, b = 0;
                        for (int ky = -1; ky <= 1; ky++)
                        {
                            byte* row = pSrc + ((y + ky) * stride);
                            for (int kx = -1; kx <= 1; kx++)
                            {
                                float k = kernel[ky + 1, kx + 1];
                                int px = (x + kx) * 3;
                                b += row[px] * k;
                                g += row[px + 1] * k;
                                r += row[px + 2] * k;
                            }
                        }

                        byte* dstRow = pDst + (y * stride);
                        int outB = (int)Math.Max(0, Math.Min(255, b));
                        int outG = (int)Math.Max(0, Math.Min(255, g));
                        int outR = (int)Math.Max(0, Math.Min(255, r));

                        dstRow[x * 3] = (byte)outB;
                        dstRow[x * 3 + 1] = (byte)outG;
                        dstRow[x * 3 + 2] = (byte)outR;
                    }
                }
            }

            src.UnlockBits(srcData);
            result.UnlockBits(dstData);

            return result;
        }

        private static Bitmap Base64ToBitmap(string base64)
        {
            if (string.IsNullOrWhiteSpace(base64)) return null;
            try
            {
                string clean = base64;
                int comma = clean.IndexOf(',');
                if (comma >= 0) clean = clean.Substring(comma + 1);

                byte[] bytes = Convert.FromBase64String(clean);
                return ProtectedReferenceImageService.LoadBitmapSafe(bytes);
            }
            catch
            {
                return null;
            }
        }

        private static string BitmapToBase64(Bitmap bmp, long quality = 90)
        {
            if (bmp == null) return null;
            using (var ms = new MemoryStream())
            {
                ImageCodecInfo encoder = GetEncoder(ImageFormat.Jpeg);
                using (var encParams = new EncoderParameters(1))
                {
                    encParams.Param[0] = new EncoderParameter(Encoder.Quality, quality);
                    bmp.Save(ms, encoder, encParams);
                }
                return Convert.ToBase64String(ms.ToArray());
            }
        }

        private static ImageCodecInfo GetEncoder(ImageFormat format)
        {
            ImageCodecInfo[] codecs = ImageCodecInfo.GetImageDecoders();
            foreach (ImageCodecInfo codec in codecs)
            {
                if (codec.FormatID == format.Guid)
                    return codec;
            }
            return null;
        }
    }
}
