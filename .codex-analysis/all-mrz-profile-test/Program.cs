using System;
using Sahtecilik.Services;

class Program
{
    static string Td2(DocumentCheckDigitService svc)
    {
        var doc = "D23145890";
        var birth = "740812";
        var expiry = "120415";
        var optional = "<<<<<<<";
        var docCd = svc.CalculateMrzCheckDigit(doc).ToString();
        var birthCd = svc.CalculateMrzCheckDigit(birth).ToString();
        var expiryCd = svc.CalculateMrzCheckDigit(expiry).ToString();
        var composite = doc + docCd + birth + birthCd + expiry + expiryCd + optional;
        var finalCd = svc.CalculateMrzCheckDigit(composite).ToString();
        return "I<UTOSAMPLE<<PERSON<<<<<<<<<<<<<<<<<<\n" + doc + docCd + "UTO" + birth + birthCd + "F" + expiry + expiryCd + optional + finalCd;
    }

    static void Main()
    {
        var svc = new DocumentCheckDigitService();
        var td3 = "P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<\nL898902C36UTO7408122F1204159ZE184226B<<<<<10";
        var td1 = "I<UTOD231458907<<<<<<<<<<<<<<<\n7408122F1204159UTO<<<<<<<<<<<6\nERIKSSON<<ANNA<MARIA<<<<<<<<<<";
        var td2 = Td2(svc);
        foreach (var item in new[] { new { Type = "passport-mrz", Input = td3 }, new { Type = "idcard-mrz", Input = td1 }, new { Type = "idcard-mrz", Input = td2 }, new { Type = "td2", Input = td2 }, new { Type = "mrz", Input = td2 } })
        {
            var r = svc.Validate(item.Type, item.Input);
            Console.WriteLine(item.Type + ": " + r.CheckType + " " + r.ScorePercent.ToString("0.0") + " " + r.StatusLabel + " valid=" + r.IsValid);
            foreach (var c in r.Checks)
                Console.WriteLine("  " + c.Name + " expected=" + c.Expected + " actual=" + c.Actual + " ok=" + c.IsValid + " skipped=" + c.IsSkipped);
        }
    }
}
