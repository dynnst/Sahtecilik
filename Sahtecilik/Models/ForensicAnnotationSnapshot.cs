using System;
using System.ComponentModel.DataAnnotations;

namespace Sahtecilik.Models
{
    public class ForensicAnnotationSnapshot
    {
        public int Id { get; set; }
        public int InspectionId { get; set; }

        [Required, StringLength(200)]
        public string UserSicil { get; set; }

        [Required, StringLength(200)]
        public string SessionId { get; set; }

        [Required]
        public string PayloadJson { get; set; }

        public DateTime UpdatedAtUtc { get; set; }
    }
}
