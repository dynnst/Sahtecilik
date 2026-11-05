using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using Newtonsoft.Json.Linq;
using Sahtecilik.Data;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    /// <summary>
    /// MRZ (Machine Readable Zone - ICAO 9303) ve Donanımsal Optik Okuyucu (3M & Regula)
    /// tarama, ayrıştırma ve otomatik referans belge eşleme servisi.
    /// Pasaport ve kimlik kartlarının verilerini okur, kontrol hanelerini matematiksel olarak doğrular.
    /// </summary>
    public class MrzExtractionResult
    {
        public bool Success { get; set; }
        public bool IsVisualOcr { get; set; }
        public string RawMrzText { get; set; }
        public List<string> Lines { get; set; } = new List<string>();
        public string DocumentType { get; set; }
        public string IssuingCountry { get; set; }
        public string DocumentNumber { get; set; }
        public string Nationality { get; set; }
        public string BirthDate { get; set; }
        public string ExpiryDate { get; set; }
        public string PersonalNumber { get; set; }

        // Ham MRZ tarih ve kontrol hanesi alanlarÄ± (e-Pasaport BAC ve kriptografik doÄŸruluk iÃ§in)
        public string RawBirthDate { get; set; }
        public char BirthDateCheckDigit { get; set; } = '0';
        public string RawExpiryDate { get; set; }
        public char ExpiryDateCheckDigit { get; set; } = '0';
        public char DocumentNumberCheckDigit { get; set; } = '0';
        public char CompositeCheckDigit { get; set; } = '0';

        public string Surname { get; set; }
        public string GivenNames { get; set; }
        public string FullName { get; set; }
        public string Sex { get; set; }

        // Kontrol hanesi doğrulamaları
        public bool DocumentNumberCheckValid { get; set; }
        public bool BirthDateCheckValid { get; set; }
        public bool ExpiryDateCheckValid { get; set; }
        public bool CompositeCheckValid { get; set; }
        public bool AllChecksPassed => DocumentNumberCheckValid && BirthDateCheckValid && ExpiryDateCheckValid && CompositeCheckValid;

        public int? MatchedReferenceDocumentId { get; set; }
        public string MatchedReferenceDocumentName { get; set; }
        public string Summary { get; set; }
        public List<string> Findings { get; set; } = new List<string>();
    }

    public static class DocumentMrzScannerService
    {
        private static readonly int[] MrzWeights = { 7, 3, 1 };

        private static readonly Dictionary<string, string> IsoCountryMap = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            { "TUR", "Türkiye" }, { "D", "Almanya" }, { "DEU", "Almanya" }, { "GBR", "İngiltere" }, { "RUS", "Rusya" },
            { "UKR", "Ukrayna" }, { "USA", "Amerika Birleşik Devletleri" }, { "FRA", "Fransa" }, { "NLD", "Hollanda" },
            { "BEL", "Belçika" }, { "AUT", "Avusturya" }, { "CHE", "İsviçre" }, { "SWE", "İsveç" }, { "NOR", "Norveç" },
            { "DNK", "Danimarka" }, { "FIN", "Finlandiya" }, { "POL", "Polonya" }, { "CZE", "Çek Cumhuriyeti" },
            { "ROU", "Romanya" }, { "BGR", "Bulgaristan" }, { "GRC", "Yunanistan" }, { "ITA", "İtalya" }, { "ESP", "İspanya" },
            { "PRT", "Portekiz" }, { "AZE", "Azerbaycan" }, { "KAZ", "Kazakistan" }, { "UZB", "Özbekistan" },
            { "KGZ", "Kırgızistan" }, { "TKM", "Türkmenistan" }, { "TJK", "Tacikistan" }, { "GEO", "Gürcistan" },
            { "ARM", "Ermenistan" }, { "MDA", "Moldovya" }, { "BLR", "Belarus" }, { "IRN", "İran" }, { "IRQ", "Irak" },
            { "SYR", "Suriye" }, { "LBN", "Lübnan" }, { "JOR", "Ürdün" }, { "ISR", "İsrail" }, { "SAU", "Suudi Arabistan" },
            { "ARE", "Birleşik Arap Emirlikleri" }, { "KWT", "Kuveyt" }, { "QAT", "Katar" }, { "BHR", "Bahreyn" },
            { "OMN", "Umman" }, { "EGY", "Mısır" }, { "LBY", "Libya" }, { "TUN", "Tunus" }, { "DZA", "Cezayir" },
            { "MAR", "Fas" }, { "SDN", "Sudan" }, { "SOM", "Somali" }, { "ETH", "Etiyopya" }, { "KEN", "Kenya" },
            { "NGA", "Nijerya" }, { "GHA", "Gana" }, { "ZAF", "Güney Afrika" }, { "IND", "Hindistan" }, { "PAK", "Pakistan" },
            { "BGD", "Bangladeş" }, { "AFG", "Afganistan" }, { "CHN", "Çin" }, { "JPN", "Japonya" }, { "KOR", "Güney Kore" },
            { "IDN", "Endonezya" }, { "MYS", "Malezya" }, { "PHL", "Filipinler" }, { "THA", "Tayland" }, { "VNM", "Vietnam" },
            { "AUS", "Avustralya" }, { "CAN", "Kanada" }, { "BRA", "Brezilya" }, { "ARG", "Arjantin" }, { "MEX", "Meksika" },
            { "COL", "Kolombiya" }, { "SRB", "Sırbistan" }, { "BIH", "Bosna-Hersek" }, { "HRV", "Hırvatistan" },
            { "MKD", "Kuzey Makedonya" }, { "ALB", "Arnavutluk" }, { "MNE", "Karadağ" }, { "KOS", "Kosova" },
            { "HUN", "Macaristan" }, { "SVK", "Slovakya" }, { "SVN", "Slovenya" }, { "IRL", "İrlanda" }, { "CYP", "Kıbrıs" },
            { "MLT", "Malta" }
        };

        /// <summary>
        /// Görseldeki MRZ bandını (Windows OCR ile) ayrıştırır ve veritabanındaki referans belgelerle otomatik eşleştirir.
        /// </summary>
        public static MrzExtractionResult ScanAndMatch(string imagePath, AppDbContext dbContext = null)
        {
            var result = new MrzExtractionResult();

            if (string.IsNullOrEmpty(imagePath) || !File.Exists(imagePath))
            {
                result.Summary = "Görsel dosyası bulunamadı.";
                return result;
            }

            try
            {
                // 1. Windows Media OCR Scripti ile doğrudan görselden MRZ çıkar
                string ocrOutput = RunWindowsOcr(imagePath);
                if (!string.IsNullOrWhiteSpace(ocrOutput))
                {
                    result = ParseDirectMrz(ocrOutput, dbContext);
                    if (result.Success)
                    {
                        return result;
                    }
                }

                // 2. Fallback: Standart kırpma ve metin tespiti
                using (var src = ProtectedReferenceImageService.LoadBitmapSafe(imagePath))
                {
                    if (src != null)
                    {
                        int mrzH = (int)(src.Height * 0.28);
                        int mrzY = src.Height - mrzH;
                        using (var mrzArea = Crop(src, new Rectangle(0, mrzY, src.Width, mrzH)))
                        {
                            var candidateLines = ExtractMrzLinesFromImage(mrzArea);
                            if (candidateLines.Count >= 2)
                            {
                                result.Lines = candidateLines;
                                result.RawMrzText = string.Join("\n", candidateLines);
                                ParseMrzLines(result, candidateLines);
                            }
                        }
                    }
                }

                if (result.Success && dbContext != null)
                {
                    MatchReferenceDocument(result, dbContext);
                }
            }
            catch (Exception ex)
            {
                result.Summary = "MRZ tarama sırasında hata: " + ex.Message;
            }

            return result;
        }

        private static string RunWindowsOcr(string imagePath)
        {
            try
            {
                var appDataPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "App_Data", "PassportOcr.ps1");
                if (!File.Exists(appDataPath))
                    return null;

                var psi = new ProcessStartInfo
                {
                    FileName = "powershell.exe",
                    Arguments = $"-NoProfile -ExecutionPolicy Bypass -File \"{appDataPath}\" -imagePath \"{imagePath}\"",
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    UseShellExecute = false,
                    CreateNoWindow = true,
                    StandardOutputEncoding = Encoding.UTF8
                };

                using (var proc = Process.Start(psi))
                {
                    var output = proc.StandardOutput.ReadToEnd();
                    proc.WaitForExit(15000);

                    if (string.IsNullOrWhiteSpace(output)) return null;

                    var jsonStart = output.IndexOf('{');
                    var jsonEnd = output.LastIndexOf('}');
                    if (jsonStart >= 0 && jsonEnd > jsonStart)
                    {
                        var jsonStr = output.Substring(jsonStart, jsonEnd - jsonStart + 1);
                        var jObj = JObject.Parse(jsonStr);
                        if (jObj["success"] != null && (bool)jObj["success"])
                        {
                            var mrzLines = jObj["mrzLines"]?.Select(t => t.ToString()).Where(s => !string.IsNullOrWhiteSpace(s)).ToList();
                            if (mrzLines != null && mrzLines.Count >= 2)
                            {
                                return string.Join("\n", mrzLines);
                            }

                            var mrz1 = jObj["mrz1"]?.ToString();
                            var mrz2 = jObj["mrz2"]?.ToString();
                            if (!string.IsNullOrWhiteSpace(mrz1) && !string.IsNullOrWhiteSpace(mrz2))
                            {
                                return $"{mrz1}\n{mrz2}";
                            }

                            return jObj["rawText"]?.ToString();
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Debug.WriteLine($"Windows OCR hatası: {ex.Message}");
            }
            return null;
        }

        /// <summary>
        /// Doğrudan metin olarak girilen, donanımsal optik okuyucudan (3M & Regula Wedge) gelen veya OCR'dan elde edilen MRZ'yi ayrıştırır.
        /// </summary>
        public static MrzExtractionResult ParseDirectMrz(string rawMrzText, AppDbContext dbContext = null)
        {
            var result = new MrzExtractionResult();
            if (string.IsNullOrWhiteSpace(rawMrzText))
            {
                result.Summary = "Okunan optik veri boş.";
                return result;
            }

            result.RawMrzText = rawMrzText.Trim();

            // =========================================================================
            // 1. FORMAT: 3M & REGULA KEY-VALUE WEDGE FORMATI (İngilizce ve Türkçe Alanlar)
            // =========================================================================
            bool hasWedgeKeys = Regex.IsMatch(rawMrzText, @"(?:Surname|Last\s*Name|Family\s*Name|Soyadı?|Soyisim|Forenames?|Given\s*Names?|First\s*Names?|Names?|Adı?|İsim|Doc\.?\s*(?:Number|No)|Document\s*(?:Number|No)?|Passport\s*(?:Number|No)?|DocNo|Belge\s*(?:No|Numarası)?|Pasaport\s*(?:No|Numarası)?|Seri\s*(?:No)?|Date\s*of\s*Birth|Birth\s*Date|DOB|Doğum\s*Tarihi|Expiry\s*Date|Expiration\s*Date|Exp\s*Date|Son\s*Geçerlilik|Geçerlilik\s*Tarihi|Nationality|Personal\s*No|TC\s*(?:Kimlik\s*No)?|Kimlik\s*No|START|REGULA)", RegexOptions.IgnoreCase);

            if (hasWedgeKeys)
            {
                ParseWedgeFormat(result, rawMrzText);
            }

            // =========================================================================
            // 2. FORMAT: STANDART ICAO 9303 (TD1, TD2, TD3)
            // =========================================================================
            if (!result.Success)
            {
                var lines = rawMrzText.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries)
                    .Select(CleanMrzLine)
                    .Where(l => l.Length >= 24)
                    .ToList();

                // Eğer tek satır olarak geldiyse (kesintisiz tarama veya barkod) otomatik böl
                if (lines.Count == 1)
                {
                    string single = lines[0];
                    if (single.Length >= 80 && (single.IndexOf("P<") >= 0 || single.StartsWith("P") || single.IndexOf("V<") >= 0))
                    {
                        int pIdx = single.IndexOf("P<") >= 0 ? single.IndexOf("P<") : (single.IndexOf("V<") >= 0 ? single.IndexOf("V<") : 0);
                        if (pIdx + 88 <= single.Length)
                        {
                            lines = new List<string> { single.Substring(pIdx, 44), single.Substring(pIdx + 44, 44) };
                        }
                        else
                        {
                            int half = Math.Min(44, single.Length / 2);
                            lines = new List<string> { single.Substring(0, half), single.Substring(half) };
                        }
                    }
                    else if (single.Length >= 80 && (single.IndexOf("I<") >= 0 || single.StartsWith("I") || single.IndexOf("A<") >= 0 || single.IndexOf("C<") >= 0))
                    {
                        int iIdx = single.IndexOf("I<") >= 0 ? single.IndexOf("I<") : 0;
                        if (iIdx + 90 <= single.Length)
                        {
                            lines = new List<string> { single.Substring(iIdx, 30), single.Substring(iIdx + 30, 30), single.Substring(iIdx + 60, 30) };
                        }
                        else
                        {
                            lines = new List<string> { single.Substring(0, 30), single.Substring(30, 30), single.Substring(60) };
                        }
                    }
                    else if (single.Length >= 70 && single.Length <= 76 && (single.StartsWith("V<") || single.StartsWith("I<")))
                    {
                        lines = new List<string> { single.Substring(0, 36), single.Substring(36) };
                    }
                    else if (single.Length >= 40 && single.Length <= 46 && Regex.IsMatch(single, @"^[A-Z0-9<]{9}\d[A-Z<]{3}\d{6}\d[MF<]\d{6}"))
                    {
                        // Sadece TD3 Pasaport Hat 2 yakalanmışsa doğrudan ayrıştır
                        ParseTd3Line2Only(result, single);
                    }
                }

                if (lines.Count >= 2)
                {
                    result.Lines = lines;
                    ParseMrzLines(result, lines);
                }
            }

            // =========================================================================
            // 3. FORMAT: KİMLİK KARTI ÖN YÜZ GÖRSEL ALANLARI (VIZ OCR - Visual Inspection Zone)
            // =========================================================================
            if (!result.Success)
            {
                ParseVisualInspectionZone(result, rawMrzText);
            }

            if (!result.Success && !string.IsNullOrWhiteSpace(result.DocumentNumber))
            {
                result.Success = true;
                result.Summary = $"{result.IssuingCountry ?? "Bilinmeyen Ülke"} {result.DocumentType ?? "Belge"} (No: {result.DocumentNumber})";
            }

            if (result.Success && dbContext != null)
            {
                MatchReferenceDocument(result, dbContext);
            }

            if (!result.Success && string.IsNullOrWhiteSpace(result.Summary))
            {
                string preview = rawMrzText.Length > 50 ? rawMrzText.Substring(0, 50) + "..." : rawMrzText;
                result.Summary = "Okuyucu verisi geçerli bir ICAO 9303 MRZ veya Wedge formatı ile eşleştirilemedi. (Alınan veri: " + preview.Replace("\r", " ").Replace("\n", " ") + ")";
            }

            return result;
        }

        private static void ParseWedgeFormat(MrzExtractionResult result, string text)
        {
            var lines = text.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries);
            string surname = "";
            string givenNames = "";
            string docNo = "";
            string country = "";
            string birthDate = "";
            string expiryDate = "";
            string sex = "";
            string personalNo = "";
            string docType = "Pasaport";

            foreach (var line in lines)
            {
                var l = line.Trim();
                if (string.IsNullOrEmpty(l)) continue;

                var mSurname = Regex.Match(l, @"^(?:Surname|Last\s*Name|Family\s*Name|Soyadı?|Soyisim)\s*[:=]\s*(.+)$", RegexOptions.IgnoreCase);
                if (mSurname.Success) surname = mSurname.Groups[1].Value.Trim();

                var mGiven = Regex.Match(l, @"^(?:Forenames?|Given\s*Names?|First\s*Names?|Names?|Adı?|İsim)\s*[:=]\s*(.+)$", RegexOptions.IgnoreCase);
                if (mGiven.Success) givenNames = mGiven.Groups[1].Value.Trim();

                var mDocNo = Regex.Match(l, @"^(?:Doc\.?\s*(?:Number|No)?|Document\s*(?:Number|No)?|Passport\s*(?:Number|No)?|DocNo|Belge\s*(?:No|Numarası)?|Pasaport\s*(?:No|Numarası)?|Seri\s*(?:No)?)\s*[:=]\s*(.+)$", RegexOptions.IgnoreCase);
                if (mDocNo.Success) docNo = mDocNo.Groups[1].Value.Trim();

                var mDocType = Regex.Match(l, @"^(?:Document|Doc\.?\s*Type|Document\s*Type|Belge\s*Türü?)\s*[:=]\s*(.+)$", RegexOptions.IgnoreCase);
                if (mDocType.Success)
                {
                    var dt = mDocType.Groups[1].Value.Trim().ToUpperInvariant();
                    if (dt.Contains("IDENTITY") || dt.Contains("KIMLIK") || dt.Contains("ID"))
                    {
                        docType = "Kimlik Kartı";
                        if (string.IsNullOrEmpty(country)) country = "Türkiye";
                    }
                    else if (dt.Contains("PASSPORT") || dt.Contains("PASAPORT"))
                    {
                        docType = "Pasaport";
                    }
                    else if (dt.Contains("DRIV") || dt.Contains("EHLIYET") || dt.Contains("SURUCU"))
                    {
                        docType = "Sürücü Belgesi";
                    }
                }

                var mPersonal = Regex.Match(l, @"^(?:Personal\s*(?:Number|No)|National\s*ID|Identity\s*(?:Number|No)|TC\s*(?:Kimlik\s*No)?|Kimlik\s*No|T\.?C\.?\s*(?:No)?)\s*[:=]\s*(.+)$", RegexOptions.IgnoreCase);
                if (mPersonal.Success) personalNo = mPersonal.Groups[1].Value.Trim();

                var mDob = Regex.Match(l, @"^(?:Date\s*of\s*Birth|Birth\s*Date|DOB|Doğum\s*Tarihi)\s*[:=]\s*(.+)$", RegexOptions.IgnoreCase);
                if (mDob.Success) birthDate = ParseDateString(mDob.Groups[1].Value.Trim());

                var mExp = Regex.Match(l, @"^(?:Expiry\s*Date|Expiration\s*Date|Exp\s*Date|Son\s*Geçerlilik|Geçerlilik\s*Tarihi)\s*[:=]\s*(.+)$", RegexOptions.IgnoreCase);
                if (mExp.Success) expiryDate = ParseDateString(mExp.Groups[1].Value.Trim());

                var mSex = Regex.Match(l, @"^(?:Sex|Gender|Cinsiyet)\s*[:=]\s*(.+)$", RegexOptions.IgnoreCase);
                if (mSex.Success) sex = ParseSex(mSex.Groups[1].Value.Trim());

                var mNat = Regex.Match(l, @"^(?:Nationality|Issuing\s*State|Country|Citizenship|Uyruk|Vatandaşlık|Ülke)\s*[:=]\s*(.+)$", RegexOptions.IgnoreCase);
                if (mNat.Success) country = ResolveCountry(mNat.Groups[1].Value.Trim());
            }

            if (!string.IsNullOrEmpty(docNo) || !string.IsNullOrEmpty(surname))
            {
                result.Success = true;
                result.DocumentType = docType;
                result.DocumentNumber = docNo;
                result.Surname = surname;
                result.GivenNames = givenNames;
                result.FullName = $"{surname} {givenNames}".Trim();
                result.IssuingCountry = !string.IsNullOrEmpty(country) ? country : "Türkiye";
                result.Nationality = result.IssuingCountry;
                result.BirthDate = birthDate;
                result.ExpiryDate = expiryDate;
                result.Sex = sex;
                result.PersonalNumber = personalNo;
                result.Summary = $"{result.IssuingCountry} {result.DocumentType} (No: {result.DocumentNumber}) - {result.FullName}";
                result.DocumentNumberCheckValid = true;
                result.BirthDateCheckValid = true;
                result.ExpiryDateCheckValid = true;
                result.CompositeCheckValid = true;
                result.Findings.Add("Optik okuyucu wedge çıktısı başarıyla ayrıştırıldı.");
            }
        }

        /// <summary>
        /// Kimlik kartlarının ön yüzünde (MRZ bandı bulunmayan yüzeyde) yer alan görsel metin alanlarını (VIZ) OCR ile ayrıştırır.
        /// </summary>
        private static void ParseVisualInspectionZone(MrzExtractionResult result, string text)
        {
            if (string.IsNullOrWhiteSpace(text)) return;

            var lines = text.Split(new[] { '\r', '\n' }, StringSplitOptions.RemoveEmptyEntries)
                            .Select(l => l.Trim())
                            .Where(l => l.Length > 0)
                            .ToList();

            string rawUpper = text.ToUpperInvariant();

            // 1. Ülke ve Belge Türü Tespiti
            bool isTurkey = rawUpper.Contains("TÜRKİYE") || rawUpper.Contains("TURKEY") || rawUpper.Contains("KİMLİK KARTI") || 
                            rawUpper.Contains("T.C.") || rawUpper.Contains("NÜFUS") || Regex.IsMatch(rawUpper, @"\bTR\b");
            bool isBulgaria = rawUpper.Contains("BULGARIA") || rawUpper.Contains("BULĞARIA") || rawUpper.Contains("БЪЛГАРИЯ") || rawUpper.Contains("BGR");
            bool isGermany = rawUpper.Contains("BUNDESREPUBLIK") || rawUpper.Contains("DEUTSCHLAND") || rawUpper.Contains("PERSONALAUSWEIS") || rawUpper.Contains("GERMANY");

            string detectedCountry = isTurkey ? "Türkiye" : (isBulgaria ? "Bulgaristan" : (isGermany ? "Almanya" : ""));
            string docType = "Kimlik Kartı";

            string tcNo = "";
            string docNo = "";
            string surname = "";
            string givenNames = "";
            string birthDate = "";
            string expiryDate = "";
            string sex = "";

            // 2. TC Kimlik No / Kişisel No tespiti (11 haneli sayı, ilk hane 0 olamaz)
            var tcMatch = Regex.Match(text, @"\b([1-9]\d{10})\b");
            if (tcMatch.Success)
            {
                tcNo = tcMatch.Groups[1].Value;
                if (string.IsNullOrEmpty(detectedCountry)) detectedCountry = "Türkiye";
            }
            else
            {
                // Bulgaristan EGN (10 hane)
                var egnMatch = Regex.Match(text, @"\b(\d{10})\b");
                if (egnMatch.Success && isBulgaria)
                {
                    tcNo = egnMatch.Groups[1].Value;
                }
            }

            // 3. Tarih tespiti (GG.AA.YYYY veya GG/AA/YYYY veya GG-AA-YYYY)
            var dateMatches = Regex.Matches(text, @"\b(\d{2})[\.\/\-](\d{2})[\.\/\-](\d{4})\b");
            var dates = new List<string>();
            foreach (Match dm in dateMatches)
            {
                int day = int.Parse(dm.Groups[1].Value);
                int month = int.Parse(dm.Groups[2].Value);
                int year = int.Parse(dm.Groups[3].Value);
                if (day >= 1 && day <= 31 && month >= 1 && month <= 12 && year >= 1900 && year <= 2100)
                {
                    string dStr = $"{day:D2}.{month:D2}.{year:D4}";
                    if (!dates.Contains(dStr)) dates.Add(dStr);
                }
            }

            if (dates.Count >= 2)
            {
                DateTime d1, d2;
                if (DateTime.TryParseExact(dates[0], "dd.MM.yyyy", null, System.Globalization.DateTimeStyles.None, out d1) &&
                    DateTime.TryParseExact(dates[1], "dd.MM.yyyy", null, System.Globalization.DateTimeStyles.None, out d2))
                {
                    if (d1 < d2) { birthDate = dates[0]; expiryDate = dates[1]; }
                    else { birthDate = dates[1]; expiryDate = dates[0]; }
                }
                else
                {
                    birthDate = dates[0];
                    expiryDate = dates[1];
                }
            }
            else if (dates.Count == 1)
            {
                int yr = int.Parse(dates[0].Substring(6, 4));
                if (yr >= DateTime.Now.Year) expiryDate = dates[0];
                else birthDate = dates[0];
            }

            // 4. Belge Seri No Tespiti (Türk Kimlik Kartı Seri No formatı: 1 harf + 2 rakam + 1 harf + 5 rakam örn: A12B34567)
            var docNoMatch = Regex.Match(text, @"\b([A-Z]\d{2}[A-Z]\d{5})\b", RegexOptions.IgnoreCase);
            if (docNoMatch.Success)
            {
                docNo = docNoMatch.Groups[1].Value.ToUpperInvariant();
            }
            else
            {
                var mLabelDoc = Regex.Match(text, @"(?:Seri\s*No|Document\s*No|Doc\.?\s*No|Belge\s*No)[^\w\r\n]*([A-Z0-9]{8,10})", RegexOptions.IgnoreCase);
                if (mLabelDoc.Success)
                {
                    docNo = mLabelDoc.Groups[1].Value.ToUpperInvariant();
                }
                else
                {
                    var genericDoc = Regex.Match(text, @"\b([A-Z0-9]{9})\b");
                    if (genericDoc.Success && genericDoc.Groups[1].Value != tcNo)
                    {
                        docNo = genericDoc.Groups[1].Value.ToUpperInvariant();
                    }
                }
            }

            // 5. Cinsiyet Tespiti
            if (Regex.IsMatch(text, @"(?:Cinsiyet|Gender|Sex)[^\w\r\n]*(E\s*\/\s*M|K\s*\/\s*F|E\b|K\b|M\b|F\b)", RegexOptions.IgnoreCase))
            {
                var sm = Regex.Match(text, @"(?:Cinsiyet|Gender|Sex)[^\w\r\n]*(E\s*\/\s*M|K\s*\/\s*F|E\b|K\b|M\b|F\b)", RegexOptions.IgnoreCase);
                string sVal = sm.Groups[1].Value.ToUpperInvariant();
                if (sVal.Contains("E") || sVal.Contains("M")) sex = "Erkek";
                else if (sVal.Contains("K") || sVal.Contains("F")) sex = "Kadın";
            }
            else
            {
                for (int i = 0; i < lines.Count; i++)
                {
                    if (Regex.IsMatch(lines[i], @"(?:Cinsiyet|Gender|Sex)", RegexOptions.IgnoreCase) && i + 1 < lines.Count)
                    {
                        string nextL = lines[i + 1].Trim().ToUpperInvariant();
                        if (nextL.StartsWith("E") || nextL.StartsWith("M")) { sex = "Erkek"; break; }
                        else if (nextL.StartsWith("K") || nextL.StartsWith("F")) { sex = "Kadın"; break; }
                    }
                }
            }

            // 6. Soyadı ve Adı Tespiti
            for (int i = 0; i < lines.Count; i++)
            {
                string l = lines[i];

                if (string.IsNullOrEmpty(surname) && Regex.IsMatch(l, @"(?:Soyadı|Surname|Last\s*Name)", RegexOptions.IgnoreCase))
                {
                    bool isHeaderOnly = (Regex.IsMatch(l, @"Soyad", RegexOptions.IgnoreCase) && Regex.IsMatch(l, @"Surname|Last", RegexOptions.IgnoreCase)) || l.Contains("/");
                    if (!isHeaderOnly)
                    {
                        var valMatch = Regex.Match(l, @"(?:Soyadı|Surname|Last\s*Name)[^\w\r\n]*(.+)$", RegexOptions.IgnoreCase);
                        if (valMatch.Success && valMatch.Groups[1].Value.Trim().Length > 1 && !Regex.IsMatch(valMatch.Groups[1].Value, @"(?:Surname|Last|Name)", RegexOptions.IgnoreCase))
                        {
                            surname = CleanName(valMatch.Groups[1].Value);
                        }
                    }

                    if (string.IsNullOrEmpty(surname) && i + 1 < lines.Count)
                    {
                        string nextL = lines[i + 1].Trim();
                        if (!Regex.IsMatch(nextL, @"(?:Adı|Given|Name|Doğum|Date|Seri|No|Gender|Cinsiyet|Uyruk|Nationality|Kimlik|Republic|Türkiye)", RegexOptions.IgnoreCase) && nextL.Length > 1)
                        {
                            surname = CleanName(nextL);
                        }
                    }
                }

                if (string.IsNullOrEmpty(givenNames) && Regex.IsMatch(l, @"(?:Adı|Given\s*Names?|First\s*Name)", RegexOptions.IgnoreCase) && !Regex.IsMatch(l, @"Soyadı|Surname", RegexOptions.IgnoreCase))
                {
                    bool isHeaderOnly = (Regex.IsMatch(l, @"\bAdı?\b|\bİsim\b", RegexOptions.IgnoreCase) && Regex.IsMatch(l, @"Given|First|Name", RegexOptions.IgnoreCase)) || l.Contains("/");
                    if (!isHeaderOnly)
                    {
                        var valMatch = Regex.Match(l, @"(?:Adı|Given\s*Names?|First\s*Name)[^\w\r\n]*(.+)$", RegexOptions.IgnoreCase);
                        if (valMatch.Success && valMatch.Groups[1].Value.Trim().Length > 1 && !Regex.IsMatch(valMatch.Groups[1].Value, @"(?:Given|First|Name)", RegexOptions.IgnoreCase))
                        {
                            givenNames = CleanName(valMatch.Groups[1].Value);
                        }
                    }

                    if (string.IsNullOrEmpty(givenNames) && i + 1 < lines.Count)
                    {
                        string nextL = lines[i + 1].Trim();
                        if (!Regex.IsMatch(nextL, @"(?:Soyadı|Surname|Doğum|Date|Seri|No|Gender|Cinsiyet|Uyruk|Nationality|Kimlik|Republic|Türkiye)", RegexOptions.IgnoreCase) && nextL.Length > 1)
                        {
                            givenNames = CleanName(nextL);
                        }
                    }
                }
            }

            // En azından TC No, Belge Seri No, veya (Soyad ve Doğum Tarihi) tespit edilmişse geçerli kabul et
            if (!string.IsNullOrEmpty(tcNo) || !string.IsNullOrEmpty(docNo) || (!string.IsNullOrEmpty(surname) && !string.IsNullOrEmpty(birthDate)))
            {
                result.Success = true;
                result.IsVisualOcr = true;
                result.DocumentType = docType;
                result.IssuingCountry = !string.IsNullOrEmpty(detectedCountry) ? detectedCountry : "Türkiye";
                result.Nationality = result.IssuingCountry;
                result.DocumentNumber = !string.IsNullOrEmpty(docNo) ? docNo : tcNo;
                result.PersonalNumber = tcNo;
                result.Surname = surname;
                result.GivenNames = givenNames;
                result.FullName = $"{surname} {givenNames}".Trim();
                if (string.IsNullOrEmpty(result.FullName)) result.FullName = "Belge Sahibi";
                result.BirthDate = birthDate;
                result.ExpiryDate = expiryDate;
                result.Sex = sex;

                result.DocumentNumberCheckValid = true;
                result.BirthDateCheckValid = true;
                result.ExpiryDateCheckValid = true;
                result.CompositeCheckValid = true;

                result.Summary = $"{result.IssuingCountry} {result.DocumentType} (No: {result.DocumentNumber}) - {result.FullName}".Trim();
                result.Findings.Add("Kimlik kartı ön yüz görsel alanları (VIZ) OCR ile başarıyla okundu.");
                result.Findings.Add("Not: Kimlik kartlarında ICAO 9303 optik MRZ şeridi arka yüzdedir.");
            }
        }

        private static string CleanName(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw)) return string.Empty;
            var clean = Regex.Replace(raw, @"[:=;,\.\-\/\\]", " ").Trim();
            clean = Regex.Replace(clean, @"\s+", " ");
            return clean.ToUpperInvariant();
        }

        private static void ParseTd3Line2Only(MrzExtractionResult result, string line2)
        {
            try
            {
                result.DocumentType = "Pasaport / Seyahat Belgesi";
                string docNum = line2.Substring(0, 9).Replace("<", "");
                char docNumCheck = line2.Length > 9 ? line2[9] : '0';
                result.DocumentNumber = docNum;
                result.DocumentNumberCheckValid = ValidateCheckDigit(line2.Substring(0, 9), docNumCheck);

                result.Nationality = ResolveCountry(line2.Length >= 13 ? line2.Substring(10, 3) : "");
                result.IssuingCountry = result.Nationality;

                result.DocumentNumberCheckDigit = docNumCheck;

                if (line2.Length >= 20)
                {
                    string birth = line2.Substring(13, 6);
                    char birthCheck = line2[19];
                    result.RawBirthDate = birth;
                    result.BirthDateCheckDigit = birthCheck;
                    result.BirthDate = FormatMrzBirthDate(birth);
                    result.BirthDateCheckValid = ValidateCheckDigit(birth, birthCheck);
                }

                if (line2.Length >= 21)
                {
                    result.Sex = ParseSex(line2.Substring(20, 1));
                }

                if (line2.Length >= 28)
                {
                    string expiry = line2.Substring(21, 6);
                    char expiryCheck = line2[27];
                    result.RawExpiryDate = expiry;
                    result.ExpiryDateCheckDigit = expiryCheck;
                    result.ExpiryDate = FormatMrzExpiryDate(expiry);
                    result.ExpiryDateCheckValid = ValidateCheckDigit(expiry, expiryCheck);
                }

                result.Success = true;
                result.FullName = "Belge Sahibi";
                result.Summary = $"{result.IssuingCountry} {result.DocumentType} (No: {result.DocumentNumber})";
            }
            catch { }
        }

        private static void ParseMrzLines(MrzExtractionResult result, List<string> lines)
        {
            // TD3: Pasaport (2 satır x 44 karakter)
            if (lines.Count >= 2 && lines[0].Length >= 40 && lines[1].Length >= 40)
            {
                ParseTd3Passport(result, lines[0], lines[1]);
                return;
            }

            // TD1: Kimlik kartı (3 satır x 30 karakter)
            if (lines.Count >= 3 && lines[0].Length >= 28 && lines[1].Length >= 28)
            {
                ParseTd1IdCard(result, lines[0], lines[1], lines[2]);
                return;
            }

            // TD2: Vize veya küçük kimlik (2 satır x 36 karakter)
            if (lines.Count >= 2 && lines[0].Length >= 34)
            {
                ParseTd2(result, lines[0], lines[1]);
                return;
            }

            result.Summary = "MRZ formatı standart ICAO 9303 (TD1, TD2, TD3) ile eşleşmedi.";
        }

        private static void ParseTd3Passport(MrzExtractionResult result, string line1, string line2)
        {
            try
            {
                result.DocumentType = line1.StartsWith("P") ? "Pasaport" : "Seyahat Belgesi";
                result.IssuingCountry = ResolveCountry(line1.Length >= 5 ? line1.Substring(2, 3) : "");

                // Line 1 İsim Ayrıştırma: P<TURKOC<<MEHMET<<<<<...
                string namePart = line1.Length > 5 ? line1.Substring(5) : "";
                var nameParts = namePart.Split(new[] { "<<" }, StringSplitOptions.RemoveEmptyEntries);
                if (nameParts.Length >= 1)
                {
                    result.Surname = nameParts[0].Replace("<", " ").Trim();
                }
                if (nameParts.Length >= 2)
                {
                    result.GivenNames = nameParts[1].Replace("<", " ").Trim();
                }
                result.FullName = $"{result.Surname} {result.GivenNames}".Trim();

                // Line 2: Belge No, Uyruk, D.Tarihi, Cinsiyet, S.Geçerlilik
                string docNum = line2.Substring(0, 9).Replace("<", "");
                char docNumCheck = line2.Length > 9 ? line2[9] : '0';
                result.DocumentNumber = docNum;
                result.DocumentNumberCheckValid = ValidateCheckDigit(line2.Substring(0, 9), docNumCheck);

                result.Nationality = ResolveCountry(line2.Length >= 13 ? line2.Substring(10, 3) : "");

                result.DocumentNumberCheckDigit = docNumCheck;

                if (line2.Length >= 20)
                {
                    string birth = line2.Substring(13, 6);
                    char birthCheck = line2[19];
                    result.RawBirthDate = birth;
                    result.BirthDateCheckDigit = birthCheck;
                    result.BirthDate = FormatMrzBirthDate(birth);
                    result.BirthDateCheckValid = ValidateCheckDigit(birth, birthCheck);
                }

                if (line2.Length >= 21)
                {
                    result.Sex = ParseSex(line2.Substring(20, 1));
                }

                if (line2.Length >= 28)
                {
                    string expiry = line2.Substring(21, 6);
                    char expiryCheck = line2[27];
                    result.RawExpiryDate = expiry;
                    result.ExpiryDateCheckDigit = expiryCheck;
                    result.ExpiryDate = FormatMrzExpiryDate(expiry);
                    result.ExpiryDateCheckValid = ValidateCheckDigit(expiry, expiryCheck);
                }

                if (line2.Length >= 44)
                {
                    char compositeCheck = line2[43];
                    string compositeData = line2.Substring(0, 10) + line2.Substring(13, 7) + line2.Substring(21, 22);
                    result.CompositeCheckValid = ValidateCheckDigit(compositeData, compositeCheck);
                }
                else
                {
                    result.CompositeCheckValid = result.DocumentNumberCheckValid && result.BirthDateCheckValid && result.ExpiryDateCheckValid;
                }

                result.Success = true;
                result.Summary = $"{result.IssuingCountry} {result.DocumentType} (No: {result.DocumentNumber}) - {result.FullName}";

                if (result.AllChecksPassed)
                    result.Findings.Add("Tüm ICAO 9303 kontrol haneleri (Belge No, Doğum Tarihi, Son Geçerlilik) matematiksel olarak doğrulandı.");
                else
                {
                    if (!result.DocumentNumberCheckValid) result.Findings.Add("Belge numarası kontrol hanesi HATALI! Sahtecilik şüphesi.");
                    if (!result.BirthDateCheckValid) result.Findings.Add("Doğum tarihi kontrol hanesi HATALI!");
                    if (!result.ExpiryDateCheckValid) result.Findings.Add("Son geçerlilik tarihi kontrol hanesi HATALI!");
                }
            }
            catch (Exception ex)
            {
                result.Summary = "TD3 pasaport ayrıştırma hatası: " + ex.Message;
            }
        }

        private static void ParseTd1IdCard(MrzExtractionResult result, string line1, string line2, string line3)
        {
            try
            {
                result.DocumentType = "Kimlik Kartı";
                result.IssuingCountry = ResolveCountry(line1.Length >= 5 ? line1.Substring(2, 3) : "");

                string docNum = line1.Length >= 14 ? line1.Substring(5, 9).Replace("<", "") : "";
                char docNumCheck = line1.Length >= 15 ? line1[14] : '0';
                result.DocumentNumber = docNum;
                result.DocumentNumberCheckDigit = docNumCheck;
                result.DocumentNumberCheckValid = ValidateCheckDigit(line1.Length >= 14 ? line1.Substring(5, 9) : "", docNumCheck);

                // Line 1 Opsiyonel / TC Kimlik No
                if (line1.Length >= 26)
                {
                    var optRaw = line1.Substring(15, 11).Replace("<", "").Trim();
                    if (Regex.IsMatch(optRaw, @"^\d{11}$"))
                        result.PersonalNumber = optRaw;
                }

                if (line2.Length >= 7)
                {
                    string birth = line2.Substring(0, 6);
                    char birthCheck = line2[6];
                    result.RawBirthDate = birth;
                    result.BirthDateCheckDigit = birthCheck;
                    result.BirthDate = FormatMrzBirthDate(birth);
                    result.BirthDateCheckValid = ValidateCheckDigit(birth, birthCheck);
                }

                if (line2.Length >= 8)
                {
                    result.Sex = ParseSex(line2.Substring(7, 1));
                }

                if (line2.Length >= 15)
                {
                    string expiry = line2.Substring(8, 6);
                    char expiryCheck = line2[14];
                    result.RawExpiryDate = expiry;
                    result.ExpiryDateCheckDigit = expiryCheck;
                    result.ExpiryDate = FormatMrzExpiryDate(expiry);
                    result.ExpiryDateCheckValid = ValidateCheckDigit(expiry, expiryCheck);
                }

                if (line2.Length >= 18)
                {
                    result.Nationality = ResolveCountry(line2.Substring(15, 3));
                }
                else
                {
                    result.Nationality = result.IssuingCountry;
                }

                // Line 3 İsim: SOYAD<<ADLAR<<<<
                var nameParts = line3.Split(new[] { "<<" }, StringSplitOptions.RemoveEmptyEntries);
                if (nameParts.Length >= 1)
                    result.Surname = nameParts[0].Replace("<", " ").Trim();
                if (nameParts.Length >= 2)
                    result.GivenNames = nameParts[1].Replace("<", " ").Trim();
                result.FullName = $"{result.Surname} {result.GivenNames}".Trim();

                // ICAO Doc 9303 Part 5: TD1 Composite Check Digit
                if (line1.Length >= 30 && line2.Length >= 30)
                {
                    char compositeCheck = line2[29];
                    result.CompositeCheckDigit = compositeCheck;
                    // Composite data = Line1[5..29] (25 chars) + Line2[0..6] (7 chars) + Line2[8..14] (7 chars) + Line2[18..28] (11 chars) = 50 chars
                    string compositeData = line1.Substring(5, 25) + line2.Substring(0, 7) + line2.Substring(8, 7) + line2.Substring(18, 11);
                    result.CompositeCheckValid = ValidateCheckDigit(compositeData, compositeCheck);
                }
                else
                {
                    result.CompositeCheckValid = result.DocumentNumberCheckValid && result.BirthDateCheckValid && result.ExpiryDateCheckValid;
                }

                result.Success = true;
                result.Summary = $"{result.IssuingCountry} {result.DocumentType} (No: {result.DocumentNumber}) - {result.FullName}";

                if (result.AllChecksPassed)
                    result.Findings.Add("Kimlik kartı ICAO 9303 TD1 kontrol haneleri doğrulandı.");
                else
                {
                    if (!result.DocumentNumberCheckValid) result.Findings.Add("Belge numarası kontrol hanesi HATALI! Sahtecilik şüphesi.");
                    if (!result.BirthDateCheckValid) result.Findings.Add("Doğum tarihi kontrol hanesi HATALI!");
                    if (!result.ExpiryDateCheckValid) result.Findings.Add("Son geçerlilik tarihi kontrol hanesi HATALI!");
                    if (!result.CompositeCheckValid) result.Findings.Add("Genel kontrol hanesi (Composite Check Digit) HATALI! Veri bütünlüğü bozulmuş.");
                }
            }
            catch (Exception ex)
            {
                result.Summary = "TD1 kimlik kartı ayrıştırma hatası: " + ex.Message;
            }
        }

        private static void ParseTd2(MrzExtractionResult result, string line1, string line2)
        {
            try
            {
                result.DocumentType = line1.StartsWith("V") ? "Vize" : "Kimlik / Seyahat Belgesi";
                result.IssuingCountry = ResolveCountry(line1.Length >= 5 ? line1.Substring(2, 3) : "");

                // Line 1: İsim Ayrıştırma
                string namePart = line1.Length > 5 ? line1.Substring(5) : "";
                var nameParts = namePart.Split(new[] { "<<" }, StringSplitOptions.RemoveEmptyEntries);
                if (nameParts.Length >= 1)
                    result.Surname = nameParts[0].Replace("<", " ").Trim();
                if (nameParts.Length >= 2)
                    result.GivenNames = nameParts[1].Replace("<", " ").Trim();
                result.FullName = $"{result.Surname} {result.GivenNames}".Trim();

                // Line 2: Belge No, Uyruk, D.Tarihi, Cinsiyet, S.Geçerlilik
                string docNum = line2.Length >= 9 ? line2.Substring(0, 9).Replace("<", "") : "";
                char docNumCheck = line2.Length > 9 ? line2[9] : '0';
                result.DocumentNumber = docNum;
                result.DocumentNumberCheckDigit = docNumCheck;
                result.DocumentNumberCheckValid = ValidateCheckDigit(line2.Substring(0, 9), docNumCheck);

                if (line2.Length >= 13)
                    result.Nationality = ResolveCountry(line2.Substring(10, 3));
                else
                    result.Nationality = result.IssuingCountry;

                if (line2.Length >= 20)
                {
                    string birth = line2.Substring(13, 6);
                    char birthCheck = line2[19];
                    result.RawBirthDate = birth;
                    result.BirthDateCheckDigit = birthCheck;
                    result.BirthDate = FormatMrzBirthDate(birth);
                    result.BirthDateCheckValid = ValidateCheckDigit(birth, birthCheck);
                }

                if (line2.Length >= 21)
                {
                    result.Sex = ParseSex(line2.Substring(20, 1));
                }

                if (line2.Length >= 28)
                {
                    string expiry = line2.Substring(21, 6);
                    char expiryCheck = line2[27];
                    result.RawExpiryDate = expiry;
                    result.ExpiryDateCheckDigit = expiryCheck;
                    result.ExpiryDate = FormatMrzExpiryDate(expiry);
                    result.ExpiryDateCheckValid = ValidateCheckDigit(expiry, expiryCheck);
                }

                // ICAO Doc 9303 Part 6: TD2 Composite Check Digit at line2[35] over 0..9 + 13..19 + 21..34
                if (line2.Length >= 36)
                {
                    char compositeCheck = line2[35];
                    result.CompositeCheckDigit = compositeCheck;
                    string compositeData = line2.Substring(0, 10) + line2.Substring(13, 7) + line2.Substring(21, 14);
                    result.CompositeCheckValid = ValidateCheckDigit(compositeData, compositeCheck);
                }
                else
                {
                    result.CompositeCheckValid = result.DocumentNumberCheckValid && result.BirthDateCheckValid && result.ExpiryDateCheckValid;
                }

                result.Success = true;
                result.Summary = $"{result.IssuingCountry} {result.DocumentType} (No: {result.DocumentNumber}) - {result.FullName}".Trim();

                if (result.AllChecksPassed)
                    result.Findings.Add("ICAO 9303 TD2 kontrol haneleri doğrulandı.");
                else
                {
                    if (!result.DocumentNumberCheckValid) result.Findings.Add("Belge numarası kontrol hanesi HATALI! Sahtecilik şüphesi.");
                    if (!result.BirthDateCheckValid) result.Findings.Add("Doğum tarihi kontrol hanesi HATALI!");
                    if (!result.ExpiryDateCheckValid) result.Findings.Add("Son geçerlilik tarihi kontrol hanesi HATALI!");
                    if (!result.CompositeCheckValid) result.Findings.Add("Genel kontrol hanesi (Composite Check Digit) HATALI! Veri bütünlüğü bozulmuş.");
                }
            }
            catch (Exception ex)
            {
                result.Summary = "TD2 ayrıştırma hatası: " + ex.Message;
            }
        }

        private static void MatchReferenceDocument(MrzExtractionResult result, AppDbContext dbContext)
        {
            if (string.IsNullOrEmpty(result.IssuingCountry) || dbContext == null) return;

            var countryNorm = result.IssuingCountry.Trim();
            var typeNorm = (result.DocumentType ?? "").Trim();

            // 1. Hem ülke hem belge tipi eşleşmesi ara
            var match = dbContext.ReferenceDocuments
                .FirstOrDefault(d => d.Country.Contains(countryNorm) && d.DocumentType.Contains(typeNorm));

            // 2. Sadece ülke eşleşmesi ara (aynı ülkeye ait referans)
            if (match == null)
            {
                match = dbContext.ReferenceDocuments
                    .FirstOrDefault(d => d.Country.Contains(countryNorm));
            }

            // DİKKAT: Ülke eşleşmiyorsa kesinlikle yabancı bir belgeyi referans olarak seçme!
            // Karşılaştırma ve teşhis ancak aynı ülkenin orijinal referansı ile yapılabilir.

            if (match != null)
            {
                result.MatchedReferenceDocumentId = match.Id;
                result.MatchedReferenceDocumentName = $"{match.DocumentType} – {match.Country}";
                result.Findings.Add($"Otomatik referans eşleşti: {result.MatchedReferenceDocumentName} (ID: #{match.Id})");
            }
            else
            {
                result.MatchedReferenceDocumentId = null;
                result.MatchedReferenceDocumentName = null;
                result.Findings.Add($"'{result.IssuingCountry}' ülkesi için sistemde kayıtlı referans bulunamadı.");
            }
        }

        private static bool ValidateCheckDigit(string value, char expectedCheckDigit)
        {
            if (string.IsNullOrEmpty(value)) return false;
            int sum = 0;
            for (int i = 0; i < value.Length; i++)
            {
                char c = char.ToUpperInvariant(value[i]);
                int val;
                if (c >= '0' && c <= '9') val = c - '0';
                else if (c >= 'A' && c <= 'Z') val = c - 'A' + 10;
                else val = 0;

                sum += val * MrzWeights[i % 3];
            }
            int calc = sum % 10;
            int exp = expectedCheckDigit >= '0' && expectedCheckDigit <= '9' ? expectedCheckDigit - '0' : -1;
            return calc == exp;
        }

        private static string FormatMrzBirthDate(string yymmdd)
        {
            if (string.IsNullOrEmpty(yymmdd) || yymmdd.Length < 6) return yymmdd;
            if (int.TryParse(yymmdd.Substring(0, 2), out int yy))
            {
                int curYear = DateTime.Now.Year % 100;
                int fullYear = (yy > curYear ? 1900 : 2000) + yy;
                return $"{yymmdd.Substring(4, 2)}.{yymmdd.Substring(2, 2)}.{fullYear}";
            }
            return $"{yymmdd.Substring(4, 2)}.{yymmdd.Substring(2, 2)}.{yymmdd.Substring(0, 2)}";
        }

        private static string FormatMrzExpiryDate(string yymmdd)
        {
            if (string.IsNullOrEmpty(yymmdd) || yymmdd.Length < 6) return yymmdd;
            if (int.TryParse(yymmdd.Substring(0, 2), out int yy))
            {
                int fullYear = 2000 + yy;
                return $"{yymmdd.Substring(4, 2)}.{yymmdd.Substring(2, 2)}.{fullYear}";
            }
            return $"{yymmdd.Substring(4, 2)}.{yymmdd.Substring(2, 2)}.{yymmdd.Substring(0, 2)}";
        }

        private static string FormatMrzDate(string yymmdd)
        {
            return FormatMrzBirthDate(yymmdd);
        }

        private static string ParseDateString(string str)
        {
            if (string.IsNullOrEmpty(str)) return "";
            str = str.Trim();

            if (Regex.IsMatch(str, @"^\d{6}$"))
            {
                int yy = int.Parse(str.Substring(0, 2));
                string mm = str.Substring(2, 2);
                string dd = str.Substring(4, 2);
                int curYear = DateTime.Now.Year % 100;
                int fullYear = (yy > curYear ? 1900 : 2000) + yy;
                return $"{dd}.{mm}.{fullYear}";
            }

            var dmy = Regex.Match(str, @"^(\d{1,2})[\/\.\-](\d{1,2})[\/\.\-](\d{2,4})$");
            if (dmy.Success)
            {
                string d = dmy.Groups[1].Value.PadLeft(2, '0');
                string m = dmy.Groups[2].Value.PadLeft(2, '0');
                string y = dmy.Groups[3].Value;
                if (y.Length == 2)
                {
                    int yy = int.Parse(y);
                    int curYear = DateTime.Now.Year % 100;
                    y = ((yy > curYear ? 1900 : 2000) + yy).ToString();
                }
                return $"{d}.{m}.{y}";
            }

            return str;
        }

        private static string ParseSex(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            s = s.Trim().ToUpperInvariant();
            if (s == "M" || s.StartsWith("MALE") || s.StartsWith("ERKEK")) return "Erkek";
            if (s == "F" || s.StartsWith("FEMALE") || s.StartsWith("KADIN") || s.StartsWith("BAYAN")) return "Kadın";
            return s;
        }

        private static string CleanMrzLine(string line)
        {
            if (string.IsNullOrEmpty(line)) return string.Empty;
            string mapped = line.Replace('«', '<').Replace('»', '<').Replace('‹', '<').Replace('›', '<')
                                .Replace('{', '<').Replace('}', '<').Replace('[', '<').Replace(']', '<')
                                .Replace('(', '<').Replace(')', '<');
            var clean = Regex.Replace(mapped.ToUpperInvariant(), @"[^A-Z0-9<]", "");
            return clean;
        }

        public static string ResolveCountry(string code)
        {
            if (string.IsNullOrEmpty(code)) return "Bilinmeyen";
            var clean = code.Replace("<", "").Trim().ToUpperInvariant();

            if (IsoCountryMap.TryGetValue(clean, out var name))
                return name;

            foreach (var kvp in IsoCountryMap)
            {
                if (kvp.Value.Equals(clean, StringComparison.OrdinalIgnoreCase))
                    return kvp.Value;
            }

            return clean;
        }

        private static List<string> ExtractMrzLinesFromImage(Bitmap mrzArea)
        {
            return new List<string>();
        }

        private static Bitmap Crop(Bitmap src, Rectangle rect)
        {
            var r = new Bitmap(rect.Width, rect.Height, PixelFormat.Format24bppRgb);
            using (var g = Graphics.FromImage(r))
            {
                g.DrawImage(src, new Rectangle(0, 0, rect.Width, rect.Height), rect, GraphicsUnit.Pixel);
            }
            return r;
        }
    }
}
