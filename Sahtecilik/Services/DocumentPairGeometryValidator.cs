using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Web;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Boyut bilgisini kaydeder; eksik dosyalar hariç boyut farkı hata değil uyarıdır (hizalama ile giderilir).
    /// </summary>
    public static class DocumentPairGeometryValidator
    {
        public const float DpiTolerance = 1.0f;

        public static DocumentGeometryValidation DescribeFromPaths(
            string refVis, string subVis,
            string refUv = null, string subUv = null,
            string refIr = null, string subIr = null,
            string refWatermark = null, string subWatermark = null,
            string refMicro = null, string subMicro = null,
            bool autoAligned = false)
        {
            var result = new DocumentGeometryValidation { IsValid = true, AutoAligned = autoAligned };

            if (string.IsNullOrEmpty(refVis) || !File.Exists(refVis))
            {
                result.IsValid = false;
                result.Errors.Add("Referans görünür (VIS) görseli tanımlı değil.");
                return result;
            }

            if (string.IsNullOrEmpty(subVis) || !File.Exists(subVis))
            {
                result.IsValid = false;
                result.Errors.Add("İncelenen görünür (VIS) görseli yüklenmemiş.");
                return result;
            }

            RecordPair(result, "vis", "Görünür (VIS)", refVis, subVis, required: true);
            RecordPair(result, "uv", "UV", refUv, subUv, required: false);
            RecordPair(result, "ir", "IR", refIr, subIr, required: false);
            RecordPair(result, "watermark", "Filigran", refWatermark, subWatermark, required: false);
            RecordPair(result, "micro", "Mikrobaskı", refMicro, subMicro, required: false);

            result.IsValid = result.Errors.Count == 0;
            return result;
        }

        /// <summary>
        /// İnceleme oluşturma: yalnızca zorunlu dosya ve referans katmanı varlığı kontrol edilir.
        /// </summary>
        public static DocumentGeometryValidation ValidateUploads(
            ReferenceDocument refDoc,
            Func<string, string> mapRefPath,
            HttpPostedFileBase subVis,
            HttpPostedFileBase subUv,
            HttpPostedFileBase subIr,
            HttpPostedFileBase subWatermark,
            HttpPostedFileBase subMicro,
            bool hasVisBase64 = false,
            bool hasUvBase64 = false,
            bool hasIrBase64 = false)
        {
            var result = new DocumentGeometryValidation { IsValid = true };

            string refVis = mapRefPath(refDoc?.VisibleImagePath);
            if (string.IsNullOrEmpty(refVis) || !File.Exists(refVis))
            {
                result.IsValid = false;
                result.Errors.Add("Seçilen referans belgede görünür (VIS) görseli yok.");
                return result;
            }

            if ((subVis == null || subVis.ContentLength <= 0) && !hasVisBase64)
            {
                result.IsValid = false;
                result.Errors.Add("İncelenecek görünür (VIS) görseli zorunludur.");
                return result;
            }

            bool hasUv = (subUv != null && subUv.ContentLength > 0) || hasUvBase64;
            if (hasUv && string.IsNullOrEmpty(mapRefPath(refDoc?.UvImagePath)))
                result.Warnings.Add("İncelenen belgeden UV görseli alındı ancak referans belgede UV katmanı bulunmadığından UV karşılaştırması atlanacak.");
            bool hasIr = (subIr != null && subIr.ContentLength > 0) || hasIrBase64;
            if (hasIr && string.IsNullOrEmpty(mapRefPath(refDoc?.IrImagePath)))
                result.Warnings.Add("İncelenen belgeden IR görseli alındı ancak referans belgede IR katmanı bulunmadığından IR karşılaştırması atlanacak.");
            if (subWatermark != null && subWatermark.ContentLength > 0 && string.IsNullOrEmpty(mapRefPath(refDoc?.WatermarkImagePath)))
                result.Warnings.Add("İncelenen belgeden Filigran görseli alındı ancak referans belgede filigran katmanı yok.");
            if (subMicro != null && subMicro.ContentLength > 0 && string.IsNullOrEmpty(mapRefPath(refDoc?.MicroPrintImagePath)))
                result.Warnings.Add("İncelenen belgeden Mikrobaskı görseli alındı ancak referans belgede mikrobaskı katmanı yok.");

            result.Warnings.Add("Farklı piksel boyutları kabul edilir; analiz sırasında görseller referansa göre otomatik hizalanır.");
            result.IsValid = result.Errors.Count == 0;
            return result;
        }

        private static void RecordPair(
            DocumentGeometryValidation result,
            string key, string label,
            string refPath, string subPath,
            bool required)
        {
            bool refOk = !string.IsNullOrEmpty(refPath) && File.Exists(refPath);
            bool subOk = !string.IsNullOrEmpty(subPath) && File.Exists(subPath);

            if (!subOk)
            {
                if (required)
                    result.Errors.Add($"{label} görseli eksik.");
                return;
            }

            if (!refOk)
            {
                if (required)
                    result.Errors.Add($"{label} yüklendi ancak referans belgede bu katman tanımlı değil.");
                else
                    result.Warnings.Add($"{label} yüklendi ancak referans belgede bu katman tanımlı değil; ilgili katman analizi atlandı.");
                return;
            }

            using (var r = LoadBitmap(refPath))
            using (var s = LoadBitmap(subPath))
            {
                if (r == null || s == null)
                {
                    result.Errors.Add($"{label} görsellerinden biri okunamadı.");
                    return;
                }

                var check = BuildCheck(key, label, r, s);
                result.Channels.Add(check);

                if (!check.DimensionsMatch && !result.AutoAligned)
                {
                    result.Warnings.Add(
                        $"{label}: orijinal boyut farkı — referans {r.Width}×{r.Height}, incelenen {s.Width}×{s.Height} (analizde hizalanacak).");
                }
                else if (check.AlignmentApplied)
                {
                    result.Warnings.Add(
                        $"{label}: {s.Width}×{s.Height} → {check.AlignedWidth}×{check.AlignedHeight} referans boyutuna ölçeklendi.");
                }
            }
        }

        internal static ChannelGeometryCheck BuildCheck(string key, string label, Bitmap refBmp, Bitmap subBmp, bool aligned = false)
        {
            bool dim = refBmp.Width == subBmp.Width && refBmp.Height == subBmp.Height;
            bool dpi = DpiMatches(refBmp.HorizontalResolution, subBmp.HorizontalResolution)
                       && DpiMatches(refBmp.VerticalResolution, subBmp.VerticalResolution);
            return new ChannelGeometryCheck
            {
                ChannelKey = key,
                ChannelLabel = label,
                ReferencePresent = true,
                SubmittedPresent = true,
                ReferenceWidth = refBmp.Width,
                ReferenceHeight = refBmp.Height,
                SubmittedWidth = subBmp.Width,
                SubmittedHeight = subBmp.Height,
                AlignedWidth = refBmp.Width,
                AlignedHeight = refBmp.Height,
                ReferenceDpiX = refBmp.HorizontalResolution,
                ReferenceDpiY = refBmp.VerticalResolution,
                SubmittedDpiX = subBmp.HorizontalResolution,
                SubmittedDpiY = subBmp.VerticalResolution,
                DimensionsMatch = dim,
                ResolutionMatch = dpi,
                AlignmentApplied = aligned || !dim
            };
        }

        private static bool DpiMatches(float a, float b) => Math.Abs(a - b) <= DpiTolerance;

        private static Bitmap LoadBitmap(string path)
        {
            try { return new Bitmap(path); }
            catch { return null; }
        }
    }
}
