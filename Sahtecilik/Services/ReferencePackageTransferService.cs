using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using Sahtecilik.Data;
using Sahtecilik.Models;
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;

namespace Sahtecilik.Services
{
    /// <summary>
    /// CEZAM ve Adli Belge İnceleme Standartlarında Referans Belge Paket Transfer Servisi.
    /// Referans belgeleri (VIS, UV, IR, Filigran, Mikrobaskı katmanları ve güvenlik bölgeleri ile birlikte)
    /// .refpkg (.zip) formatında dışa aktarır (Export) ve içe aktarır (Import).
    /// </summary>
    public static class ReferencePackageTransferService
    {
        public const string PackageExtension = ".refpkg";
        public const string ManifestFileName = "manifest.json";
        public const string RegionsFileName = "regions.json";
        private const long MaxPackageBytes = 50L * 1024 * 1024;
        private const long MaxEntryBytes = 20L * 1024 * 1024;
        private const long MaxExpandedBytes = 50L * 1024 * 1024;
        private const int MaxArchiveEntries = 100;

        /// <summary>
        /// Tekil bir referans belgeyi tüm spektral katmanları ve adli inceleme bölgeleriyle birlikte .refpkg olarak paketler.
        /// </summary>
        public static (byte[] bytes, string fileName) ExportPackage(int documentId, AppDbContext dbContext)
        {
            if (dbContext == null) throw new ArgumentNullException(nameof(dbContext));

            var doc = dbContext.ReferenceDocuments
                .Include("Regions")
                .Include("AdditionalImages")
                .FirstOrDefault(d => d.Id == documentId);
            if (doc == null)
            {
                throw new FileNotFoundException($"#{documentId} numaralı referans belge bulunamadı.");
            }

            using (var memoryStream = new MemoryStream())
            {
                using (var archive = new ZipArchive(memoryStream, ZipArchiveMode.Create, true, Encoding.UTF8))
                {
                    var manifest = new JObject
                    {
                        ["packageFormat"] = "CEZAM-RefPackage-V1",
                        ["exportedAt"] = DateTime.UtcNow.ToString("o"),
                        ["id"] = doc.Id,
                        ["country"] = doc.Country,
                        ["documentType"] = doc.DocumentType,
                        ["description"] = doc.Description,
                        ["createdBy"] = doc.CreatedBy,
                        ["createdAt"] = doc.CreatedAt.ToString("o")
                    };

                    // Spektral Görselleri Arşive Ekle
                    AddImageToArchive(archive, doc.VisibleImagePath, "vis.jpg", manifest, "visibleImage");
                    AddImageToArchive(archive, doc.UvImagePath, "uv.jpg", manifest, "uvImage");
                    AddImageToArchive(archive, doc.IrImagePath, "ir.jpg", manifest, "irImage");
                    AddImageToArchive(archive, doc.WatermarkImagePath, "watermark.jpg", manifest, "watermarkImage");
                    AddImageToArchive(archive, doc.MicroPrintImagePath, "microprint.jpg", manifest, "microPrintImage");

                    // Adli Bölgeler (Regions)
                    if (doc.Regions != null && doc.Regions.Any())
                    {
                        var regionsArray = new JArray();
                        foreach (var r in doc.Regions)
                        {
                            regionsArray.Add(new JObject
                            {
                                ["regionType"] = (int)r.RegionType,
                                ["regionTypeName"] = r.RegionType.ToString(),
                                ["customRegionName"] = r.CustomRegionName,
                                ["x"] = r.X,
                                ["y"] = r.Y,
                                ["width"] = r.Width,
                                ["height"] = r.Height
                            });
                        }
                        manifest["regions"] = regionsArray;

                        var regEntry = archive.CreateEntry(RegionsFileName, CompressionLevel.Optimal);
                        using (var writer = new StreamWriter(regEntry.Open(), Encoding.UTF8))
                        {
                            writer.Write(regionsArray.ToString(Formatting.Indented));
                        }
                    }

                    // Dinamik Ek Spektral Görselleri Arşive Ekle
                    if (doc.AdditionalImages != null && doc.AdditionalImages.Any())
                    {
                        var addImagesArray = new JArray();
                        int idx = 1;
                        foreach (var img in doc.AdditionalImages)
                        {
                            string archiveFileName = $"extra_{idx}_{img.ChannelType}.jpg";
                            AddImageToArchive(archive, img.ImagePath, archiveFileName, null, null);
                            addImagesArray.Add(new JObject
                            {
                                ["channelType"] = (int)img.ChannelType,
                                ["channelTypeName"] = img.ChannelType.ToString(),
                                ["title"] = img.Title,
                                ["archiveFileName"] = archiveFileName,
                                ["description"] = img.Description,
                                ["wavelengthOrAngle"] = img.WavelengthOrAngle,
                                ["sortOrder"] = img.SortOrder
                            });
                            idx++;
                        }
                        manifest["additionalImages"] = addImagesArray;
                    }

                    // Manifest Dosyasını Yaz
                    var manifestEntry = archive.CreateEntry(ManifestFileName, CompressionLevel.Optimal);
                    using (var writer = new StreamWriter(manifestEntry.Open(), Encoding.UTF8))
                    {
                        writer.Write(manifest.ToString(Formatting.Indented));
                    }
                }

                string safeCountry = CleanFileName(doc.Country ?? "Bilinmeyen");
                string safeType = CleanFileName(doc.DocumentType ?? "Belge");
                string fileName = $"CEZAM_RefPkg_{safeCountry}_{safeType}_{doc.Id}{PackageExtension}";

                return (memoryStream.ToArray(), fileName);
            }
        }

