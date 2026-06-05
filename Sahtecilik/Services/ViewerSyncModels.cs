using System;
using System.Collections.Generic;

namespace Sahtecilik.Services
{
    // ─────────────────────────────────────────────────────────────────────
    //  COORDINATE TRANSFORM
    // ─────────────────────────────────────────────────────────────────────
    public sealed class AffineTransform2D
    {
        public double Scale { get; private set; } = 1.0;
        public double TransX { get; private set; } = 0.0;
        public double TransY { get; private set; } = 0.0;

        public AffineTransform2D() { }
        public AffineTransform2D(double scale, double tx, double ty) { Scale = scale; TransX = tx; TransY = ty; }

        public AffineTransform2D Zoom(double factor, double cx, double cy)
        {
            double newScale = Math.Max(0.05, Math.Min(40.0, Scale * factor));
            double ratio = newScale / Scale;
            return new AffineTransform2D(newScale, cx - (cx - TransX) * ratio, cy - (cy - TransY) * ratio);
        }

        public AffineTransform2D Pan(double dx, double dy) => new AffineTransform2D(Scale, TransX + dx, TransY + dy);
        public static AffineTransform2D FitToView(double imgW, double imgH, double vpW, double vpH)
        {
            if (imgW <= 0 || imgH <= 0 || vpW <= 0 || vpH <= 0) return new AffineTransform2D(1, 0, 0);
            double s = Math.Min(vpW / imgW, vpH / imgH);
            double tx = (vpW - imgW * s) / 2.0;
            double ty = (vpH - imgH * s) / 2.0;
            return new AffineTransform2D(s, tx, ty);
        }

        public (double X, double Y) ImageToScreen(double ix, double iy) => (ix * Scale + TransX, iy * Scale + TransY);
        public (double X, double Y) ScreenToImage(double sx, double sy) => ((sx - TransX) / Scale, (sy - TransY) / Scale);
        public (double X, double Y, double W, double H) NormToScreen(double nx, double ny, double nw, double nh, double imgW, double imgH)
        {
            var tl = ImageToScreen(nx * imgW, ny * imgH);
            var br = ImageToScreen((nx + nw) * imgW, (ny + nh) * imgH);
            return (tl.X, tl.Y, br.X - tl.X, br.Y - tl.Y);
        }
        public (double NX, double NY, double NW, double NH) ScreenToNorm(double sx, double sy, double sw, double sh, double imgW, double imgH)
        {
            var tl = ScreenToImage(sx, sy);
            var br = ScreenToImage(sx + sw, sy + sh);
            return (Math.Max(0, tl.X / imgW), Math.Max(0, tl.Y / imgH), Math.Min(1, (br.X - tl.X) / imgW), Math.Min(1, (br.Y - tl.Y) / imgH));
        }
        public string ToCssTransform() => $"translate({TransX:F2}px,{TransY:F2}px) scale({Scale:F4})";
        public TransformDto ToDto() => new TransformDto { Scale = Scale, TransX = TransX, TransY = TransY };
    }

    public class TransformDto { public double Scale { get; set; } public double TransX { get; set; } public double TransY { get; set; } }

    // ─────────────────────────────────────────────────────────────────────
    //  VIEWER STATE
    // ─────────────────────────────────────────────────────────────────────
    public enum ViewerLayerId { VIS, UV, IR, Watermark, Micro }
    public enum CompareMode { Normal, Slider, Blink, Opacity, Diff }

    public sealed class SharedViewState
    {
        public AffineTransform2D Transform { get; }
        public ViewerLayerId ActiveLayer { get; }
        public CompareMode Mode { get; }
        public ViewerLayerId LayerB { get; }
        public bool SyncLocked { get; }
        public NormRect SelectedRegion { get; }

        public SharedViewState(AffineTransform2D transform = null, ViewerLayerId activeLayer = ViewerLayerId.VIS,
            CompareMode mode = CompareMode.Normal, ViewerLayerId layerB = ViewerLayerId.UV, bool syncLocked = true, NormRect selectedRegion = null)
        {
            Transform = transform ?? new AffineTransform2D();
            ActiveLayer = activeLayer;
            Mode = mode;
            LayerB = layerB;
            SyncLocked = syncLocked;
            SelectedRegion = selectedRegion;
        }

        public SharedViewState WithTransform(AffineTransform2D t) => new SharedViewState(t, ActiveLayer, Mode, LayerB, SyncLocked, SelectedRegion);
        public SharedViewState WithActiveLayer(ViewerLayerId l) => new SharedViewState(Transform, l, Mode, LayerB, SyncLocked, SelectedRegion);
        public SharedViewState WithMode(CompareMode m) => new SharedViewState(Transform, ActiveLayer, m, LayerB, SyncLocked, SelectedRegion);
        public SharedViewState WithLayerB(ViewerLayerId l) => new SharedViewState(Transform, ActiveLayer, Mode, l, SyncLocked, SelectedRegion);
        public SharedViewState WithSyncLocked(bool v) => new SharedViewState(Transform, ActiveLayer, Mode, LayerB, v, SelectedRegion);
        public SharedViewState WithSelectedRegion(NormRect r) => new SharedViewState(Transform, ActiveLayer, Mode, LayerB, SyncLocked, r);
    }

    public sealed class NormRect
    {
        public double NX { get; set; }
        public double NY { get; set; }
        public double NW { get; set; }
        public double NH { get; set; }
        public NormRect() { }
        public NormRect(double nx, double ny, double nw, double nh) { NX = nx; NY = ny; NW = nw; NH = nh; }
        public bool IsValid => NW > 0 && NH > 0;
    }

    public sealed class NormPoint
    {
        public double X { get; set; }
        public double Y { get; set; }
        public NormPoint() { }
        public NormPoint(double x, double y) { X = x; Y = y; }
    }

    // ─────────────────────────────────────────────────────────────────────
    //  ADVANCED ANNOTATION
    // ─────────────────────────────────────────────────────────────────────
    public enum AnnotationType { Rectangle, Polygon, Arrow, Freehand, TextNote, Highlight }
    public enum RiskLevel { Low, Medium, High }
    public enum AnnotationCategory { Forgery, Suspicious, Normal, Review }

    public sealed class AdvancedAnnotation
    {
        public string Id { get; set; } = Guid.NewGuid().ToString("N");
        public string SessionId { get; set; }
        public string LayerId { get; set; }
        public bool MirroredToAll { get; set; }
        public NormRect Bounds { get; set; }
        public List<NormPoint> Points { get; set; } = new List<NormPoint>();
        public AnnotationType Type { get; set; }
        public RiskLevel Risk { get; set; }
        public AnnotationCategory Category { get; set; }
        public string Label { get; set; }
        public string Description { get; set; }
        public string CreatedBy { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public bool IsLocked { get; set; }
        public int ZOrder { get; set; }
    }
}