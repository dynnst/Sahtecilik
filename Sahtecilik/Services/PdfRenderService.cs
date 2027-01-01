using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Net.Sockets;
using System.Reflection;
using System.Threading.Tasks;
using System.Web; // HttpRuntime Cache için

namespace Sahtecilik.Services
{
    public class PdfSessionInfo
    {
        public string SessionId { get; set; }
        public int PageCount { get; set; }
    }

    /// <summary>
    /// Ağdaki URL veya yüklenen PDF dosyasını RAM'e depolayarak sayfa bazlı Lazy Render işlemini yapar.
    /// Diske asla veri yazılmaz. RAM'deki yük Limit ve Sliding Expiration ile yönetilir.
    /// </summary>
    public class PdfRenderService
    {
        private static readonly HttpClient _httpClient;

        static PdfRenderService()
        {
            var handler = new HttpClientHandler { AllowAutoRedirect = false, UseProxy = false };
            _httpClient = new HttpClient(handler) { Timeout = TimeSpan.FromSeconds(60) };
            _httpClient.DefaultRequestHeaders.UserAgent.ParseAdd(
                "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0 Safari/537.36");
            _httpClient.DefaultRequestHeaders.Accept.ParseAdd("application/pdf,*/*");
        }

        private static string UrlCacheKey(string url, string ownerId) => "pdfurl_" + ownerId + "_" + url;
        private static string OwnerCacheKey(string sessionId) => "pdfowner_" + sessionId;

        /// <summary>
        /// Doğrudan byte dizisi (örn: yüklenen dosya) üzerinden PDF oturumu başlatır.
        /// </summary>
        public PdfSessionInfo InitializePdfSessionFromBytes(byte[] pdfBytes, string ownerId)
        {
            if (string.IsNullOrWhiteSpace(ownerId))
                throw new UnauthorizedAccessException("PDF oturumu için kullanıcı kimliği gerekli.");
            if (pdfBytes == null || pdfBytes.Length < 5)
                throw new Exception("PDF içeriği boş veya geçersiz.");

            if (pdfBytes.Length > 50 * 1024 * 1024)
                throw new Exception("PDF dosya boyutu çok büyük (Maks. 50MB izni var).");

            if (pdfBytes[0] != 0x25 || pdfBytes[1] != 0x50 || pdfBytes[2] != 0x44 || pdfBytes[3] != 0x46)
            {
                var preview = System.Text.Encoding.ASCII.GetString(pdfBytes, 0, Math.Min(64, pdfBytes.Length))
                                  .Replace("\r", " ").Replace("\n", " ").Trim();
                throw new Exception(
                    $"Yüklenen dosya geçerli bir PDF değil (%PDF başlığı bulunamadı, ilk byte'lar: \"{preview}\"). " +
                    "Lütfen doğrudan bir PDF dosyası seçtiğinizden emin olun.");
            }

            int pageCount = GetPdfPageCount(pdfBytes);
            string sessionId = Guid.NewGuid().ToString("N");

            // Bellekte tut (10 Dakika hareketsiz kalınca silinir Memory Leak olmaz)
            HttpRuntime.Cache.Insert(
                sessionId,
                pdfBytes,
                null,
                System.Web.Caching.Cache.NoAbsoluteExpiration,
                TimeSpan.FromMinutes(10)
            );
            HttpRuntime.Cache.Insert(
                OwnerCacheKey(sessionId),
                ownerId,
                null,
                System.Web.Caching.Cache.NoAbsoluteExpiration,
                TimeSpan.FromMinutes(10)
            );

            return new PdfSessionInfo { SessionId = sessionId, PageCount = pageCount };
        }

        private static int GetPdfPageCount(byte[] pdfBytes)
        {
            try
            {
                Assembly pdfiumAssembly = Assembly.Load("PdfiumViewer");
                Type pdfDocType = pdfiumAssembly.GetType("PdfiumViewer.PdfDocument");
                var loadMethod = pdfDocType.GetMethod("Load", new[] { typeof(Stream) });

                using (var ms = new MemoryStream(pdfBytes))
                {
                    object document = null;
                    try
                    {
                        document = loadMethod.Invoke(null, new object[] { ms });
                        var pageCountProp = pdfDocType.GetProperty("PageCount");
                        int pageCount = (int)pageCountProp.GetValue(document);
                        if (pageCount <= 0 || pageCount > 500)
                            throw new InvalidDataException("PDF sayfa sayısı güvenli işleme sınırını aşıyor (1-500).");
                        return pageCount;
                    }
                    finally
                    {
                        if (document != null)
                            pdfDocType.GetMethod("Dispose")?.Invoke(document, null);
                    }
                }
            }
            catch (Exception ex)
            {
                if (ex is TargetInvocationException tie && (tie.InnerException is DllNotFoundException || tie.InnerException?.Message.Contains("pdfium") == true))
                    throw new Exception("NATIVE HATA: pdfium.dll eksik veya uyumsuz!", tie.InnerException);

                throw new Exception("PDF mimarisi çözümlenemedi. Geçerli bir PDF olduğundan emin olun.", ex);
            }
        }

