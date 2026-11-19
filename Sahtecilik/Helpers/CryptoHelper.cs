using System;
using System.Security.Cryptography;

namespace Sahtecilik.Helpers
{
    public static class CryptoHelper
    {
        public static bool VerifyHashedPassword(string hashedPassword, string password)
        {
            if (string.IsNullOrWhiteSpace(hashedPassword) || string.IsNullOrWhiteSpace(password)) return false;

            try
            {
                // 1. Önce CEZA projesinin kullandığı standart ASP.NET Crypto ile doğrula (0x00 formatı)
                if (System.Web.Helpers.Crypto.VerifyHashedPassword(hashedPassword.Trim(), password.Trim()))
                {
                    return true;
                }
            }
            catch { }

            try
            {
                // 2. Identity v3 formatı kontrolü (0x01 formatı)
                byte[] hashedPasswordBytes = Convert.FromBase64String(hashedPassword);

                if (hashedPasswordBytes.Length >= 49 && hashedPasswordBytes[0] == 0x01)
                {
                    byte[] salt = new byte[16];
                    Buffer.BlockCopy(hashedPasswordBytes, 13, salt, 0, 16);

                    byte[] expectedSubkey = new byte[32];
                    Buffer.BlockCopy(hashedPasswordBytes, 29, expectedSubkey, 0, 32);

                    byte[] actualSubkey;
                    using (var deriveBytes = new Rfc2898DeriveBytes(password, salt, 10000, HashAlgorithmName.SHA256))
                    {
                        actualSubkey = deriveBytes.GetBytes(32);
                    }

                    return ByteArraysEqual(actualSubkey, expectedSubkey);
                }
            }
            catch { }

            return false;
        }

        private static bool ByteArraysEqual(byte[] a, byte[] b)
        {
            if (a == null || b == null || a.Length != b.Length) return false;
            bool areEqual = true;
            for (int i = 0; i < a.Length; i++)
            {
                areEqual &= (a[i] == b[i]);
            }
            return areEqual;
        }
    }
}