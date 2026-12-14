using System;
using System.ComponentModel.DataAnnotations;

namespace Sahtecilik.Models
{
    /// <summary>Belge görüntüleme ve referans belge değişikliklerinin denetim izi.</summary>
    public class DocumentNavigationLog
    {
        public int Id { get; set; }

        [Required, StringLength(200)]
        public string UserSicil { get; set; }

        [StringLength(200)]
        public string UserName { get; set; }

        public int? FromDocumentId { get; set; }

        [StringLength(250)]
        public string FromDocumentTitle { get; set; }

        public int ToDocumentId { get; set; }

        [Required, StringLength(250)]
        public string ToDocumentTitle { get; set; }

        [Required, StringLength(100)]
        public string EventType { get; set; }

        [Required]
        public DateTime OccurredAtUtc { get; set; }

        [StringLength(300)]
        public string PagePath { get; set; }
    }
}
