using System;
using System.Collections.Generic;
using System.Security.Principal;
using System.Web.Mvc;
using Sahtecilik.Infrastructure;
using Sahtecilik.Models;

namespace Sahtecilik.Helpers
{
    public static class ReferenceDocumentAccessHelper
    {
        public const string ScopeGateOnly = "GateOnly";
        public const string ScopePublic = "Public";
        public const string ScopeTeachersOnly = "TeachersOnly";
        public const string ScopePrivate = "Private";

        public static List<SelectListItem> GetSharingScopeList(string selected = "GateOnly")
        {
            return new List<SelectListItem>
            {
                new SelectListItem { Value = ScopeGateOnly, Text = "Kapıya Aç (Bağlı Bulunduğum Kapı Personeli & Öğretmenler)", Selected = selected == ScopeGateOnly },
                new SelectListItem { Value = ScopePublic, Text = "Herkese Aç (Tüm Sınır Kapıları ve Personel)", Selected = selected == ScopePublic },
                new SelectListItem { Value = ScopeTeachersOnly, Text = "Öğretmenlere Aç (Yalnızca Öğretmenler ve Yönetim)", Selected = selected == ScopeTeachersOnly },
                new SelectListItem { Value = ScopePrivate, Text = "Sadece Bana Aç (Yalnızca Ben ve Sistem Yöneticisi)", Selected = selected == ScopePrivate }
            };
        }

        public static bool CanUserViewDocument(ReferenceDocument doc, IPrincipal user, string userFullName, string userSicil, string userGate)
        {
            if (doc == null) return false;
            
            // 1. Admin her şeyi görür ve yönetir
            if (user != null && user.IsInRole(AppRoles.Admin)) return true;

            // 2. Belgeyi ekleyen kullanıcı daima kendi belgesini görür
            bool isOwner = (!string.IsNullOrWhiteSpace(doc.CreatedBySicil) && string.Equals(doc.CreatedBySicil, userSicil, StringComparison.OrdinalIgnoreCase))
                || (!string.IsNullOrWhiteSpace(doc.CreatedBy) && (
                    string.Equals(doc.CreatedBy, userFullName, StringComparison.OrdinalIgnoreCase) ||
                    string.Equals(doc.CreatedBy, userSicil, StringComparison.OrdinalIgnoreCase)));

            if (isOwner) return true;

            string scope = string.IsNullOrWhiteSpace(doc.SharingScope) ? ScopeGateOnly : doc.SharingScope.Trim();

            // 3. Herkese Açık
            if (string.Equals(scope, ScopePublic, StringComparison.OrdinalIgnoreCase))
                return true;

            bool isTeacher = user != null && user.IsInRole(AppRoles.Teacher);

            // 4. Öğretmenler:
            // "fakat bu referansı kendi bağlı bulunduğu kapı personeli ve öğretmenler görsün."
            // Bu nedenle öğretmenler; TeachersOnly ve GateOnly olan belgeleri görebilir.
            if (isTeacher)
            {
                if (string.Equals(scope, ScopeTeachersOnly, StringComparison.OrdinalIgnoreCase) ||
                    string.Equals(scope, ScopeGateOnly, StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }
            }

            // 5. Kapı Personeli (Student / Personel):
            if (string.Equals(scope, ScopeGateOnly, StringComparison.OrdinalIgnoreCase))
            {
                if (!string.IsNullOrWhiteSpace(userGate) && !string.IsNullOrWhiteSpace(doc.CreatedGate))
                {
                    if (string.Equals(userGate.Trim(), doc.CreatedGate.Trim(), StringComparison.OrdinalIgnoreCase))
                        return true;
                }
                else if (string.IsNullOrWhiteSpace(doc.CreatedGate))
                {
                    // Eski/kapısı atanmamış belgeler kütüphaneden kaybolmasın diye görünür kalır
                    return true;
                }
            }

            return false;
        }

        public static bool CanUserEditDocument(ReferenceDocument doc, IPrincipal user, string userFullName, string userSicil)
        {
            if (doc == null) return false;
            if (user != null && user.IsInRole(AppRoles.Admin)) return true;

            bool isOwner = (!string.IsNullOrWhiteSpace(doc.CreatedBySicil) && string.Equals(doc.CreatedBySicil, userSicil, StringComparison.OrdinalIgnoreCase))
                || (!string.IsNullOrWhiteSpace(doc.CreatedBy) && (
                    string.Equals(doc.CreatedBy, userFullName, StringComparison.OrdinalIgnoreCase) ||
                    string.Equals(doc.CreatedBy, userSicil, StringComparison.OrdinalIgnoreCase)));

            if (isOwner) return true;
            if (user != null && user.IsInRole(AppRoles.Teacher)) return true;

            return false;
        }

        public static string GetSharingScopeDisplay(string scope, string gate = null)
        {
            switch ((scope ?? "").Trim())
            {
                case ScopePublic:
                    return "Herkese Açık (Tüm Hudut Kapıları)";
                case ScopeTeachersOnly:
                    return "Öğretmenlere Özel";
                case ScopePrivate:
                    return "Sadece Bana Özel (Gizli)";
                case ScopeGateOnly:
                default:
                    return !string.IsNullOrWhiteSpace(gate) ? $"Kapıya Özel ({gate})" : "Kapıya Özel (Bağlı Bulunulan Kapı & Öğretmenler)";
            }
        }

        public static string GetSharingScopeBadgeClass(string scope)
        {
            switch ((scope ?? "").Trim())
            {
                case ScopePublic:
                    return "bg-success text-white";
                case ScopeTeachersOnly:
                    return "bg-warning text-dark";
                case ScopePrivate:
                    return "bg-secondary text-white";
                case ScopeGateOnly:
                default:
                    return "bg-primary text-white";
            }
        }

        public static string GetSharingScopeIcon(string scope)
        {
            switch ((scope ?? "").Trim())
            {
                case ScopePublic:
                    return "bi-globe";
                case ScopeTeachersOnly:
                    return "bi-mortarboard-fill";
                case ScopePrivate:
                    return "bi-lock-fill";
                case ScopeGateOnly:
                default:
                    return "bi-building-check";
            }
        }
    }
}
