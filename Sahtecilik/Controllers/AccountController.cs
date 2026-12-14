using System;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using System.Web.Security;
using Sahtecilik.Data;
using Sahtecilik.ViewModels;
using Sahtecilik.Helpers;
using Sahtecilik.Models;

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
                    if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
                    {
                        return Redirect(returnUrl);
                    }
                    return RedirectToAction("Dashboard", "Home");
                }
                catch
                {
                    FormsAuthentication.SignOut();
                }
            }

            // =========================================================================
            // CEZAM SSO (Single Sign-On): Ortak "Token" çerezi veya URL "ssoToken" ile sessizce oturum aç
            // =========================================================================
            try
            {
                string rawToken = Request.QueryString["ssoToken"];
                
                // ReturnUrl içinde URL-encode edilmiş ssoToken varsa onu da ayıkla
                if (string.IsNullOrWhiteSpace(rawToken) && !string.IsNullOrWhiteSpace(returnUrl))
                {
                    try
                    {
                        var qIdx = returnUrl.IndexOf('?');
                        if (qIdx >= 0 && qIdx < returnUrl.Length - 1)
                        {
                            var parsedQs = HttpUtility.ParseQueryString(returnUrl.Substring(qIdx + 1));
                            rawToken = parsedQs["ssoToken"];
                        }
                    }
                    catch { }
                }

                if (string.IsNullOrWhiteSpace(rawToken))
                {
                    var tokenCookie = Request.Cookies["Token"];
                    if (tokenCookie != null && !string.IsNullOrWhiteSpace(tokenCookie.Value))
                    {
                        rawToken = tokenCookie.Value;
                    }
                }

                if (!string.IsNullOrWhiteSpace(rawToken))
                {
                    rawToken = rawToken.Trim();
                    var tokenAlt1 = rawToken.Contains("+") ? rawToken.Replace("+", " ") : rawToken.Replace(" ", "+");
                    var tokenAlt2 = HttpUtility.UrlDecode(rawToken);

                    // EF6: DateTime.Now.AddHours(...) metodu LINQ to Entities ifadesi içinde
                    // SQL'e çevrilemediğinden (NotSupportedException fırlattığından) dışarıda hesaplanmalıdır!
                    var cutoffTime = DateTime.Now.AddHours(-12);

                    var tokenRecord = _cezaContext.E_Tokens
                        .FirstOrDefault(t => (t.fldToken == rawToken || t.fldToken == tokenAlt1 || t.fldToken == tokenAlt2) &&
                                             t.fldDateTime >= cutoffTime);

                    if (tokenRecord != null && tokenRecord.fldUserId.HasValue)
                    {
                        var user = _cezaContext.E_Users.FirstOrDefault(u => u.fldId == tokenRecord.fldUserId.Value &&
                            (u.IsActive == null || u.IsActive == true) &&
                            u.fldActive != "0");

                        if (user != null)
                        {
                            IssueAuthenticationCookieAndSession(user, rememberMe: false);

                            if (!string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl))
                            {
                                return Redirect(returnUrl);
                            }
                            return RedirectToAction("Index", "ReferenceDocument");
                        }
                    }
                }
            }
            catch (Exception ssoEx)
            {
                System.Diagnostics.Debug.WriteLine("SSO Auto-Login Hatası: " + ssoEx.Message);
            }

            ViewBag.ReturnUrl = returnUrl;
            return View();
        }

        private void IssueAuthenticationCookieAndSession(E_User user, bool rememberMe)
        {
            var issuedAt = DateTime.Now;
            var expiresAt = rememberMe
                ? issuedAt.AddDays(7)
                : issuedAt.AddHours(12);

            var authTicket = new FormsAuthenticationTicket(
                version: 1,
                name: user.fldSicil,
                issueDate: issuedAt,
                expiration: expiresAt,
                isPersistent: rememberMe,
                userData: user.Role ?? "User"
            );

            string encryptedTicket = FormsAuthentication.Encrypt(authTicket);
            var authCookie = new HttpCookie(FormsAuthentication.FormsCookieName, encryptedTicket)
            {
                HttpOnly = true,
                Secure = FormsAuthentication.RequireSSL
            };

            if (rememberMe)
            {
                authCookie.Expires = authTicket.Expiration;
            }

            Response.Cookies.Add(authCookie);

            Session["UserFullName"] = $"{user.fldName} {user.fldLastName}".Trim();
            Session["UserRole"] = user.Role;
            Session["UserGate"] = user.fldBorder;
            Session["UserSicil"] = user.fldSicil;

            try
            {
                user.LastLogin = DateTime.Now;
                _cezaContext.SaveChanges();
            }
            catch { }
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
                var user = _cezaContext.E_Users.FirstOrDefault(u => u.fldSicil == model.Sicil &&
                    (u.IsActive == null || u.IsActive == true) &&
                    u.fldActive != "0");

                if (user != null)
                {
                    // Şifre hash kontrolü (CryptoHelper sınıfını kullanır)
                    bool isPasswordValid = CryptoHelper.VerifyHashedPassword(user.fldPassword, model.Password);

                    if (isPasswordValid)
                    {
                        IssueAuthenticationCookieAndSession(user, model.RememberMe);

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

            // Sorumluluk reddi kabul çerezini de temizle
            if (Request.Cookies["Sahtecilik_DisclaimerAccepted"] != null)
            {
                var cookie = new HttpCookie("Sahtecilik_DisclaimerAccepted")
                {
                    Expires = DateTime.Now.AddDays(-1)
                };
                Response.Cookies.Add(cookie);
            }

            return RedirectToAction("Index", "Home");
        }

        [HttpPost]
        public JsonResult AcceptDisclaimer()
        {
            try
            {
                Session["LegalDisclaimerAccepted"] = true;

                var cookie = new HttpCookie("Sahtecilik_DisclaimerAccepted", "true")
                {
                    Expires = DateTime.Now.AddDays(1),
                    HttpOnly = true
                };
                Response.Cookies.Add(cookie);

                return Json(new { success = true });
            }
            catch (Exception ex)
            {
                return Json(new { success = false, message = ex.Message });
            }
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
