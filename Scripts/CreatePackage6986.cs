// EdisonTD #6986 - Afganistan Diplomatik Pasaport Paketi Oluşturucu
// Kullanım: csc.exe CreatePackage6986.cs /r:System.IO.Compression.dll /r:System.IO.Compression.FileSystem.dll && CreatePackage6986.exe
using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.IO;
using System.IO.Compression;
using System.Text;

class CreatePackage6986
{
    static void Main(string[] args)
    {
        Console.OutputEncoding = Encoding.UTF8;

        // ======== Belge Bilgileri ========
        int docId = 1049;
        string docName = "Afganistan_Diplomatik_Pasaport";
        string displayName = "Afganistan Diplomatik Pasaport";
        string documentType = "Diplomatik Pasaport";
        string country = "Afganistan";
        string edisonSource = "EdisonTD #6986";
        string description = "Afganistan Diplomatik Pasaportu (Model 004 - D Serisi, Koyu Mavi Kapak). Makine yazılı biyografik veri sayfası, 48 sayfa, dikiş ciltleme, Kinefoil fotoğraf güvenliği, UV reaktif güvenlik özellikleri.";
        string today = DateTime.Now.ToString("yyyy-MM-dd");

        string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
        string projectDir = Path.Combine(userProfile, "source", "repos", "Sahtecilik");
        string imgSrcDir = Path.Combine(projectDir, "Scripts", "temp_6986");

        // Paket çıktı konumları
        string sahtecilikPkgDir = Path.Combine(userProfile, "Desktop", "Sahtecilik_Paketleri");
        string cezamPkgDir = Path.Combine(userProfile, "Desktop", "CEZAM_Egitim_Paketleri");
        string uploadsDir = Path.Combine(projectDir, "Sahtecilik", "Uploads", "References", docId.ToString());

        Directory.CreateDirectory(sahtecilikPkgDir);
        Directory.CreateDirectory(cezamPkgDir);
        Directory.CreateDirectory(uploadsDir);

        // ======== Bölge Tanımları ========
        var regions = new List<RegionDef>
        {
            new RegionDef { Id = 1, Name = "Kapak", RegionType = "Cover", ImageFile = "images/cover.jpg",
                Description = "Koyu mavi sentetik kapak. Altın rengi baskı ve tasarım. Esnek, granit dokulu malzeme." },
            new RegionDef { Id = 2, Name = "Ön İç Sayfa", RegionType = "FrontEndpaper", ImageFile = "images/front_endpaper.jpg",
                Description = "Pasaportunun ön iç sayfası. Güvenlik baskısı ve arka zemin deseni içerir." },
            new RegionDef { Id = 3, Name = "Biyografik Veri Sayfası", RegionType = "BiographicalData", ImageFile = "images/biographical_data.jpg",
                Description = "Makine yazılı biyografik veriler. 2. sayfada yer alır. 2011-2016 dönemine ait, Dışişleri Bakanlığı Protokol birimi tarafından düzenlenmiş, 5 yıl geçerlilik." },
            new RegionDef { Id = 4, Name = "Cilt", RegionType = "Binding", ImageFile = "images/binding.jpg",
                Description = "48 sayfalı pasaport. Tekli beyaz iplik ile dikiş ciltleme. Vize sayfaları: 8-47 arası." },
            new RegionDef { Id = 5, Name = "Filigran / Kağıt Altyapısı", RegionType = "Watermark", ImageFile = "images/watermark.jpg",
                Description = "Tüm sayfalarda mevcut çizgi filigranı. Kağıt altyapı." },
            new RegionDef { Id = 6, Name = "Fotoğraf", RegionType = "Photograph", ImageFile = "images/photograph.jpg",
                Description = "Renkli fotoğraf, 2. sayfaya entegre edilmiş. Kinefoil fotoğraf güvenliği. Parlak laminat ile korunmuş." },
            new RegionDef { Id = 7, Name = "Laminat", RegionType = "Laminate", ImageFile = "images/laminate.jpg",
                Description = "Parlak laminat katmanı. Fotoğraf ve biyografik veri sayfasını kapsar." },
            new RegionDef { Id = 8, Name = "UV Reaksiyonları", RegionType = "UvReactions", ImageFile = "images/uv_reactions.jpg",
                Description = "UV ışık altında reaksiyonlar: Sarı floresan mürekkep (laminat üzeri). Yeşil, Beyaz/Mavi, Sarı floresan güvenlik lifleri." }
        };

        // ======== .refpkg oluştur ========
        string refPkgPath = Path.Combine(sahtecilikPkgDir, $"{docName}_6986.refpkg");
        Console.WriteLine($"\n[1/4] .refpkg oluşturuluyor: {refPkgPath}");
        CreateRefPkg(refPkgPath, docId, docName, displayName, documentType, country, description, edisonSource, today, imgSrcDir, regions);

        // ======== .cezapkg oluştur ========
        string cezaPkgPath = Path.Combine(cezamPkgDir, $"{docName}-6986_v100.cezapkg");
        Console.WriteLine($"\n[2/4] .cezapkg oluşturuluyor: {cezaPkgPath}");
        CreateCezaPkg(cezaPkgPath, docId, docName, displayName, documentType, country, description, edisonSource, today, imgSrcDir, regions);

        // ======== Uploads klasörüne kopyala ========
        Console.WriteLine($"\n[3/4] Görseller Uploads klasörüne kopyalanıyor: {uploadsDir}");
        foreach (var img in new[] { "cover.jpg", "front_endpaper.jpg", "biographical_data.jpg", "binding.jpg",
                                     "watermark.jpg", "photograph.jpg", "laminate.jpg", "uv_reactions.jpg" })
        {
            string src = Path.Combine(imgSrcDir, img);
            string dst = Path.Combine(uploadsDir, img);
            if (File.Exists(src)) { File.Copy(src, dst, true); Console.WriteLine($"  Kopyalandı: {img}"); }
            else Console.WriteLine($"  UYARI: {src} bulunamadı!");
        }

        // ======== Veritabanına ekle ========
        Console.WriteLine($"\n[4/4] Veritabanına ekleniyor...");
        InsertToDatabase(docId, displayName, documentType, country, description, today, regions, projectDir);

        Console.WriteLine("\n✓ Tüm işlemler tamamlandı!");
        Console.WriteLine($"  .refpkg: {refPkgPath}");
        Console.WriteLine($"  .cezapkg: {cezaPkgPath}");
        Console.WriteLine($"  Görseller: {uploadsDir}");
    }

