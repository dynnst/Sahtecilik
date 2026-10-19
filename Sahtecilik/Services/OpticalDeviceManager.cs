using System;
using System.Diagnostics;
using System.IO;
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
    }
}
