using System.Web;
using System.Web.Mvc;

namespace Sahtecilik
{
    public class FilterConfig
    {
        public static void RegisterGlobalFilters(GlobalFilterCollection filters)
        {
            filters.Add(new HandleErrorAttribute());

            // Giriş yapmayanları otomatik olarak Login sayfasına yönlendirir
            filters.Add(new AuthorizeAttribute());
        }
    }
}
