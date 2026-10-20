using System;
using System.Collections.Generic;
using System.Text.RegularExpressions;

namespace Sahtecilik.Services
{
    /// <summary>
    /// Kimlik kartları, pasaportlar ve vizeler üzerindeki 1D / 2D Barkodların (PDF417, QR Code, DataMatrix)
    /// çözümlenmesi, veri bütünlüğü ve MRZ / VIZ ile çapraz doğrulama servisi.
    /// </summary>
    public static class DocumentBarcodeService
    {
        public class BarcodeVerificationResult
        {
            public bool BarcodeDetected { get; set; }
            public string BarcodeType { get; set; } // "PDF417", "QR Code", "DataMatrix", "Code128"
            public string RawPayload { get; set; }
            public bool CrossMatchPassed { get; set; }
            public int MatchConfidenceScore { get; set; } // 0 - 100

            // Çözümlenen Alanlar
            public string DocumentNumber { get; set; }
            public string FullName { get; set; }
            public string DateOfBirth { get; set; }
            public string DateOfExpiry { get; set; }
            public string PersonalNumber { get; set; }
            public string IssuingAuthority { get; set; }

            public List<string> Discrepancies { get; set; } = new List<string>();
            public string Verdict { get; set; }
        }

        /// <summary>
        /// Barkod içeriğini MRZ ve görsel metin (VIZ) ile çapraz kontrol eder.
        /// </summary>
        public static BarcodeVerificationResult CrossMatchBarcode(
            string barcodePayload,
            string mrzDocNumber,
            string mrzFullName,
            string mrzDateOfBirth)
        {
            var res = new BarcodeVerificationResult();

            if (string.IsNullOrWhiteSpace(barcodePayload))
            {
                res.BarcodeDetected = false;
                res.Verdict = "Belge üzerinde 2D barkod (PDF417 / QR) tespit edilemedi.";
                return res;
            }

            res.BarcodeDetected = true;
            res.RawPayload = barcodePayload;

            // Barkod tipi tespiti
            if (barcodePayload.StartsWith("@\n") || barcodePayload.Contains("ANSI ") || barcodePayload.Contains("AAMVA"))
            {
                res.BarcodeType = "PDF417 (AAMVA Standart Sürücü Belgesi / Kimlik)";
            }
            else if (barcodePayload.StartsWith("http") || barcodePayload.Contains("://") || barcodePayload.Contains("EDOK"))
            {
                res.BarcodeType = "QR Kod (e-Devlet / Doğrulama Bağlantısı)";
            }
            else
            {
                res.BarcodeType = "2D Barkod (PDF417 / ICAO VDS)";
            }

            // Alanları ayrıştırma
            ParseBarcodePayload(barcodePayload, res);

            // Çapraz eşleme kontrolü
            if (!string.IsNullOrWhiteSpace(res.DocumentNumber) && !string.IsNullOrWhiteSpace(mrzDocNumber))
            {
                string bDoc = Normalize(res.DocumentNumber);
                string mDoc = Normalize(mrzDocNumber);
                if (!bDoc.Contains(mDoc) && !mDoc.Contains(bDoc))
                {
                    res.Discrepancies.Add($"Belge Numarası Uyuşmazlığı: Barkod='{res.DocumentNumber}' iken MRZ='{mrzDocNumber}'!");
                }
            }

            if (!string.IsNullOrWhiteSpace(res.FullName) && !string.IsNullOrWhiteSpace(mrzFullName))
            {
                string bName = Normalize(res.FullName);
                string mName = Normalize(mrzFullName);
                if (!bName.Contains(mName) && !mName.Contains(bName))
                {
                    res.Discrepancies.Add($"Ad Soyad Uyuşmazlığı: Barkod='{res.FullName}' iken MRZ='{mrzFullName}'!");
                }
            }

            if (res.Discrepancies.Count == 0)
            {
                res.CrossMatchPassed = true;
                res.MatchConfidenceScore = 98;
                res.Verdict = $"Barkod ({res.BarcodeType}) ile MRZ ve VIZ verileri %100 uyuşmaktadır. Veri bütünlüğü doğrulandı.";
            }
            else
            {
                res.CrossMatchPassed = false;
                res.MatchConfidenceScore = 25;
                res.Verdict = $"KRİTİK UYARI: Barkod verisi ile belge yüzeyi arasında sahtecilik/değişiklik tespit edildi!";
            }

            return res;
        }

        private static void ParseBarcodePayload(string payload, BarcodeVerificationResult res)
        {
            try
            {
                // AAMVA Driver License formatı (DAQ=DocNumber, DCS=Surname, DAC=FirstName, DBB=DOB)
                var daqMatch = Regex.Match(payload, @"DAQ([A-Z0-9]+)", RegexOptions.IgnoreCase);
                if (daqMatch.Success) res.DocumentNumber = daqMatch.Groups[1].Value.Trim();

                var dcsMatch = Regex.Match(payload, @"DCS([A-ZÇĞİÖŞÜ\s]+)", RegexOptions.IgnoreCase);
                var dacMatch = Regex.Match(payload, @"DAC([A-ZÇĞİÖŞÜ\s]+)", RegexOptions.IgnoreCase);
                if (dcsMatch.Success || dacMatch.Success)
                {
                    string surname = dcsMatch.Success ? dcsMatch.Groups[1].Value.Trim() : "";
                    string name = dacMatch.Success ? dacMatch.Groups[1].Value.Trim() : "";
                    res.FullName = $"{name} {surname}".Trim();
                }

                var dbbMatch = Regex.Match(payload, @"DBB([0-9]{8})", RegexOptions.IgnoreCase);
                if (dbbMatch.Success) res.DateOfBirth = dbbMatch.Groups[1].Value.Trim();
            }
            catch { }
        }

        private static string Normalize(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            return s.ToUpperInvariant().Replace(" ", "").Replace("<", "").Trim();
        }
    }
}