        /// <summary>
        /// Sistemdeki tüm referans belgeleri tek bir arşivde (.zip) toplu yedekleme/transfer için dışa aktarır.
        /// </summary>
        public static (byte[] bytes, string fileName) ExportAllPackages(AppDbContext dbContext)
        {
            if (dbContext == null) throw new ArgumentNullException(nameof(dbContext));

            var allDocs = dbContext.ReferenceDocuments
                .Include("Regions")
                .Include("AdditionalImages")
                .ToList();

            using (var memoryStream = new MemoryStream())
            {
                using (var masterArchive = new ZipArchive(memoryStream, ZipArchiveMode.Create, true, Encoding.UTF8))
                {
                    foreach (var doc in allDocs)
                    {
                        try
                        {
                            var (singlePkgBytes, singlePkgName) = ExportPackage(doc.Id, dbContext);
                            var entry = masterArchive.CreateEntry(singlePkgName, CompressionLevel.Fastest);
                            using (var entryStream = entry.Open())
                            {
                                entryStream.Write(singlePkgBytes, 0, singlePkgBytes.Length);
                            }
                        }
                        catch { }
                    }
                }

                string fileName = $"CEZAM_Toplu_Referans_Kutuphane_{DateTime.Now:yyyyMMdd_HHmm}.zip";
                return (memoryStream.ToArray(), fileName);
            }
        }

