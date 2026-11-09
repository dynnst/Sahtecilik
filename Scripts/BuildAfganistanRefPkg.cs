using System;
using System.IO;
using System.IO.Compression;
using System.Text;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;

class Program
{
    static void Main()
    {
        string userProfile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
        string desktopPkgDir = Path.Combine(userProfile, "Desktop", "Sahtecilik_Paketleri");
        string offlineDir = Path.Combine(userProfile, "source", "repos", "Sahtecilik", "Sahtecilik", "App_Data", "OfflineReferenceImages");
        string tempImgDir = Path.Combine(userProfile, "source", "repos", "Sahtecilik", "Scripts", "temp_6986");
        string uploadRefDir = Path.Combine(userProfile, "source", "repos", "Sahtecilik", "Sahtecilik", "Uploads", "References", "1049");

        Directory.CreateDirectory(desktopPkgDir);
        Directory.CreateDirectory(offlineDir);
        Directory.CreateDirectory(uploadRefDir);

        string refPkgName = "Afganistan_Diplomatik_Pasaport_6986.refpkg";
        string desktopPkgPath = Path.Combine(desktopPkgDir, refPkgName);
        string offlinePkgPath = Path.Combine(offlineDir, refPkgName);

        var utf8WithoutBom = new UTF8Encoding(false);

        // manifest nesnesi (CEZAM-RefPackage-V1 standartlarında)
        var manifest = new JObject
        {
            ["packageFormat"] = "CEZAM-RefPackage-V1",
            ["exportedAt"] = DateTime.UtcNow.ToString("o"),
            ["id"] = 6986,
            ["country"] = "Afganistan",
            ["documentType"] = "Diplomatik Pasaport",
            ["description"] = "Afganistan Diplomatik Pasaportu (Model 004 - D Serisi, Koyu Mavi Kapak). EdisonTD #6986 referanslı adli altın standart referans belge kaydı. 5 spektral adli katman (VIS, UV, IR/Cilt, Filigran, Mikrobaskı/Laminat) ve ICAO 9303 TD3 2-satırlı MRZ bandı tanımlıdır.",
            ["createdBy"] = "EdisonTD (6986)",
            ["createdAt"] = DateTime.UtcNow.ToString("o"),
            ["visibleImage"] = "vis.jpg",
            ["uvImage"] = "uv.jpg",
            ["irImage"] = "ir.jpg",
            ["watermarkImage"] = "watermark.jpg",
            ["microPrintImage"] = "microprint.jpg"
        };

        var regionsArray = new JArray
        {
            new JObject
            {
                ["regionType"] = 0,
                ["regionTypeName"] = "Photo",
                ["customRegionName"] = "Biyometrik Portre Fotoğrafı ve Kinefoil Güvenliği",
                ["x"] = 40,
                ["y"] = 180,
                ["width"] = 280,
                ["height"] = 360
            },
            new JObject
            {
                ["regionType"] = 1,
                ["regionTypeName"] = "PassportNumber",
                ["customRegionName"] = "Pasaport Numarası",
                ["x"] = 690,
                ["y"] = 65,
                ["width"] = 310,
                ["height"] = 70
            },
            new JObject
            {
                ["regionType"] = 2,
                ["regionTypeName"] = "BirthDate",
                ["customRegionName"] = "Doğum Tarihi Alanı",
                ["x"] = 350,
                ["y"] = 310,
                ["width"] = 250,
                ["height"] = 50
            },
            new JObject
            {
                ["regionType"] = 3,
                ["regionTypeName"] = "ExpiryDate",
                ["customRegionName"] = "Son Geçerlilik Tarihi",
                ["x"] = 350,
                ["y"] = 460,
                ["width"] = 250,
                ["height"] = 50
            },
            new JObject
            {
                ["regionType"] = 4,
                ["regionTypeName"] = "SewingThread",
                ["customRegionName"] = "Tek İplikli Güvenlik Dikişi",
                ["x"] = 5,
                ["y"] = 10,
                ["width"] = 40,
                ["height"] = 720
            },
            new JObject
            {
                ["regionType"] = 5,
                ["regionTypeName"] = "MrzLine",
                ["customRegionName"] = "ICAO 9303 TD3 2-Satırlı MRZ Bandı",
                ["x"] = 20,
                ["y"] = 580,
                ["width"] = 1000,
                ["height"] = 150
            },
            new JObject
            {
                ["regionType"] = 7,
                ["regionTypeName"] = "Custom",
                ["customRegionName"] = "Kinefoil Optik Güvenlik Katmanı",
                ["x"] = 240,
                ["y"] = 200,
                ["width"] = 240,
                ["height"] = 280
            },
            new JObject
            {
                ["regionType"] = 7,
                ["regionTypeName"] = "Custom",
                ["customRegionName"] = "Çizgi Filigranı ve Güvenlik Altyapısı",
                ["x"] = 700,
                ["y"] = 180,
                ["width"] = 300,
                ["height"] = 360
            }
        };

        manifest["regions"] = regionsArray;

        // Dosyaları ZIP içine yazma
        Action<string> buildZip = (targetPath) =>
        {
            if (File.Exists(targetPath)) File.Delete(targetPath);

            using (var zipStream = new FileStream(targetPath, FileMode.Create))
            using (var archive = new ZipArchive(zipStream, ZipArchiveMode.Create, false, utf8WithoutBom))
            {
                // manifest.json
                var mEntry = archive.CreateEntry("manifest.json", CompressionLevel.Optimal);
                using (var writer = new StreamWriter(mEntry.Open(), utf8WithoutBom))
                {
                    writer.Write(manifest.ToString(Formatting.Indented));
                }

                // regions.json
                var rEntry = archive.CreateEntry("regions.json", CompressionLevel.Optimal);
                using (var writer = new StreamWriter(rEntry.Open(), utf8WithoutBom))
                {
                    writer.Write(regionsArray.ToString(Formatting.Indented));
                }

                // Görseller - Kök dizinde (CEZAM-RefPackage-V1 standardı)
                // 5 temel spektral katman
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "biographical_data.jpg"), "vis.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "uv_reactions.jpg"), "uv.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "binding.jpg"), "ir.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "watermark.jpg"), "watermark.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "laminate.jpg"), "microprint.jpg");

                // Ek görsel belgeler (orijinal EdisonTD detayları)
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "cover.jpg"), "cover.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "front_endpaper.jpg"), "front_endpaper.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "photograph.jpg"), "photograph.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "binding.jpg"), "binding.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "laminate.jpg"), "laminate.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "uv_reactions.jpg"), "uv_reactions.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "biographical_data.jpg"), "biographical_data.jpg");

                // Ayrıca Sahtecilik/CEZAM alt klasörlü çağrımlar için images/ klasörü de ekleyelim
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "biographical_data.jpg"), "images/vis.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "uv_reactions.jpg"), "images/uv.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "binding.jpg"), "images/ir.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "watermark.jpg"), "images/watermark.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "laminate.jpg"), "images/microprint.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "cover.jpg"), "images/cover.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "front_endpaper.jpg"), "images/front_endpaper.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "photograph.jpg"), "images/photograph.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "binding.jpg"), "images/binding.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "laminate.jpg"), "images/laminate.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "uv_reactions.jpg"), "images/uv_reactions.jpg");
                archive.CreateEntryFromFile(Path.Combine(tempImgDir, "biographical_data.jpg"), "images/biographical_data.jpg");
            }
        };

        buildZip(desktopPkgPath);
        Console.WriteLine("Olusturuldu: " + desktopPkgPath);

        buildZip(offlinePkgPath);
        Console.WriteLine("Olusturuldu: " + offlinePkgPath);

        // Uploads/References/1049 klasörüne de dosyaları standart isimleriyle koyalım
        File.Copy(Path.Combine(tempImgDir, "biographical_data.jpg"), Path.Combine(uploadRefDir, "vis.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "uv_reactions.jpg"), Path.Combine(uploadRefDir, "uv.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "binding.jpg"), Path.Combine(uploadRefDir, "ir.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "watermark.jpg"), Path.Combine(uploadRefDir, "watermark.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "laminate.jpg"), Path.Combine(uploadRefDir, "microprint.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "cover.jpg"), Path.Combine(uploadRefDir, "cover.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "front_endpaper.jpg"), Path.Combine(uploadRefDir, "front_endpaper.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "photograph.jpg"), Path.Combine(uploadRefDir, "photograph.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "biographical_data.jpg"), Path.Combine(uploadRefDir, "biographical_data.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "uv_reactions.jpg"), Path.Combine(uploadRefDir, "uv_reactions.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "binding.jpg"), Path.Combine(uploadRefDir, "binding.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "watermark.jpg"), Path.Combine(uploadRefDir, "watermark.jpg"), true);
        File.Copy(Path.Combine(tempImgDir, "laminate.jpg"), Path.Combine(uploadRefDir, "laminate.jpg"), true);

        Console.WriteLine("Uploads gorselleri senkronize edildi: " + uploadRefDir);
    }
}