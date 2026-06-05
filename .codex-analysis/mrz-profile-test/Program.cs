using System;
using Sahtecilik.Services;

class Program
{
    static void Main()
    {
        var svc = new DocumentCheckDigitService();
        var td3 = "P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<\nL898902C36UTO7408122F1204159ZE184226B<<<<<10";
        var td1 = "I<UTOD231458907<<<<<<<<<<<<<<<\n7408122F1204159UTO<<<<<<<<<<<6\nERIKSSON<<ANNA<MARIA<<<<<<<<<<";
        foreach (var item in new[] { new { Type = "de-passport", Input = td3 }, new { Type = "nl-id", Input = td1 }, new { Type = "mrz", Input = td3 }, new { Type = "mrz", Input = td1 } })
        {
            var r = svc.Validate(item.Type, item.Input);
            Console.WriteLine(item.Type + ": " + r.CheckType + " " + r.ScorePercent.ToString("0.0") + " " + r.StatusLabel + " valid=" + r.IsValid);
            foreach (var c in r.Checks)
                Console.WriteLine("  " + c.Name + " expected=" + c.Expected + " actual=" + c.Actual + " ok=" + c.IsValid + " skipped=" + c.IsSkipped);
        }
    }
}
