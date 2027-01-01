using System;
using System.ComponentModel.DataAnnotations;

namespace Sahtecilik.Models
{
    /// <summary>
    /// Anasayfa duyuru slider kaydı. Yayınlanan kayıtlar ziyaretçiye, tümü yöneticiye görünür.
    /// </summary>
    public class HomeSlide
    {
        public int Id { get; set; }

        [Required, StringLength(160)]
        public string Title { get; set; }

        [Required, StringLength(500)]
        public string Summary { get; set; }

        [StringLength(4000)]
        public string Body { get; set; }

        [StringLength(500)]
        public string ImagePath { get; set; }

        [StringLength(500)]
        public string LinkUrl { get; set; }

        public bool IsPublished { get; set; }

        public int SortOrder { get; set; }

        public DateTime PublishedAt { get; set; }

        public DateTime CreatedAt { get; set; }

        [StringLength(120)]
        public string CreatedBy { get; set; }
    }
}
