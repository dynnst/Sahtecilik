using System;
using Sahtecilik.Services;

class Program
{
    static void Print(string label, DocumentTextValidationResult r)
    {
        Console.WriteLine(label + ": " + r.BadgeClass + " | " + r.StatusLabel + " | incomplete=" + r.IsIncomplete + " | valid=" + r.IsValid + " | score=" + r.ScorePercent.ToString("0.0"));
    }

    static void Main()
    {
        var svc = new DocumentCheckDigitService();
        var code = svc.CalculateMrzCheckDigit("U12345678").ToString();
        Print("passport-missing-code", svc.ValidateWithCheckDigit("passport", "U12345678", ""));
        Print("passport-valid-code", svc.ValidateWithCheckDigit("passport", "U12345678", code));
        Print("auto-unknown", svc.ValidateWithCheckDigit("auto", "U12345678", ""));
        Console.WriteLine("expected-code=" + code);
    }
}
