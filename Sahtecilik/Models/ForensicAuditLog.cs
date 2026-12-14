using System;
using System.ComponentModel.DataAnnotations;

namespace Sahtecilik.Models
{
    public class ForensicAuditLog
    {
        public int Id { get; set; }
        public int InspectionId { get; set; }

        [Required, StringLength(200)]
        public string UserSicil { get; set; }

        [Required, StringLength(200)]
        public string SessionId { get; set; }

        [Required, StringLength(50)]
        public string EventType { get; set; }

        [StringLength(250)]
        public string DocumentRef { get; set; }

        [StringLength(1000)]
        public string Details { get; set; }

        public DateTime OccurredAtUtc { get; set; }
    }
}
