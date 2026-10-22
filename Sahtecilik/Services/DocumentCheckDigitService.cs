using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace Sahtecilik.Services
{
    public class DocumentTextValidationResult
    {
        public bool IsValid { get; set; }
        public bool IsIncomplete { get; set; }
        public double ScorePercent { get; set; }
        public string CheckType { get; set; }
        public string Title { get; set; }
        public string NormalizedInput { get; set; }
        public string StatusLabel { get; set; }
        public string BadgeClass { get; set; }
        public List<DocumentTextCheckItem> Checks { get; set; } = new List<DocumentTextCheckItem>();
        public List<string> Findings { get; set; } = new List<string>();
    }

    public class CheckDigitStepItem
    {
        public int Position { get; set; }
        public char Character { get; set; }
        public int Value { get; set; }
        public int Weight { get; set; }
        public int Product { get; set; }
    }

    public class CheckDigitCalculationDetail
    {
        public string RawValue { get; set; }
        public string NormalizedValue { get; set; }
        public List<CheckDigitStepItem> Steps { get; set; } = new List<CheckDigitStepItem>();
        public int TotalSum { get; set; }
        public int CheckDigit { get; set; }
        public string Formula { get; set; }
    }

    public class DocumentTextCheckItem
    {
        public string Name { get; set; }
        public string SourceValue { get; set; }
        public string Expected { get; set; }
        public string Actual { get; set; }
        public bool IsValid { get; set; }
        public bool IsSkipped { get; set; }
        public string Detail { get; set; }
        public int TotalSum { get; set; }
        public int Remainder { get; set; }
        public string FormulaText { get; set; }
        public List<CheckDigitStepItem> Steps { get; set; } = new List<CheckDigitStepItem>();
    }

    public class DocumentCheckDigitService
    {
        private static readonly int[] MrzWeights = { 7, 3, 1 };

        public DocumentTextValidationResult Validate(string checkType, string rawInput)
        {
            var input = rawInput ?? string.Empty;
            var type = ResolveType(checkType, input);

            if (string.IsNullOrWhiteSpace(input))
            {
                return Error(type, "Doğrulanacak metin girilmedi.");
            }

            if (type == "tckn")
                return ValidateTurkishIdentityNumber(input);

            if (type == "mrz")
                return ValidateMrz(input);

            if (IsMrzProfile(type))
                return ValidateMrzProfile(type, input);

            if (type == "date")
                return ValidateWeightedValue(type, "Tarih Kontrol Hanesi", input, 6);

            if (type == "visa")
                return ValidateWeightedValue(type, "Vize / Pul Seri No Kontrol Hanesi", input, null);

            if (type == "passport")
                return ValidateWeightedValue(type, "Pasaport No Kontrol Hanesi", input, null);

            if (type == "auto")
                return MissingSecurityCode("auto", "Belge formatı otomatik algılanamadı. Tek alan kontrolü için kontrol tipini seçip güvenlik/kontrol kodunu girin.");

            return ValidateWeightedValue("weighted", "Serbest 7-3-1 Kontrol Hanesi", input, null);
        }

        public DocumentTextValidationResult ValidateWithCheckDigit(string checkType, string rawInput, string checkDigit)
        {
            var type = NormalizeType(checkType);
            var input = rawInput ?? string.Empty;

            if (type == "auto" && !string.IsNullOrWhiteSpace(checkDigit))
            {
                var resolvedType = ResolveType(type, input);
                type = resolvedType == "auto" ? "weighted" : resolvedType;
            }

            if (!RequiresSeparateCheckDigit(type))
                return Validate(checkType, input);

            if (string.IsNullOrWhiteSpace(input))
                return MissingSecurityCode(type, "Değer girilmedi.");

            if (string.IsNullOrWhiteSpace(checkDigit))
            {
                var normalized = NormalizeMrzChars(input);
                if (normalized.Length >= 2 && char.IsDigit(normalized[normalized.Length - 1]))
                    return Validate(type, input);

                return MissingSecurityCode(type, "Güvenlik/kontrol kodu girilmedi.");
            }

            var digit = NormalizeMrzChars(checkDigit);
            if (digit.Length != 1 || !char.IsDigit(digit[0]))
                return MissingSecurityCode(type, "Güvenlik/kontrol kodu tek rakam olmalıdır.");

            return Validate(type, input + digit);
        }

        public int CalculateMrzCheckDigit(string value)
        {
            var normalized = NormalizeMrzChars(value);
            var sum = 0;

            for (var i = 0; i < normalized.Length; i++)
                sum += CharValue(normalized[i]) * MrzWeights[i % MrzWeights.Length];

            return sum % 10;
        }

        public CheckDigitCalculationDetail CalculateMrzCheckDigitDetailed(string value)
        {
            var normalized = NormalizeMrzChars(value);
            var detail = new CheckDigitCalculationDetail
            {
                RawValue = value,
                NormalizedValue = normalized
            };

            var sum = 0;
            var parts = new List<string>();

            for (var i = 0; i < normalized.Length; i++)
            {
                var ch = normalized[i];
                var val = CharValue(ch);
                var weight = MrzWeights[i % MrzWeights.Length];
                var product = val * weight;
                sum += product;

                detail.Steps.Add(new CheckDigitStepItem
                {
                    Position = i + 1,
                    Character = ch,
                    Value = val,
                    Weight = weight,
                    Product = product
                });

                if (char.IsLetter(ch))
                    parts.Add(string.Format("({0}[{1}]×{2}={3})", ch, val, weight, product));
                else if (ch == '<')
                    parts.Add(string.Format("('<'➔0×{0}=0)", weight));
                else
                    parts.Add(string.Format("({0}×{1}={2})", val, weight, product));
            }

            detail.TotalSum = sum;
            detail.CheckDigit = sum % 10;
            detail.Formula = parts.Count > 0
                ? string.Format("{0} = {1} ➔ {1} mod 10 = {2}", string.Join(" + ", parts), sum, detail.CheckDigit)
                : "Boş değer";

            return detail;
        }

        private DocumentTextValidationResult ValidateWeightedValue(string type, string title, string rawInput, int? expectedBodyLength)
        {
            var normalized = NormalizeMrzChars(rawInput);
            var result = NewResult(type, title, normalized);

            if (normalized.Length < 2)
            {
                MarkIncomplete(result, "Kontrol için değer ve sonda bir güvenlik/kontrol kodu gereklidir.");
                return FinalizeResult(result);
            }

            var body = normalized.Substring(0, normalized.Length - 1);
            var actual = normalized[normalized.Length - 1].ToString();

            if (expectedBodyLength.HasValue)
            {
                var lenOk = body.Length == expectedBodyLength.Value;
                AddCheck(result, "Uzunluk", body, expectedBodyLength.Value.ToString(), body.Length.ToString(), lenOk,
                    lenOk ? "Beklenen uzunlukta." : "Tarih alanı YYMMDD formatında 6 karakter olmalıdır.");

                if (body.Length == 6)
                {
                    var dateOk = IsBasicMrzDate(body);
                    AddCheck(result, "Tarih biçimi", body, "Geçerli YYMMDD", body, dateOk,
                        dateOk ? "Ay ve gün aralığı geçerli." : "Ay veya gün değeri geçerli aralıkta değil.");
                }
            }

            if (!char.IsDigit(actual[0]))
            {
                MarkIncomplete(result, "Güvenlik/kontrol kodu 0-9 arasında tek rakam olmalıdır.");
                AddSkipped(result, "Kontrol hanesi", body, "Kod eksik veya geçersiz olduğu için hesaplama yapılmadı.");
                return FinalizeResult(result);
            }

            AddMrzCheck(result, "7-3-1 kontrol", body, actual[0]);
            return FinalizeResult(result);
        }

        private DocumentTextValidationResult ValidateTurkishIdentityNumber(string rawInput)
        {
            var digits = new string((rawInput ?? string.Empty).Where(char.IsDigit).ToArray());
            var result = NewResult("tckn", "T.C. Kimlik No Doğrulama", digits);

            var lengthOk = digits.Length == 11;
            AddCheck(result, "Uzunluk", digits, "11", digits.Length.ToString(), lengthOk,
                lengthOk ? "T.C. kimlik numarası 11 haneli." : "T.C. kimlik numarası 11 haneli olmalıdır.");

            if (!lengthOk)
                return FinalizeResult(result);

            var nums = digits.Select(ch => ch - '0').ToArray();

            AddCheck(result, "İlk hane", digits.Substring(0, 1), "1-9", digits.Substring(0, 1), nums[0] != 0,
                nums[0] != 0 ? "İlk hane sıfır değil." : "T.C. kimlik numarası 0 ile başlayamaz.");

            var oddSum = nums[0] + nums[2] + nums[4] + nums[6] + nums[8];
            var evenSum = nums[1] + nums[3] + nums[5] + nums[7];
            var tenth = PositiveMod((oddSum * 7) - evenSum, 10);
            AddCheck(result, "10. hane", digits.Substring(0, 9), tenth.ToString(), nums[9].ToString(), nums[9] == tenth,
                "1,3,5,7,9. haneler ve 2,4,6,8. haneler üzerinden hesaplanır.");

            var eleventh = nums.Take(10).Sum() % 10;
            AddCheck(result, "11. hane", digits.Substring(0, 10), eleventh.ToString(), nums[10].ToString(), nums[10] == eleventh,
                "İlk 10 hanenin toplamının 10'a bölümünden kalan olmalıdır.");

            AddCheck(result, "Son hane çiftliği", digits.Substring(10, 1), "0,2,4,6,8", digits.Substring(10, 1), nums[10] % 2 == 0,
                nums[10] % 2 == 0 ? "Son hane çift." : "T.C. kimlik numarasının son hanesi çift olmalıdır.");

            return FinalizeResult(result);
        }

        private DocumentTextValidationResult ValidateMrz(string rawInput)
        {
            var lines = BuildMrzLines(rawInput);
            var result = NewResult("mrz", "MRZ Kontrol Hanesi Doğrulama", string.Join("\n", lines));

            if (!lines.Any())
            {
                result.Findings.Add("MRZ metni okunamadı.");
                return FinalizeResult(result);
            }

            lines = ExpandPackedMrzLines(lines);

            // TD1: 3 satır x 30 karakter (Kimlik Kartı)
            if (lines.Count >= 3 && (lines[0].Length >= 25 || lines[1].Length >= 25))
            {
                var l1 = lines[0].PadRight(30, '<').Substring(0, 30);
                var l2 = lines[1].PadRight(30, '<').Substring(0, 30);
                ValidateTd1(result, l1, l2);
                return FinalizeResult(result);
            }

            // TD3: 2 satır x 44 karakter (Pasaport) veya MRV-A (Vize)
            if (lines.Count >= 2 && (lines[0].StartsWith("P", StringComparison.OrdinalIgnoreCase) || lines[0].Length >= 35 || lines[1].Length >= 35))
            {
                var l1 = lines[0].PadRight(44, '<').Substring(0, 44);
                var l2 = lines[1].PadRight(44, '<').Substring(0, 44);
                if (l1.StartsWith("V", StringComparison.OrdinalIgnoreCase))
                    ValidateMrvA(result, l2);
                else
                    ValidateTd3(result, l2);
                return FinalizeResult(result);
            }

            // TD2: 2 satır x 36 karakter (Kimlik / Vize MRV-B)
            if (lines.Count >= 2 && (lines[0].Length >= 28 || lines[1].Length >= 28))
            {
                var l1 = lines[0].PadRight(36, '<').Substring(0, 36);
                var l2 = lines[1].PadRight(36, '<').Substring(0, 36);
                if (l1.StartsWith("V", StringComparison.OrdinalIgnoreCase))
                    ValidateMrvB(result, l2);
                else
                    ValidateTd2(result, l2);
                return FinalizeResult(result);
            }

            // Tek satır 44 karakter (Pasaport 2. satırı)
            if (lines.Count == 1 && lines[0].Length >= 35)
            {
                var l = lines[0].PadRight(44, '<').Substring(0, 44);
                ValidateCommonMrzLine2(result, l, "Tek satır MRZ");
                return FinalizeResult(result);
            }

            // Tek satır 36 karakter
            if (lines.Count == 1 && lines[0].Length >= 28)
            {
                var l = lines[0].PadRight(36, '<').Substring(0, 36);
                ValidateCommonMrzLine2(result, l, "Tek satır MRZ");
                return FinalizeResult(result);
            }

            if (lines[0].Length > 1 && char.IsDigit(lines[0][lines[0].Length - 1]))
            {
                var body = lines[0].Substring(0, lines[0].Length - 1);
                AddMrzCheck(result, "Tek satır 7-3-1 kontrol", body, lines[0][lines[0].Length - 1]);
            }
            else
            {
                MarkIncomplete(result, "MRZ biçimi TD3 (2x44), TD1 (3x30), TD2 (2x36) veya MRV vize olarak tanınamadı.");
            }

            return FinalizeResult(result);
        }

        private DocumentTextValidationResult ValidateMrzProfile(string profile, string rawInput)
        {
            var lines = ExpandPackedMrzLines(BuildMrzLines(rawInput));
            var result = NewResult(profile, ProfileTitle(profile), string.Join("\n", lines));

            if (!lines.Any())
            {
                result.Findings.Add("MRZ metni okunamadı.");
                return FinalizeResult(result);
            }

            if (IsTd1Profile(profile))
            {
                if (!EnsureMrzShape(result, lines, 3, 30, "TD1 kimlik kartı MRZ biçimi"))
                    return FinalizeResult(result);

                ValidateTd1(result, lines[0].Substring(0, 30), lines[1].Substring(0, 30));
                return FinalizeResult(result);
            }

            if (IsTd2Profile(profile))
            {
                if (!EnsureMrzShape(result, lines, 2, 36, "TD2 kimlik kartı MRZ biçimi"))
                    return FinalizeResult(result);

                ValidateTd2(result, lines[1].Substring(0, 36));
                return FinalizeResult(result);
            }

            if (IsGenericIdCardProfile(profile))
            {
                if (lines.Count >= 3 && lines[0].Length >= 30 && lines[1].Length >= 30)
                {
                    AddCheck(result, "Kimlik MRZ biçimi", "TD1", "TD1 veya TD2", "TD1", true,
                        "3 satır x 30 karakter TD1 kimlik kartı olarak algılandı.");
                    ValidateTd1(result, lines[0].Substring(0, 30), lines[1].Substring(0, 30));
                    return FinalizeResult(result);
                }

                if (lines.Count >= 2 && lines[0].Length >= 36 && lines[1].Length >= 36)
                {
                    AddCheck(result, "Kimlik MRZ biçimi", "TD2", "TD1 veya TD2", "TD2", true,
                        "2 satır x 36 karakter TD2 kimlik kartı olarak algılandı.");
                    ValidateTd2(result, lines[1].Substring(0, 36));
                    return FinalizeResult(result);
                }

                AddCheck(result, "Kimlik MRZ biçimi", string.Join(" + ", lines.Select(l => l.Length + " karakter")),
                    "TD1: 3x30 veya TD2: 2x36",
                    lines.Count + " satır",
                    false,
                    "Girilen MRZ kimlik kartı için beklenen TD1/TD2 biçimine uymuyor.");
                return FinalizeResult(result);
            }

            if (IsTd3Profile(profile))
            {
                if (!EnsureMrzShape(result, lines, 2, 44, "TD3 pasaport MRZ biçimi"))
                    return FinalizeResult(result);

                ValidateTd3(result, lines[1].Substring(0, 44));
                return FinalizeResult(result);
            }

            if (profile == "mrva")
            {
                if (!EnsureMrzShape(result, lines, 2, 44, "MRV-A vize MRZ biçimi"))
                    return FinalizeResult(result);

                ValidateMrvA(result, lines[1].Substring(0, 44));
                return FinalizeResult(result);
            }

            if (profile == "mrvb")
            {
                if (!EnsureMrzShape(result, lines, 2, 36, "MRV-B vize MRZ biçimi"))
                    return FinalizeResult(result);

                ValidateMrvB(result, lines[1].Substring(0, 36));
                return FinalizeResult(result);
            }

            return ValidateMrz(rawInput);
        }

        private void ValidateTd3(DocumentTextValidationResult result, string line2)
        {
            line2 = (line2 ?? string.Empty).PadRight(44, '<');
            AddMrzCheck(result, "Belge no", line2.Substring(0, 9), line2[9]);
            AddDateCheck(result, "Doğum tarihi", line2.Substring(13, 6), line2[19]);
            AddDateCheck(result, "Son kullanma tarihi", line2.Substring(21, 6), line2[27]);

            if (char.IsDigit(line2[42]))
                AddMrzCheck(result, "Kişisel no", line2.Substring(28, 14), line2[42]);
            else
                AddSkipped(result, "Kişisel no", line2.Substring(28, 14), "Kontrol hanesi boş/filler (<) olduğu için atlandı.");

            if (char.IsDigit(line2[43]))
            {
                var composite = line2.Substring(0, 10) + line2.Substring(13, 7) + line2.Substring(21, 22);
                AddMrzCheck(result, "Birleşik kontrol", composite, line2[43]);
            }
            else
            {
                AddSkipped(result, "Birleşik kontrol", line2, "Birleşik kontrol hanesi rakam değil.");
            }
        }

        private void ValidateMrvA(DocumentTextValidationResult result, string line2)
        {
            line2 = (line2 ?? string.Empty).PadRight(44, '<');
            AddMrzCheck(result, "Vize/belge no", line2.Substring(0, 9), line2[9]);
            AddDateCheck(result, "Doğum tarihi", line2.Substring(13, 6), line2[19]);
            AddDateCheck(result, "Son kullanma tarihi", line2.Substring(21, 6), line2[27]);
            AddSkipped(result, "Opsiyonel veri", line2.Substring(28, 16),
                "MRV-A vize MRZ alanında pasaporttaki birleşik kontrol hanesi bulunmaz.");
        }

        private void ValidateTd2(DocumentTextValidationResult result, string line2)
        {
            line2 = (line2 ?? string.Empty).PadRight(36, '<');
            AddMrzCheck(result, "Belge no", line2.Substring(0, 9), line2[9]);
            AddDateCheck(result, "Doğum tarihi", line2.Substring(13, 6), line2[19]);
            AddDateCheck(result, "Son kullanma tarihi", line2.Substring(21, 6), line2[27]);

            if (char.IsDigit(line2[35]))
            {
                var composite = line2.Substring(0, 10) + line2.Substring(13, 7) + line2.Substring(21, 14);
                AddMrzCheck(result, "Birleşik kontrol", composite, line2[35]);
            }
            else
            {
                AddSkipped(result, "Birleşik kontrol", line2, "Birleşik kontrol hanesi rakam değil.");
            }
        }

        private void ValidateMrvB(DocumentTextValidationResult result, string line2)
        {
            line2 = (line2 ?? string.Empty).PadRight(36, '<');
            AddMrzCheck(result, "Vize/belge no", line2.Substring(0, 9), line2[9]);
            AddDateCheck(result, "Doğum tarihi", line2.Substring(13, 6), line2[19]);
            AddDateCheck(result, "Son kullanma tarihi", line2.Substring(21, 6), line2[27]);
        }

        private void ValidateCommonMrzLine2(DocumentTextValidationResult result, string line2, string label)
        {
            if ((line2 ?? string.Empty).Length >= 40)
            {
                ValidateTd3(result, line2);
                return;
            }
            if ((line2 ?? string.Empty).Length >= 32)
            {
                ValidateTd2(result, line2);
                return;
            }

            line2 = (line2 ?? string.Empty).PadRight(44, '<');
            AddCheck(result, label, line2, "MRZ ikinci satır", line2.Length + " karakter", true,
                "Tek satır girildiği için ortak MRZ kontrol alanları doğrulanır.");
            AddMrzCheck(result, "Belge no", line2.Substring(0, 9), line2[9]);
            AddDateCheck(result, "Doğum tarihi", line2.Substring(13, 6), line2[19]);
            AddDateCheck(result, "Son kullanma tarihi", line2.Substring(21, 6), line2[27]);
        }

        private void ValidateTd1(DocumentTextValidationResult result, string line1, string line2)
        {
            line1 = (line1 ?? string.Empty).PadRight(30, '<');
            line2 = (line2 ?? string.Empty).PadRight(30, '<');
            AddMrzCheck(result, "Belge no", line1.Substring(5, 9), line1[14]);
            AddDateCheck(result, "Doğum tarihi", line2.Substring(0, 6), line2[6]);
            AddDateCheck(result, "Son kullanma tarihi", line2.Substring(8, 6), line2[14]);

            // Türk Kimlik Kartı ise Line 1 opsiyonel alanındaki (pos 15-25) TCKN'yi otomatik doğrula
            if (line1.StartsWith("I<TUR", StringComparison.OrdinalIgnoreCase) && line1.Length >= 26)
            {
                var optTckn = line1.Substring(15, 11);
                if (optTckn.Length == 11 && optTckn.All(char.IsDigit))
                {
                    var tcknRes = ValidateTurkishIdentityNumber(optTckn);
                    foreach (var tcCheck in tcknRes.Checks)
                    {
                        tcCheck.Name = "TCKN (" + tcCheck.Name + ")";
                        result.Checks.Add(tcCheck);
                    }
                }
            }

            if (char.IsDigit(line2[29]))
            {
                var composite = line1.Substring(5, 25) + line2.Substring(0, 7) + line2.Substring(8, 7) + line2.Substring(18, 11);
                AddMrzCheck(result, "Birleşik kontrol", composite, line2[29]);
            }
            else
            {
                AddSkipped(result, "Birleşik kontrol", line1 + line2, "Birleşik kontrol hanesi rakam değil.");
            }
        }

        private void AddDateCheck(DocumentTextValidationResult result, string name, string value, char actual)
        {
            AddCheck(result, name + " biçimi", value, "Geçerli YYMMDD", value, IsBasicMrzDate(value),
                "Ay ve gün aralığı kontrol edilir; yıl iki haneli olduğu için yüzyıl yorumu yapılmaz.");
            AddMrzCheck(result, name + " kontrol", value, actual);
        }

        private void AddMrzCheck(DocumentTextValidationResult result, string name, string value, char actualChar)
        {
            var detail = CalculateMrzCheckDigitDetailed(value);
            var expected = detail.CheckDigit.ToString();
            var actual = actualChar.ToString();
            var ok = char.IsDigit(actualChar) && expected == actual;
            result.Checks.Add(new DocumentTextCheckItem
            {
                Name = name,
                SourceValue = value,
                Expected = expected,
                Actual = actual,
                IsValid = ok,
                Detail = ok ? "7-3-1 ağırlıklı kontrol hanesi uyumlu." : string.Format("Hesaplanan: {0}, Belgedeki: {1} (Uyuşmazlık)", expected, actual),
                TotalSum = detail.TotalSum,
                Remainder = detail.CheckDigit,
                FormulaText = detail.Formula,
                Steps = detail.Steps
            });
        }

        private static void AddCheck(DocumentTextValidationResult result, string name, string sourceValue,
            string expected, string actual, bool isValid, string detail)
        {
            result.Checks.Add(new DocumentTextCheckItem
            {
                Name = name,
                SourceValue = sourceValue,
                Expected = expected,
                Actual = actual,
                IsValid = isValid,
                Detail = detail
            });
        }

        private static void AddSkipped(DocumentTextValidationResult result, string name, string sourceValue, string detail)
        {
            result.Checks.Add(new DocumentTextCheckItem
            {
                Name = name,
                SourceValue = sourceValue,
                Expected = "-",
                Actual = "-",
                IsValid = true,
                IsSkipped = true,
                Detail = detail
            });
        }

        private static void MarkIncomplete(DocumentTextValidationResult result, string message)
        {
            result.IsIncomplete = true;
            result.Findings.Add(message);
        }

        private static DocumentTextValidationResult FinalizeResult(DocumentTextValidationResult result)
        {
            var scored = result.Checks.Where(c => !c.IsSkipped).ToList();
            var passed = scored.Count(c => c.IsValid);
            result.ScorePercent = scored.Count == 0 ? 0 : Math.Round((passed * 100.0) / scored.Count, 1);
            result.IsValid = scored.Count > 0 && passed == scored.Count;

            if (result.IsIncomplete)
            {
                result.IsValid = false;
                result.ScorePercent = 0;
                result.StatusLabel = "Eksik bilgi / güvenlik kodu gerekli";
                result.BadgeClass = "secondary";
            }
            else if (result.IsValid)
            {
                result.StatusLabel = "Kontrol haneleri uyumlu";
                result.BadgeClass = "success";
            }
            else if (result.ScorePercent >= 60)
            {
                result.StatusLabel = "Kısmi uyum / manuel inceleme";
                result.BadgeClass = "warning";
            }
            else
            {
                result.StatusLabel = "Uyumsuz / şüpheli";
                result.BadgeClass = "danger";
            }

            foreach (var check in result.Checks.Where(c => !c.IsSkipped))
            {
                result.Findings.Add(check.IsValid
                    ? check.Name + ": uyumlu."
                    : check.Name + ": beklenen " + check.Expected + ", okunan " + check.Actual + ".");
            }

            foreach (var check in result.Checks.Where(c => c.IsSkipped))
                result.Findings.Add(check.Name + ": " + check.Detail);

            return result;
        }

        private static DocumentTextValidationResult Error(string type, string message)
        {
            var result = NewResult(type, "Belge Metni Doğrulama", string.Empty);
            result.Findings.Add(message);
            result.StatusLabel = "Doğrulama yapılamadı";
            result.BadgeClass = "secondary";
            return result;
        }

        private static DocumentTextValidationResult MissingSecurityCode(string type, string message)
        {
            var result = NewResult(type, "Güvenlik Kodu Gerekli", string.Empty);
            MarkIncomplete(result, message);
            AddSkipped(result, "Güvenlik/kontrol kodu", string.Empty,
                "Analiz için belge üzerindeki kontrol hanesini ayrı alana girin.");
            return FinalizeResult(result);
        }

        private static DocumentTextValidationResult NewResult(string type, string title, string normalizedInput)
        {
            return new DocumentTextValidationResult
            {
                CheckType = type,
                Title = title,
                NormalizedInput = normalizedInput
            };
        }

        private static bool IsMrzProfile(string type)
        {
            return IsTd3Profile(type)
                || IsTd1Profile(type)
                || IsTd2Profile(type)
                || IsGenericIdCardProfile(type)
                || type == "mrva"
                || type == "mrvb";
        }

        private static bool RequiresSeparateCheckDigit(string type)
        {
            return type == "passport"
                || type == "visa"
                || type == "date"
                || type == "weighted";
        }

        private static bool IsTd3Profile(string type)
        {
            return type == "td3"
                || type == "passport-mrz"
                || type == "de-passport";
        }

        private static bool IsTd1Profile(string type)
        {
            return type == "td1"
                || type == "nl-id"
                || type == "de-id";
        }

        private static bool IsTd2Profile(string type)
        {
            return type == "td2";
        }

        private static bool IsGenericIdCardProfile(string type)
        {
            return type == "idcard-mrz"
                || type == "identity-mrz"
                || type == "all-id";
        }

        private static string ProfileTitle(string profile)
        {
            switch (profile)
            {
                case "de-passport":
                    return "Almanya Pasaportu MRZ Doğrulama (TD3 - 2x44)";
                case "nl-id":
                    return "Hollanda Kimlik Kartı MRZ Doğrulama (TD1 - 3x30)";
                case "de-id":
                    return "Almanya Kimlik Kartı MRZ Doğrulama (TD1 - 3x30)";
                case "td3":
                case "passport-mrz":
                    return "Pasaport MRZ Doğrulama (TD3 - 2x44)";
                case "td1":
                    return "Kimlik Kartı MRZ Doğrulama (TD1 - 3x30)";
                case "td2":
                    return "Kimlik Kartı MRZ Doğrulama (TD2 - 2x36)";
                case "idcard-mrz":
                case "identity-mrz":
                case "all-id":
                    return "Tüm Ülkeler Kimlik Kartı MRZ Doğrulama (TD1/TD2)";
                case "mrva":
                    return "Vize MRZ Doğrulama (MRV-A - 2x44)";
                case "mrvb":
                    return "Vize MRZ Doğrulama (MRV-B - 2x36)";
                default:
                    return "MRZ Kontrol Hanesi Doğrulama";
            }
        }

        private static List<string> ExpandPackedMrzLines(List<string> lines)
        {
            if (lines == null || lines.Count != 1)
                return lines ?? new List<string>();

            var single = lines[0];
            if (single.Length >= 80 && single.Length <= 89)
            {
                var l1 = single.Substring(0, 44);
                var l2 = single.Substring(44).PadRight(44, '<');
                return new List<string> { l1, l2 };
            }
            if (single.Length == 88)
                return new List<string> { single.Substring(0, 44), single.Substring(44, 44) };
            if (single.Length >= 88 && single.Length <= 92)
            {
                var l1 = single.Substring(0, 30);
                var l2 = single.Substring(30, 30);
                var l3 = single.Substring(60).PadRight(30, '<');
                return new List<string> { l1, l2, l3 };
            }
            if (single.Length == 90)
                return new List<string> { single.Substring(0, 30), single.Substring(30, 30), single.Substring(60, 30) };
            if (single.Length >= 70 && single.Length <= 74)
            {
                var l1 = single.Substring(0, 36);
                var l2 = single.Substring(36).PadRight(36, '<');
                return new List<string> { l1, l2 };
            }
            if (single.Length == 72)
                return new List<string> { single.Substring(0, 36), single.Substring(36, 36) };

            return lines;
        }

        private static bool EnsureMrzShape(DocumentTextValidationResult result, List<string> lines,
            int expectedLineCount, int expectedLineLength, string label)
        {
            if (lines == null || lines.Count < expectedLineCount)
            {
                var act = (lines == null || lines.Count == 0)
                    ? "0 satır"
                    : string.Join(" + ", lines.Select(l => (l ?? string.Empty).Length + " karakter"));
                MarkIncomplete(result, $"Girilen MRZ satırları eksik ({lines?.Count ?? 0}/{expectedLineCount} satır).");
                AddCheck(result, label, act,
                    expectedLineCount + " satır x " + expectedLineLength + " karakter",
                    act, false, "Yetersiz MRZ satırı girildi.");
                return false;
            }

            // Satır sonlarındaki eksik dolgu (<) karakterlerini otomatik tamamla
            for (int i = 0; i < expectedLineCount; i++)
            {
                var cur = lines[i] ?? string.Empty;
                if (cur.Length < expectedLineLength)
                {
                    lines[i] = cur.PadRight(expectedLineLength, '<');
                }
                else if (cur.Length > expectedLineLength)
                {
                    lines[i] = cur.Substring(0, expectedLineLength);
                }
            }

            var actual = string.Join(" + ", lines.Take(expectedLineCount).Select(l => l.Length + " karakter"));
            AddCheck(result, label, actual,
                expectedLineCount + " satır x " + expectedLineLength + " karakter",
                actual,
                true,
                "MRZ satır biçimi doğrulandı.");

            return true;
        }

        private static string NormalizeType(string checkType)
        {
            var type = (checkType ?? string.Empty).Trim().ToLowerInvariant();
            if (type == "otomatik" || type == "auto-detect")
                return "auto";
            if (type == "tc" || type == "tckimlik" || type == "tcno")
                return "tckn";
            if (type == "almanya-pasaport" || type == "germany-passport" || type == "deu-passport")
                return "de-passport";
            if (type == "hollanda-kimlik" || type == "netherlands-id" || type == "nld-id")
                return "nl-id";
            if (type == "almanya-kimlik" || type == "germany-id" || type == "deu-id")
                return "de-id";
            if (type == "tum-pasaport" || type == "tüm-pasaport" || type == "all-passport" || type == "passport-all")
                return "passport-mrz";
            if (type == "tum-kimlik" || type == "tüm-kimlik" || type == "all-id" || type == "identity-all")
                return "idcard-mrz";
            if (type == "pasaport-mrz" || type == "passport-td3")
                return "passport-mrz";
            if (type == "kimlik-mrz" || type == "idcard-td1")
                return "idcard-mrz";
            if (type == "kimlik-td2" || type == "idcard-td2")
                return "td2";
            if (type == "visa-mrva" || type == "vize-mrva")
                return "mrva";
            if (type == "visa-mrvb" || type == "vize-mrvb")
                return "mrvb";
            if (type == "pasaport")
                return "passport";
            if (type == "vize")
                return "visa";
            if (type == "mrzline")
                return "mrz";
            return string.IsNullOrEmpty(type) ? "auto" : type;
        }

        private static string ResolveType(string checkType, string input)
        {
            var type = NormalizeType(checkType);
            if (type != "auto")
                return type;

            var compact = NormalizeMrzChars(input);
            var digits = new string((input ?? string.Empty).Where(char.IsDigit).ToArray());

            if (compact.Length == 11 && digits.Length == 11)
                return "tckn";

            var lines = BuildMrzLines(input);
            if (lines.Count >= 2
                || compact.Length >= 70
                || (lines.Count == 1 && lines[0].Length >= 28))
                return "mrz";

            if (LooksLikeCompleteDateField(compact, digits))
                return "date";

            if (LooksLikeCompleteWeightedField(compact))
                return "weighted";

            return "auto";
        }

        private static bool LooksLikeCompleteDateField(string compact, string digits)
        {
            if (string.IsNullOrEmpty(compact) || compact.Length != 7 || digits.Length != 7)
                return false;

            return IsBasicMrzDate(compact.Substring(0, 6));
        }

        private static bool LooksLikeCompleteWeightedField(string compact)
        {
            if (string.IsNullOrEmpty(compact) || compact.Length < 2)
                return false;

            return char.IsDigit(compact[compact.Length - 1])
                && compact.Any(ch => (ch >= 'A' && ch <= 'Z') || ch == '<' || char.IsDigit(ch));
        }

        private static List<string> BuildMrzLines(string input)
        {
            var rawLines = (input ?? string.Empty)
                .Replace("\r", "\n")
                .Split(new[] { '\n' }, StringSplitOptions.RemoveEmptyEntries)
                .Select(NormalizeMrzChars)
                .Where(x => x.Length > 0)
                .ToList();

            if (rawLines.Count > 0)
                return rawLines;

            var single = NormalizeMrzChars(input);
            return single.Length > 0 ? new List<string> { single } : new List<string>();
        }

        private static string NormalizeMrzChars(string input)
        {
            var sb = new StringBuilder();
            foreach (var raw in (input ?? string.Empty).ToUpperInvariant())
            {
                if ((raw >= 'A' && raw <= 'Z') || (raw >= '0' && raw <= '9') || raw == '<')
                    sb.Append(raw);
            }
            return sb.ToString();
        }

        public static int CharValue(char ch)
        {
            if (ch >= '0' && ch <= '9') return ch - '0';
            if (ch >= 'A' && ch <= 'Z') return ch - 'A' + 10;
            if (ch == '<') return 0;
            return 0;
        }

        private static int PositiveMod(int value, int divisor)
        {
            var mod = value % divisor;
            return mod < 0 ? mod + divisor : mod;
        }

        private static bool IsBasicMrzDate(string yymmdd)
        {
            if (string.IsNullOrWhiteSpace(yymmdd) || yymmdd.Length != 6 || yymmdd.Any(ch => !char.IsDigit(ch)))
                return false;

            var month = int.Parse(yymmdd.Substring(2, 2));
            var day = int.Parse(yymmdd.Substring(4, 2));
            if (month < 1 || month > 12 || day < 1)
                return false;

            var maxDay = new[] { 31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 }[month - 1];
            return day <= maxDay;
        }
    }
}
