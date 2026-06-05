using System.Collections.Generic;
using System.Linq;

namespace Sahtecilik.Models
{
    /// <summary>
    /// Referans ile incelenen görsellerin boyut bilgisi (analiz öncesi / hizalama sonrası).
    /// </summary>
    public class DocumentGeometryValidation
    {
        public bool IsValid { get; set; } = true;
        public bool AutoAligned { get; set; }
        public List<string> Errors { get; set; } = new List<string>();
        public List<string> Warnings { get; set; } = new List<string>();
        public List<ChannelGeometryCheck> Channels { get; set; } = new List<ChannelGeometryCheck>();

        public string Summary
        {
            get
            {
                if (!IsValid)
                    return Errors.Any() ? string.Join(" ", Errors) : "Analiz için gerekli görseller eksik.";
                if (AutoAligned)
                    return "İncelenen görseller referans boyutuna otomatik hizalandı; analiz hizalı görseller üzerinde yapıldı.";
                if (Warnings.Any())
                    return string.Join(" ", Warnings);
                return "Görseller referansla aynı piksel boyutunda (hizalama gerekmedi).";
            }
        }
    }

    public class ChannelGeometryCheck
    {
        public string ChannelKey { get; set; }
        public string ChannelLabel { get; set; }
        public bool ReferencePresent { get; set; }
        public bool SubmittedPresent { get; set; }
        public int ReferenceWidth { get; set; }
        public int ReferenceHeight { get; set; }
        public int SubmittedWidth { get; set; }
        public int SubmittedHeight { get; set; }
        public int AlignedWidth { get; set; }
        public int AlignedHeight { get; set; }
        public float ReferenceDpiX { get; set; }
        public float ReferenceDpiY { get; set; }
        public float SubmittedDpiX { get; set; }
        public float SubmittedDpiY { get; set; }
        public bool DimensionsMatch { get; set; }
        public bool ResolutionMatch { get; set; }
        public bool AlignmentApplied { get; set; }
    }
}
