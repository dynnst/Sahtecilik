// =========================================================================================
// EdisonTD #9637 - Avusturya Biyometrik Pasaportu (Model 2023) Paket Oluşturucu
// Referans Belge Paketi (.refpkg) & CEZAM Entegrasyonu
// Kullanım: csc.exe BuildAustriaRefPkg.cs /r:System.IO.Compression.dll /r:System.IO.Compression.FileSystem.dll && BuildAustriaRefPkg.exe
// =========================================================================================
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Text;

class BuildAustriaRefPkg
{
    class RegionDef
    {
        public int Id { get; set; }
        public int RegionType { get; set; }
        public string RegionTypeName { get; set; }
        public string CustomRegionName { get; set; }
        public int X { get; set; }
        public int Y { get; set; }
        public int Width { get; set; }
        public int Height { get; set; }
        public string Description { get; set; }
    }

    static void Main(string[] args)
    {
        Console.OutputEncoding = Encoding.UTF8;
        Console.WriteLine("=================================================================");
        Console.WriteLine("EdisonTD #9637 - Avusturya Biyometrik Pasaportu Paket Oluşturuluyor");
        Console.WriteLine("=================================================================");

        int docId = 9637;
        string country = "Avusturya";
        string docType = "Ulusal Biyometrik Pasaport";
        string docCode = "503.NAP.013.S.0";
        string docModel = "Model 2023 (Dolaşım: 01.12.2023)";
        string description = "Avusturya Ulusal Biyometrik Pasaportu (Model 2023 - 34 Sayfa) [EdisonTD Ref: 503.NAP.013.S.0 - No: 9637] - 01.12.2023. Polikarbonat kimlik kartı, menteşeli dikiş yapısı (Mavi, Pembe, Beyaz iplik), O.V.I. optik değişken mürekkep, konumlandırılmış filigran, UV floresan reaksiyonları ve ICAO 9303 TD3 2-satırlı MRZ bandı içeren adli altın standart referans belge kaydı.";
        string createdBy = "Naşit DAYAN";
        string createdBySicil = "313258";
        string createdGate = "ANTALYA GAZİPAŞA HAVA LİMANI";
        string sharingScope = "GateOnly";
        string nowIso = DateTime.UtcNow.ToString("o");
        string todayStr = DateTime.Now.ToString("yyyy-MM-dd");

        string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
        string repoDir = Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, ".."));
        // Eğer Scripts içinde çalışıyorsa bir üstü repo köküdür
        if (!Directory.Exists(Path.Combine(repoDir, "Sahtecilik")) && Directory.Exists(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Sahtecilik")))
        {
            repoDir = AppDomain.CurrentDomain.BaseDirectory;
        }

        string tempImgDir = Path.Combine(repoDir, "Scripts", "temp_9637");
        if (!Directory.Exists(tempImgDir))
        {
            tempImgDir = Path.Combine(userProfile, "source", "repos", "GZPCEZA", "austria_passport_assets");
        }

        string desktopRefPkgDir = Path.Combine(userProfile, "Desktop", "SAHTECİLİK PAKETLER");
        string desktopCezaDir = Path.Combine(userProfile, "Desktop", "CEZA EĞİTİM KLASÖRÜ");
        string offlinePkgDir = Path.Combine(repoDir, "Sahtecilik", "App_Data", "OfflineReferenceImages");
        string uploadsDir = Path.Combine(repoDir, "Sahtecilik", "Uploads", "References", docId.ToString());
        string repoPackagesDir = Path.Combine(repoDir, "Scripts", "packages");

        Directory.CreateDirectory(desktopRefPkgDir);
        Directory.CreateDirectory(desktopCezaDir);
        Directory.CreateDirectory(offlinePkgDir);
        Directory.CreateDirectory(uploadsDir);
        Directory.CreateDirectory(repoPackagesDir);

        string refPkgName = "CEZAM_RefPkg_Avusturya_Biyometrik_Pasaport_9637.refpkg";
        string desktopRefPkgPath = Path.Combine(desktopRefPkgDir, refPkgName);
        string offlineRefPkgPath = Path.Combine(offlinePkgDir, refPkgName);
        string repoRefPkgPath = Path.Combine(repoPackagesDir, refPkgName);

        // Bölge Tanımları (2100 x 1477 px koordinat sistemi)
        var regions = new List<RegionDef>
        {
            new RegionDef
            {
                Id = 1,
                RegionType = 0,
                RegionTypeName = "Photo",
                CustomRegionName = "Biyometrik Hamili Fotoğrafı (Lazer Kazıma ve Gri Tonlamalı Dijital Baskı)",
                X = 140,
                Y = 330,
                Width = 520,
                Height = 710,
                Description = "Polikarbonat veri sayfasına lazer kazıma ile aktarılmış yüksek çözünürlüklü gri tonlamalı portre fotoğrafı."
            },
            new RegionDef
            {
                Id = 2,
                RegionType = 1,
                RegionTypeName = "PassportNumber",
                CustomRegionName = "Pasaport Numarası (Sağ Üst ve Lazer Perforasyon)",
                X = 1380,
                Y = 110,
                Width = 560,
                Height = 120,
                Description = "Sağ üst köşede basılı pasaport numarası. Polikarbonat kart boyunca lazer delikli (perforasyon) yapı ile korunmuştur."
            },
            new RegionDef
            {
                Id = 3,
                RegionType = 2,
                RegionTypeName = "BirthDate",
                CustomRegionName = "Doğum Tarihi Alanı (Date of Birth)",
                X = 710,
                Y = 630,
                Width = 500,
                Height = 80,
                Description = "Hamili doğum tarihi ve kişisel veriler alanı."
            },
            new RegionDef
            {
                Id = 4,
                RegionType = 3,
                RegionTypeName = "ExpiryDate",
                CustomRegionName = "Son Geçerlilik Tarihi (Date of Expiry)",
                X = 710,
                Y = 960,
                Width = 500,
                Height = 80,
                Description = "Pasaport geçerlilik süresi (01.12.2023 - 01.12.2033 / 10 Yıl geçerlilik)."
            },
            new RegionDef
            {
                Id = 5,
                RegionType = 4,
                RegionTypeName = "SewingThread",
                CustomRegionName = "3 Renkli Cilt Dikiş İpliği (Mavi, Pembe, Beyaz) ve Polikarbonat Menteşe",
                X = 10,
                Y = 20,
                Width = 80,
                Height = 1430,
                Description = "34 sayfalık kitapçığı bir arada tutan özel 3 renkli (Mavi, Pembe, Beyaz) dikiş ipliği ve esnek polikarbonat menteşe katmanı."
            },
            new RegionDef
            {
                Id = 6,
                RegionType = 5,
                RegionTypeName = "MrzLine",
                CustomRegionName = "ICAO 9303 TD3 2-Satırlı Makine Okunabilir Alan (MRZ Bandı)",
                X = 70,
                Y = 1160,
                Width = 1960,
                Height = 270,
                Description = "ICAO 9303 TD3 standardında 2 satırlı makine okunabilir optik karakter bandı."
            },
            new RegionDef
            {
                Id = 7,
                RegionType = 7,
                RegionTypeName = "Custom",
                CustomRegionName = "Optik Değişken Mürekkep (O.V.I. - Değişken Renk Efekti)",
                X = 1480,
                Y = 560,
                Width = 460,
                Height = 340,
                Description = "Bakış açısına göre rengi yeşilden maviye/mora dönen yüksek güvenlikli O.V.I. baskı."
            },
            new RegionDef
            {
                Id = 8,
                RegionType = 7,
                RegionTypeName = "Custom",
                CustomRegionName = "Difraktif Optik Değişken Güvenlik Cihazı (DOVID / Kinegram)",
                X = 480,
                Y = 340,
                Width = 460,
                Height = 440,
                Description = "Fotoğraf üzerine taşan ve şeffaf optik kırınım sağlayan difraktif güvenlik elemanı (DOVID)."
            },
            new RegionDef
            {
                Id = 9,
                RegionType = 7,
                RegionTypeName = "Custom",
                CustomRegionName = "Konumlandırılmış Çok Tonlu Filigran (Watermark) ve Güvenlik Altyapısı",
                X = 720,
                Y = 240,
                Width = 700,
                Height = 600,
                Description = "Kağıt vize sayfalarında (3-34) konumlandırılmış yüksek çözünürlüklü çok tonlu filigran ve emniyet lifleri."
            }
        };

        // 1. .refpkg Arşivi Oluştur
        Console.WriteLine("\n[1/4] .refpkg Arşivi Hazırlanıyor: " + refPkgName);
        CreateRefPackage(desktopRefPkgPath, docId, country, docType, docCode, docModel, description, createdBy, createdBySicil, createdGate, sharingScope, nowIso, tempImgDir, regions);

        // Offline ve repo paket dizinine de kopyala
        File.Copy(desktopRefPkgPath, offlineRefPkgPath, true);
        File.Copy(desktopRefPkgPath, repoRefPkgPath, true);
        Console.WriteLine("  ✓ Masaüstü: " + desktopRefPkgPath);
        Console.WriteLine("  ✓ Offline Arşiv: " + offlineRefPkgPath);
        Console.WriteLine("  ✓ Repo Paketi: " + repoRefPkgPath);

        // 2. Uploads/References/9637 Dizinine Görselleri Kopyala
        Console.WriteLine("\n[2/4] Referans Görselleri Uploads Dizinine Aktarılıyor: " + uploadsDir);
        var imageFiles = new Dictionary<string, string>
        {
            { "vis.jpg", "05-personalisation.jpg" },
            { "uv.jpg", "11-uv-reaction-identity-page-card-front-.jpg" },
            { "ir.jpg", "07-binding.jpg" },
            { "watermark.jpg", "08-watermark-1-.jpg" },
            { "microprint.jpg", "12-security-feature-1-.jpg" },
            { "cover.jpg", "cover.jpg" },
            { "01-cover.jpg", "01-cover.jpg" },
            { "02-cover.jpg", "02-cover.jpg" },
            { "03-front-endpaper.jpg", "03-front-endpaper.jpg" },
            { "04-rear-endpaper.jpg", "04-rear-endpaper.jpg" },
            { "05-personalisation.jpg", "05-personalisation.jpg" },
            { "06-authorization-method.jpg", "06-authorization-method.jpg" },
            { "07-binding.jpg", "07-binding.jpg" },
            { "08-watermark-1-.jpg", "08-watermark-1-.jpg" },
            { "09-image-of-bearer-1-.jpg", "09-image-of-bearer-1-.jpg" },
            { "10-image-security-1-.jpg", "10-image-security-1-.jpg" },
            { "11-uv-reaction-identity-page-card-front-.jpg", "11-uv-reaction-identity-page-card-front-.jpg" },
            { "12-security-feature-1-.jpg", "12-security-feature-1-.jpg" }
        };

        foreach (var kvp in imageFiles)
        {
            string src = Path.Combine(tempImgDir, kvp.Value);
            string dst = Path.Combine(uploadsDir, kvp.Key);
            if (File.Exists(src))
            {
                File.Copy(src, dst, true);
                Console.WriteLine("  Kopyalandı: " + kvp.Key);
            }
            else
            {
                Console.WriteLine("  UYARI: " + src + " bulunamadı!");
            }
        }

        // 3. SQL Betiği Hazırla (insert_9637.sql)
        Console.WriteLine("\n[3/4] SQL Veritabanı Betiği Hazırlanıyor: insert_9637.sql");
        string sqlPath = Path.Combine(repoDir, "Scripts", "insert_9637.sql");
        GenerateSqlScript(sqlPath, docId, country, docType, description, createdBy, createdBySicil, createdGate, sharingScope, regions);
        Console.WriteLine("  ✓ SQL Betiği Oluşturuldu: " + sqlPath);

        // 4. CEZAM Eğitim Paketi (.cezapkg) Senkronizasyonu
        Console.WriteLine("\n[4/4] CEZAM Eğitim Paketi (.cezapkg) Doğrulanıyor...");
        string cezaPkgSrc = Path.Combine(userProfile, "source", "repos", "GZPCEZA", "AUT-NAP-013-2023_v1.0.0.cezapkg");
        string cezaPkgDst = Path.Combine(desktopCezaDir, "AUT-NAP-013-2023_v1.0.0.cezapkg");
        string cezaPkgRepo = Path.Combine(repoPackagesDir, "AUT-NAP-013-2023_v1.0.0.cezapkg");

        if (File.Exists(cezaPkgSrc))
        {
            if (!File.Exists(cezaPkgDst))
            {
                File.Copy(cezaPkgSrc, cezaPkgDst, true);
                Console.WriteLine("  Masaüstü Eğitim Klasörüne Kopyalandı: " + cezaPkgDst);
            }
            File.Copy(cezaPkgSrc, cezaPkgRepo, true);
            Console.WriteLine("  Repo Paket Klasörüne Kopyalandı: " + cezaPkgRepo);
        }

        Console.WriteLine("\n=================================================================");
        Console.WriteLine("✓ TÜM PAKETLEME VE ENTEGRASYON İŞLEMLERİ BAŞARIYLA TAMAMLANDI!");
        Console.WriteLine("  - Referans Paketi: " + desktopRefPkgPath);
        Console.WriteLine("  - Eğitim Paketi  : " + cezaPkgDst);
        Console.WriteLine("  - Uploads Klasörü: " + uploadsDir);
        Console.WriteLine("  - SQL Betiği     : " + sqlPath);
        Console.WriteLine("=================================================================");
    }

    static void CreateRefPackage(string targetPath, int docId, string country, string docType,
        string docCode, string docModel, string description, string createdBy, string createdBySicil,
        string createdGate, string sharingScope, string nowIso, string imgDir, List<RegionDef> regions)
    {
        if (File.Exists(targetPath)) File.Delete(targetPath);

        var utf8WithoutBom = new UTF8Encoding(false);

        using (var zipStream = new FileStream(targetPath, FileMode.Create))
        using (var archive = new ZipArchive(zipStream, ZipArchiveMode.Create, false, utf8WithoutBom))
        {
            // 1. manifest.json
            var sbManifest = new StringBuilder();
            sbManifest.AppendLine("{");
            sbManifest.AppendLine("  \"packageFormat\": \"CEZAM-RefPackage-V1\",");
            sbManifest.AppendLine("  \"id\": " + docId + ",");
            sbManifest.AppendLine("  \"country\": \"" + EscapeJson(country) + "\",");
            sbManifest.AppendLine("  \"documentType\": \"" + EscapeJson(docType) + "\",");
            sbManifest.AppendLine("  \"documentCode\": \"" + EscapeJson(docCode) + "\",");
            sbManifest.AppendLine("  \"documentModel\": \"" + EscapeJson(docModel) + "\",");
            sbManifest.AppendLine("  \"description\": \"" + EscapeJson(description) + "\",");
            sbManifest.AppendLine("  \"createdBy\": \"" + EscapeJson(createdBy) + "\",");
            sbManifest.AppendLine("  \"createdBySicil\": \"" + EscapeJson(createdBySicil) + "\",");
            sbManifest.AppendLine("  \"createdGate\": \"" + EscapeJson(createdGate) + "\",");
            sbManifest.AppendLine("  \"sharingScope\": \"" + EscapeJson(sharingScope) + "\",");
            sbManifest.AppendLine("  \"createdAt\": \"" + nowIso + "\",");
            sbManifest.AppendLine("  \"exportedAt\": \"" + nowIso + "\",");
            sbManifest.AppendLine("  \"visibleImage\": \"vis.jpg\",");
            sbManifest.AppendLine("  \"uvImage\": \"uv.jpg\",");
            sbManifest.AppendLine("  \"irImage\": \"ir.jpg\",");
            sbManifest.AppendLine("  \"watermarkImage\": \"watermark.jpg\",");
            sbManifest.AppendLine("  \"microPrintImage\": \"microprint.jpg\",");
            sbManifest.AppendLine("  \"regions\": [");
            for (int i = 0; i < regions.Count; i++)
            {
                var r = regions[i];
                bool last = (i == regions.Count - 1);
                sbManifest.AppendLine("    {");
                sbManifest.AppendLine("      \"regionType\": " + r.RegionType + ",");
                sbManifest.AppendLine("      \"regionTypeName\": \"" + EscapeJson(r.RegionTypeName) + "\",");
                sbManifest.AppendLine("      \"customRegionName\": \"" + EscapeJson(r.CustomRegionName) + "\",");
                sbManifest.AppendLine("      \"x\": " + r.X + ",");
                sbManifest.AppendLine("      \"y\": " + r.Y + ",");
                sbManifest.AppendLine("      \"width\": " + r.Width + ",");
                sbManifest.AppendLine("      \"height\": " + r.Height);
                sbManifest.AppendLine(last ? "    }" : "    },");
            }
            sbManifest.AppendLine("  ]");
            sbManifest.AppendLine("}");

            var mEntry = archive.CreateEntry("manifest.json", CompressionLevel.Optimal);
            using (var writer = new StreamWriter(mEntry.Open(), utf8WithoutBom))
            {
                writer.Write(sbManifest.ToString());
            }

            // 2. regions.json
            var sbRegions = new StringBuilder();
            sbRegions.AppendLine("[");
            for (int i = 0; i < regions.Count; i++)
            {
                var r = regions[i];
                bool last = (i == regions.Count - 1);
                sbRegions.AppendLine("  {");
                sbRegions.AppendLine("    \"regionType\": " + r.RegionType + ",");
                sbRegions.AppendLine("    \"regionTypeName\": \"" + EscapeJson(r.RegionTypeName) + "\",");
                sbRegions.AppendLine("    \"customRegionName\": \"" + EscapeJson(r.CustomRegionName) + "\",");
                sbRegions.AppendLine("    \"x\": " + r.X + ",");
                sbRegions.AppendLine("    \"y\": " + r.Y + ",");
                sbRegions.AppendLine("    \"width\": " + r.Width + ",");
                sbRegions.AppendLine("    \"height\": " + r.Height);
                sbRegions.AppendLine(last ? "  }" : "  },");
            }
            sbRegions.AppendLine("]");

            var rEntry = archive.CreateEntry("regions.json", CompressionLevel.Optimal);
            using (var writer = new StreamWriter(rEntry.Open(), utf8WithoutBom))
            {
                writer.Write(sbRegions.ToString());
            }

            // 3. Spektral Görseller (Kök Dizin ve images/ Dizininde Uyumluluk İçin)
            var spectralMap = new Dictionary<string, string>
            {
                { "vis.jpg", "05-personalisation.jpg" },
                { "uv.jpg", "11-uv-reaction-identity-page-card-front-.jpg" },
                { "ir.jpg", "07-binding.jpg" },
                { "watermark.jpg", "08-watermark-1-.jpg" },
                { "microprint.jpg", "12-security-feature-1-.jpg" }
            };

            foreach (var kvp in spectralMap)
            {
                string src = Path.Combine(imgDir, kvp.Value);
                if (File.Exists(src))
                {
                    archive.CreateEntryFromFile(src, kvp.Key, CompressionLevel.Optimal);
                    archive.CreateEntryFromFile(src, "images/" + kvp.Key, CompressionLevel.Optimal);
                }
            }

            // 4. Diğer Orijinal EdisonTD Detay Görselleri
            string[] extraImages = new[]
            {
                "cover.jpg",
                "01-cover.jpg",
                "02-cover.jpg",
                "03-front-endpaper.jpg",
                "04-rear-endpaper.jpg",
                "05-personalisation.jpg",
                "06-authorization-method.jpg",
                "07-binding.jpg",
                "08-watermark-1-.jpg",
                "09-image-of-bearer-1-.jpg",
                "10-image-security-1-.jpg",
                "11-uv-reaction-identity-page-card-front-.jpg",
                "12-security-feature-1-.jpg"
            };

            foreach (var img in extraImages)
            {
                string src = Path.Combine(imgDir, img);
                if (File.Exists(src))
                {
                    archive.CreateEntryFromFile(src, img, CompressionLevel.Optimal);
                    archive.CreateEntryFromFile(src, "images/" + img, CompressionLevel.Optimal);
                }
            }
        }
    }

    static void GenerateSqlScript(string sqlPath, int docId, string country, string docType,
        string description, string createdBy, string createdBySicil, string createdGate,
        string sharingScope, List<RegionDef> regions)
    {
        var sb = new StringBuilder();
        sb.AppendLine("-- =========================================================================================");
        sb.AppendLine("-- EdisonTD #9637 - Avusturya Biyometrik Pasaportu (Model 2023) Veritabanı Kayıt Betiği");
        sb.AppendLine("-- Veritabanı: PasaportDB (veya CEZA)");
        sb.AppendLine("-- Oluşturulma Tarihi: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));
        sb.AppendLine("-- =========================================================================================");
        sb.AppendLine();
        sb.AppendLine("SET NOCOUNT ON;");
        sb.AppendLine();
        sb.AppendLine("-- 1. Referans Belge Kaydını Ekle / Güncelle");
        sb.AppendLine("IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = " + docId + ")");
        sb.AppendLine("BEGIN");
        sb.AppendLine("    SET IDENTITY_INSERT ReferenceDocuments ON;");
        sb.AppendLine("    INSERT INTO ReferenceDocuments (");
        sb.AppendLine("        Id, Country, DocumentType, Description,");
        sb.AppendLine("        VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath,");
        sb.AppendLine("        CreatedAt, CreatedBy, CreatedBySicil, CreatedGate, SharingScope");
        sb.AppendLine("    )");
        sb.AppendLine("    VALUES (");
        sb.AppendLine("        " + docId + ",");
        sb.AppendLine("        N'" + EscapeSql(country) + "',");
        sb.AppendLine("        N'" + EscapeSql(docType) + "',");
        sb.AppendLine("        N'" + EscapeSql(description) + "',");
        sb.AppendLine("        N'/Uploads/References/" + docId + "/vis.jpg',");
        sb.AppendLine("        N'/Uploads/References/" + docId + "/uv.jpg',");
        sb.AppendLine("        N'/Uploads/References/" + docId + "/ir.jpg',");
        sb.AppendLine("        N'/Uploads/References/" + docId + "/watermark.jpg',");
        sb.AppendLine("        N'/Uploads/References/" + docId + "/microprint.jpg',");
        sb.AppendLine("        GETDATE(),");
        sb.AppendLine("        N'" + EscapeSql(createdBy) + "',");
        sb.AppendLine("        N'" + EscapeSql(createdBySicil) + "',");
        sb.AppendLine("        N'" + EscapeSql(createdGate) + "',");
        sb.AppendLine("        N'" + EscapeSql(sharingScope) + "'");
        sb.AppendLine("    );");
        sb.AppendLine("    SET IDENTITY_INSERT ReferenceDocuments OFF;");
        sb.AppendLine("    PRINT N'ReferenceDocuments: " + docId + " nolu Avusturya Pasaportu başarıyla eklendi.';");
        sb.AppendLine("END");
        sb.AppendLine("ELSE");
        sb.AppendLine("BEGIN");
        sb.AppendLine("    UPDATE ReferenceDocuments SET");
        sb.AppendLine("        Country = N'" + EscapeSql(country) + "',");
        sb.AppendLine("        DocumentType = N'" + EscapeSql(docType) + "',");
        sb.AppendLine("        Description = N'" + EscapeSql(description) + "',");
        sb.AppendLine("        VisibleImagePath = N'/Uploads/References/" + docId + "/vis.jpg',");
        sb.AppendLine("        UvImagePath = N'/Uploads/References/" + docId + "/uv.jpg',");
        sb.AppendLine("        IrImagePath = N'/Uploads/References/" + docId + "/ir.jpg',");
        sb.AppendLine("        WatermarkImagePath = N'/Uploads/References/" + docId + "/watermark.jpg',");
        sb.AppendLine("        MicroPrintImagePath = N'/Uploads/References/" + docId + "/microprint.jpg',");
        sb.AppendLine("        SharingScope = N'" + EscapeSql(sharingScope) + "'");
        sb.AppendLine("    WHERE Id = " + docId + ";");
        sb.AppendLine("    PRINT N'ReferenceDocuments: " + docId + " nolu Avusturya Pasaportu güncellendi.';");
        sb.AppendLine("END");
        sb.AppendLine();
        sb.AppendLine("-- 2. Adli İnceleme Bölgelerini (DocumentRegions) Yenile");
        sb.AppendLine("DELETE FROM DocumentRegions WHERE ReferenceDocumentId = " + docId + ";");
        sb.AppendLine();

        foreach (var r in regions)
        {
            sb.AppendLine("INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height)");
            sb.AppendLine("VALUES (" + docId + ", " + r.RegionType + ", N'" + EscapeSql(r.CustomRegionName) + "', " + r.X + ", " + r.Y + ", " + r.Width + ", " + r.Height + ");");
        }

        sb.AppendLine();
        sb.AppendLine("PRINT N'DocumentRegions: " + regions.Count + " adet adli güvenlik bölgesi başarıyla kaydedildi.';");

        File.WriteAllText(sqlPath, sb.ToString(), new UTF8Encoding(false));
    }

    static string EscapeJson(string str)
    {
        if (string.IsNullOrEmpty(str)) return "";
        return str.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\r", "").Replace("\n", "\\n");
    }

    static string EscapeSql(string str)
    {
        if (string.IsNullOrEmpty(str)) return "";
        return str.Replace("'", "''");
    }
}
