using System.ComponentModel.DataAnnotations;

namespace Sahtecilik.ViewModels
{
    public class LoginViewModel
    {
        [Required(ErrorMessage = "Sicil numarası boş geçilemez.")]
        [Display(Name = "Sicil Numarası")]
        public string Sicil { get; set; }

        [Required(ErrorMessage = "Şifre boş geçilemez.")]
        [DataType(DataType.Password)]
        [Display(Name = "Şifre")]
        public string Password { get; set; }

        [Display(Name = "Beni Hatırla")]
        public bool RememberMe { get; set; }
    }
}