using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Text.RegularExpressions;
using System.Web;
using Newtonsoft.Json.Linq;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    /// <summary>
    /// EdisonTD (https://www.edisontd.nl) gibi harici kaynaklardan belge ve görselleri
    /// çekerek otomatik olarak referans belge paketi oluþturan servis.
    /// </summary>
    public class ExternalPackageScraperService
    {
        public class ScrapedDocumentData
        {
            public string Country { get; set; }
            public string DocumentType { get; set; }
            public string Description { get; set; }
            public Dictionary<string, byte[]> Images { get; set; } = new Dictionary<string, byte[]>();
            public List<RegionData> Regions { get; set; } = new List<RegionData>();
            public string SourceUrl { get; set; }
            public string SourceDocumentId { get; set; }
        }

        public class RegionData
        {
            public string RegionType { get; set; }
            public string CustomRegionName { get; set; }
            public int X { get; set; }
            public int Y { get; set; }
            public int Width { get; set; }
            public int Height { get; set; }
        }

        /// <summary>
        /// EdisonTD URL'sinden belge metadata'sý ve görselleri çeker.
        /// Örnek: https://www.edisontd.nl/document-details/8168
        /// </summary>
        public static ScrapedDocumentData ScrapeEdisonTdDocument(string documentUrl)
        {
            if (string.IsNullOrWhiteSpace(documentUrl))
                throw new ArgumentNullException(nameof(documentUrl));

            var data = new ScrapedDocumentData { SourceUrl = documentUrl };

            try
            {
                // Document ID'yi URL'den çýkart
                var match = Regex.Match(documentUrl, @"/document-details/(\d+)");
                if (!match.Success)
                    throw new InvalidOperationException("Geçersiz EdisonTD URL formatý.");

                data.SourceDocumentId = match.Groups[1].Value;

                // HTML sayfasýný indir
                using (var client = new WebClient())
                {
                    client.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)");
                    string html = client.DownloadString(documentUrl);

                    // Basit metatag çýkarýmý
                    ExtractMetadataFromHtml(html, data);

                    // Görselleri çýkart ve indir
                    ExtractAndDownloadImages(html, data, documentUrl);
                }

                return data;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine(string.Format("EdisonTD scraping hatasý: {0} - {1}", documentUrl, ex.Message));
                throw new InvalidOperationException(string.Format("Belge çekme baþarýsýz: {0}", ex.Message), ex);
            }
        }

        /// <summary>
        /// Genel bir kaynaktan (OpenData vb.) JSON API üzerinden belge verileri çeker.
        /// </summary>
        public static ScrapedDocumentData ScrapeFromJsonApi(string apiUrl, string documentId)
        {
            if (string.IsNullOrWhiteSpace(apiUrl))
                throw new ArgumentNullException(nameof(apiUrl));

            var data = new ScrapedDocumentData { SourceUrl = apiUrl, SourceDocumentId = documentId };

            try
            {
                using (var client = new WebClient())
                {
                    client.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)");
                    string json = client.DownloadString(apiUrl);

                    var jObj = JObject.Parse(json);

                    // JSON yapýsýný ayrýþtýr
                    data.Country = (string)jObj["country"] ?? "Bilinmiyor";
                    data.DocumentType = (string)jObj["documentType"] ?? "Belge";
                    data.Description = (string)jObj["description"] ?? "";

                    // Resim URL'lerini iþle
                    var imagesArray = jObj["images"] as JArray ?? new JArray();
                    foreach (var imgObj in imagesArray)
                    {
                        string imgUrl = (string)imgObj["url"];
                        string imgType = (string)imgObj["type"] ?? "image";

                        if (!string.IsNullOrWhiteSpace(imgUrl))
                        {
                            byte[] imgBytes = DownloadImageBytes(imgUrl);
                            if (imgBytes != null && imgBytes.Length > 0)
                            {
                                data.Images[imgType] = imgBytes;
                            }
                        }
                    }
                }

                return data;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine(string.Format("JSON API scraping hatasý: {0} - {1}", apiUrl, ex.Message));
                throw new InvalidOperationException(string.Format("JSON API verileri çekme baþarýsýz: {0}", ex.Message), ex);
            }
        }

        private static void ExtractMetadataFromHtml(string html, ScrapedDocumentData data)
        {
            try
            {
                // OpenGraph metatag'larýndan çýkart
                var countryMatch = Regex.Match(html, @"<meta\s+property=""og:title""\s+content=""([^""]*)""", RegexOptions.IgnoreCase);
                if (countryMatch.Success)
                {
                    data.Country = System.Net.WebUtility.HtmlDecode(countryMatch.Groups[1].Value.Trim());
                }

                var descMatch = Regex.Match(html, @"<meta\s+property=""og:description""\s+content=""([^""]*)""", RegexOptions.IgnoreCase);
                if (descMatch.Success)
                {
                    data.Description = System.Net.WebUtility.HtmlDecode(descMatch.Groups[1].Value.Trim());
                }

                // H1 veya baþlýk etiketlerinden
                var h1Match = Regex.Match(html, @"<h1[^>]*>([^<]+)</h1>", RegexOptions.IgnoreCase);
                if (h1Match.Success && string.IsNullOrWhiteSpace(data.Country))
                {
                    data.Country = System.Net.WebUtility.HtmlDecode(h1Match.Groups[1].Value.Trim());
                }

                // Boþ alanlarý doldur
                if (string.IsNullOrWhiteSpace(data.Country))
                    data.Country = "Ýçe Aktarýlan Belge";
                if (string.IsNullOrWhiteSpace(data.DocumentType))
                    data.DocumentType = "EdisonTD Referans";
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine(string.Format("Metadata çýkarma kýsmi baþarýsýz: {0}", ex.Message));
                data.Country = "Ýçe Aktarýlan Belge";
                data.DocumentType = "EdisonTD Referans";
            }
        }

        private static void ExtractAndDownloadImages(string html, ScrapedDocumentData data, string sourceUrl)
        {
            try
            {
                // Resim URL'lerini bul
                var imgMatches = Regex.Matches(html, @"<img[^>]+src=""([^""]+)""[^>]*(?:alt=""([^""]*)"")?", RegexOptions.IgnoreCase);

                var spectralTypes = new[] { "vis", "visible", "uv", "ir", "infrared", "watermark", "filigran", "microprint", "micro" };
                int imgIndex = 0;

                foreach (Match imgMatch in imgMatches)
                {
                    string imgUrl = imgMatch.Groups[1].Value;
                    string altText = imgMatch.Groups[2].Value ?? string.Format("image_{0}", imgIndex);

                    if (string.IsNullOrWhiteSpace(imgUrl))
                        continue;

                    // Mutlak URL'e dönüþtür
                    if (!imgUrl.StartsWith("http"))
                    {
                        try
                        {
                            imgUrl = new Uri(new Uri(sourceUrl), imgUrl).AbsoluteUri;
                        }
                        catch
                        {
                            continue;
                        }
                    }

                    // Resim türünü tahmin et
                    string imgType = Regex.Replace(altText.ToLower(), @"[^a-z0-9_]", "_");

                    byte[] imgBytes = DownloadImageBytes(imgUrl);
                    if (imgBytes != null && imgBytes.Length > 1000) // En az 1KB
                    {
                        bool isSpectral = spectralTypes.Any(t => imgType.Contains(t));
                        string key = isSpectral ? imgType : string.Format("extra_{0}", imgIndex);

                        if (!data.Images.ContainsKey(key))
                        {
                            data.Images[key] = imgBytes;
                            imgIndex++;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine(string.Format("Resim çýkarma kýsmi baþarýsýz: {0}", ex.Message));
            }
        }

        private static byte[] DownloadImageBytes(string imageUrl)
        {
            try
            {
                using (var client = new WebClient())
                {
                    client.Headers.Add("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64)");
                    return client.DownloadData(imageUrl);
                }
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.WriteLine(string.Format("Resim indirme hatasý ({0}): {1}", imageUrl, ex.Message));
                return null;
            }
        }

        /// <summary>
        /// Çekilen verileri ReferenceDocument'a dönüþtür.
        /// </summary>
        public static ReferenceDocument ConvertToReferenceDocument(ScrapedDocumentData data, string createdBy)
        {
            var doc = new ReferenceDocument
            {
                Country = data.Country ?? "Bilinmiyor",
                DocumentType = data.DocumentType ?? "Belge",
                Description = string.Format("{0}\n[Kaynak: {1}]", data.Description, data.SourceUrl),
                CreatedBy = createdBy ?? "Sistem",
                CreatedAt = DateTime.Now,
                SharingScope = "Public"
            };

            return doc;
        }

        /// <summary>
        /// Çekilen görselleri kaydedip ReferenceDocument'e baðla.
        /// </summary>
        public static void SaveImagesToDocument(ScrapedDocumentData data, ReferenceDocument doc)
        {
            if (data == null || data.Images == null || data.Images.Count == 0)
                return;

            string uploadDir = UploadStorage.GetUploadDirectory("References");

            // Standart spektral görselleri eþle
            var spectralMapping = new Dictionary<string, string>
            {
                { "vis", "VisibleImagePath" },
                { "visible", "VisibleImagePath" },
                { "uv", "UvImagePath" },
                { "ir", "IrImagePath" },
                { "infrared", "IrImagePath" },
                { "watermark", "WatermarkImagePath" },
                { "filigran", "WatermarkImagePath" },
                { "microprint", "MicroPrintImagePath" },
                { "micro", "MicroPrintImagePath" }
            };

            var processedTypes = new HashSet<string>();

            // Standart görselleri ata
            foreach (var kvp in data.Images)
            {
                string key = kvp.Key.ToLower();
                byte[] imgBytes = kvp.Value;

                foreach (var mapping in spectralMapping)
                {
                    if (key.Contains(mapping.Key) && !processedTypes.Contains(mapping.Value))
                    {
                        string fileName = string.Format("ref_{0}_{1}.jpg", mapping.Key, Guid.NewGuid().ToString("N"));
                        string fullPath = Path.Combine(uploadDir, fileName);

                        // JPEG'e dönüþtür
                        byte[] jpegBytes = ProtectedReferenceImageService.ConvertToJpegBytes(imgBytes, 92L) ?? imgBytes;
                        File.WriteAllBytes(fullPath, jpegBytes);

                        var propInfo = typeof(ReferenceDocument).GetProperty(mapping.Value);
                        if (propInfo != null)
                        {
                            propInfo.SetValue(doc, string.Format("~/Uploads/References/{0}", fileName));
                            processedTypes.Add(mapping.Value);
                        }

                        break;
                    }
                }
            }

            // Kalan görselleri ek spektral görseller olarak kaydet
            int extraIdx = 1;
            foreach (var kvp in data.Images)
            {
                string key = kvp.Key.ToLower();
                bool alreadyProcessed = spectralMapping.Keys.Any(spKey => key.Contains(spKey));

                if (!alreadyProcessed)
                {
                    string fileName = string.Format("ref_extra_{0}_{1}.jpg", extraIdx, Guid.NewGuid().ToString("N"));
                    string fullPath = Path.Combine(uploadDir, fileName);

                    byte[] jpegBytes = ProtectedReferenceImageService.ConvertToJpegBytes(kvp.Value, 92L) ?? kvp.Value;
                    File.WriteAllBytes(fullPath, jpegBytes);

                    var refImg = new ReferenceDocumentImage
                    {
                        ReferenceDocumentId = doc.Id,
                        ChannelType = SpectralChannelType.Other,
                        Title = kvp.Key,
                        ImagePath = string.Format("~/Uploads/References/{0}", fileName),
                        Description = "Harici kaynaktan aktarýlan görseli",
                        SortOrder = extraIdx,
                        CreatedAt = DateTime.Now
                    };

                    doc.AdditionalImages.Add(refImg);
                    extraIdx++;
                }
            }
        }
    }
}
