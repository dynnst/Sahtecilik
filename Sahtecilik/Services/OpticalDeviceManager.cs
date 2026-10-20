using System;
using System.Diagnostics;
using System.IO;
using Newtonsoft.Json.Linq;
using Sahtecilik.Data;

namespace Sahtecilik.Services
{
    /// <summary>
    /// 3M (Cogent/Gemalto PV40/PV60) ve Regula Document Reader donanımsal cihaz yönetim servisi.
    /// Kullanıcının harici script çalıştırmasına gerek kalmadan cihaz servislerini denetler ve başlatır.
    /// </summary>
    public static class OpticalDeviceManager
    {
        private static readonly string[] MmmPaths = new string[]
        {
            @"C:\Program Files (x86)\Thales\Gemalto Document Reader SDK\3.7.1.18\Bin\OutputWedgeSysTray.exe",
            @"C:\Program Files\Thales\Gemalto Document Reader SDK\3.7.1.18\Bin\OutputWedgeSysTray.exe",
            @"C:\Program Files (x86)\3M\3M Page Reader\OutputWedgeSysTray.exe"
        };

        private static readonly string[] RegulaPaths = new string[]
        {
            @"C:\Program Files\Regula\Document Reader SDK\Bin\DocReader.exe",
            @"C:\Program Files (x86)\Regula\Document Reader SDK\Bin\DocReader.exe",
            @"C:\Program Files\Regula\Reader\DocReader.exe",
            @"C:\Program Files (x86)\Regula\Reader\DocReader.exe",
            @"C:\Program Files\Regula\Document Reader SDK\Bin\Regula Reader.exe",
            @"C:\Program Files (x86)\Regula\Document Reader SDK\Bin\Regula Reader.exe"
        };

        public static object ConnectDevice(string deviceType = "auto")
        {
            try
            {
                bool is3MRunning = Process.GetProcessesByName("OutputWedgeSysTray").Length > 0;
                bool isRegulaRunning = Process.GetProcessesByName("DocReader").Length > 0
                                    || Process.GetProcessesByName("Regula Reader").Length > 0
                                    || Process.GetProcessesByName("RegulaReaderService").Length > 0;

                string requested = (deviceType ?? "auto").ToLowerInvariant();
                bool started = false;
                string deviceName = "";

                if (requested == "3m" || requested == "auto")
                {
                    if (is3MRunning)
                    {
                        deviceName = "3M Cogent / Gemalto (PV40/PV60)";
                    }
                    else
                    {
                        foreach (var p in MmmPaths)
                        {
                            if (File.Exists(p))
                            {
                                var psi = new ProcessStartInfo
                                {
                                    FileName = p,
                                    WorkingDirectory = Path.GetDirectoryName(p),
                                    UseShellExecute = true
                                };
                                Process.Start(psi);
                                deviceName = "3M Cogent / Gemalto (PV40/PV60)";
                                started = true;
                                break;
                            }
                        }
                    }
                }

                if ((requested == "regula" || (requested == "auto" && !started && !is3MRunning)) && !isRegulaRunning)
                {
                    foreach (var rp in RegulaPaths)
                    {
                        if (File.Exists(rp))
                        {
                            var psi = new ProcessStartInfo
                            {
                                FileName = rp,
                                WorkingDirectory = Path.GetDirectoryName(rp),
                                UseShellExecute = true
                            };
                            Process.Start(psi);
                            deviceName = "Regula Document Reader";
                            started = true;
                            break;
                        }
                    }
                }
                else if (isRegulaRunning && string.IsNullOrEmpty(deviceName))
                {
                    deviceName = "Regula Document Reader";
                }

                if (started)
                {
                    System.Threading.Thread.Sleep(800);
                }

                bool is3M = Process.GetProcessesByName("OutputWedgeSysTray").Length > 0;
                bool isRegula = Process.GetProcessesByName("DocReader").Length > 0
                             || Process.GetProcessesByName("Regula Reader").Length > 0
                             || Process.GetProcessesByName("RegulaReaderService").Length > 0;
                bool isAnyRunning = is3M || isRegula;

                string activeDevice = is3M && isRegula ? "3M & Regula" : (is3M ? "3M PV40/PV60" : (isRegula ? "Regula" : (deviceName != "" ? deviceName : "Optik Okuyucu")));

                return new
                {
                    success = true,
                    isRunning = isAnyRunning,
                    is3MRunning = is3M,
                    isRegulaRunning = isRegula,
                    deviceName = activeDevice,
                    message = isAnyRunning
                        ? $"{activeDevice} servisine başarıyla bağlanıldı ve dinleniyor. Pasaport veya kimliği okuyucuya koyabilirsiniz."
                        : "Okuyucu servisi başlatılamadı. Lütfen cihazın USB bağlantısını ve sürücüsünü kontrol ediniz."
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Cihaza bağlanırken hata: " + ex.Message };
            }
        }

