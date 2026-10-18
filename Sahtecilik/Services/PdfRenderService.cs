using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Net.Http;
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
            var handler = new HttpClientHandler { AllowAutoRedirect = true };
            _httpClient = new HttpClient(handler) { Timeout = TimeSpan.FromSeconds(60) };
            _httpClient.DefaultRequestHeaders.UserAgent.ParseAdd(
                "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/124.0 Safari/537.36");
            _httpClient.DefaultRequestHeaders.Accept.ParseAdd("application/pdf,*/*");
        }

        private static string UrlCacheKey(string url) => "pdfurl_" + url;

        /// <summary>
        /// Doğrudan byte dizisi (örn: yüklenen dosya) üzerinden PDF oturumu başlatır.
        /// </summary>
        public PdfSessionInfo InitializePdfSessionFromBytes(byte[] pdfBytes)
        {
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
                        return (int)pageCountProp.GetValue(document);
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
        public async Task<PdfSessionInfo> InitializePdfSessionAsync(string url)
        {
            if (string.IsNullOrWhiteSpace(url))
                throw new ArgumentException("PDF URL boş olamaz.");

            if (!url.StartsWith("http://", StringComparison.OrdinalIgnoreCase) && !url.StartsWith("https://", StringComparison.OrdinalIgnoreCase))
                url = "http://" + url;

            if (!Uri.TryCreate(url, UriKind.Absolute, out var uri))
                throw new ArgumentException("Geçersiz URL formatı.");

            // Aynı URL için zaten geçerli bir oturum varsa tekrar indirme
            var urlKey = UrlCacheKey(url);
            if (HttpRuntime.Cache.Get(urlKey) is PdfSessionInfo existing &&
                HttpRuntime.Cache.Get(existing.SessionId) is byte[])
            {
                return existing;
            }

            using (var response = await _httpClient.GetAsync(uri, HttpCompletionOption.ResponseHeadersRead))
            {
                response.EnsureSuccessStatusCode();

                // Maksimum dosya boyutu kontrolü (Riskli büyük dosyaları RAM'den koruma) - Örn: 50MB
                var contentLength = response.Content.Headers.ContentLength;
                if (contentLength.HasValue && contentLength.Value > 50 * 1024 * 1024)
                    throw new Exception("PDF dosya boyutu çok büyük (Maks. 50MB izni var).");

                // RAM üzerine indirme
                byte[] pdfBytes = await response.Content.ReadAsByteArrayAsync();

                var sessionInfo = InitializePdfSessionFromBytes(pdfBytes);

                // URL -> oturum eşlemesini cache'e kaydet (aynı süre)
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

        /// <summary>
        /// Cache üzerinde var olan PDF bytes'ına erişip spesifik bir sayfasını render eder.
        /// (Pagination / Lazy Load Request)
        /// </summary>
        public string GetSinglePageBase64(string sessionId, int pageIndex, int dpi)
        {
            // Session kontrol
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