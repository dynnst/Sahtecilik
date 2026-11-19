using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Sahtecilik.Models
{
    [Table("E_User")]
    public class E_User
    {
        [Key]
        public int fldId { get; set; }
        public string fldSicil { get; set; }
        public string fldName { get; set; }
        public string fldLastName { get; set; }
        public string fldPassword { get; set; }
        public string Role { get; set; }
        public bool? IsActive { get; set; }
        public string fldActive { get; set; }
        public DateTime? LastLogin { get; set; }
        public string fldBorder { get; set; }
    }
}
