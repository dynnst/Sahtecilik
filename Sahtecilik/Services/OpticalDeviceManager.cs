using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Text.RegularExpressions;
using Newtonsoft.Json.Linq;
using Sahtecilik.Data;

namespace Sahtecilik.Services
{
    /// <summary>
    /// DonanÄ±m Soyutlama KatmanÄ± (Hardware Abstraction Layer - HAL):
    /// 3M (Cogent/Gemalto PV40/PV60/AT9000), Regula Document Reader (70X4/70X7) ve Desko PENTA Scanner
    /// optik ve temassÄ±z Ã§ip (RFID) tarayÄ±cÄ± donanÄ±m yÃ¶netim servisi.
    /// </summary>
    public static class OpticalDeviceManager
    {
        private static readonly object _scanLock = new object();

        private static readonly string[] MmmPaths = new string[]
        {
            @"C:\Program Files (x86)\Thales\Gemalto Document Reader SDK\3.7.1.18\Bin\OutputWedgeSysTray.exe",
            @"C:\Program Files\Thales\Gemalto Document Reader SDK\3.7.1.18\Bin\OutputWedgeSysTray.exe",
            @"C:\Program Files (x86)\3M\3M Page Reader\OutputWedgeSysTray.exe",
            @"C:\Program Files\3M\3M Page Reader\OutputWedgeSysTray.exe"
        };

        private static string[] GetMmmOutputWedgePaths()
        {
            var list = new System.Collections.Generic.List<string>(MmmPaths);
            try
            {
                string[] roots = new string[]
                {
                    @"C:\Program Files (x86)\Thales\Gemalto Document Reader SDK",
                    @"C:\Program Files\Thales\Gemalto Document Reader SDK",
                    @"C:\Program Files (x86)\Gemalto\Document Reader SDK",
                    @"C:\Program Files\Gemalto\Document Reader SDK",
                    @"C:\Program Files (x86)\Thales",
                    @"C:\Program Files\Thales",
                    @"C:\Program Files (x86)\Gemalto",
                    @"C:\Program Files\Gemalto",
                    @"C:\Program Files (x86)\3M",
                    @"C:\Program Files\3M",
                    @"C:\Program Files (x86)\3M Cogent",
                    @"C:\Program Files\3M Cogent"
                };

                foreach (var r in roots)
                {
                    if (Directory.Exists(r))
                    {
                        var files = Directory.GetFiles(r, "OutputWedgeSysTray.exe", SearchOption.AllDirectories);
                        foreach (var f in files)
                        {
                            if (!list.Contains(f)) list.Add(f);
                        }
                    }
                }
            }
            catch { }
            return list.ToArray();
        }

        private static readonly string[] RegulaPaths = new string[]
        {
            @"C:\Program Files\Regula\Document Reader SDK\Bin\DocReader.exe",
            @"C:\Program Files (x86)\Regula\Document Reader SDK\Bin\DocReader.exe",
            @"C:\Program Files\Regula\Reader\DocReader.exe",
            @"C:\Program Files (x86)\Regula\Reader\DocReader.exe",
            @"C:\Program Files\Regula\Document Reader SDK\Bin\Regula Reader.exe",
            @"C:\Program Files (x86)\Regula\Document Reader SDK\Bin\Regula Reader.exe",
            @"C:\Program Files\Regula\Document Reader SDK\RegulaReaderService.exe"
        };

        private static readonly string[] DeskoPaths = new string[]
        {
            @"C:\Program Files\DESKO\PENTA Scanner\PentaScanner.exe",
            @"C:\Program Files (x86)\DESKO\PENTA Scanner\PentaScanner.exe",
            @"C:\Program Files\DESKO\DeskoService.exe",
            @"C:\Program Files (x86)\DESKO\DeskoService.exe",
            @"C:\Program Files\DESKO\PENTA Scanner SDK\Bin\PentaScanner.exe"
        };

