using UnityEngine;

namespace TasFirin.Arayuz
{
    /// <summary>Oyunun renk paleti (belgeler/TASARIM.md > Renk Paleti) ve Godot'nun renk işlemleri.</summary>
    public static class Renk
    {
        public static readonly Color ArkaPlan = Hex("2b1d16");
        public static readonly Color Duvar = Hex("4a3428");
        public static readonly Color Kirmizi = Hex("c8102e");
        public static readonly Color UnBeyazi = Hex("f5f0e6");
        public static readonly Color PeynirSarisi = Hex("ffd23f");
        public static readonly Color FeslegenYesili = Hex("2e8b3a");
        public static readonly Color Kontur = Hex("2b1d16");
        public static readonly Color Beyaz = Color.white;
        public static readonly Color Saydam = new Color(0, 0, 0, 0);

        /// <summary>"2b1d16", "#2b1d16" ya da "2b1d16cc".</summary>
        public static Color Hex(string hex, float a = -1f)
        {
            hex = hex.TrimStart('#');
            float B(int i) => System.Convert.ToInt32(hex.Substring(i, 2), 16) / 255f;
            var c = new Color(B(0), B(2), B(4), hex.Length >= 8 ? B(6) : 1f);
            if (a >= 0) c.a = a;
            return c;
        }

        /// <summary>Godot'daki Color(renk, a).</summary>
        public static Color A(Color c, float a) { c.a = a; return c; }

        /// <summary>Godot'daki darkened: siyaha doğru.</summary>
        public static Color Koyu(Color c, float m) => new Color(c.r * (1 - m), c.g * (1 - m), c.b * (1 - m), c.a);

        /// <summary>Godot'daki lightened: beyaza doğru.</summary>
        public static Color Acik(Color c, float m) =>
            new Color(c.r + (1 - c.r) * m, c.g + (1 - c.g) * m, c.b + (1 - c.b) * m, c.a);

        /// <summary>Godot'daki get_luminance.</summary>
        public static float Parlaklik(Color c) => 0.2126f * c.r + 0.7152f * c.g + 0.0722f * c.b;

        public static Color Karistir(Color a, Color b, float t) => Color.Lerp(a, b, t);
    }
}