    static void CreateRefPkg(string pkgPath, int docId, string docName, string displayName,
        string docType, string country, string description, string source, string today,
        string imgDir, List<RegionDef> regions)
    {
        if (File.Exists(pkgPath)) File.Delete(pkgPath);

        using (var zip = ZipFile.Open(pkgPath, ZipArchiveMode.Create))
        {
            // manifest.json
            var sb = new StringBuilder();
            sb.AppendLine("{");
            sb.AppendLine($"  \"id\": {docId},");
            sb.AppendLine($"  \"name\": \"{Escape(displayName)}\",");
            sb.AppendLine($"  \"documentType\": \"{Escape(docType)}\",");
            sb.AppendLine($"  \"country\": \"{Escape(country)}\",");
            sb.AppendLine($"  \"description\": \"{Escape(description)}\",");
            sb.AppendLine($"  \"source\": \"{Escape(source)}\",");
            sb.AppendLine($"  \"createdAt\": \"{today}\",");
            sb.AppendLine($"  \"version\": \"1.0.0\",");
            sb.AppendLine("  \"regions\": [");
            for (int i = 0; i < regions.Count; i++)
            {
                var r = regions[i];
                bool last = (i == regions.Count - 1);
                sb.AppendLine("    {");
                sb.AppendLine($"      \"id\": {r.Id},");
                sb.AppendLine($"      \"name\": \"{Escape(r.Name)}\",");
                sb.AppendLine($"      \"regionType\": \"{Escape(r.RegionType)}\",");
                sb.AppendLine($"      \"imageFile\": \"{r.ImageFile}\",");
                sb.AppendLine($"      \"description\": \"{Escape(r.Description)}\"");
                sb.AppendLine(last ? "    }" : "    },");
            }
            sb.AppendLine("  ]");
            sb.AppendLine("}");

            var manifestEntry = zip.CreateEntry("manifest.json");
            using (var w = new StreamWriter(manifestEntry.Open(), new UTF8Encoding(false)))
                w.Write(sb.ToString());

            // regions/*.json
            foreach (var r in regions)
            {
                var rsb = new StringBuilder();
                rsb.AppendLine("{");
                rsb.AppendLine($"  \"id\": {r.Id},");
                rsb.AppendLine($"  \"name\": \"{Escape(r.Name)}\",");
                rsb.AppendLine($"  \"regionType\": \"{Escape(r.RegionType)}\",");
                rsb.AppendLine($"  \"imageFile\": \"{r.ImageFile}\",");
                rsb.AppendLine($"  \"description\": \"{Escape(r.Description)}\"");
                rsb.AppendLine("}");
                var regionEntry = zip.CreateEntry($"regions/region_{r.Id:D2}.json");
                using (var w = new StreamWriter(regionEntry.Open(), new UTF8Encoding(false)))
                    w.Write(rsb.ToString());
            }

            // images/*.jpg
            foreach (var r in regions)
            {
                string imgFileName = Path.GetFileName(r.ImageFile);
                string imgPath = Path.Combine(imgDir, imgFileName);
                if (File.Exists(imgPath))
                {
                    var imgEntry = zip.CreateEntry($"images/{imgFileName}");
                    using (var imgStream = imgEntry.Open())
                    using (var fs = File.OpenRead(imgPath))
                        fs.CopyTo(imgStream);
                    Console.WriteLine($"  Görsel eklendi: {imgFileName}");
                }
                else Console.WriteLine($"  UYARI: {imgPath} bulunamadı!");
            }
        }

        long size = new FileInfo(pkgPath).Length;
        Console.WriteLine($"  ✓ .refpkg oluşturuldu ({size / 1024} KB)");
    }

