using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Sahtecilik.Models
{
    [Table("E_Token")]
    public class E_Token
    {
        [Key]
        public int fldId { get; set; }
        public int? fldUserId { get; set; }
        public string fldToken { get; set; }
        public DateTime? fldDateTime { get; set; }
        public string fldIp { get; set; }
    }
}
