using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Sahtecilik.Models
{
    public class InspectionCaseImage
    {
        public int Id { get; set; }

        [Required]
        public int InspectionCaseId { get; set; }

        [Required, StringLength(100)]
        public string LayerKey { get; set; }

        [Required, StringLength(150)]
        public string LayerName { get; set; }

        [Required, StringLength(500)]
        public string ImagePath { get; set; }

        public int Width { get; set; }
        public int Height { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.Now;

        [ForeignKey("InspectionCaseId")]
        public virtual InspectionCase InspectionCase { get; set; }
    }
}
