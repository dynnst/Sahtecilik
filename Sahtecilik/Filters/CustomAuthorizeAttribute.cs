using System;
using System.Web.Mvc;

namespace Sahtecilik.Filters
{
    /// <summary>
    /// Yetkisiz eriþim durumunda logout yerine uyarý mesajý göstererek ayný sayfada kalmasýný saðlar.
    /// </summary>
    [AttributeUsage(AttributeTargets.Class | AttributeTargets.Method)]
    public class CustomAuthorizeAttribute : AuthorizeAttribute
    {
        protected override void HandleUnauthorizedRequest(AuthorizationContext filterContext)
        {
            // Eðer kullanýcý oturum açmýþsa (ancak rolü yanlýþsa)
            if (filterContext.HttpContext.User.Identity.IsAuthenticated)
            {
                // TempData'ya uyarý mesajý yazýyoruz
                filterContext.Controller.TempData["ErrorMessage"] = 
                    "Bu alana eriþim yetkiniz yok. Lütfen sayfayý yenile veya ana sayfaya dön.";

                // Ayný sayfaya geri yönlendiriyoruz (Referer var ise)
                string referrerUrl = filterContext.HttpContext.Request.UrlReferrer?.ToString();
                if (!string.IsNullOrEmpty(referrerUrl))
                {
                    filterContext.Result = new RedirectResult(referrerUrl);
                }
                else
                {
                    // Referer yoksa Index sayfasýna git
                    filterContext.Result = new RedirectToRouteResult(
                        new System.Web.Routing.RouteValueDictionary
                        {
                            { "controller", "Home" },
                            { "action", "Index" }
                        });
                }
            }
            else
            {
                // Oturum açmamýþsa normal login sayfasýna yönlendir
                base.HandleUnauthorizedRequest(filterContext);
            }
        }
    }
}
