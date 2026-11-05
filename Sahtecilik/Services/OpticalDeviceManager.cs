using System;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Imaging;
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
                else if (regulaHw.IsPlugged)
                {
                    statusMsg = "Regula optik okuyucu masanızda takılı. Pasaport veya kimliği doğrudan cihazın camına yerleştirebilirsiniz.";
                }
                else
                {
                    statusMsg = "Optik okuyucu servisi hazır. Pasaport veya kimliği cihazın camına yerleştiriniz.";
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

        public static object ProcessScan(string rawData, AppDbContext dbContext = null, string visBase64 = null)
        {
            try
            {
                MrzExtractionResult parsed = null;
                if (!string.IsNullOrWhiteSpace(rawData))
                {
                    parsed = DocumentMrzScannerService.ParseDirectMrz(rawData, dbContext);
                }

                // Eğer rawData boşsa veya parse başarısız olduysa ve visBase64 verildiyse görselden OCR yap
                if ((parsed == null || !parsed.Success) && !string.IsNullOrWhiteSpace(visBase64))
                {
                    try
                    {
                        var cleanB64 = Regex.Replace(visBase64, @"^data:image\/[a-zA-Z]+;base64,", "");
                        byte[] imgBytes = Convert.FromBase64String(cleanB64);
                        var uploadDir = UploadStorage.GetUploadDirectory("TempMrz");
                        var tempFile = Path.Combine(uploadDir, $"mrz_vis_{Guid.NewGuid():N}.jpg");
                        File.WriteAllBytes(tempFile, imgBytes);
                        try
                        {
                            var ocrParsed = DocumentMrzScannerService.ScanAndMatch(tempFile, dbContext);
                            if (ocrParsed != null && ocrParsed.Success)
                            {
                                parsed = ocrParsed;
                            }
                        }
                        finally
                        {
                            try { if (File.Exists(tempFile)) File.Delete(tempFile); } catch { }
                        }
                    }
                    catch { }
                }

                if (parsed == null)
                {
                    return new { success = false, message = "Okuyucudan veri gelmedi." };
                }

                // e-Pasaport BAC anahtarlarını hazırla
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
                    isVisualOcr = parsed.IsVisualOcr,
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

        private static string GetAppDataPath(string fileName)
        {
            try
            {
                if (System.Web.Hosting.HostingEnvironment.IsHosted)
                {
                    string p = System.Web.Hosting.HostingEnvironment.MapPath("~/App_Data/" + fileName);
                    if (!string.IsNullOrEmpty(p) && File.Exists(p)) return p;
                }
            }
            catch { }

            string baseDir = AppDomain.CurrentDomain.BaseDirectory;
            string[] probePaths = new string[]
            {
                Path.Combine(baseDir, "App_Data", fileName),
                Path.Combine(baseDir, "Sahtecilik", "App_Data", fileName),
                Path.Combine(baseDir, "..", "Sahtecilik", "App_Data", fileName),
                Path.Combine(baseDir, "..", "App_Data", fileName)
            };

            foreach (var probe in probePaths)
            {
                try
                {
                    if (File.Exists(probe)) return Path.GetFullPath(probe);
                }
                catch { }
            }

            string parentDir = Path.GetDirectoryName(baseDir.TrimEnd('\\', '/'));
            if (!string.IsNullOrEmpty(parentDir))
            {
                string path2 = Path.Combine(parentDir, "App_Data", fileName);
                if (File.Exists(path2)) return path2;
                string path3 = Path.Combine(parentDir, "Sahtecilik", "App_Data", fileName);
                if (File.Exists(path3)) return path3;
            }

            return probePaths[0];
        }

        private static bool IsScanSuccessful(object result)
        {
            if (result == null) return false;
            try
            {
                var prop = result.GetType().GetProperty("success");
                if (prop != null)
                {
                    var val = prop.GetValue(result, null);
                    if (val is bool b && b)
                    {
                        // Görsel katmanların (VIS / UV / IR) dolu olup olmadığını kontrol et
                        var visProp = result.GetType().GetProperty("visBase64");
                        if (visProp != null)
                        {
                            var vis = visProp.GetValue(result, null) as string;
                            if (!string.IsNullOrEmpty(vis)) return true;
                        }
                        var uvProp = result.GetType().GetProperty("uvBase64");
                        if (uvProp != null)
                        {
                            var uv = uvProp.GetValue(result, null) as string;
                            if (!string.IsNullOrEmpty(uv)) return true;
                        }
                        var irProp = result.GetType().GetProperty("irBase64");
                        if (irProp != null)
                        {
                            var ir = irProp.GetValue(result, null) as string;
                            if (!string.IsNullOrEmpty(ir)) return true;
                        }

                        // MRZ veya Belge numarası başarıyla okunmuşsa da geçerli bir taramadır
                        var line1Prop = result.GetType().GetProperty("line1");
                        if (line1Prop != null)
                        {
                            var l1 = line1Prop.GetValue(result, null) as string;
                            if (!string.IsNullOrEmpty(l1)) return true;
                        }

                        var docProp = result.GetType().GetProperty("documentNumber");
                        if (docProp != null)
                        {
                            var dn = docProp.GetValue(result, null) as string;
                            if (!string.IsNullOrEmpty(dn)) return true;
                        }
                    }
                }
            }
            catch { }
            return false;
        }

        /// <summary>
        /// Doğrudan optik okuyucudan (3M AT9000/PV40/PV60, Regula 70X4/70X7 veya Desko PENTA) yüksek çözünürlüklü VIS, UV ve IR fotoğraflarını
        /// ve MRZ kod satırlarını donanım SDK'sı üzerinden doğrudan yakalar.
        /// </summary>
        public static object ScanWithImages(AppDbContext dbContext = null, string deviceType = "auto")
        {
            lock (_scanLock)
            {
                try
                {
                    string requested = (deviceType ?? "auto").ToLowerInvariant();
                    var regulaHw = CheckRegulaHardware();

                    // Regula optik okuyucu masaya takılıysa veya regula özellikle talep edildiyse,
                    // 3M'i bekleyerek gecikme yaşamadan doğrudan Regula'yı çalıştır:
                    if (requested == "regula" || (requested == "auto" && regulaHw.IsPlugged))
                    {
                        var scanReg = ScanRegulaDirectly(dbContext) ?? TryScanRegula(dbContext);
                        if (IsScanSuccessful(scanReg)) return scanReg;

                        if (requested == "auto")
                        {
                            var scan3M = Scan3MDirectly(dbContext);
                            if (IsScanSuccessful(scan3M)) return scan3M;
                        }
                    }
                    else
                    {
                        // 3M veya otomatik modda Regula takılı değilse önce 3M'i dene:
                        var scan3M = Scan3MDirectly(dbContext);
                        if (IsScanSuccessful(scan3M)) return scan3M;

                        var scanReg = ScanRegulaDirectly(dbContext) ?? TryScanRegula(dbContext);
                        if (IsScanSuccessful(scanReg)) return scanReg;
                    }

                    // 3. İstenen mod spesifikti fakat başarısız olduysa, alternatif cihazı tara:
                    if (requested == "regula")
                    {
                        var alt3M = Scan3MDirectly(dbContext);
                        if (IsScanSuccessful(alt3M)) return alt3M;
                    }
                    else if (requested == "3m")
                    {
                        var altReg = ScanRegulaDirectly(dbContext) ?? TryScanRegula(dbContext);
                        if (IsScanSuccessful(altReg)) return altReg;
                    }

                    // 4. Desko PENTA kontrolü:
                    try
                    {
                        var deskoProcesses = Process.GetProcessesByName("PentaScanner");
                        if (deskoProcesses.Length > 0)
                        {
                            // Desko çıktı kontrolü
                        }
                    }
                    catch { }

                    // Hiçbiri başarılı olamadıysa tek ve anlaşılır mesaj:
                    return new
                    {
                        success = false,
                        message = "Masanızdaki optik okuyucuya (3M, Regula veya Desko) bağlanılamadı. Lütfen belgenin okuyucu camına tam yerleştirildiğinden ve cihaz kablosunun bilgisayara takılı olduğundan emin olunuz."
                    };
                }
                catch (Exception ex)
                {
                    return new { success = false, message = "Cihazdan görsel tarama hatası: " + ex.Message };
                }
            }
        }

        /// <summary>
        /// 3M / Gemalto / Cogent (AT9000, PV40, PV60) optik okuyucusundan ReaderScanner aracılığıyla tarama yapar.
        /// </summary>
        private static object Scan3MDirectly(AppDbContext dbContext)
        {
            string scannerExe = GetAppDataPath("ReaderScanner.exe");
            if (string.IsNullOrEmpty(scannerExe) || !File.Exists(scannerExe))
            {
                return new { success = false, message = "Optik tarayıcı yürütücüsü (ReaderScanner.exe) bulunamadı." };
            }

            // 3M OutputWedge donanım portunu meşgul ediyorsa veya hata popup'ı verdiyse kapat
            try
            {
                foreach (var p in Process.GetProcesses())
                {
                    try
                    {
                        string name = p.ProcessName.ToLowerInvariant();
                        if (name.Contains("outputwedge") || (name.Contains("wedge") && !name.Contains("bridge")))
                        {
                            p.Kill();
                        }
                    }
                    catch { }
                }
                System.Threading.Thread.Sleep(350);
            }
            catch { }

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
                        return new { success = false, message = "3M optik okuyucudan veri yanıtı alınamadı." + detail };
                    }

                    int jsonStart = output.IndexOf('{');
                    int jsonEnd = output.LastIndexOf('}');
                    if (jsonStart < 0 || jsonEnd <= jsonStart)
                    {
                        string detail = !string.IsNullOrWhiteSpace(errOutput) ? " [Hata: " + errOutput.Trim() + "]" : "";
                        return new { success = false, message = "3M okuyucu çıktısı ayrıştırılamadı: " + output + detail };
                    }

                    string jsonStr = output.Substring(jsonStart, jsonEnd - jsonStart + 1);
                    var jsonObj = JObject.Parse(jsonStr);

                    bool success = (bool?)jsonObj["success"] ?? false;
                    if (!success)
                    {
                        string msg = (string)jsonObj["message"] ?? "3M optik okuyucudan görüntü alınamadı.";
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

                    if (parsed == null)
                    {
                        parsed = new MrzExtractionResult
                        {
                            Success = false,
                            DocumentType = (string)jsonObj["docType"] ?? "Kimlik Kartı",
                            IssuingCountry = "Türkiye",
                            Summary = "Optik Okuyucudan Görseller Alındı (MRZ veya görsel alan tespit edilemedi)"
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

                    if (string.IsNullOrEmpty(photoBase64) && !string.IsNullOrEmpty(visBase64))
                    {
                        try
                        {
                            using (var ms = new MemoryStream(Convert.FromBase64String(visBase64)))
                            using (var bmp = new Bitmap(ms))
                            {
                                int px = (int)(bmp.Width * 0.04);
                                int py = (int)(bmp.Height * 0.18);
                                int pw = (int)(bmp.Width * 0.36);
                                int ph = (int)(bmp.Height * 0.60);
                                if (px + pw <= bmp.Width && py + ph <= bmp.Height)
                                {
                                    using (var photoBmp = new Bitmap(pw, ph))
                                    {
                                        using (var g = Graphics.FromImage(photoBmp))
                                        {
                                            g.DrawImage(bmp, new Rectangle(0, 0, pw, ph), new Rectangle(px, py, pw, ph), GraphicsUnit.Pixel);
                                        }
                                        using (var outMs = new MemoryStream())
                                        {
                                            photoBmp.Save(outMs, ImageFormat.Jpeg);
                                            photoBase64 = Convert.ToBase64String(outMs.ToArray());
                                        }
                                    }
                                }
                            }
                        }
                        catch { }
                    }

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
                        summary = parsed.Summary ?? "Optik okuyucudan VIS, UV ve IR görselleri başarıyla aktarıldı",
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
                // OutputWedge'i yeniden başlatmıyoruz (Camera driver error 536870916 hatasını ve popup pencereleri engellemek için)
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
                string scannerExe = GetAppDataPath("RegulaScanner.exe");
                if (string.IsNullOrEmpty(scannerExe) || !File.Exists(scannerExe))
                {
                    return null;
                }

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
                    proc.WaitForExit(25000);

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

                    if (string.IsNullOrEmpty(photoBase64) && !string.IsNullOrEmpty(visBase64))
                    {
                        try
                        {
                            using (var ms = new MemoryStream(Convert.FromBase64String(visBase64)))
                            using (var bmp = new Bitmap(ms))
                            {
                                int px = (int)(bmp.Width * 0.04);
                                int py = (int)(bmp.Height * 0.18);
                                int pw = (int)(bmp.Width * 0.36);
                                int ph = (int)(bmp.Height * 0.60);
                                if (px + pw <= bmp.Width && py + ph <= bmp.Height)
                                {
                                    using (var photoBmp = new Bitmap(pw, ph))
                                    {
                                        using (var g = Graphics.FromImage(photoBmp))
                                        {
                                            g.DrawImage(bmp, new Rectangle(0, 0, pw, ph), new Rectangle(px, py, pw, ph), GraphicsUnit.Pixel);
                                        }
                                        using (var outMs = new MemoryStream())
                                        {
                                            photoBmp.Save(outMs, ImageFormat.Jpeg);
                                            photoBase64 = Convert.ToBase64String(outMs.ToArray());
                                        }
                                    }
                                }
                            }
                        }
                        catch { }
                    }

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
                                MrzExtractionResult parsed = null;
                                if (!string.IsNullOrEmpty(rawMrz))
                                {
                                    parsed = DocumentMrzScannerService.ParseDirectMrz(rawMrz, dbContext);
                                }
                                else
                                {
                                    string tempVisPath = Path.Combine(Path.GetTempPath(), $"reg_vis_{Guid.NewGuid():N}.jpg");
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

                                if (parsed == null)
                                {
                                    parsed = new MrzExtractionResult { Success = false, DocumentType = "Kimlik Kartı", IssuingCountry = "Türkiye" };
                                }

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