    static void CreateCezaPkg(string pkgPath, int docId, string docName, string displayName,
        string docType, string country, string description, string source, string today,
        string imgDir, List<RegionDef> regions)
    {
        if (File.Exists(pkgPath)) File.Delete(pkgPath);

        using (var zip = ZipFile.Open(pkgPath, ZipArchiveMode.Create))
        {
            // manifest.json
            var sb = new StringBuilder();
            sb.AppendLine("{");
            sb.AppendLine($"  \"packageId\": \"AFG-DIP-PASSPORT-6986\",");
            sb.AppendLine($"  \"name\": \"{Escape(displayName)} Eğitim Paketi\",");
            sb.AppendLine($"  \"documentType\": \"{Escape(docType)}\",");
            sb.AppendLine($"  \"country\": \"{Escape(country)}\",");
            sb.AppendLine($"  \"description\": \"{Escape(description)}\",");
            sb.AppendLine($"  \"source\": \"{Escape(source)}\",");
            sb.AppendLine($"  \"version\": \"1.0.0\",");
            sb.AppendLine($"  \"createdAt\": \"{today}\",");
            sb.AppendLine($"  \"referenceDocumentId\": {docId}");
            sb.AppendLine("}");

            var manifestEntry = zip.CreateEntry("manifest.json");
            using (var w = new StreamWriter(manifestEntry.Open(), new UTF8Encoding(false)))
                w.Write(sb.ToString());

            // questions.json
            var qsb = new StringBuilder();
            qsb.AppendLine("[");
            qsb.AppendLine("  {");
            qsb.AppendLine("    \"id\": 1,");
            qsb.AppendLine($"    \"question\": \"Afganistan Diplomatik Pasaportu'nun kapak rengi nedir?\",");
            qsb.AppendLine("    \"options\": [\"Koyu Mavi\", \"Siyah\", \"Kırmızı\", \"Yeşil\"],");
            qsb.AppendLine("    \"answer\": 0,");
            qsb.AppendLine($"    \"explanation\": \"Afganistan Diplomatik Pasaportu D serisi modeli koyu mavi (dark blue) sentetik kapağa sahiptir.\",");
            qsb.AppendLine("    \"imageFile\": \"images/cover.jpg\"");
            qsb.AppendLine("  },");
            qsb.AppendLine("  {");
            qsb.AppendLine("    \"id\": 2,");
            qsb.AppendLine($"    \"question\": \"Biyografik veri sayfası hangi sayfada yer almaktadır?\",");
            qsb.AppendLine("    \"options\": [\"Sayfa 1\", \"Sayfa 2\", \"Sayfa 3\", \"Sayfa 4\"],");
            qsb.AppendLine("    \"answer\": 1,");
            qsb.AppendLine($"    \"explanation\": \"Biyografik veri sayfası 2. sayfada yer almaktadır.\",");
            qsb.AppendLine("    \"imageFile\": \"images/biographical_data.jpg\"");
            qsb.AppendLine("  },");
            qsb.AppendLine("  {");
            qsb.AppendLine("    \"id\": 3,");
            qsb.AppendLine($"    \"question\": \"Pasaport kaç sayfalıdır?\",");
            qsb.AppendLine("    \"options\": [\"32\", \"40\", \"48\", \"64\"],");
            qsb.AppendLine("    \"answer\": 2,");
            qsb.AppendLine($"    \"explanation\": \"Afganistan Diplomatik Pasaportu 48 sayfalıdır.\",");
            qsb.AppendLine("    \"imageFile\": \"images/binding.jpg\"");
            qsb.AppendLine("  },");
            qsb.AppendLine("  {");
            qsb.AppendLine("    \"id\": 4,");
            qsb.AppendLine($"    \"question\": \"Fotoğraf güvenlik yöntemi nedir?\",");
            qsb.AppendLine("    \"options\": [\"OVD\", \"Kinefoil\", \"Hologram\", \"Guilloche\"],");
            qsb.AppendLine("    \"answer\": 1,");
            qsb.AppendLine($"    \"explanation\": \"Fotoğraf güvenliği için Kinefoil yöntemi kullanılmaktadır.\",");
            qsb.AppendLine("    \"imageFile\": \"images/photograph.jpg\"");
            qsb.AppendLine("  },");
            qsb.AppendLine("  {");
            qsb.AppendLine("    \"id\": 5,");
            qsb.AppendLine($"    \"question\": \"UV ışık altında hangi renk floresan güvenlik lifleri görülür?\",");
            qsb.AppendLine("    \"options\": [\"Yalnız Sarı\", \"Yalnız Kırmızı\", \"Yeşil, Beyaz/Mavi, Sarı\", \"Turuncu ve Pembe\"],");
            qsb.AppendLine("    \"answer\": 2,");
            qsb.AppendLine($"    \"explanation\": \"UV ışık altında Yeşil, Beyaz/Mavi ve Sarı renklerde floresan güvenlik lifleri görülür.\",");
            qsb.AppendLine("    \"imageFile\": \"images/uv_reactions.jpg\"");
            qsb.AppendLine("  },");
            qsb.AppendLine("  {");
            qsb.AppendLine("    \"id\": 6,");
            qsb.AppendLine($"    \"question\": \"Cilt yöntemi nedir?\",");
            qsb.AppendLine("    \"options\": [\"Yapıştırmalı\", \"Zımbalı\", \"Dikiş (tek iplik)\", \"Spiral\"],");
            qsb.AppendLine("    \"answer\": 2,");
            qsb.AppendLine($"    \"explanation\": \"Pasaport tek beyaz iplikle dikiş yöntemiyle ciltlenmiştir.\",");
            qsb.AppendLine("    \"imageFile\": \"images/binding.jpg\"");
            qsb.AppendLine("  },");
            qsb.AppendLine("  {");
            qsb.AppendLine("    \"id\": 7,");
            qsb.AppendLine($"    \"question\": \"Filigranın türü nedir?\",");
            qsb.AppendLine("    \"options\": [\"Fotoğraf filigranı\", \"Çizgi filigranı\", \"Marka filigranı\", \"Yok\"],");
            qsb.AppendLine("    \"answer\": 1,");
            qsb.AppendLine($"    \"explanation\": \"Tüm sayfalarda çizgi filigranı (Linewatermark) bulunmaktadır.\",");
            qsb.AppendLine("    \"imageFile\": \"images/watermark.jpg\"");
            qsb.AppendLine("  },");
            qsb.AppendLine("  {");
            qsb.AppendLine("    \"id\": 8,");
            qsb.AppendLine($"    \"question\": \"Vize sayfaları hangi sayfa aralığındadır?\",");
            qsb.AppendLine("    \"options\": [\"3-47\", \"5-47\", \"8-47\", \"10-48\"],");
            qsb.AppendLine("    \"answer\": 2,");
            qsb.AppendLine($"    \"explanation\": \"Vize sayfaları 8. sayfadan 47. sayfaya kadar uzanmaktadır.\",");
            qsb.AppendLine("    \"imageFile\": \"images/binding.jpg\"");
            qsb.AppendLine("  }");
            qsb.AppendLine("]");

            var qEntry = zip.CreateEntry("questions.json");
            using (var w = new StreamWriter(qEntry.Open(), new UTF8Encoding(false)))
                w.Write(qsb.ToString());

            // guide.html
            var gsb = new StringBuilder();
            gsb.AppendLine("<!DOCTYPE html><html lang=\"tr\"><head><meta charset=\"UTF-8\">");
            gsb.AppendLine($"<title>{displayName} Referans Kılavuzu</title>");
            gsb.AppendLine("<style>body{font-family:Arial,sans-serif;max-width:900px;margin:0 auto;padding:20px}");
            gsb.AppendLine("h1{color:#1a237e}h2{color:#283593;border-bottom:2px solid #3f51b5;padding-bottom:8px}");
            gsb.AppendLine("table{width:100%;border-collapse:collapse;margin:10px 0}");
            gsb.AppendLine("th{background:#3f51b5;color:white;padding:8px;text-align:left}");
            gsb.AppendLine("td{padding:8px;border:1px solid #ddd}tr:nth-child(even){background:#f5f5f5}");
            gsb.AppendLine(".section{background:#e8eaf6;padding:15px;border-radius:8px;margin:15px 0}</style></head>");
            gsb.AppendLine("<body>");
            gsb.AppendLine($"<h1>🛂 {displayName} Referans Kılavuzu</h1>");
            gsb.AppendLine($"<div class=\"section\"><strong>Kaynak:</strong> {source} &nbsp;|&nbsp;");
            gsb.AppendLine($"<strong>Ülke:</strong> {country} &nbsp;|&nbsp;");
            gsb.AppendLine($"<strong>Belge Türü:</strong> {docType}</div>");
            gsb.AppendLine($"<p>{description}</p>");
            gsb.AppendLine("<h2>Kapak Özellikleri</h2><table><tr><th>Özellik</th><th>Değer</th></tr>");
            gsb.AppendLine("<tr><td>Renk</td><td>Koyu Mavi</td></tr>");
            gsb.AppendLine("<tr><td>Malzeme</td><td>Sentetik</td></tr>");
            gsb.AppendLine("<tr><td>Model</td><td>004 - D Serisi</td></tr>");
            gsb.AppendLine("<tr><td>Baskı Rengi</td><td>Altın</td></tr></table>");
            gsb.AppendLine("<h2>Biyografik Veri Sayfası</h2><table><tr><th>Özellik</th><th>Değer</th></tr>");
            gsb.AppendLine("<tr><td>Konum</td><td>2. Sayfa</td></tr>");
            gsb.AppendLine("<tr><td>Yazım Yöntemi</td><td>Makine Yazısı</td></tr>");
            gsb.AppendLine("<tr><td>Renk</td><td>Siyah</td></tr>");
            gsb.AppendLine("<tr><td>Normal Geçerlilik</td><td>5 Yıl</td></tr></table>");
            gsb.AppendLine("<h2>Fiziksel Özellikler</h2><table><tr><th>Özellik</th><th>Değer</th></tr>");
            gsb.AppendLine("<tr><td>Sayfa Sayısı</td><td>48</td></tr>");
            gsb.AppendLine("<tr><td>Vize Sayfaları</td><td>8-47</td></tr>");
            gsb.AppendLine("<tr><td>Cilt Yöntemi</td><td>Dikiş - Tek Beyaz İplik</td></tr>");
            gsb.AppendLine("<tr><td>Kağıt Altyapısı</td><td>Filigran kağıdı</td></tr></table>");
            gsb.AppendLine("<h2>Güvenlik Özellikleri</h2><table><tr><th>Özellik</th><th>Değer</th></tr>");
            gsb.AppendLine("<tr><td>Fotoğraf Güvenliği</td><td>Kinefoil</td></tr>");
            gsb.AppendLine("<tr><td>Laminat</td><td>Parlak laminat</td></tr>");
            gsb.AppendLine("<tr><td>Filigran</td><td>Çizgi filigranı (tüm sayfalarda)</td></tr>");
            gsb.AppendLine("<tr><td>UV Lif Renkleri</td><td>Yeşil, Beyaz/Mavi, Sarı</td></tr>");
            gsb.AppendLine("<tr><td>UV Laminat</td><td>Sarı floresan mürekkep</td></tr></table>");
            gsb.AppendLine($"<p style=\"color:#999;font-size:12px\">Oluşturulma: {today} | {source}</p>");
            gsb.AppendLine("</body></html>");

            var guideEntry = zip.CreateEntry("guide.html");
            using (var w = new StreamWriter(guideEntry.Open(), new UTF8Encoding(false)))
                w.Write(gsb.ToString());

            // images/*.jpg
            foreach (var r in regions)
            {
                string imgFileName = Path.GetFileName(r.ImageFile);
                string imgPath = Path.Combine(imgDir, imgFileName);
                if (File.Exists(imgPath))
                {
                    var imgEntry = zip.CreateEntry($"images/{imgFileName}");
                    using (var imgStream = imgEntry.Open())
                    using (var fs = File.OpenRead(imgPath))
                        fs.CopyTo(imgStream);
                }
            }
        }

        long size = new FileInfo(pkgPath).Length;
        Console.WriteLine($"  ✓ .cezapkg oluşturuldu ({size / 1024} KB)");
    }