        public static object GetStatus()
        {
            try
            {
                bool is3M = Process.GetProcessesByName("OutputWedgeSysTray").Length > 0;
                bool isRegula = Process.GetProcessesByName("DocReader").Length > 0
                             || Process.GetProcessesByName("Regula Reader").Length > 0
                             || Process.GetProcessesByName("RegulaReaderService").Length > 0;
                bool isRunning = is3M || isRegula;
                string deviceName = is3M && isRegula ? "3M & Regula" : (is3M ? "3M PV40/PV60" : (isRegula ? "Regula" : "Optik Okuyucu"));

                return new
                {
                    success = true,
                    isRunning = isRunning,
                    is3MRunning = is3M,
                    isRegulaRunning = isRegula,
                    deviceName = deviceName,
                    statusText = isRunning ? (deviceName + " Bağlı & Dinleniyor") : "Bağlantı Bekleniyor"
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

                return new
                {
                    success = parsed.Success,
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
                    rawText = parsed.RawMrzText
                };
            }
            catch (Exception ex)
            {
                return new { success = false, message = "Optik tarama işleme hatası: " + ex.Message };
            }
        }

        /// <summary>
        /// Doğrudan optik okuyucudan (3M AT9000/PV40/PV60 veya Regula) yüksek çözünürlüklü VIS, UV ve IR fotoğraflarını
        /// ve MRZ kod satırlarını donanım SDK'sı üzerinden doğrudan yakalar.
        /// </summary>
        public static object ScanWithImages(AppDbContext dbContext = null)
        {
            try
            {
                string baseDir = AppDomain.CurrentDomain.BaseDirectory;
                string scannerExe = Path.Combine(baseDir, "App_Data", "ReaderScanner.exe");
                if (!File.Exists(scannerExe))
                {
                    return new { success = false, message = "Optik tarayıcı yürütücüsü (ReaderScanner.exe) bulunamadı." };
                }

                // 3M OutputWedge donanım portunu meşgul ediyorsa geçici olarak durdur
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

                    // 3M SDK Bin klasörünü PATH'e ekle
                    foreach (var p in MmmPaths)
                    {
                        var dir = Path.GetDirectoryName(p);
                        if (Directory.Exists(dir))
                        {
                            psi.EnvironmentVariables["PATH"] = dir + ";" + Environment.GetEnvironmentVariable("PATH");
                            break;
                        }
                    }

                    using (var proc = Process.Start(psi))
                    {
                        string output = proc.StandardOutput.ReadToEnd();
                        proc.WaitForExit(14000);

                        if (string.IsNullOrWhiteSpace(output))
                        {
                            return new { success = false, message = "Optik okuyucudan veri yanıtı alınamadı." };
                        }

                        int jsonStart = output.IndexOf('{');
                        int jsonEnd = output.LastIndexOf('}');
                        if (jsonStart < 0 || jsonEnd <= jsonStart)
                        {
                            return new { success = false, message = "Okuyucu çıktısı ayrıştırılamadı: " + output };
                        }

                        string jsonStr = output.Substring(jsonStart, jsonEnd - jsonStart + 1);
                        var jsonObj = JObject.Parse(jsonStr);

                        bool success = (bool?)jsonObj["success"] ?? false;
                        if (!success)
                        {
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
                                IssuingCountry = "Türkiye",
                                Summary = "Optik Okuyucudan Görseller Alındı"
                            };
                        }

                        // Optik okuyucudan alınan yüksek çözünürlüklü taramadan Adli Filigran ve Mikrobaskı katmanlarını ayıkla
                        string watermarkBase64 = null;
                        string microBase64 = null;
                        try
                        {
                            watermarkBase64 = ForensicFeatureExtractor.ExtractWatermarkBase64(visBase64, irBase64, coaxVisBase64);
                            microBase64 = ForensicFeatureExtractor.ExtractMicroprintBase64(visBase64);
                        }
                        catch { }

                        return new
                        {
                            success = true,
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
                            rawText = parsed.RawMrzText
                        };
                    }
                }
                finally
                {
                    // Daha önce OutputWedge çalışıyorduysa tekrar arka planda başlat
                    if (was3MRunning)
                    {
                        try
                        {
                            foreach (var p in MmmPaths)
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
                return new { success = false, message = "Cihazdan görsel tarama hatası: " + ex.Message };
            }
        }
    }
}