        private static readonly string[] RegulaScanFolders = new string[]
        {
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"Regula\Document Reader SDK\Scans"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData), @"Regula\Document Reader SDK\Scans"),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments), @"Regula\Scans"),
            @"C:\Regula\Scans",
            @"C:\RegulaScans"
        };

        public static object ConnectDevice(string deviceType = "auto")
        {
            try
            {
                bool is3MRunning = Process.GetProcessesByName("OutputWedgeSysTray").Length > 0;
                bool isRegulaRunning = Process.GetProcessesByName("DocReader").Length > 0
                                    || Process.GetProcessesByName("Regula Reader").Length > 0
                                    || Process.GetProcessesByName("RegulaReaderService").Length > 0;
                bool isDeskoRunning = Process.GetProcessesByName("PentaScanner").Length > 0
                                   || Process.GetProcessesByName("DeskoService").Length > 0;

                string requested = (deviceType ?? "auto").ToLowerInvariant();
                bool started = false;
                string deviceName = "";

                // 1. 3M / Gemalto KontrolÃ¼
                if (requested == "3m" || requested == "auto")
                {
                    if (is3MRunning)
                    {
                        deviceName = "3M Cogent / Gemalto (PV40/PV60/AT9000)";
                    }
                    else
                    {
                        foreach (var p in GetMmmOutputWedgePaths())
                        {
                            if (File.Exists(p))
                            {
                                Process.Start(new ProcessStartInfo
                                {
                                    FileName = p,
                                    WorkingDirectory = Path.GetDirectoryName(p),
                                    UseShellExecute = true
                                });
                                deviceName = "3M Cogent / Gemalto (PV40/PV60/AT9000)";
                                started = true;
                                break;
                            }
                        }
                    }
                }

                // 2. Regula KontrolÃ¼
                if ((requested == "regula" || (requested == "auto" && !started && !is3MRunning)) && !isRegulaRunning)
                {
                    foreach (var rp in RegulaPaths)
                    {
                        if (File.Exists(rp))
                        {
                            Process.Start(new ProcessStartInfo
                            {
                                FileName = rp,
                                WorkingDirectory = Path.GetDirectoryName(rp),
                                UseShellExecute = true
                            });
                            deviceName = "Regula Document Reader (70X4/70X7)";
                            started = true;
                            break;
                        }
                    }
                }
                else if (isRegulaRunning && string.IsNullOrEmpty(deviceName))
                {
                    deviceName = "Regula Document Reader (70X4/70X7)";
                }

                // 3. Desko PENTA KontrolÃ¼
                if ((requested == "desko" || (requested == "auto" && !started && !is3MRunning && !isRegulaRunning)) && !isDeskoRunning)
                {
                    foreach (var dp in DeskoPaths)
                    {
                        if (File.Exists(dp))
                        {
                            Process.Start(new ProcessStartInfo
                            {
                                FileName = dp,
                                WorkingDirectory = Path.GetDirectoryName(dp),
                                UseShellExecute = true
                            });
                            deviceName = "Desko PENTA Scanner";
                            started = true;
                            break;
                        }
                    }
                }
                else if (isDeskoRunning && string.IsNullOrEmpty(deviceName))
                {
                    deviceName = "Desko PENTA Scanner";
                }

                if (started)
                {
                    System.Threading.Thread.Sleep(800);
                }

                bool is3M = Process.GetProcessesByName("OutputWedgeSysTray").Length > 0;
                bool isRegula = Process.GetProcessesByName("DocReader").Length > 0
                             || Process.GetProcessesByName("Regula Reader").Length > 0
                             || Process.GetProcessesByName("RegulaReaderService").Length > 0;
                bool isDesko = Process.GetProcessesByName("PentaScanner").Length > 0
                            || Process.GetProcessesByName("DeskoService").Length > 0;

                var regulaHw = CheckRegulaHardware();
                bool isRegulaReady = isRegula || (regulaHw.IsPlugged && !regulaHw.DriverMissing);
                bool isAnyRunning = is3M || isRegulaReady || isDesko;

                string activeDevice = is3M && isRegulaReady ? "3M & Regula" : (is3M ? "3M PV40/PV60/AT9000" : (isRegulaReady ? "Regula 7024M / 70X4" : (isDesko ? "Desko PENTA" : (deviceName != "" ? deviceName : "Optik Okuyucu"))));

                string statusMsg;

                if (isRegulaReady && !is3M)
                {
                    statusMsg = "Regula optik okuyucu (7024M / 70X4) masanızda takılı ve arka plan tarama servisi hazır. Pasaport veya kimliği doğrudan cihazın camına yerleştirebilirsiniz.";
                }
                else if (isAnyRunning)
                {
                    statusMsg = $"{activeDevice} servisine başarıyla bağlanıldı ve dinleniyor. Pasaport veya kimliği okuyucuya koyabilirsiniz.";
                }
                else if (regulaHw.IsPlugged && regulaHw.DriverMissing)
                {
                    statusMsg = "Regula optik okuyucu (VID_1C6A) USB portuna takılı tespit edildi; ancak Windows sürücüsü henüz yüklenmemiş (Aygıt Yöneticisinde 'FX3' Kod 28 hatası mevcut). Regula Document Reader SDK & Sürücü Paketi'nin (Driver Pack) kurulması gerekmektedir.";
                }
                else
                {
                    statusMsg = "Okuyucu servisi başlatılamadı. Lütfen cihazın USB bağlantısını ve sürücüsünü kontrol ediniz.";
                }

                return new
                {
                    success = true,
                    isRunning = isAnyRunning,
                    is3MRunning = is3M,
                    isRegulaRunning = isRegulaReady,
                    isDeskoRunning = isDesko,
                    isRegulaPlugged = regulaHw.IsPlugged,
                    regulaDriverMissing = regulaHw.DriverMissing,
                    deviceName = activeDevice,
                    message = statusMsg
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Cihaza bağlanırken hata: " + ex.Message };
            }
        }

        private static (bool IsPlugged, bool DriverMissing, string HardwareInfo) CheckRegulaHardware()
        {
            try
            {
                using (var searcher = new System.Management.ManagementObjectSearcher(
                    "SELECT DeviceID, ConfigManagerErrorCode, Name FROM Win32_PnPEntity WHERE DeviceID LIKE '%VID_1C6A%'"))
                {
                    bool plugged = false;
                    bool driverMissing = false;
                    string name = null;

                    foreach (var obj in searcher.Get())
                    {
                        plugged = true;
                        var errCode = (uint?)obj["ConfigManagerErrorCode"] ?? 0;
                        var deviceId = (string)obj["DeviceID"] ?? "";
                        name = (string)obj["Name"] ?? name;

                        if (errCode == 28 || (deviceId.IndexOf("E338", StringComparison.OrdinalIgnoreCase) >= 0 && errCode != 0))
                        {
                            driverMissing = true;
                        }
                    }

                    if (plugged)
                    {
                        return (true, driverMissing, driverMissing
                            ? "Regula Okuyucu (VID_1C6A: " + (name ?? "FX3") + " Sürücüsüz - Kod 28)"
                            : "Regula Okuyucu (" + (name ?? "VID_1C6A") + ")");
                    }
                }
            }
            catch { }
            return (false, false, null);
        }

        public static object GetStatus()
        {
            try
            {
                bool is3M = Process.GetProcessesByName("OutputWedgeSysTray").Length > 0;
                bool isRegulaProc = Process.GetProcessesByName("DocReader").Length > 0
                                 || Process.GetProcessesByName("Regula Reader").Length > 0
                                 || Process.GetProcessesByName("RegulaReaderService").Length > 0;
                bool isDesko = Process.GetProcessesByName("PentaScanner").Length > 0
                            || Process.GetProcessesByName("DeskoService").Length > 0;

                var regulaHw = CheckRegulaHardware();
                bool isRegulaReady = isRegulaProc || (regulaHw.IsPlugged && !regulaHw.DriverMissing);
                bool isRunning = is3M || isRegulaReady || isDesko;
                string deviceName = is3M && isRegulaReady ? "3M & Regula" : (is3M ? "3M PV40/PV60/AT9000" : (isRegulaReady ? "Regula 7024M / 70X4" : (isDesko ? "Desko PENTA" : "Optik Okuyucu")));

                string statusText;
                if (isRegulaReady)
                {
                    statusText = "Regula 7024M / 70X4 Bağlı & Hazır";
                }
                else if (isRunning)
                {
                    statusText = deviceName + " Bağlı & Dinleniyor";
                }
                else if (regulaHw.IsPlugged && regulaHw.DriverMissing)
                {
                    statusText = "Regula Takılı (Sürücü Bekleniyor - Kod 28)";
                }
                else
                {
                    statusText = "Bağlantı Bekleniyor";
                }

                return new
                {
                    success = true,
                    isRunning = isRunning,
                    is3MRunning = is3M,
                    isRegulaRunning = isRegulaReady,
                    isDeskoRunning = isDesko,
                    isRegulaPlugged = regulaHw.IsPlugged,
                    regulaDriverMissing = regulaHw.DriverMissing,
                    deviceName = deviceName,
                    statusText = statusText
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = ex.Message };
            }
        }

        public static object ProcessScan(string rawData, AppDbContext dbContext = null)
        {
            try
            {
                if (string.IsNullOrWhiteSpace(rawData))
                {
                    return new { success = false, message = "Okuyucudan veri gelmedi." };
                }

                var parsed = DocumentMrzScannerService.ParseDirectMrz(rawData, dbContext);

                // e-Pasaport BAC anahtarlarÄ±nÄ± hazÄ±rla
                string kEnc = "", kMac = "";
                if (parsed.Success && !string.IsNullOrEmpty(parsed.DocumentNumber))
                {
                    char docCd = parsed.DocumentNumberCheckDigit != '\0' ? parsed.DocumentNumberCheckDigit : '\0';
                    char dobCd = parsed.BirthDateCheckDigit != '\0' ? parsed.BirthDateCheckDigit : '\0';
                    char expCd = parsed.ExpiryDateCheckDigit != '\0' ? parsed.ExpiryDateCheckDigit : '\0';
                    var (ke, km, _) = EPassportVerificationService.DeriveBacKeys(
                        parsed.DocumentNumber, docCd,
                        parsed.RawBirthDate ?? parsed.BirthDate ?? "000000", dobCd,
                        parsed.RawExpiryDate ?? parsed.ExpiryDate ?? "000000", expCd);
                    kEnc = ke;
                    kMac = km;
                }

                return new
                {
                    success = parsed.Success,
                    message = parsed.Success ? (parsed.Summary ?? "Optik tarama başarıyla ayrıştırıldı.") : (parsed.Summary ?? "Belge formatı standart ICAO 9303 veya Wedge yapısıyla eşleşmedi."),
                    summary = parsed.Summary,
                    documentType = parsed.DocumentType,
                    country = parsed.IssuingCountry,
                    documentNumber = parsed.DocumentNumber,
                    fullName = parsed.FullName,
                    surname = parsed.Surname,
                    givenNames = parsed.GivenNames,
                    birthDate = parsed.BirthDate,
                    expiryDate = parsed.ExpiryDate,
                    personalNumber = parsed.PersonalNumber,
                    sex = parsed.Sex,
                    matchedRefId = parsed.MatchedReferenceDocumentId,
                    matchedRefName = parsed.MatchedReferenceDocumentName,
                    allChecksPassed = parsed.AllChecksPassed,
                    docNumberCheckValid = parsed.DocumentNumberCheckValid,
                    birthDateCheckValid = parsed.BirthDateCheckValid,
                    expiryDateCheckValid = parsed.ExpiryDateCheckValid,
                    compositeCheckValid = parsed.CompositeCheckValid,
                    findings = parsed.Findings,
                    rawText = parsed.RawMrzText,
                    bacEncKey = kEnc,
                    bacMacKey = kMac
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Optik tarama iÅŸleme hatasÄ±: " + ex.Message };
            }
        }

        /// <summary>
        /// DoÄŸrudan optik okuyucudan (3M AT9000/PV40/PV60, Regula 70X4/70X7 veya Desko PENTA) yÃ¼ksek Ã§Ã¶zÃ¼nÃ¼rlÃ¼klÃ¼ VIS, UV ve IR fotoÄŸraflarÄ±nÄ±
        /// ve MRZ kod satÄ±rlarÄ±nÄ± donanÄ±m SDK'sÄ± Ã¼zerinden doÄŸrudan yakalar.
        /// </summary>
        public static object ScanWithImages(AppDbContext dbContext = null, string deviceType = "auto")
        {
            lock (_scanLock)
            {
                try
                {
                    string requested = (deviceType ?? "auto").ToLowerInvariant();
                    var regulaHw = CheckRegulaHardware();
                    bool isRegulaRunning = Process.GetProcessesByName("DocReader").Length > 0
                                        || Process.GetProcessesByName("Regula Reader").Length > 0
                                        || Process.GetProcessesByName("RegulaReaderService").Length > 0;

                    // 1. Doğrudan 'regula' talep edildiyse veya auto modda Regula cihazı hazırsa:
                    if (requested == "regula" || (requested == "auto" && (regulaHw.IsPlugged || isRegulaRunning) && !regulaHw.DriverMissing))
                    {
                        var directScan = ScanRegulaDirectly(dbContext) ?? TryScanRegula(dbContext);
                        if (directScan != null)
                        {
                            return directScan;
                        }

                        if (requested == "regula")
                        {
                            if (regulaHw.DriverMissing)
                            {
                                return new { success = false, message = "Regula optik okuyucu USB portuna takılı tespit edildi; ancak Windows sürücüsü henüz yüklenmemiş (FX3 Kod 28 hatası). Lütfen Regula Document Reader SDK & Driver Pack paketini kurunuz." };
                            }
                            return new { success = false, message = "Regula optik okuyucu hazır; ancak belgeden veri okunamadı. Lütfen pasaportu cihaz camına yerleştiriniz." };
                        }
                        // auto modundaysa burada takılma, aşağıya devam edip 3M okuyucusunu dene!
                    }

                // 2. 3M / Gemalto donanım tarayıcısını dene
                string baseDir = AppDomain.CurrentDomain.BaseDirectory;
                string scannerExe = Path.Combine(baseDir, "App_Data", "ReaderScanner.exe");
                if (!File.Exists(scannerExe))
                {
                    return new { success = false, message = "Optik tarayÄ±cÄ± yÃ¼rÃ¼tÃ¼cÃ¼sÃ¼ (ReaderScanner.exe) bulunamadÄ±." };
                }

                // 3M OutputWedge donanÄ±m portunu meÅŸgul ediyorsa geÃ§ici olarak durdur
                bool was3MRunning = false;
                var runningWedges = Process.GetProcessesByName("OutputWedgeSysTray");
                if (runningWedges.Length > 0)
                {
                    was3MRunning = true;
                    foreach (var p in runningWedges)
                    {
                        try { p.Kill(); } catch { }
                    }
                    System.Threading.Thread.Sleep(350);
                }

                try
                {
                    var psi = new ProcessStartInfo
                    {
                        FileName = scannerExe,
                        Arguments = "--scan",
                        UseShellExecute = false,
                        RedirectStandardOutput = true,
                        RedirectStandardError = true,
                        CreateNoWindow = true,
                        StandardOutputEncoding = System.Text.Encoding.UTF8
                    };

                    using (var proc = Process.Start(psi))
                    {
                        string output = proc.StandardOutput.ReadToEnd();
                        string errOutput = proc.StandardError.ReadToEnd();
                        proc.WaitForExit(14000);

                        if (string.IsNullOrWhiteSpace(output))
                        {
                            string detail = !string.IsNullOrWhiteSpace(errOutput) ? " (" + errOutput.Trim() + ")" : "";
                            return new { success = false, message = "Optik okuyucudan veri yanıtı alınamadı." + detail };
                        }

                        int jsonStart = output.IndexOf('{');
                        int jsonEnd = output.LastIndexOf('}');
                        if (jsonStart < 0 || jsonEnd <= jsonStart)
                        {
                            string detail = !string.IsNullOrWhiteSpace(errOutput) ? " [Hata: " + errOutput.Trim() + "]" : "";
                            return new { success = false, message = "Okuyucu çıktısı ayrıştırılamadı: " + output + detail };
                        }

                        string jsonStr = output.Substring(jsonStart, jsonEnd - jsonStart + 1);
                        var jsonObj = JObject.Parse(jsonStr);

                        bool success = (bool?)jsonObj["success"] ?? false;
                        if (!success)
                        {
                            if (requested == "auto")
                            {
                                var regDirect = ScanRegulaDirectly(dbContext) ?? TryScanRegula(dbContext);
                                if (regDirect != null)
                                {
                                    return regDirect;
                                }
                            }
                            string msg = (string)jsonObj["message"] ?? "Optik okuyucudan görüntü alınamadı.";
                            return new { success = false, message = msg };
                        }

                        string visBase64 = (string)jsonObj["visBase64"] ?? "";
                        string uvBase64 = (string)jsonObj["uvBase64"] ?? "";
                        string irBase64 = (string)jsonObj["irBase64"] ?? "";
                        string photoBase64 = (string)jsonObj["photoBase64"] ?? "";
                        string coaxVisBase64 = (string)jsonObj["coaxVisBase64"] ?? "";
                        string line1 = (string)jsonObj["line1"] ?? "";
                        string line2 = (string)jsonObj["line2"] ?? "";
                        string line3 = (string)jsonObj["line3"] ?? "";
                    int? regSecStatus = (int?)jsonObj["regulaSecurityStatus"];
                    int? regMrzStatus = (int?)jsonObj["regulaMrzStatus"];
                    int? regOptStatus = (int?)jsonObj["regulaOpticalStatus"];
                    int? regTxtStatus = (int?)jsonObj["regulaTextStatus"];
                    string regAuthRaw = (string)jsonObj["regulaAuthenticityRaw"];

                        string rawMrz = "";
                        if (!string.IsNullOrWhiteSpace(line1)) rawMrz += line1 + "\r\n";
                        if (!string.IsNullOrWhiteSpace(line2)) rawMrz += line2 + "\r\n";
                        if (!string.IsNullOrWhiteSpace(line3)) rawMrz += line3 + "\r\n";

                        MrzExtractionResult parsed = null;
                        if (!string.IsNullOrWhiteSpace(rawMrz))
                        {
                            parsed = DocumentMrzScannerService.ParseDirectMrz(rawMrz, dbContext);
                        }
                        else if (!string.IsNullOrWhiteSpace(visBase64))
                        {
                            string tempVisPath = Path.Combine(Path.GetTempPath(), $"scan_vis_{Guid.NewGuid():N}.jpg");
                            try
                            {
                                File.WriteAllBytes(tempVisPath, Convert.FromBase64String(visBase64));
                                parsed = DocumentMrzScannerService.ScanAndMatch(tempVisPath, dbContext);
                            }
                            catch { }
                            finally
                            {
                                try { if (File.Exists(tempVisPath)) File.Delete(tempVisPath); } catch { }
                            }
                        }

                        if (parsed == null || !parsed.Success)
                        {
                            parsed = new MrzExtractionResult
                            {
                                Success = true,
                                DocumentType = (string)jsonObj["docType"] ?? "Umuma Mahsus Pasaport",
                                IssuingCountry = "TÃ¼rkiye",
                                Summary = "Optik Okuyucudan GÃ¶rseller AlÄ±ndÄ±"
                            };
                        }

                        // Optik okuyucudan alÄ±nan yÃ¼ksek Ã§Ã¶zÃ¼nÃ¼rlÃ¼klÃ¼ taramadan Adli Filigran ve MikrobaskÄ± katmanlarÄ±nÄ± ayÄ±kla
                        string watermarkBase64 = null;
                        string microBase64 = null;
                        try
                        {
                            watermarkBase64 = ForensicFeatureExtractor.ExtractWatermarkBase64(visBase64, irBase64, coaxVisBase64);
                            microBase64 = ForensicFeatureExtractor.ExtractMicroprintBase64(visBase64);
                        }
                        catch { }

                        // e-Pasaport Ã§ip doÄŸrulamasÄ± (BAC & DG2 YÃ¼z KarÅŸÄ±laÅŸtÄ±rma)
                        var epassportResult = EPassportVerificationService.VerifyEPassport(
                            parsed.DocumentNumber ?? "", parsed.DocumentNumberCheckDigit,
                            parsed.RawBirthDate ?? parsed.BirthDate ?? "", parsed.BirthDateCheckDigit,
                            parsed.RawExpiryDate ?? parsed.ExpiryDate ?? "", parsed.ExpiryDateCheckDigit,
                            photoBase64,
                            parsed.IssuingCountry);

                        return new
                        {
                            success = true,
                            deviceName = "3M Cogent / Gemalto (AT9000/PV60)",
                            visBase64 = visBase64,
                            uvBase64 = uvBase64,
                            irBase64 = irBase64,
                            watermarkBase64 = watermarkBase64,
                            microBase64 = microBase64,
                            photoBase64 = photoBase64,
                            coaxVisBase64 = coaxVisBase64,
                            summary = parsed.Summary ?? "Optik okuyucudan VIS, UV ve IR gÃ¶rselleri baÅŸarÄ±yla aktarÄ±ldÄ±",
                            documentType = parsed.DocumentType,
                            country = parsed.IssuingCountry,
                            documentNumber = parsed.DocumentNumber,
                            fullName = parsed.FullName,
                            surname = parsed.Surname,
                            givenNames = parsed.GivenNames,
                            birthDate = parsed.BirthDate,
                            expiryDate = parsed.ExpiryDate,
                            personalNumber = parsed.PersonalNumber,
                            sex = parsed.Sex,
                            matchedRefId = parsed.MatchedReferenceDocumentId,
                            matchedRefName = parsed.MatchedReferenceDocumentName,
                            allChecksPassed = parsed.AllChecksPassed,
                            docNumberCheckValid = parsed.DocumentNumberCheckValid,
                            birthDateCheckValid = parsed.BirthDateCheckValid,
                            expiryDateCheckValid = parsed.ExpiryDateCheckValid,
                            compositeCheckValid = parsed.CompositeCheckValid,
                            findings = parsed.Findings,
                            rawText = parsed.RawMrzText,
                            epassport = new
                            {
                                verified = epassportResult.Success,
                                bacKey = epassportResult.BacDerivedKeyHex,
                                passiveAuth = epassportResult.PassiveAuthSuccess,
                                activeAuth = epassportResult.ActiveAuthSuccess,
                                biometricMatch = epassportResult.FacialMatchPassed,
                                biometricScore = epassportResult.FacialSimilarityScore,
                                summary = epassportResult.Summary
                            }
                        };
                    }
                }
                finally
                {
                    // Daha Ã¶nce OutputWedge Ã§alÄ±ÅŸÄ±yorduysa tekrar arka planda baÅŸlat
                    if (was3MRunning)
                    {
                        try
                        {
                            foreach (var p in GetMmmOutputWedgePaths())
                            {
                                if (File.Exists(p))
                                {
                                    Process.Start(new ProcessStartInfo
                                    {
                                        FileName = p,
                                        WorkingDirectory = Path.GetDirectoryName(p),
                                        UseShellExecute = true
                                    });
                                    break;
                                }
                            }
                        }
                        catch { }
                    }
                }
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Cihazdan gÃ¶rsel tarama hatasÄ±: " + ex.Message };
            }
            }
        }

        /// <summary>
        /// Regula Document Reader donanımından harici program (DocReader) açmaya GEREK KALMADAN,
        /// arka planda sessizce (headless COM otomasyonu) VIS, UV, IR ve MRZ verilerini çeker.
        /// </summary>
        private static object ScanRegulaDirectly(AppDbContext dbContext)
        {
            try
            {
                string baseDir = AppDomain.CurrentDomain.BaseDirectory;
                string scannerExe = Path.Combine(baseDir, "App_Data", "RegulaScanner.exe");
                if (!File.Exists(scannerExe))
                {
                    return null;
                }

                // COM sunucu kilitlenmesini önlemek için önceki oturumdan kalan zombie READERDEMO süreçlerini temizle
                try
                {
                    var zombies = Process.GetProcessesByName("READERDEMO");
                    foreach (var z in zombies) { try { z.Kill(); z.WaitForExit(600); } catch { } }
                }
                catch { }

                var psi = new ProcessStartInfo
                {
                    FileName = scannerExe,
                    Arguments = "--scan",
                    UseShellExecute = false,
                    RedirectStandardOutput = true,
                    RedirectStandardError = true,
                    CreateNoWindow = true,
                    StandardOutputEncoding = System.Text.Encoding.UTF8
                };

                using (var proc = Process.Start(psi))
                {
                    string output = proc.StandardOutput.ReadToEnd();
                    string errOutput = proc.StandardError.ReadToEnd();
                    proc.WaitForExit(18000);

                    if (string.IsNullOrWhiteSpace(output))
                    {
                        string detail = !string.IsNullOrWhiteSpace(errOutput) ? " (" + errOutput.Trim() + ")" : "";
                        return new { success = false, message = "Regula okuyucudan veri yanıtı alınamadı." + detail };
                    }

                    int jsonStart = output.IndexOf('{');
                    int jsonEnd = output.LastIndexOf('}');
                    if (jsonStart < 0 || jsonEnd <= jsonStart)
                    {
                        string detail = !string.IsNullOrWhiteSpace(errOutput) ? " [Hata: " + errOutput.Trim() + "]" : "";
                        return new { success = false, message = "Regula okuyucu çıktısı ayrıştırılamadı: " + output + detail };
                    }

                    string jsonStr = output.Substring(jsonStart, jsonEnd - jsonStart + 1);
                    var jsonObj = JObject.Parse(jsonStr);

                    bool success = (bool?)jsonObj["success"] ?? false;
                    if (!success)
                    {
                        string msg = (string)jsonObj["message"] ?? "Regula okuyucudan görüntü alınamadı.";
                        return new { success = false, message = msg };
                    }

                    string visBase64 = (string)jsonObj["visBase64"] ?? "";
                    string uvBase64 = (string)jsonObj["uvBase64"] ?? "";
                    string irBase64 = (string)jsonObj["irBase64"] ?? "";
                    string photoBase64 = (string)jsonObj["photoBase64"] ?? "";
                    string coaxVisBase64 = (string)jsonObj["coaxVisBase64"] ?? "";
                    string line1 = (string)jsonObj["line1"] ?? "";
                    string line2 = (string)jsonObj["line2"] ?? "";
                    string line3 = (string)jsonObj["line3"] ?? "";
                    int? regSecStatus = (int?)jsonObj["regulaSecurityStatus"];
                    int? regMrzStatus = (int?)jsonObj["regulaMrzStatus"];
                    int? regOptStatus = (int?)jsonObj["regulaOpticalStatus"];
                    int? regTxtStatus = (int?)jsonObj["regulaTextStatus"];
                    string regAuthRaw = (string)jsonObj["regulaAuthenticityRaw"];

                    string rawMrz = "";
                    if (!string.IsNullOrWhiteSpace(line1)) rawMrz += line1 + "\r\n";
                    if (!string.IsNullOrWhiteSpace(line2)) rawMrz += line2 + "\r\n";
                    if (!string.IsNullOrWhiteSpace(line3)) rawMrz += line3 + "\r\n";

                    MrzExtractionResult parsed = null;
                    if (!string.IsNullOrWhiteSpace(rawMrz))
                    {
                        parsed = DocumentMrzScannerService.ParseDirectMrz(rawMrz, dbContext);
                    }
                    else if (!string.IsNullOrWhiteSpace(visBase64))
                    {
                        string tempVisPath = Path.Combine(Path.GetTempPath(), $"scan_regula_vis_{Guid.NewGuid():N}.jpg");
                        try
                        {
                            File.WriteAllBytes(tempVisPath, Convert.FromBase64String(visBase64));
                            parsed = DocumentMrzScannerService.ScanAndMatch(tempVisPath, dbContext);
                        }
                        catch { }
                        finally
                        {
                            try { if (File.Exists(tempVisPath)) File.Delete(tempVisPath); } catch { }
                        }
                    }

                    if (parsed == null || !parsed.Success)
                    {
                        parsed = new MrzExtractionResult
                        {
                            Success = true,
                            DocumentType = (string)jsonObj["docType"] ?? "Umuma Mahsus Pasaport",
                            IssuingCountry = "Türkiye",
                            Summary = "Regula optik okuyucudan görseller alındı"
                        };
                    }

                    string watermarkBase64 = null;
                    string microBase64 = null;
                    try
                    {
                        watermarkBase64 = ForensicFeatureExtractor.ExtractWatermarkBase64(visBase64, irBase64, coaxVisBase64);
                        microBase64 = ForensicFeatureExtractor.ExtractMicroprintBase64(visBase64);
                    }
                    catch { }

                    var epassportResult = EPassportVerificationService.VerifyEPassport(
                        parsed.DocumentNumber ?? "", parsed.DocumentNumberCheckDigit,
                        parsed.RawBirthDate ?? parsed.BirthDate ?? "", parsed.BirthDateCheckDigit,
                        parsed.RawExpiryDate ?? parsed.ExpiryDate ?? "", parsed.ExpiryDateCheckDigit,
                        photoBase64,
                        parsed.IssuingCountry);

                    return new
                    {
                        success = true,
                        deviceName = "Regula Document Reader (7024M / 70X4)",
                        visBase64 = visBase64,
                        uvBase64 = uvBase64,
                        irBase64 = irBase64,
                        watermarkBase64 = watermarkBase64,
                        microBase64 = microBase64,
                        photoBase64 = photoBase64,
                        coaxVisBase64 = coaxVisBase64,
                        summary = parsed.Summary ?? "Regula okuyucudan VIS, UV ve IR görselleri başarıyla aktarıldı",
                        documentType = parsed.DocumentType,
                        country = parsed.IssuingCountry,
                        documentNumber = parsed.DocumentNumber,
                        fullName = parsed.FullName,
                        surname = parsed.Surname,
                        givenNames = parsed.GivenNames,
                        birthDate = parsed.BirthDate,
                        expiryDate = parsed.ExpiryDate,
                        personalNumber = parsed.PersonalNumber,
                        sex = parsed.Sex,
                        matchedRefId = parsed.MatchedReferenceDocumentId,
                        matchedRefName = parsed.MatchedReferenceDocumentName,
                        allChecksPassed = parsed.AllChecksPassed,
                        docNumberCheckValid = parsed.DocumentNumberCheckValid,
                        birthDateCheckValid = parsed.BirthDateCheckValid,
                        expiryDateCheckValid = parsed.ExpiryDateCheckValid,
                        compositeCheckValid = parsed.CompositeCheckValid,
                        findings = parsed.Findings,
                        rawText = parsed.RawMrzText,
                        epassport = new
                        {
                            verified = epassportResult.Success,
                            bacKey = epassportResult.BacDerivedKeyHex,
                            passiveAuth = epassportResult.PassiveAuthSuccess,
                            activeAuth = epassportResult.ActiveAuthSuccess,
                            biometricMatch = epassportResult.FacialMatchPassed,
                            biometricScore = epassportResult.FacialSimilarityScore,
                            summary = epassportResult.Summary
                        },
                        regulaAuthenticity = new
                        {
                            securityStatus = regSecStatus == 1 ? "Geçti" : regSecStatus == 0 ? "Başarısız" : regSecStatus == 3 ? "Şüpheli" : "Belirsiz",
                            mrzStatus = regMrzStatus == 1 ? "Geçti" : regMrzStatus == 0 ? "Başarısız" : regMrzStatus == 3 ? "Şüpheli" : "Belirsiz",
                            opticalStatus = regOptStatus == 1 ? "Geçti" : regOptStatus == 0 ? "Başarısız" : regOptStatus == 3 ? "Şüpheli" : "Belirsiz",
                            textStatus = regTxtStatus == 1 ? "Geçti" : regTxtStatus == 0 ? "Başarısız" : regTxtStatus == 3 ? "Şüpheli" : "Belirsiz",
                            isAuthentic = (regSecStatus == 1 || regSecStatus == -1) && (regMrzStatus == 1 || regMrzStatus == -1),
                            rawResult = regAuthRaw
                        }
                    };
                }
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Regula doğrudan tarama hatası: " + ex.Message };
            }
            finally
            {
                try
                {
                    var leftovers = Process.GetProcessesByName("READERDEMO");
                    foreach (var l in leftovers) { try { l.Kill(); } catch { } }
                }
                catch { }
            }
        }

        /// <summary>
        /// Regula Document Reader Web Service veya Aktif Ã‡Ä±ktÄ± KlasÃ¶rÃ¼nden (File Drop) gÃ¶rselleri ve MRZ'yi Ã§eker.
        /// </summary>
        private static object TryScanRegula(AppDbContext dbContext)
        {
            try
            {
                // A) Regula Web API kontrolÃ¼ (localhost:41101)
                try
                {
                    using (var client = new HttpClient())
                    {
                        client.Timeout = TimeSpan.FromMilliseconds(1800);
                        var response = client.GetAsync("http://127.0.0.1:41101/api/process").Result;
                        if (response.IsSuccessStatusCode)
                        {
                            string jsonContent = response.Content.ReadAsStringAsync().Result;
                            var json = JObject.Parse(jsonContent);

                            string visBase64 = "";
                            string uvBase64 = "";
                            string irBase64 = "";
                            string photoBase64 = "";
                            string rawMrz = "";

                            var containerList = json["ContainerList"]?["List"] as JArray;
                            if (containerList != null)
                            {
                                foreach (var item in containerList)
                                {
                                    int resultType = (int?)item["result_type"] ?? 0;
                                    if (resultType == 1 || resultType == 201)
                                        visBase64 = (string)item["image"] ?? visBase64;
                                    else if (resultType == 2 || resultType == 202)
                                        uvBase64 = (string)item["image"] ?? uvBase64;
                                    else if (resultType == 3 || resultType == 203)
                                        irBase64 = (string)item["image"] ?? irBase64;
                                    else if (resultType == 5)
                                        photoBase64 = (string)item["image"] ?? photoBase64;
                                    else if (resultType == 36 || resultType == 3)
                                    {
                                        string text = (string)item["raw_data"] ?? (string)item["mrz"] ?? "";
                                        if (!string.IsNullOrEmpty(text)) rawMrz = text;
                                    }
                                }
                            }

                            if (!string.IsNullOrEmpty(visBase64))
                            {
                                var parsed = !string.IsNullOrEmpty(rawMrz) 
                                    ? DocumentMrzScannerService.ParseDirectMrz(rawMrz, dbContext) 
                                    : new MrzExtractionResult { Success = true, DocumentType = "Pasaport", IssuingCountry = "TÃ¼rkiye" };

                                string watermarkBase64 = null;
                                string microBase64 = null;
                                try
                                {
                                    watermarkBase64 = ForensicFeatureExtractor.ExtractWatermarkBase64(visBase64, irBase64, null);
                                    microBase64 = ForensicFeatureExtractor.ExtractMicroprintBase64(visBase64);
                                }
                                catch { }

                                return new
                                {
                                    success = true,
                                    deviceName = "Regula Document Reader (Web API)",
                                    visBase64 = visBase64,
                                    uvBase64 = uvBase64,
                                    irBase64 = irBase64,
                                    watermarkBase64 = watermarkBase64,
                                    microBase64 = microBase64,
                                    photoBase64 = photoBase64,
                                    summary = parsed.Summary ?? "Regula Document Reader ile tarama tamamlandÄ±.",
                                    documentType = parsed.DocumentType,
                                    country = parsed.IssuingCountry,
                                    documentNumber = parsed.DocumentNumber,
                                    fullName = parsed.FullName,
                                    surname = parsed.Surname,
                                    givenNames = parsed.GivenNames,
                                    birthDate = parsed.BirthDate,
                                    expiryDate = parsed.ExpiryDate,
                                    personalNumber = parsed.PersonalNumber,
                                    sex = parsed.Sex,
                                    matchedRefId = parsed.MatchedReferenceDocumentId,
                                    matchedRefName = parsed.MatchedReferenceDocumentName,
                                    allChecksPassed = parsed.AllChecksPassed,
                                    docNumberCheckValid = parsed.DocumentNumberCheckValid,
                                    birthDateCheckValid = parsed.BirthDateCheckValid,
                                    expiryDateCheckValid = parsed.ExpiryDateCheckValid,
                                    compositeCheckValid = parsed.CompositeCheckValid,
                                    findings = parsed.Findings,
                                    rawText = parsed.RawMrzText
                                };
                            }
                        }
                    }
                }
                catch { }

                // B) Regula dosya aktarÄ±m (File Drop / Scans Folder) kontrolÃ¼
                foreach (var folder in RegulaScanFolders)
                {
                    if (Directory.Exists(folder))
                    {
                        var dir = new DirectoryInfo(folder);
                        var recentFiles = dir.GetFiles("*.*", SearchOption.TopDirectoryOnly)
                                             .Where(f => (DateTime.UtcNow - f.LastWriteTimeUtc).TotalMinutes < 3)
                                             .OrderByDescending(f => f.LastWriteTimeUtc)
                                             .ToList();

                        if (recentFiles.Any())
                        {
                            string visBase64 = "";
                            string uvBase64 = "";
                            string irBase64 = "";
                            string photoBase64 = "";

                            foreach (var f in recentFiles)
                            {
                                string name = f.Name.ToLowerInvariant();
                                if ((name.Contains("vis") || name.Contains("white") || name.Contains("color")) && string.IsNullOrEmpty(visBase64))
                                    visBase64 = Convert.ToBase64String(File.ReadAllBytes(f.FullName));
                                else if (name.Contains("uv") && string.IsNullOrEmpty(uvBase64))
                                    uvBase64 = Convert.ToBase64String(File.ReadAllBytes(f.FullName));
                                else if (name.Contains("ir") && string.IsNullOrEmpty(irBase64))
                                    irBase64 = Convert.ToBase64String(File.ReadAllBytes(f.FullName));
                                else if (name.Contains("photo") && string.IsNullOrEmpty(photoBase64))
                                    photoBase64 = Convert.ToBase64String(File.ReadAllBytes(f.FullName));
                            }

                            if (!string.IsNullOrEmpty(visBase64))
                            {
                                string watermarkBase64 = null;
                                string microBase64 = null;
                                try
                                {
                                    watermarkBase64 = ForensicFeatureExtractor.ExtractWatermarkBase64(visBase64, irBase64, null);
                                    microBase64 = ForensicFeatureExtractor.ExtractMicroprintBase64(visBase64);
                                }
                                catch { }

                                var parsed = new MrzExtractionResult { Success = true, DocumentType = "Pasaport", IssuingCountry = "TÃ¼rkiye" };

                                return new
                                {
                                    success = true,
                                    deviceName = "Regula Document Reader (Folder)",
                                    visBase64 = visBase64,
                                    uvBase64 = uvBase64,
                                    irBase64 = irBase64,
                                    watermarkBase64 = watermarkBase64,
                                    microBase64 = microBase64,
                                    photoBase64 = photoBase64,
                                    summary = "Regula Document Reader dosya klasÃ¶rÃ¼nden aktarÄ±ldÄ±.",
                                    documentType = parsed.DocumentType,
                                    country = parsed.IssuingCountry,
                                    documentNumber = parsed.DocumentNumber,
                                    fullName = parsed.FullName,
                                    surname = parsed.Surname,
                                    givenNames = parsed.GivenNames,
                                    birthDate = parsed.BirthDate,
                                    expiryDate = parsed.ExpiryDate,
                                    personalNumber = parsed.PersonalNumber,
                                    sex = parsed.Sex,
                                    matchedRefId = parsed.MatchedReferenceDocumentId,
                                    matchedRefName = parsed.MatchedReferenceDocumentName,
                                    allChecksPassed = parsed.AllChecksPassed,
                                    docNumberCheckValid = parsed.DocumentNumberCheckValid,
                                    birthDateCheckValid = parsed.BirthDateCheckValid,
                                    expiryDateCheckValid = parsed.ExpiryDateCheckValid,
                                    compositeCheckValid = parsed.CompositeCheckValid,
                                    findings = parsed.Findings,
                                    rawText = parsed.RawMrzText
                                };
                            }
                        }
                    }
                }
            }
            catch { }

            return null;
        }
    }
}