using System;
using Sahtecilik.Services;

class Program
{
    static void Main()
    {
        var svc = new DocumentCheckDigitService();
        foreach (var type in new[] { "auto", "tckn", "mrz" })
        {
            var r = svc.Validate(type, "28123829162");
            Console.WriteLine(type + ": " + r.CheckType + " " + r.ScorePercent.ToString("0.0") + " " + r.StatusLabel + " valid=" + r.IsValid);
            foreach (var c in r.Checks)
                Console.WriteLine("  " + c.Name + " expected=" + c.Expected + " actual=" + c.Actual + " ok=" + c.IsValid + " skipped=" + c.IsSkipped);
        }
    }
}
