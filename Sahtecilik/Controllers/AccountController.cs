using System;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using System.Web.Security;
using Sahtecilik.Data;
using Sahtecilik.ViewModels;
using Sahtecilik.Helpers;

namespace Sahtecilik.Controllers
{
    [AllowAnonymous]
    public class AccountController : Controller
    {
        // Kullanıcı doğrulaması için CEZA veritabanı context'ini çağırıyoruz
        private readonly CezaDbContext _cezaContext;

        public AccountController()
        {
            _cezaContext = new CezaDbContext();
        }

        [HttpGet]
        public ActionResult Login(string returnUrl)
        {
            if (Request.IsAuthenticated)
            {
                try
                {
                    return RedirectToAction("Dashboard", "Home");
                }
                catch
                {
                    FormsAuthentication.SignOut();
                }
            }

            ViewBag.ReturnUrl = returnUrl;
            return View();
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Login(LoginViewModel model, string returnUrl)
        {
            ViewBag.ReturnUrl = returnUrl;

            if (!ModelState.IsValid) return View(model);

            try
            {
                // Sorgu doğrudan CEZA veritabanındaki E_User tablosuna gidiyor
                var user = _cezaContext.E_Users.FirstOrDefault(u => u.fldSicil == model.Sicil && u.IsActive);

                if (user != null)
                {
                    // Şifre hash kontrolü (CryptoHelper sınıfını kullanır)
                    bool isPasswordValid = CryptoHelper.VerifyHashedPassword(user.fldPassword, model.Password);

                    if (isPasswordValid)
                    {
                        var issuedAt = DateTime.Now;
                        var expiresAt = model.RememberMe
                            ? issuedAt.AddDays(7)
                            : issuedAt.AddHours(12);

                        // Rol bilgisini içeren FormsAuthenticationTicket oluştur
                        var authTicket = new FormsAuthenticationTicket(
                            version: 1,
                            name: user.fldSicil,
                            issueDate: issuedAt,
                            expiration: expiresAt,
                            isPersistent: model.RememberMe,
                            userData: user.Role
                        );

                        // Ticket'ı şifrele ve cookie oluştur
                        string encryptedTicket = FormsAuthentication.Encrypt(authTicket);
                        var authCookie = new HttpCookie(FormsAuthentication.FormsCookieName, encryptedTicket)
                        {
                            HttpOnly = true,
                            Secure = FormsAuthentication.RequireSSL
                        };

                        if (model.RememberMe)
                        {
                            authCookie.Expires = authTicket.Expiration;
                        }

                        // Cookie'yi response'a ekle
                        Response.Cookies.Add(authCookie);

                        // Arayüzlerde (Layout vb.) hoş geldin mesajı göstermek için Session dolduruyoruz
                        Session["UserFullName"] = $"{user.fldName} {user.fldLastName}";
                        Session["UserRole"] = user.Role;
                        Session["UserGate"] = user.fldBorder;
                        Session["UserSicil"] = user.fldSicil;

                        // CEZA veritabanındaki son giriş tarihini güncelle ve kaydet
                        try
                        {
                            user.LastLogin = DateTime.Now;
                            _cezaContext.SaveChanges();
                        }
                        catch { }

                        if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
                        {
                            return Redirect(returnUrl);
                        }
                        return RedirectToAction("Dashboard", "Home");
                    }
                }

                ModelState.AddModelError("", "Sicil numarası veya şifre hatalı.");
                return View(model);
            }
            catch (Exception ex)
            {
                ModelState.AddModelError("", "Veritabanı veya kullanıcı doğrulama servisine bağlanılamadı: " + ex.Message);
                return View(model);
            }
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Logout()
        {
            FormsAuthentication.SignOut();
            Session.Clear();
            return RedirectToAction("Index", "Home");
        }

        protected override void OnException(ExceptionContext filterContext)
        {
            if (filterContext.Exception is HttpAntiForgeryException)
            {
                filterContext.ExceptionHandled = true;
                ModelState.AddModelError("", "Güvenlik oturumunuzun süresi doldu veya doğrulama belirteci geçersiz. Lütfen bilgilerinizi tekrar giriniz.");
                filterContext.Result = View("Login", new LoginViewModel());
                return;
            }
            base.OnException(filterContext);
        }

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                _cezaContext.Dispose();
            }
            base.Dispose(disposing);
        }
    }
}
