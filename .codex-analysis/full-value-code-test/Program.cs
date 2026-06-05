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
        Print("passport-full-in-input", svc.ValidateWithCheckDigit("passport", "FA19548185", ""));
        Print("date-full-in-input", svc.ValidateWithCheckDigit("date", "9505210", ""));
        Print("date-split", svc.ValidateWithCheckDigit("date", "950521", "0"));
        Print("missing-code", svc.ValidateWithCheckDigit("passport", "FA1954818A", ""));
    }
}