    static void InsertToDatabase(int docId, string displayName, string docType, string country,
        string description, string today, List<RegionDef> regions, string projectDir)
    {
        string connStr = @"Data Source=.\CEZA;Initial Catalog=PasaportDB;Integrated Security=True";
        try
        {
            using (var conn = new SqlConnection(connStr))
            {
                conn.Open();

                // Check if exists
                using (var cmd = new SqlCommand($"SELECT COUNT(*) FROM ReferenceDocuments WHERE Id = {docId}", conn))
                {
                    int count = (int)cmd.ExecuteScalar();
                    if (count > 0)
                    {
                        Console.WriteLine($"  Kayıt zaten mevcut (Id={docId}), güncelleniyor...");
                        using (var updCmd = new SqlCommand($@"
                            UPDATE ReferenceDocuments SET
                                Name=@Name, DocumentType=@DocType, Country=@Country,
                                Description=@Desc, IsActive=1
                            WHERE Id={docId}", conn))
                        {
                            updCmd.Parameters.AddWithValue("@Name", displayName);
                            updCmd.Parameters.AddWithValue("@DocType", docType);
                            updCmd.Parameters.AddWithValue("@Country", country);
                            updCmd.Parameters.AddWithValue("@Desc", description);
                            updCmd.ExecuteNonQuery();
                        }
                    }
                    else
                    {
                        using (var insCmd = new SqlCommand($@"
                            INSERT INTO ReferenceDocuments (Id, Name, DocumentType, Country, Description, IsActive, CreatedAt)
                            VALUES ({docId}, @Name, @DocType, @Country, @Desc, 1, GETDATE())", conn))
                        {
                            insCmd.Parameters.AddWithValue("@Name", displayName);
                            insCmd.Parameters.AddWithValue("@DocType", docType);
                            insCmd.Parameters.AddWithValue("@Country", country);
                            insCmd.Parameters.AddWithValue("@Desc", description);
                            insCmd.ExecuteNonQuery();
                        }
                        Console.WriteLine($"  ✓ ReferenceDocuments'a eklendi (Id={docId})");
                    }
                }

                // Delete existing regions for this doc
                using (var delCmd = new SqlCommand($"DELETE FROM DocumentRegions WHERE ReferenceDocumentId = {docId}", conn))
                    delCmd.ExecuteNonQuery();

                // Insert regions
                int displayOrder = 1;
                foreach (var r in regions)
                {
                    string imgPath = $"/Uploads/References/{docId}/{Path.GetFileName(r.ImageFile)}";
                    using (var regCmd = new SqlCommand(@"
                        INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)
                        VALUES (@RefId, @Name, @RegType, @ImgPath, @Desc, @Order)", conn))
                    {
                        regCmd.Parameters.AddWithValue("@RefId", docId);
                        regCmd.Parameters.AddWithValue("@Name", r.Name);
                        regCmd.Parameters.AddWithValue("@RegType", r.RegionType);
                        regCmd.Parameters.AddWithValue("@ImgPath", imgPath);
                        regCmd.Parameters.AddWithValue("@Desc", r.Description);
                        regCmd.Parameters.AddWithValue("@Order", displayOrder++);
                        regCmd.ExecuteNonQuery();
                    }
                }
                Console.WriteLine($"  ✓ DocumentRegions'a {regions.Count} bölge eklendi");
            }
        }
        catch (Exception ex)
        {
            Console.WriteLine($"  HATA (DB): {ex.Message}");
            // Generate SQL file as fallback
            string sqlPath = Path.Combine(projectDir, "Scripts", "insert_6986.sql");
            var sql = new StringBuilder();
            sql.AppendLine("-- EdisonTD #6986 - Afganistan Diplomatik Pasaport");
            sql.AppendLine($"-- Oluşturulma: {today}");
            sql.AppendLine("SET NAMES utf8;");
            sql.AppendLine($"IF NOT EXISTS (SELECT 1 FROM ReferenceDocuments WHERE Id = {docId})");
            sql.AppendLine("BEGIN");
            sql.AppendLine($"  INSERT INTO ReferenceDocuments (Id, Name, DocumentType, Country, Description, IsActive, CreatedAt)");
            sql.AppendLine($"  VALUES ({docId}, N'{displayName.Replace("'", "''")}', N'{docType.Replace("'","''")}', N'{country}', N'{description.Replace("'","''")}', 1, GETDATE())");
            sql.AppendLine("END");
            sql.AppendLine($"DELETE FROM DocumentRegions WHERE ReferenceDocumentId = {docId};");
            int order = 1;
            foreach (var r in regions)
            {
                string imgPath = $"/Uploads/References/{docId}/{Path.GetFileName(r.ImageFile)}";
                sql.AppendLine($"INSERT INTO DocumentRegions (ReferenceDocumentId, Name, RegionType, ImagePath, Description, DisplayOrder)");
                sql.AppendLine($"VALUES ({docId}, N'{r.Name.Replace("'","''")}', N'{r.RegionType}', N'{imgPath}', N'{r.Description.Replace("'","''")}', {order++});");
            }
            File.WriteAllText(sqlPath, sql.ToString(), new UTF8Encoding(false));
            Console.WriteLine($"  → SQL dosyası oluşturuldu: {sqlPath}");
        }
    }

    static string Escape(string s) => s?.Replace("\\", "\\\\").Replace("\"", "\\\"") ?? "";
}

class RegionDef
{
    public int Id;
    public string Name;
    public string RegionType;
    public string ImageFile;
    public string Description;
}