        /// <summary>
        /// Yüklenen .refpkg veya .zip arşivini sisteme yeni bir referans belge olarak içe aktarır.
        /// </summary>
        public static ReferenceDocument ImportPackage(Stream packageStream, string uploadedBy, AppDbContext dbContext)
        {
            if (packageStream == null) throw new ArgumentNullException(nameof(packageStream));
            if (dbContext == null) throw new ArgumentNullException(nameof(dbContext));
            ValidatePackageStream(packageStream);

            using (var archive = new ZipArchive(packageStream, ZipArchiveMode.Read, true, Encoding.UTF8))
            {
                ValidateArchiveEntries(archive);
                var manifestEntry = archive.GetEntry(ManifestFileName);
                if (manifestEntry != null && manifestEntry.Length > 1024 * 1024)
                    throw new InvalidDataException("manifest.json 1 MB sınırını aşıyor.");
                if (manifestEntry == null)
                {
                    throw new InvalidDataException("Geçersiz referans paketi: manifest.json dosyası bulunamadı.");
                }

                JObject manifest;
                using (var reader = new StreamReader(manifestEntry.Open(), Encoding.UTF8))
                {
                    manifest = JObject.Parse(reader.ReadToEnd());
                }

                string uploadDir = UploadStorage.GetUploadDirectory("References");

                string country = (string)manifest["country"] ?? "Bilinmiyor";
                if (country.Length > 100) country = country.Substring(0, 100);

                string docType = (string)manifest["documentType"] ?? "Referans Belge";
                if (docType.Length > 100) docType = docType.Substring(0, 100);

                string desc = (string)manifest["description"] ?? "[CEZAM Referans Paket Transferi]";
                if (desc.Length > 500) desc = desc.Substring(0, 500);

                string createdBy = uploadedBy ?? (string)manifest["createdBy"] ?? "Sistem";
                if (createdBy.Length > 200) createdBy = createdBy.Substring(0, 200);

                string createdBySicil = (string)manifest["createdBySicil"];
                if (createdBySicil != null && createdBySicil.Length > 50) createdBySicil = createdBySicil.Substring(0, 50);

                string createdGate = (string)manifest["createdGate"];
                if (createdGate != null && createdGate.Length > 200) createdGate = createdGate.Substring(0, 200);

                string sharingScope = (string)manifest["sharingScope"] ?? "GateOnly";
                if (sharingScope.Length > 50) sharingScope = sharingScope.Substring(0, 50);

                var doc = new ReferenceDocument
                {
                    Country = country,
                    DocumentType = docType,
                    Description = desc,
                    CreatedBy = createdBy,
                    CreatedBySicil = createdBySicil,
                    CreatedGate = createdGate,
                    SharingScope = sharingScope,
                    CreatedAt = DateTime.Now
                };

                // Görselleri çıkarıp kaydet
                doc.VisibleImagePath = ExtractAndSaveImage(archive, (string)manifest["visibleImage"], "vis", uploadDir);
                doc.UvImagePath = ExtractAndSaveImage(archive, (string)manifest["uvImage"], "uv", uploadDir);
                doc.IrImagePath = ExtractAndSaveImage(archive, (string)manifest["irImage"], "ir", uploadDir);
                doc.WatermarkImagePath = ExtractAndSaveImage(archive, (string)manifest["watermarkImage"], "watermark", uploadDir);
                doc.MicroPrintImagePath = ExtractAndSaveImage(archive, (string)manifest["microPrintImage"], "micro", uploadDir);

                dbContext.ReferenceDocuments.Add(doc);
                try
                {
                    dbContext.SaveChanges();
                }
                catch (System.Data.Entity.Validation.DbEntityValidationException dbEx)
                {
                    var errors = string.Join("; ", dbEx.EntityValidationErrors
                        .SelectMany(x => x.ValidationErrors)
                        .Select(x => $"{x.PropertyName}: {x.ErrorMessage}"));
                    throw new InvalidOperationException($"Referans belge doğrulama hatası ({errors})", dbEx);
                }

                // Güvenlik bölgelerini (DocumentRegions) geri yükle
                var regionsArray = manifest["regions"] as JArray;
                if (regionsArray != null)
                {
                    foreach (var rObj in regionsArray)
                    {
                        try
                        {
                            string customRegionName = (string)rObj["customRegionName"];
                            if (customRegionName != null && customRegionName.Length > 100)
                            {
                                customRegionName = customRegionName.Substring(0, 100);
                            }

                            var reg = new DocumentRegion
                            {
                                ReferenceDocumentId = doc.Id,
                                RegionType = (RegionType)(int)rObj["regionType"],
                                CustomRegionName = customRegionName,
                                X = (int)rObj["x"],
                                Y = (int)rObj["y"],
                                Width = (int)rObj["width"],
                                Height = (int)rObj["height"]
                            };
                            dbContext.DocumentRegions.Add(reg);
                        }
                        catch { }
                    }
                    try
                    {
                        dbContext.SaveChanges();
                    }
                    catch (System.Data.Entity.Validation.DbEntityValidationException dbEx)
                    {
                        var errors = string.Join("; ", dbEx.EntityValidationErrors
                            .SelectMany(x => x.ValidationErrors)
                            .Select(x => $"{x.PropertyName}: {x.ErrorMessage}"));
                        throw new InvalidOperationException($"Bölge kayıt doğrulama hatası ({errors})", dbEx);
                    }
                }

                // Ek Spektral Görselleri Geri Yükle
                var addImagesArray = manifest["additionalImages"] as JArray;
                if (addImagesArray != null && addImagesArray.Any())
                {
                    foreach (var item in addImagesArray)
                    {
                        try
                        {
                            string archFile = (string)item["archiveFileName"];
                            string prefix = "extra_" + (string)item["channelTypeName"];
                            string savedPath = ExtractAndSaveImage(archive, archFile, prefix, uploadDir);
                            if (!string.IsNullOrWhiteSpace(savedPath))
                            {
                                var refImg = new ReferenceDocumentImage
                                {
                                    ReferenceDocumentId = doc.Id,
                                    ChannelType = (SpectralChannelType)(int)item["channelType"],
                                    Title = (string)item["title"] ?? "Ek Spektral Görsel",
                                    ImagePath = savedPath,
                                    Description = (string)item["description"],
                                    WavelengthOrAngle = (string)item["wavelengthOrAngle"],
                                    SortOrder = (int)(item["sortOrder"] ?? 0),
                                    CreatedAt = DateTime.Now
                                };
                                dbContext.ReferenceDocumentImages.Add(refImg);
                            }
                        }
                        catch { }
                    }
                    try
                    {
                        dbContext.SaveChanges();
                    }
                    catch { }
                }

                return doc;
            }
        }

