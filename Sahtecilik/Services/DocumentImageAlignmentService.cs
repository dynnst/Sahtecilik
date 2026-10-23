using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    /// <summary>
    /// İncelenen belge görsellerini kanal bazında referans piksel boyutuna ölçekler (en-boy hizalama).
    /// </summary>
    public sealed class AlignedImageSet : IDisposable
    {
        private readonly List<string> _tempFiles = new List<string>();

        public string SubVis { get; set; }
        public string SubUv { get; set; }
        public string SubIr { get; set; }
        public string SubWatermark { get; set; }
        public string SubMicro { get; set; }

        public bool AnyAligned { get; private set; }

        internal void RegisterTemp(string path)
        {
            if (!string.IsNullOrEmpty(path))
                _tempFiles.Add(path);
        }

        internal void MarkAligned() => AnyAligned = true;

        public void Dispose()
        {
            foreach (var f in _tempFiles)
            {
                try { if (File.Exists(f)) File.Delete(f); } catch { /* ignore */ }
            }
            _tempFiles.Clear();
        }
    }

    public static class DocumentImageAlignmentService
    {
        /// <summary>
        /// Her kanalda incelenen görseli, o kanalın referans görseliyle aynı genişlik×yüksekliğe getirir.
        /// </summary>
        public static AlignedImageSet AlignAll(
            int? sessionId,
            string refVis, string subVis,
            string refUv = null, string subUv = null,
            string refIr = null, string subIr = null,
            string refWatermark = null, string subWatermark = null,
            string refMicro = null, string subMicro = null)
        {
            var set = new AlignedImageSet();
            string workDir = GetWorkDirectory(sessionId);

            set.SubVis = AlignChannel(set, workDir, "vis", refVis, subVis);
            set.SubUv = AlignChannel(set, workDir, "uv", refUv, subUv);
            set.SubIr = AlignChannel(set, workDir, "ir", refIr, subIr);
            set.SubWatermark = AlignChannel(set, workDir, "watermark", refWatermark, subWatermark);
            set.SubMicro = AlignChannel(set, workDir, "micro", refMicro, subMicro);

            return set;
        }

        /// <summary>
        /// Referans ROI koordinatlarını orijinal incelenen görsel piksel uzayına taşır.
        /// </summary>
        public static DocumentRegion MapRegionFromReferenceToSubmitted(
            DocumentRegion region,
            int referenceWidth, int referenceHeight,
            int submittedWidth, int submittedHeight)
        {
            if (region == null || referenceWidth <= 0 || referenceHeight <= 0
                || submittedWidth <= 0 || submittedHeight <= 0)
                return region;

            if (referenceWidth == submittedWidth && referenceHeight == submittedHeight)
                return region;

            double sx = (double)submittedWidth / referenceWidth;
            double sy = (double)submittedHeight / referenceHeight;

            return new DocumentRegion
            {
                Id = region.Id,
                ReferenceDocumentId = region.ReferenceDocumentId,
                RegionType = region.RegionType,
                CustomRegionName = region.CustomRegionName,
                X = (int)Math.Round(region.X * sx),
                Y = (int)Math.Round(region.Y * sy),
                Width = Math.Max(1, (int)Math.Round(region.Width * sx)),
                Height = Math.Max(1, (int)Math.Round(region.Height * sy))
            };
        }

        /// <summary>
        /// İncelenen ROI koordinatlarını (orijinal piksel uzayı) referans hizalı uzaya taşır.
        /// </summary>
        public static DocumentRegion MapRegionToReferenceSpace(
            DocumentRegion region,
            int originalSubWidth, int originalSubHeight,
            int referenceWidth, int referenceHeight)
        {
            if (region == null || originalSubWidth <= 0 || originalSubHeight <= 0
                || referenceWidth <= 0 || referenceHeight <= 0)
                return region;

            if (originalSubWidth == referenceWidth && originalSubHeight == referenceHeight)
                return region;

            double sx = (double)referenceWidth / originalSubWidth;
            double sy = (double)referenceHeight / originalSubHeight;

            return new DocumentRegion
            {
                Id = region.Id,
                ReferenceDocumentId = region.ReferenceDocumentId,
                RegionType = region.RegionType,
                CustomRegionName = region.CustomRegionName,
                X = (int)Math.Round(region.X * sx),
                Y = (int)Math.Round(region.Y * sy),
                Width = Math.Max(1, (int)Math.Round(region.Width * sx)),
                Height = Math.Max(1, (int)Math.Round(region.Height * sy))
            };
        }

        public static void GetImageSize(string path, out int width, out int height)
        {
            width = 0;
            height = 0;
            if (string.IsNullOrEmpty(path) || !File.Exists(path)) return;
            using (var bmp = ProtectedReferenceImageService.LoadBitmapSafe(path))
            {
                if (bmp != null) width = bmp.Width;
                if (bmp != null) height = bmp.Height;
            }
        }

        private static string AlignChannel(AlignedImageSet set, string workDir, string key, string refPath, string subPath)
        {
            if (string.IsNullOrEmpty(subPath) || !File.Exists(subPath))
                return subPath;

            if (string.IsNullOrEmpty(refPath) || !File.Exists(refPath))
                return subPath;

            Bitmap refBmp = null, subBmp = null;
            try
            {
                refBmp = ProtectedReferenceImageService.LoadBitmapSafe(refPath);
                subBmp = ProtectedReferenceImageService.LoadBitmapSafe(subPath);
                if (refBmp == null || subBmp == null) return subPath;

                if (refBmp.Width == subBmp.Width && refBmp.Height == subBmp.Height)
                    return subPath;

                using (var aligned = ResizeToReference(subBmp, refBmp.Width, refBmp.Height, refBmp.HorizontalResolution, refBmp.VerticalResolution))
                {
                    string ext = Path.GetExtension(subPath);
                    if (string.IsNullOrEmpty(ext)) ext = ".png";
                    string outPath = Path.Combine(workDir, "aligned_" + key + ext);
                    aligned.Save(outPath, ChooseFormat(ext));
                    set.RegisterTemp(outPath);
                    set.MarkAligned();
                    return outPath;
                }
            }
            finally
            {
                refBmp?.Dispose();
                subBmp?.Dispose();
            }
        }

        private static Bitmap ResizeToReference(Bitmap source, int targetW, int targetH, float dpiX, float dpiY)
        {
            var bmp = new Bitmap(targetW, targetH, PixelFormat.Format24bppRgb);
            bmp.SetResolution(dpiX > 0 ? dpiX : source.HorizontalResolution,
                dpiY > 0 ? dpiY : source.VerticalResolution);

            using (var g = Graphics.FromImage(bmp))
            {
                g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                g.PixelOffsetMode = PixelOffsetMode.HighQuality;
                g.CompositingQuality = CompositingQuality.HighQuality;
                g.DrawImage(source, 0, 0, targetW, targetH);
            }
            return bmp;
        }

        private static ImageFormat ChooseFormat(string ext)
        {
            switch ((ext ?? "").ToLowerInvariant())
            {
                case ".png": return ImageFormat.Png;
                case ".gif": return ImageFormat.Gif;
                case ".bmp": return ImageFormat.Bmp;
                default: return ImageFormat.Jpeg;
            }
        }

        private static string GetWorkDirectory(int? sessionId)
        {
            string root = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "App_Data", "aligned");
            string dir = Path.Combine(root, sessionId.HasValue ? sessionId.Value.ToString() : Guid.NewGuid().ToString("N"));
            Directory.CreateDirectory(dir);
            return dir;
        }
    }
}
