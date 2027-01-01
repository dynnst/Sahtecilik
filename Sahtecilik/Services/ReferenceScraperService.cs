using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Harici web kaynaklarından (PRADO, EdisonTD vb.) ve web sayfalarından 
    /// referans belge görselleri ve meta verilerini ayıklayan servis.
    /// </summary>
    public static class ReferenceScraperService
    {
        public static void ConfigureSecurityProtocols()
        {
            try
            {
                // .NET Framework 4.7.2+ işletim sistemi varsayılan TLS ayarlarını kullanabilir;
                // açıkça eski TLS sürümlerini etkinleştirmeyin.
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            }
            catch
            {
                try
                {
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                }
                catch { }
            }

            // Sertifika doğrulamasını devre dışı bırakmayın. Geçersiz sertifikalar reddedilmelidir.
            ServicePointManager.Expect100Continue = true;
        }

        private static void ConfigureRequest(HttpWebRequest request)
        {
            if (request == null) return;
            try
            {
                request.Proxy = WebRequest.GetSystemWebProxy();
                request.Proxy.Credentials = null;
            }
            catch { }
        }

        private static void CopyBounded(Stream source, Stream destination, long maxBytes)
        {
            byte[] buffer = new byte[81920];
            long total = 0;
            int read;
            while ((read = source.Read(buffer, 0, buffer.Length)) > 0)
            {
                total += read;
                if (total > maxBytes)
                    throw new InvalidDataException("Uzak kaynaktan alınan dosya boyut sınırını aşıyor.");
                destination.Write(buffer, 0, read);
            }
        }

        private static string ReadBoundedText(Stream source, long maxBytes)
        {
            using (var ms = new MemoryStream())
            {
                CopyBounded(source, ms, maxBytes);
                return Encoding.UTF8.GetString(ms.ToArray());
            }
        }

        public static bool IsPublicHttpUri(Uri uri)
        {
            if (uri == null || (uri.Scheme != Uri.UriSchemeHttp && uri.Scheme != Uri.UriSchemeHttps)
                || !string.IsNullOrEmpty(uri.UserInfo))
                return false;

            var host = uri.DnsSafeHost.TrimEnd('.').ToLowerInvariant();
            if (host == "localhost" || host.EndsWith(".localhost") || host.EndsWith(".local")
                || host.EndsWith(".internal"))
                return false;

            IPAddress literal;
            IPAddress[] addresses;
            if (IPAddress.TryParse(host, out literal))
                addresses = new[] { literal };
            else
            {
                try { addresses = System.Net.Dns.GetHostAddresses(host); }
                catch { return false; }
            }

            return addresses != null && addresses.Length > 0 && addresses.All(IsPublicAddress);
        }

        private static bool IsPublicAddress(IPAddress address)
        {
            if (address == null || IPAddress.IsLoopback(address)) return false;
            if (address.IsIPv4MappedToIPv6)
                address = address.MapToIPv4();

            if (address.AddressFamily == System.Net.Sockets.AddressFamily.InterNetworkV6)
            {
                var b = address.GetAddressBytes();
                bool unspecifiedOrV4Compatible = b.Take(12).All(x => x == 0);
                bool documentationRange = b[0] == 0x20 && b[1] == 0x01 && b[2] == 0x0D && b[3] == 0xB8;
                return !unspecifiedOrV4Compatible && !documentationRange
                    && !address.IsIPv6LinkLocal && !address.IsIPv6SiteLocal
                    && !address.IsIPv6Multicast
                    && (b[0] & 0xFE) != 0xFC;
            }

            if (address.AddressFamily != System.Net.Sockets.AddressFamily.InterNetwork)
                return false;

            var bytes = address.GetAddressBytes();
            int a = bytes[0], b4 = bytes[1];
            if (a == 0 || a == 10 || a == 127 || a >= 224) return false;
            if (a == 169 && b4 == 254) return false;
            if (a == 172 && b4 >= 16 && b4 <= 31) return false;
            if (a == 192 && (b4 == 168 || b4 == 0 || b4 == 2)) return false;
            if (a == 100 && b4 >= 64 && b4 <= 127) return false;
            if (a == 198 && (b4 == 18 || b4 == 19 || b4 == 51)) return false;
            if (a == 203 && b4 == 0 && bytes[2] == 113) return false;
            return true;
        }

        public static object ScrapeMediaUrl(string mediaUrl, string uploadDir)
        {
            if (string.IsNullOrWhiteSpace(mediaUrl))
            {
                return new
                {
                    success = false,
                    message = "URL adresi boş olamaz."
                };
            }
            if (mediaUrl.Length > 2048)
                return new { success = false, message = "URL uzunluğu izin verilen sınırı aşıyor." };

            string tempPath = null;

            try
            {
                ConfigureSecurityProtocols();

                var normalizedUrl = mediaUrl.Trim();
                if (!normalizedUrl.StartsWith("http://", StringComparison.OrdinalIgnoreCase) &&
                    !normalizedUrl.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                {
                    normalizedUrl = "http://" + normalizedUrl;
                }

                Uri uri;
                if (!Uri.TryCreate(normalizedUrl, UriKind.Absolute, out uri))
                {
                    return new
                    {
                        success = false,
                        message = "Geçersiz URL formatı."
                    };
                }

                if (!IsPublicHttpUri(uri))
                    return new { success = false, message = "Bu URL güvenli bir genel internet adresi değil." };

                // EdisonTD Entegrasyonu (edisontd.nl)
                if ((uri.Host.Equals("edisontd.nl", StringComparison.OrdinalIgnoreCase)
                    || uri.Host.EndsWith(".edisontd.nl", StringComparison.OrdinalIgnoreCase)) &&
                    !uri.AbsolutePath.EndsWith(".jpg", StringComparison.OrdinalIgnoreCase) &&
                    !uri.AbsolutePath.EndsWith(".jpeg", StringComparison.OrdinalIgnoreCase) &&
                    !uri.AbsolutePath.EndsWith(".png", StringComparison.OrdinalIgnoreCase))
                {
                    return HandleEdisonTdUrl(uri, normalizedUrl);
                }

                var request = (HttpWebRequest)WebRequest.Create(uri);
                ConfigureRequest(request);
                request.AllowAutoRedirect = false;
                request.Timeout = 25000;
                request.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36";
                request.Accept = "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8";
                request.Headers.Add("Accept-Language", "tr-TR,tr;q=0.9,en-US;q=0.8,en;q=0.7");
                request.Headers.Add("Upgrade-Insecure-Requests", "1");
                request.AutomaticDecompression = DecompressionMethods.GZip | DecompressionMethods.Deflate;

                string contentType = string.Empty;
                byte[] responseBytes;

                using (var response = (HttpWebResponse)request.GetResponse())
                {
                    contentType = (response.ContentType ?? string.Empty).ToLowerInvariant();
                    using (var rs = response.GetResponseStream())
                    using (var ms = new MemoryStream())
                    {
                        if (rs == null) throw new Exception("URL yanıt akışı boş.");
                        CopyBounded(rs, ms, 20L * 1024 * 1024);
                        responseBytes = ms.ToArray();
                    }
                }

                var extFromPath = Path.GetExtension(uri.AbsolutePath ?? string.Empty)?.ToLowerInvariant();
                var isPdf = extFromPath == ".pdf" || contentType.Contains("application/pdf");
                var isDirectImage = contentType.StartsWith("image/") ||
                                    extFromPath == ".jpg" || extFromPath == ".jpeg" ||
                                    extFromPath == ".png" || extFromPath == ".webp" ||
                                    extFromPath == ".bmp" || extFromPath == ".gif" ||
                                    extFromPath == ".tif" || extFromPath == ".tiff";

                // 1) PDF Dosyası ise sayfaları render et
                if (isPdf)
                {
                    if (responseBytes.Length < 5 || responseBytes[0] != 0x25 || responseBytes[1] != 0x50
                        || responseBytes[2] != 0x44 || responseBytes[3] != 0x46)
                        return new { success = false, message = "Uzak kaynak geçerli bir PDF dosyası döndürmedi." };
                    tempPath = Path.Combine(uploadDir, $"preview_{Guid.NewGuid()}_temp.pdf");
                    File.WriteAllBytes(tempPath, responseBytes);

                    var pages = RenderPdfPagesToBase64(tempPath, 300);

                    return new
                    {
                        success = true,
                        mediaType = "pdf",
                        count = pages.Count,
                        pages = pages,
                        message = $"{pages.Count} adet PDF sayfası hazırlandı."
                    };
                }

                // 2) Doğrudan resim bağlantısı ise
                if (isDirectImage)
                {
                    string mimeType = contentType.StartsWith("image/") ? contentType.Split(';')[0].Trim() : "image/jpeg";
                    string b64 = Convert.ToBase64String(responseBytes);
                    string dataUrl = $"data:{mimeType};base64,{b64}";
                    string fileName = Path.GetFileName(uri.LocalPath);
                    if (string.IsNullOrWhiteSpace(fileName)) fileName = "Orijinal_Görsel.jpg";

                    var pages = new List<object>
                    {
                        new
                        {
                            pageNumber = 1,
                            title = fileName,
                            imageBase64 = dataUrl,
                            url = normalizedUrl
                        }
                    };

                    return new
                    {
                        success = true,
                        mediaType = "image",
                        count = 1,
                        pages = pages,
                        message = "Görsel başarıyla getirildi."
                    };
                }

                // 3) HTML Web Sayfası ise sayfadaki <img> etiketlerini ve görselleri tara
                string htmlContent;
                try
                {
                    htmlContent = Encoding.UTF8.GetString(responseBytes);
                }
                catch
                {
                    htmlContent = Encoding.Default.GetString(responseBytes);
                }

                var candidateUrls = ExtractImageUrlsFromHtml(htmlContent, uri);

                if (candidateUrls.Count == 0)
                {
                    return new
                    {
                        success = false,
                        message = "Belirtilen web sayfasında uygun görsel bulunamadı."
                    };
                }

                var extractedPages = new List<object>();
                int imgIndex = 1;

                foreach (var imgUrl in candidateUrls.Take(15))
                {
                    try
                    {
                        string b64Image = DownloadCandidateImageAsBase64(imgUrl);
                        if (!string.IsNullOrWhiteSpace(b64Image))
                        {
                            string imgTitle = Path.GetFileName(new Uri(imgUrl).LocalPath);
                            if (string.IsNullOrWhiteSpace(imgTitle) || imgTitle.Length > 30)
                            {
                                imgTitle = $"Web Görseli #{imgIndex}";
                            }

                            extractedPages.Add(new
                            {
                                pageNumber = imgIndex,
                                title = imgTitle,
                                imageBase64 = b64Image,
                                url = imgUrl
                            });
                            imgIndex++;
                        }
                    }
                    catch
                    {
                    }
                }

                if (extractedPages.Count == 0)
                {
                    return new
                    {
                        success = false,
                        message = "Web sayfasındaki görseller korumalı veya indirilemedi."
                    };
                }

                return new
                {
                    success = true,
                    mediaType = "html",
                    count = extractedPages.Count,
                    pages = extractedPages,
                    message = $"Web sayfasından {extractedPages.Count} adet görsel başarıyla çıkarıldı."
                };
            }
            catch (WebException webEx)
            {
                bool is403 = false;
                if (webEx.Response is HttpWebResponse webResp)
                {
                    is403 = (webResp.StatusCode == HttpStatusCode.Forbidden || webResp.StatusCode == HttpStatusCode.Unauthorized);
                }
                else if ((webEx.Message ?? "").IndexOf("403", StringComparison.OrdinalIgnoreCase) >= 0 ||
                         (webEx.Message ?? "").IndexOf("Yasak", StringComparison.OrdinalIgnoreCase) >= 0 ||
                         (webEx.Message ?? "").IndexOf("Forbidden", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    is403 = true;
                }

                bool isPrado = (mediaUrl ?? "").IndexOf("consilium.europa.eu", StringComparison.OrdinalIgnoreCase) >= 0 ||
                               (mediaUrl ?? "").IndexOf("/prado/", StringComparison.OrdinalIgnoreCase) >= 0;

                string detectedCountry = null;
                string detectedDocType = null;
                string detectedCode = null;
                string detectedImgId = null;

                if (isPrado)
                {
                    ParsePradoMetadata(mediaUrl, out detectedCountry, out detectedDocType, out detectedCode, out detectedImgId);
                }

                if (is403 || isPrado)
                {
                    string siteLabel = isPrado ? "Avrupa Birliği PRADO (consilium.europa.eu)" : "Hedef web sitesi";
                    return new
                    {
                        success = false,
                        isCloudflare = true,
                        isPrado = isPrado,
                        detectedCountry = detectedCountry,
                        detectedDocType = detectedDocType,
                        detectedCode = detectedCode,
                        detectedImgId = detectedImgId,
                        message = $"{siteLabel} Cloudflare bot koruması kullandığı için sunucu üzerinden doğrudan web sayfası indirilemiyor (403 Yasak)." +
                                  (isPrado
                                      ? " Ancak belge meta verileri başarıyla çözümlendi! PRADO sayfasındaki görseli sağ tıklayıp 'Resmi Kopyala' diyerek aşağıdaki alana Ctrl+V ile yapıştırabilir veya sürükleyip bırakabilirsiniz."
                                      : " Lütfen görseli bilgisayarınıza indirip dosya seçiniz veya kopyalayıp yapıştırınız.")
                    };
                }

                return new
                {
                    success = false,
                    message = "Web kaynağına erişilemedi: " + webEx.Message
                };
            }
            catch (Exception ex)
            {
                return new
                {
                    success = false,
                    message = "Görsel / Sayfa URL'si çözümlenemedi: " + ex.Message
                };
            }
            finally
            {
                if (!string.IsNullOrEmpty(tempPath) && File.Exists(tempPath))
                {
                    try { File.Delete(tempPath); } catch { }
                }
            }
        }

        public static object HandleEdisonTdUrl(Uri uri, string originalUrl)
        {
            try
            {
                var cookies = new CookieContainer();
                ConfigureSecurityProtocols();

                // 1. GET /about to establish session and get csrf token
                var req1 = (HttpWebRequest)WebRequest.Create("https://www.edisontd.nl/about");
                ConfigureRequest(req1);
                req1.CookieContainer = cookies;
                req1.AllowAutoRedirect = false;
                req1.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36";
                req1.Accept = "text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8";
                req1.Timeout = 15000;

                string htmlAbout;
                using (var res1 = (HttpWebResponse)req1.GetResponse())
                using (var responseStream = res1.GetResponseStream())
                {
                    if (res1.ContentLength > 10L * 1024 * 1024)
                        throw new InvalidDataException("EdisonTD yanıtı 10 MB sınırını aşıyor.");
                    htmlAbout = ReadBoundedText(responseStream, 10L * 1024 * 1024);
                }

                var csrfMatch = Regex.Match(htmlAbout, @"name=""csrfmiddlewaretoken""\s+value=""([^""]+)""");
                if (csrfMatch.Success)
                {
                    string csrf = csrfMatch.Groups[1].Value;

                    // 2. POST /about to accept disclaimer
                    var req2 = (HttpWebRequest)WebRequest.Create("https://www.edisontd.nl/about");
                    ConfigureRequest(req2);
                    req2.Method = "POST";
                    req2.CookieContainer = cookies;
                    req2.AllowAutoRedirect = false;
                    req2.ContentType = "application/x-www-form-urlencoded";
                    req2.Referer = "https://www.edisontd.nl/about";
                    req2.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36";
                    req2.Timeout = 15000;

                    string postData = "csrfmiddlewaretoken=" + WebUtility.UrlEncode(csrf);
                    byte[] bytes = Encoding.UTF8.GetBytes(postData);
                    req2.ContentLength = bytes.Length;
                    using (var os = req2.GetRequestStream())
                    {
                        os.Write(bytes, 0, bytes.Length);
                    }
                    using (var res2 = req2.GetResponse()) { }
                }

                // 3. GET target document page
                var reqDoc = (HttpWebRequest)WebRequest.Create(uri);
                ConfigureRequest(reqDoc);
                reqDoc.CookieContainer = cookies;
                reqDoc.AllowAutoRedirect = false;
                reqDoc.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36";
                reqDoc.Timeout = 20000;

                string htmlDoc;
                using (var resDoc = (HttpWebResponse)reqDoc.GetResponse())
                using (var responseStream = resDoc.GetResponseStream())
                {
                    if (resDoc.ContentLength > 10L * 1024 * 1024)
                        throw new InvalidDataException("EdisonTD belge sayfası 10 MB sınırını aşıyor.");
                    htmlDoc = ReadBoundedText(responseStream, 10L * 1024 * 1024);
                }

                // Extract Country
                string detectedCountry = null;
                var countryMatch = Regex.Match(htmlDoc, @"data-testid=""sidebar-country"">\s*([^<]+?)\s*<", RegexOptions.Singleline);
                if (countryMatch.Success)
                {
                    detectedCountry = countryMatch.Groups[1].Value.Trim();
                }

                // Extract Document Type
                string detectedDocType = null;
                var docTypeMatch = Regex.Match(htmlDoc, @"class=""breadcrumb-item active\s*""[^>]*>\s*([^<]+?)\s*<", RegexOptions.Singleline);
                if (docTypeMatch.Success)
                {
                    string rawType = docTypeMatch.Groups[1].Value.Trim();
                    if (rawType.IndexOf("passport", StringComparison.OrdinalIgnoreCase) >= 0)
                        detectedDocType = "Umuma Mahsus Pasaport";
                    else if (rawType.IndexOf("identity", StringComparison.OrdinalIgnoreCase) >= 0 || rawType.IndexOf("id card", StringComparison.OrdinalIgnoreCase) >= 0)
                        detectedDocType = "Kimlik Kartı";
                    else if (rawType.IndexOf("residence", StringComparison.OrdinalIgnoreCase) >= 0)
                        detectedDocType = "Oturum İzin Kartı";
                    else if (rawType.IndexOf("visa", StringComparison.OrdinalIgnoreCase) >= 0)
                        detectedDocType = "Vize";
                    else
                        detectedDocType = rawType;
                }
                else
                {
                    detectedDocType = "Umuma Mahsus Pasaport";
                }

                string docId = Path.GetFileName(uri.AbsolutePath.TrimEnd('/'));

                var extractedPages = new List<object>();
                var partMatches = Regex.Matches(htmlDoc,
                    @"data-testid=""part-detail-url-[^""]*"".*?<img[^>]+src=""([^""]+)"".*?<span class=""font-small"">([^<]+)</span>",
                    RegexOptions.Singleline);

                var seenUrls = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                int imgIndex = 1;

                foreach (Match pm in partMatches)
                {
                    string imgRelUrl = pm.Groups[1].Value.Trim();
                    string partTitle = pm.Groups[2].Value.Trim();
                    string fullImgUrl = new Uri(new Uri("https://www.edisontd.nl"), imgRelUrl).AbsoluteUri;

                    if (seenUrls.Add(fullImgUrl))
                    {
                        string b64 = DownloadCandidateImageAsBase64(fullImgUrl);
                        if (!string.IsNullOrEmpty(b64))
                        {
                            string suggestedLayer = "vis";
                            string titleLower = partTitle.ToLowerInvariant();
                            if (titleLower.Contains("uv") || titleLower.Contains("ultraviolet"))
                                suggestedLayer = "uv";
                            else if (titleLower.Contains("ir") || titleLower.Contains("infrared"))
                                suggestedLayer = "ir";
                            else if (titleLower.Contains("bearer") || titleLower.Contains("photo"))
                                suggestedLayer = "photo";
                            else if (titleLower.Contains("watermark"))
                                suggestedLayer = "watermark";
                            else if (titleLower.Contains("micro"))
                                suggestedLayer = "micro";
                            else if (titleLower.Contains("personalisation") || titleLower.Contains("bio-data") || titleLower.Contains("identity page"))
                                suggestedLayer = "vis";

                            string turkishTitle = MapEdisonPartTitle(partTitle);

                            extractedPages.Add(new
                            {
                                pageNumber = imgIndex,
                                title = turkishTitle,
                                originalTitle = partTitle,
                                suggestedLayer = suggestedLayer,
                                imageBase64 = b64,
                                url = fullImgUrl
                            });
                            imgIndex++;
                        }
                    }
                }

                if (extractedPages.Count == 0)
                {
                    var fallbackMatches = Regex.Matches(htmlDoc, @"(/media/documents/[^""'\s>]+)");
                    foreach (Match fm in fallbackMatches)
                    {
                        string fullImgUrl = new Uri(new Uri("https://www.edisontd.nl"), fm.Groups[1].Value).AbsoluteUri;
                        if (seenUrls.Add(fullImgUrl))
                        {
                            string b64 = DownloadCandidateImageAsBase64(fullImgUrl);
                            if (!string.IsNullOrEmpty(b64))
                            {
                                extractedPages.Add(new
                                {
                                    pageNumber = imgIndex,
                                    title = $"EdisonTD Görseli #{imgIndex}",
                                    originalTitle = $"Image #{imgIndex}",
                                    suggestedLayer = (imgIndex == 1 ? "vis" : (imgIndex == 2 ? "uv" : "ir")),
                                    imageBase64 = b64,
                                    url = fullImgUrl
                                });
                                imgIndex++;
                            }
                        }
                    }
                }

                if (extractedPages.Count == 0)
                {
                    return new
                    {
                        success = false,
                        message = "EdisonTD belgesinde uygun görsel bulunamadı."
                    };
                }

                return new
                {
                    success = true,
                    isEdison = true,
                    mediaType = "edisontd",
                    detectedCountry = detectedCountry,
                    detectedDocType = detectedDocType,
                    detectedCode = docId,
                    count = extractedPages.Count,
                    pages = extractedPages,
                    message = $"EdisonTD veritabanından {detectedCountry} belgesine ait {extractedPages.Count} adet yüksek çözünürlüklü adli görsel başarıyla aktarıldı."
                };
            }
            catch (Exception ex)
            {
                return new
                {
                    success = false,
                    message = "EdisonTD sayfası çözümlenemedi: " + ex.Message
                };
            }
        }

        public static void ParsePradoMetadata(string url, out string country, out string docType, out string docCode, out string imgId)
        {
            country = null;
            docType = null;
            docCode = null;
            imgId = null;

            if (string.IsNullOrWhiteSpace(url)) return;

            var m = Regex.Match(url, @"([A-Z]{3})-([A-Z0-9]{2,4})-([0-9]{4,6})", RegexOptions.IgnoreCase);
            if (m.Success)
            {
                docCode = m.Value.ToUpperInvariant();
                string cCode = m.Groups[1].Value.ToUpperInvariant();
                country = MapCountryCodeToName(cCode);

                string cat = m.Groups[2].Value.ToUpperInvariant();
                if (cat.StartsWith("AO")) docType = "Umuma Mahsus Pasaport";
                else if (cat.StartsWith("AD")) docType = "Diplomatik Pasaport";
                else if (cat.StartsWith("AS")) docType = "Servis Pasaportu";
                else if (cat.StartsWith("AP")) docType = "Hususi Pasaport";
                else if (cat.StartsWith("A")) docType = "Umuma Mahsus Pasaport";
                else if (cat.StartsWith("BO") || cat.StartsWith("B") || cat.StartsWith("I")) docType = "Kimlik Kartı";
                else if (cat.StartsWith("HO") || cat.StartsWith("H")) docType = "Oturum İzin Kartı";
                else if (cat.StartsWith("VO") || cat.StartsWith("V")) docType = "Vize";
                else if (cat.StartsWith("D")) docType = "Gemi Adamı Cüzdanı";
                else docType = "Umuma Mahsus Pasaport";
            }

            var imgM = Regex.Match(url, @"image-?([0-9]+)", RegexOptions.IgnoreCase);
            if (imgM.Success)
            {
                imgId = imgM.Groups[1].Value;
            }
        }

        public static string MapCountryCodeToName(string alpha3)
        {
            if (string.IsNullOrWhiteSpace(alpha3)) return null;
            alpha3 = alpha3.Trim().ToUpperInvariant();
            switch (alpha3)
            {
                case "TUR": return "Türkiye";
                case "DNK": return "Danimarka";
                case "DEU": return "Almanya";
                case "FRA": return "Fransa";
                case "GBR": return "Birleşik Krallık";
                case "USA": return "Amerika Birleşik Devletleri";
                case "ITA": return "İtalya";
                case "ESP": return "İspanya";
                case "NLD": return "Hollanda";
                case "BEL": return "Belçika";
                case "AUT": return "Avusturya";
                case "SWE": return "İsveç";
                case "NOR": return "Norveç";
                case "FIN": return "Finlandiya";
                case "CHE": return "İsviçre";
                case "POL": return "Polonya";
                case "GRC": return "Yunanistan";
                case "BGR": return "Bulgaristan";
                case "ROU": return "Romanya";
                case "AZE": return "Azerbaycan";
                case "RUS": return "Rusya";
                case "UKR": return "Ukrayna";
                case "IRN": return "İran";
                case "IRQ": return "Irak";
                case "SYR": return "Suriye";
                case "AFG": return "Afganistan";
                case "GEO": return "Gürcistan";
                case "KAZ": return "Kazakistan";
                case "UZB": return "Özbekistan";
                case "TKM": return "Türkmenistan";
                case "KGZ": return "Kırgızistan";
                case "PRT": return "Portekiz";
                case "IRL": return "İrlanda";
                case "CZE": return "Çek Cumhuriyeti";
                case "HUN": return "Macaristan";
                case "SVK": return "Slovakya";
                case "SVN": return "Slovenya";
                case "HRV": return "Hırvatistan";
                case "EST": return "Estonya";
                case "LVA": return "Letonya";
                case "LTU": return "Litvanya";
                case "CYP": return "Kıbrıs";
                case "MLT": return "Malta";
                case "BLR":
                case "BELARUS": return "Belarus";
                default: return alpha3;
            }
        }

        public static string MapEdisonPartTitle(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw)) return "Görsel";
            string t = raw.Trim();
            string tl = t.ToLowerInvariant();

            if (tl.Contains("uv reaction") || (tl.Contains("uv") && tl.Contains("identity")))
                return "Morötesi (UV 365 nm)";
            if (tl.Contains("personalisation"))
                return "Biyometrik Kimlik Sayfası (VIS)";
            if (tl.Contains("cover"))
                return "Ön Kapak (Cover)";
            if (tl.Contains("front endpaper"))
                return "Kapak İçi / Sayfa 1";
            if (tl.Contains("image of bearer"))
                return "Belge Sahibi Fotoğrafı";
            if (tl.Contains("laminate"))
                return "Koruyucu Laminat / Hologram";
            if (tl.Contains("binding"))
                return "Dikiş & Ciltleme Detayı";
            if (tl.Contains("substrate"))
                return "Kağıt / Polimer Malzeme Tabanı";
            if (tl.Contains("back endpaper"))
                return "Arka Kapak İçi";

            return t;
        }

        public static HashSet<string> ExtractImageUrlsFromHtml(string html, Uri baseUri)
        {
            var results = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

            var imgMatches = Regex.Matches(html, @"<img[^>]+src=[""']([^""'\s>]+)[""']", RegexOptions.IgnoreCase);
            foreach (Match m in imgMatches)
            {
                AddValidCandidateUrl(m.Groups[1].Value, baseUri, results);
            }

            // Birçok site düşük çözünürlüklü önizleme için src, asıl görsel için
            // srcset/data-src/data-original kullanır. Önce yüksek çözünürlüklü
            // adayları da toplamak kalite kaybını önler.
            var srcsetMatches = Regex.Matches(html, @"(?:srcset|data-srcset)=[""']([^""']+)[""']", RegexOptions.IgnoreCase);
            foreach (Match m in srcsetMatches)
            {
                var candidates = m.Groups[1].Value.Split(',');
                foreach (var candidate in candidates)
                {
                    var parts = candidate.Trim().Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                    if (parts.Length > 0)
                        AddValidCandidateUrl(parts[0], baseUri, results);
                }
            }

            var deferredImageMatches = Regex.Matches(html, @"(?:data-src|data-original|data-lazy-src)=[""']([^""']+)[""']", RegexOptions.IgnoreCase);
            foreach (Match m in deferredImageMatches)
            {
                AddValidCandidateUrl(m.Groups[1].Value, baseUri, results);
            }

            var ogMatches = Regex.Matches(
                html,
                @"<meta[^>]+(?:property|name)=[""']og:image[""'][^>]+content=[""']([^""'\s>]+)[""']",
                RegexOptions.IgnoreCase);

            foreach (Match m in ogMatches)
            {
                AddValidCandidateUrl(m.Groups[1].Value, baseUri, results);
            }

            var ogRevMatches = Regex.Matches(
                html,
                @"<meta[^>]+content=[""']([^""'\s>]+)[""'][^>]+(?:property|name)=[""']og:image[""']",
                RegexOptions.IgnoreCase);

            foreach (Match m in ogRevMatches)
            {
                AddValidCandidateUrl(m.Groups[1].Value, baseUri, results);
            }

            var linkMatches = Regex.Matches(
                html,
                @"<link[^>]+rel=[""']image_src[""'][^>]+href=[""']([^""'\s>]+)[""']",
                RegexOptions.IgnoreCase);

            foreach (Match m in linkMatches)
            {
                AddValidCandidateUrl(m.Groups[1].Value, baseUri, results);
            }

            return results;
        }

        private static void AddValidCandidateUrl(string rawUrl, Uri baseUri, HashSet<string> results)
        {
            if (string.IsNullOrWhiteSpace(rawUrl)) return;
            string clean = rawUrl.Trim();

            if (clean.StartsWith("data:image/svg", StringComparison.OrdinalIgnoreCase)) return;
            if (clean.IndexOf("1x1", StringComparison.OrdinalIgnoreCase) >= 0) return;
            if (clean.IndexOf("pixel", StringComparison.OrdinalIgnoreCase) >= 0) return;
            if (clean.IndexOf("analytics", StringComparison.OrdinalIgnoreCase) >= 0) return;

            if (clean.StartsWith("data:image/", StringComparison.OrdinalIgnoreCase))
            {
                if (clean.Length > 1000) results.Add(clean);
                return;
            }

            Uri resolvedUri;
            if (Uri.TryCreate(baseUri, clean, out resolvedUri))
            {
                if (resolvedUri.Scheme == Uri.UriSchemeHttp || resolvedUri.Scheme == Uri.UriSchemeHttps)
                {
                    results.Add(resolvedUri.AbsoluteUri);
                }
            }
        }

        public static string DownloadCandidateImageAsBase64(string imageUrl)
        {
            if (string.IsNullOrWhiteSpace(imageUrl)) return null;

            if (imageUrl.StartsWith("data:image/", StringComparison.OrdinalIgnoreCase))
            {
                return imageUrl.Length <= 28 * 1024 * 1024 ? imageUrl : null;
            }

            ConfigureSecurityProtocols();

            Uri candidateUri;
            if (!Uri.TryCreate(imageUrl, UriKind.Absolute, out candidateUri) || !IsPublicHttpUri(candidateUri))
                return null;

            var req = (HttpWebRequest)WebRequest.Create(candidateUri);
            ConfigureRequest(req);
            req.Timeout = 6000;
            req.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36";
            req.AllowAutoRedirect = false;

            using (var resp = (HttpWebResponse)req.GetResponse())
            {
                string ct = (resp.ContentType ?? "").ToLowerInvariant();
                using (var s = resp.GetResponseStream())
                using (var ms = new MemoryStream())
                {
                    if (s == null) return null;
                    CopyBounded(s, ms, 20L * 1024 * 1024);
                    byte[] data = ms.ToArray();
                    if (data.Length < 600) return null;

                    string mime = ct.StartsWith("image/") ? ct.Split(';')[0] : "image/jpeg";
                    return $"data:{mime};base64,{Convert.ToBase64String(data)}";
                }
            }
        }

        private static List<object> RenderPdfPagesToBase64(string pdfPath, int dpi)
        {
            var result = new List<object>();

            Type pdfDocType = Type.GetType("PdfiumViewer.PdfDocument, PdfiumViewer");

            if (pdfDocType == null)
                throw new Exception("PdfiumViewer kütüphanesi bulunamadı.");

            object pdfDoc = null;

            try
            {
                pdfDoc = pdfDocType
                    .GetMethod("Load", new[] { typeof(string) })
                    .Invoke(null, new object[] { pdfPath });

                var pageCountProperty = pdfDocType.GetProperty("PageCount");
                int pageCount = Convert.ToInt32(pageCountProperty.GetValue(pdfDoc, null));
                if (pageCount <= 0 || pageCount > 50)
                    throw new InvalidDataException("PDF sayfa sayısı güvenli işleme sınırını aşıyor (1-50).");

                for (int i = 0; i < pageCount; i++)
                {
                    using (var img = (System.Drawing.Image)pdfDocType
                        .GetMethod("Render", new[] { typeof(int), typeof(int), typeof(int), typeof(bool) })
                        .Invoke(pdfDoc, new object[] { i, dpi, dpi, true }))
                    using (var ms = new MemoryStream())
                    {
                        if (img.Width <= 0 || img.Height <= 0 || img.Width > 12000 || img.Height > 12000
                            || (long)img.Width * img.Height > 40000000L)
                            throw new InvalidDataException("PDF sayfa boyutları güvenli işleme sınırını aşıyor.");
                var jpegEncoder = System.Drawing.Imaging.ImageCodecInfo.GetImageEncoders()
                    .FirstOrDefault(c => c.FormatID == System.Drawing.Imaging.ImageFormat.Jpeg.Guid);
                if (jpegEncoder == null)
                {
                    img.Save(ms, System.Drawing.Imaging.ImageFormat.Jpeg);
                }
                else
                {
                    using (var encoderParams = new System.Drawing.Imaging.EncoderParameters(1))
                    {
                        encoderParams.Param[0] = new System.Drawing.Imaging.EncoderParameter(
                            System.Drawing.Imaging.Encoder.Quality, 95L);
                        img.Save(ms, jpegEncoder, encoderParams);
                    }
                }

                        result.Add(new
                        {
                            pageNumber = i + 1,
                            imageBase64 = "data:image/jpeg;base64," + Convert.ToBase64String(ms.ToArray())
                        });
                    }
                }

                return result;
            }
            finally
            {
                if (pdfDoc != null)
                {
                    var disposeMethod = pdfDocType.GetMethod("Dispose");
                    if (disposeMethod != null)
                        disposeMethod.Invoke(pdfDoc, null);
                }
            }
        }
    }
}