        /// <summary>
        /// Create.cshtml sayfasındayken kullanıcı paket yüklediğinde veritabanına kaydetmeden
        /// formu (Ülke, Tür, Açıklama ve 5 Katman görseli) anında doldurmak için paketi çözer.
        /// </summary>
        public static object ExtractPackageForPreview(Stream packageStream)
        {
            if (packageStream == null) throw new ArgumentNullException(nameof(packageStream));
            ValidatePackageStream(packageStream);

            using (var archive = new ZipArchive(packageStream, ZipArchiveMode.Read, true, Encoding.UTF8))
            {
                ValidateArchiveEntries(archive);
                var manifestEntry = archive.GetEntry(ManifestFileName);
                if (manifestEntry != null && manifestEntry.Length > 1024 * 1024)
                    throw new InvalidDataException("manifest.json 1 MB sınırını aşıyor.");
                if (manifestEntry == null)
                {
                    return new { success = false, message = "Geçersiz paket: manifest.json bulunamadı." };
                }

                JObject manifest;
                using (var reader = new StreamReader(manifestEntry.Open(), Encoding.UTF8))
                {
                    manifest = JObject.Parse(reader.ReadToEnd());
                }

                string visBase64 = ExtractEntryAsBase64(archive, (string)manifest["visibleImage"] ?? "vis.jpg");
                string uvBase64 = ExtractEntryAsBase64(archive, (string)manifest["uvImage"] ?? "uv.jpg");
                string irBase64 = ExtractEntryAsBase64(archive, (string)manifest["irImage"] ?? "ir.jpg");
                string watermarkBase64 = ExtractEntryAsBase64(archive, (string)manifest["watermarkImage"] ?? "watermark.jpg");
                string microBase64 = ExtractEntryAsBase64(archive, (string)manifest["microPrintImage"] ?? "microprint.jpg");

                int regionsCount = (manifest["regions"] as JArray)?.Count ?? 0;
                string regionsJson = (manifest["regions"] as JArray)?.ToString(Newtonsoft.Json.Formatting.None);

                return new
                {
                    success = true,
                    country = (string)manifest["country"],
                    documentType = (string)manifest["documentType"],
                    description = (string)manifest["description"],
                    visBase64 = visBase64,
                    uvBase64 = uvBase64,
                    irBase64 = irBase64,
                    watermarkBase64 = watermarkBase64,
                    microBase64 = microBase64,
                    regionsCount = regionsCount,
                    regionsJson = regionsJson,
                    message = $"Paket başarıyla çözümlendi: {manifest["country"]} – {manifest["documentType"]}"
                };
            }
        }

        #region Helper Methods

        private static void AddImageToArchive(ZipArchive archive, string virtualPath, string entryName, JObject manifest, string manifestKey)
        {
            if (string.IsNullOrWhiteSpace(virtualPath)) return;

            string physicalPath = UploadStorage.MapUploadsVirtualPath(virtualPath);
            if (!string.IsNullOrWhiteSpace(physicalPath) && File.Exists(physicalPath))
            {
                var entry = archive.CreateEntry(entryName, CompressionLevel.Optimal);
                using (var entryStream = entry.Open())
                using (var fileStream = File.OpenRead(physicalPath))
                {
                    fileStream.CopyTo(entryStream);
                }
                manifest[manifestKey] = entryName;
            }
        }

