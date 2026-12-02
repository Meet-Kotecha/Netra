using System;
using System.Security.Cryptography;
using System.Text;

namespace Netra.Security
{
    public static class PasswordHasher
    {
        private const int SaltSize = 16;
        private const int KeySize = 32;
        private const int Iterations = 100000;
        private const string Prefix = "PBKDF2$SHA256$";

        public static string HashPassword(string password)
        {
            if (string.IsNullOrEmpty(password))
                throw new ArgumentNullException(nameof(password));

            byte[] salt = new byte[SaltSize];
            using (var rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(salt);
            }

            byte[] subkey;
            using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, Iterations, HashAlgorithmName.SHA256))
            {
                subkey = pbkdf2.GetBytes(KeySize);
            }

            return $"{Prefix}{Iterations}${Convert.ToBase64String(salt)}${Convert.ToBase64String(subkey)}";
        }

        public static bool VerifyPassword(string password, string storedHash, out bool needsUpgrade)
        {
            needsUpgrade = false;
            if (string.IsNullOrEmpty(password) || string.IsNullOrWhiteSpace(storedHash))
                return false;

            if (storedHash.StartsWith(Prefix, StringComparison.Ordinal))
            {
                string[] parts = storedHash.Split('$');
                if (parts.Length != 5 || !int.TryParse(parts[2], out int iterations))
                    return false;

                byte[] salt;
                byte[] expectedSubkey;
                try
                {
                    salt = Convert.FromBase64String(parts[3]);
                    expectedSubkey = Convert.FromBase64String(parts[4]);
                }
                catch
                {
                    return false;
                }

                byte[] actualSubkey;
                using (var pbkdf2 = new Rfc2898DeriveBytes(password, salt, iterations, HashAlgorithmName.SHA256))
                {
                    actualSubkey = pbkdf2.GetBytes(expectedSubkey.Length);
                }

                if (iterations < Iterations)
                {
                    needsUpgrade = true;
                }

                return FixedTimeEquals(actualSubkey, expectedSubkey);
            }

            // Backward-compatible legacy unsalted SHA-256 hex check (64 hex chars)
            if (storedHash.Length == 64)
            {
                using (var sha = SHA256.Create())
                {
                    byte[] hashBytes = sha.ComputeHash(Encoding.UTF8.GetBytes(password));
                    var sb = new StringBuilder(64);
                    foreach (byte b in hashBytes)
                    {
                        sb.Append(b.ToString("x2"));
                    }

                    byte[] candidateBytes = Encoding.ASCII.GetBytes(sb.ToString());
                    byte[] storedBytes = Encoding.ASCII.GetBytes(storedHash.ToLowerInvariant());
                    if (FixedTimeEquals(candidateBytes, storedBytes))
                    {
                        needsUpgrade = true;
                        return true;
                    }
                }
            }

            return false;
        }

        private static bool FixedTimeEquals(byte[] a, byte[] b)
        {
            if (a == null || b == null || a.Length != b.Length)
                return false;

            int diff = 0;
            for (int i = 0; i < a.Length; i++)
            {
                diff |= a[i] ^ b[i];
            }
            return diff == 0;
        }
    }
}