        /// <summary>
        /// PDF dosyasını belleğe indirir, sayfa sayısını öğrenir ve RAM Cache'te tutar.
        /// Aynı URL için zaten geçerli bir oturum varsa tekrar indirmez.
        /// </summary>
        public async Task<PdfSessionInfo> InitializePdfSessionAsync(string url, string ownerId)
        {
            if (string.IsNullOrWhiteSpace(ownerId))
                throw new UnauthorizedAccessException("PDF oturumu için kullanıcı kimliği gerekli.");
            if (string.IsNullOrWhiteSpace(url))
                throw new ArgumentException("PDF URL boş olamaz.");
            if (url.Length > 2048)
                throw new ArgumentException("PDF URL uzunluğu izin verilen sınırı aşıyor.");

            if (!url.StartsWith("http://", StringComparison.OrdinalIgnoreCase) && !url.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                url = "http://" + url;

            if (!Uri.TryCreate(url, UriKind.Absolute, out var uri))
                throw new ArgumentException("Geçersiz URL formatı.");

            // Aynı URL için zaten geçerli bir oturum varsa tekrar indirme
            var urlKey = UrlCacheKey(url, ownerId);
            if (HttpRuntime.Cache.Get(urlKey) is PdfSessionInfo existing &&
                HttpRuntime.Cache.Get(existing.SessionId) is byte[])
            {
                return existing;
            }

            var currentUri = uri;
            for (var redirectCount = 0; redirectCount <= 5; redirectCount++)
            {
                await EnsurePublicDestinationAsync(currentUri);
                using (var response = await _httpClient.GetAsync(currentUri, HttpCompletionOption.ResponseHeadersRead))
                {
                    if ((int)response.StatusCode >= 300 && (int)response.StatusCode < 400)
                    {
                        if (response.Headers.Location == null || redirectCount == 5)
                            throw new Exception("PDF adresi çok fazla veya geçersiz yönlendirme içeriyor.");
                        currentUri = response.Headers.Location.IsAbsoluteUri
                            ? response.Headers.Location
                            : new Uri(currentUri, response.Headers.Location);
                        continue;
                    }

                    response.EnsureSuccessStatusCode();

                    const int maxPdfBytes = 50 * 1024 * 1024;
                    var contentLength = response.Content.Headers.ContentLength;
                    if (contentLength.HasValue && contentLength.Value > maxPdfBytes)
                        throw new Exception("PDF dosya boyutu çok büyük (Maks. 50MB izni var).");

                    using (var source = await response.Content.ReadAsStreamAsync())
                    using (var buffer = new MemoryStream())
                    {
                        var chunk = new byte[81920];
                        int read;
                        while ((read = await source.ReadAsync(chunk, 0, chunk.Length)) > 0)
                        {
                            if (buffer.Length + read > maxPdfBytes)
                                throw new Exception("PDF dosya boyutu çok büyük (Maks. 50MB izni var).");
                            buffer.Write(chunk, 0, read);
                        }

                        var sessionInfo = InitializePdfSessionFromBytes(buffer.ToArray(), ownerId);

                        HttpRuntime.Cache.Insert(
                            urlKey,
                            sessionInfo,
                            null,
                            System.Web.Caching.Cache.NoAbsoluteExpiration,
                            TimeSpan.FromMinutes(10)
                        );

                        return sessionInfo;
                    }
                }
            }

            throw new Exception("PDF adresi alınamadı.");
        }

        private static async Task EnsurePublicDestinationAsync(Uri uri)
        {
            if (uri == null || (uri.Scheme != Uri.UriSchemeHttp && uri.Scheme != Uri.UriSchemeHttps)
                || !string.IsNullOrEmpty(uri.UserInfo) || (uri.Port != 80 && uri.Port != 443))
                throw new ArgumentException("PDF adresi yalnızca herkese açık HTTP/HTTPS sunucularından alınabilir.");

            var host = uri.DnsSafeHost.TrimEnd('.');
            if (string.Equals(host, "localhost", StringComparison.OrdinalIgnoreCase)
                || host.EndsWith(".localhost", StringComparison.OrdinalIgnoreCase)
                || host.EndsWith(".local", StringComparison.OrdinalIgnoreCase))
                throw new UnauthorizedAccessException("Yerel ağ adreslerinden PDF alınamaz.");

            IPAddress[] addresses;
            IPAddress literalAddress;
            if (IPAddress.TryParse(host, out literalAddress))
                addresses = new[] { literalAddress };
            else
                addresses = await Dns.GetHostAddressesAsync(host);

            if (addresses == null || addresses.Length == 0 || addresses.Any(IsNonPublicAddress))
                throw new UnauthorizedAccessException("PDF adresi genel internet üzerindeki bir sunucuya çözümlenmiyor.");
        }

        private static bool IsNonPublicAddress(IPAddress address)
        {
            if (address.IsIPv4MappedToIPv6)
                return IsNonPublicAddress(address.MapToIPv4());
            if (IPAddress.IsLoopback(address) || address.Equals(IPAddress.Any) || address.Equals(IPAddress.IPv6Any)
                || address.Equals(IPAddress.IPv6None) || address.IsIPv6LinkLocal || address.IsIPv6SiteLocal
                || address.IsIPv6Multicast)
                return true;

            var bytes = address.GetAddressBytes();
            if (address.AddressFamily == AddressFamily.InterNetwork)
            {
                int a = bytes[0], b = bytes[1], c = bytes[2];
                return a == 0 || a == 10 || a == 127 || (a == 100 && b >= 64 && b <= 127)
                    || (a == 169 && b == 254) || (a == 172 && b >= 16 && b <= 31)
                    || (a == 192 && (b == 168 || (b == 0 && c == 0) || (b == 0 && c == 2) || (b == 88 && c == 99)))
                    || (a == 198 && (b == 18 || b == 19 || (b == 51 && c == 100)))
                    || (a == 203 && b == 0 && c == 113) || a >= 224;
            }

            if (address.AddressFamily == AddressFamily.InterNetworkV6)
            {
                bool documentationRange = bytes[0] == 0x20 && bytes[1] == 0x01
                    && bytes[2] == 0x0D && bytes[3] == 0xB8;
                return documentationRange || (bytes[0] & 0xFE) == 0xFC; // documentation and unique-local ranges
            }
            return false;
        }

        /// <summary>
        /// Cache üzerinde var olan PDF bytes'ına erişip spesifik bir sayfasını render eder.
        /// (Pagination / Lazy Load Request)
        /// </summary>
        public string GetSinglePageBase64(string sessionId, int pageIndex, int dpi, string ownerId)
        {
            // Session ID is a bearer-like identifier; bind it to the authenticated owner as well.
            var sessionOwner = HttpRuntime.Cache.Get(OwnerCacheKey(sessionId)) as string;
            if (string.IsNullOrWhiteSpace(ownerId)
                || !string.Equals(sessionOwner, ownerId, StringComparison.OrdinalIgnoreCase))
                throw new UnauthorizedAccessException("Bu PDF oturumuna erişim yetkiniz bulunmuyor.");

            var cachedBytes = HttpRuntime.Cache.Get(sessionId) as byte[];
            if (cachedBytes == null)
                throw new Exception("PDF oturumu zaman aşımına uğramış veya geçersiz. Lütfen sayfayı yenileyiniz.");

            Assembly pdfiumAssembly = Assembly.Load("PdfiumViewer");
            Type pdfDocType = pdfiumAssembly.GetType("PdfiumViewer.PdfDocument");
            var loadMethod = pdfDocType.GetMethod("Load", new[] { typeof(Stream) });
            var renderMethod = pdfDocType.GetMethod("Render", new[] { typeof(int), typeof(int), typeof(int), typeof(bool) });

            object document = null;
            try
            {
                using (var ms = new MemoryStream(cachedBytes))
                {
                    document = loadMethod.Invoke(null, new object[] { ms });

                    var pageCountProp = pdfDocType.GetProperty("PageCount");
                    int totalPages = (int)pageCountProp.GetValue(document);

                    if (pageIndex < 0 || pageIndex >= totalPages)
                        throw new ArgumentOutOfRangeException("Geçersiz sayfa indeksi.");

                    // İstenilen tek sayfanın Render işlemi
                    using (var image = (Image)renderMethod.Invoke(document, new object[] { pageIndex, dpi, dpi, true }))
                    using (var imgStream = new MemoryStream())
                    {
                        var encoder = GetEncoder(ImageFormat.Jpeg);
                        var encoderParams = new EncoderParameters(1);
                        // OCR hazırlığı için Compression kalitesi (%90 ideal)
                        encoderParams.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, 90L);

                        image.Save(imgStream, encoder, encoderParams);
                        return $"data:image/jpeg;base64,{Convert.ToBase64String(imgStream.ToArray())}";
                    }
                }
            }
            finally
            {
                if (document != null)
                {
                    var disposeMethod = pdfDocType.GetMethod("Dispose");
                    disposeMethod?.Invoke(document, null);
                }
            }
        }

        private ImageCodecInfo GetEncoder(ImageFormat format)
        {
            ImageCodecInfo[] codecs = ImageCodecInfo.GetImageDecoders();
            foreach (ImageCodecInfo codec in codecs)
            {
                if (codec.FormatID == format.Guid)
                    return codec;
            }
            return null;
        }
    }
}