        private static string ExtractAndSaveImage(ZipArchive archive, string entryName, string prefix, string uploadDir)
        {
            if (string.IsNullOrWhiteSpace(entryName)) return null;

            var entry = archive.GetEntry(entryName);
            if (entry == null || entry.Length <= 0 || entry.Length > MaxEntryBytes) return null;

            string ext = Path.GetExtension(entryName).ToLowerInvariant();
            string[] allowed = { ".jpg", ".jpeg", ".png", ".bmp", ".tif", ".tiff", ".webp" };
            if (!allowed.Contains(ext))
                throw new InvalidDataException("Paket içinde izin verilmeyen görsel uzantısı var.");

            string safePrefix = CleanFileName(prefix);
            string fileName = $"ref_{safePrefix}_{Guid.NewGuid():N}{ext}";
            string fullPath = Path.Combine(uploadDir, fileName);

            try
            {
                using (var entryStream = entry.Open())
                using (var fileStream = File.Create(fullPath))
                    CopyBounded(entryStream, fileStream, MaxEntryBytes);

                using (var image = ProtectedReferenceImageService.LoadBitmapSafe(fullPath))
                {
                    if (image == null)
                        throw new InvalidDataException("Paket içindeki dosya geçerli veya güvenli bir görsel değil.");
                }

                return UploadStorage.ToUploadsVirtualPath("References", fileName);
            }
            catch
            {
                try { if (File.Exists(fullPath)) File.Delete(fullPath); } catch { }
                throw;
            }
        }

        private static string ExtractEntryAsBase64(ZipArchive archive, string entryName)
        {
            if (string.IsNullOrWhiteSpace(entryName)) return null;

            var entry = archive.GetEntry(entryName);
            if (entry == null) return null;
            if (entry.Length <= 0 || entry.Length > MaxEntryBytes)
                throw new InvalidDataException("Paket içindeki görsel boyutu izin verilen sınırı aşıyor.");
            string extension = Path.GetExtension(entryName).ToLowerInvariant();
            string[] allowed = { ".jpg", ".jpeg", ".png", ".bmp", ".tif", ".tiff", ".webp" };
            if (!allowed.Contains(extension))
                throw new InvalidDataException("Paket içindeki görsel uzantısı izin verilen türde değil.");

            using (var ms = new MemoryStream())
            {
                using (var source = entry.Open())
                    CopyBounded(source, ms, MaxEntryBytes);
                return Convert.ToBase64String(ms.ToArray());
            }
        }

        private static void ValidatePackageStream(Stream stream)
        {
            if (stream.CanSeek && (stream.Length - stream.Position) > MaxPackageBytes)
                throw new InvalidDataException("Referans paketi 50 MB sınırını aşıyor.");
        }

        private static void ValidateArchiveEntries(ZipArchive archive)
        {
            if (archive.Entries.Count == 0 || archive.Entries.Count > MaxArchiveEntries)
                throw new InvalidDataException("Paket içindeki dosya sayısı izin verilen sınırın dışında.");

            long expanded = 0;
            foreach (var entry in archive.Entries)
            {
                if (entry.Length < 0 || entry.Length > MaxEntryBytes)
                    throw new InvalidDataException("Paket içindeki bir dosya 20 MB sınırını aşıyor.");
                expanded += entry.Length;
                if (expanded > MaxExpandedBytes)
                    throw new InvalidDataException("Paketin açılmış toplam boyutu 100 MB sınırını aşıyor.");
                if (entry.CompressedLength == 0 && entry.Length > 0)
                    throw new InvalidDataException("Geçersiz sıkıştırılmış dosya girdisi.");
                if (entry.CompressedLength > 0 && entry.Length / Math.Max(1L, entry.CompressedLength) > 1000)
                    throw new InvalidDataException("Paketin sıkıştırma oranı güvenli sınırı aşıyor.");
            }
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
                    throw new InvalidDataException("Açılan dosya izin verilen boyut sınırını aşıyor.");
                destination.Write(buffer, 0, read);
            }
        }

        private static string CleanFileName(string input)
        {
            if (string.IsNullOrWhiteSpace(input)) return "ref";
            var invalids = Path.GetInvalidFileNameChars();
            var clean = new string(input.Where(c => !invalids.Contains(c) && c != ' ').ToArray());
            return clean.Length > 20 ? clean.Substring(0, 20) : clean;
        }

        #endregion
    }
}
