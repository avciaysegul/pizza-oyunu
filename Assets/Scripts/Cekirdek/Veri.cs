using System;
using System.Collections.Generic;

namespace TasFirin.Cekirdek
{
    /// <summary>
    /// Assets/Resources/Veri/*.json dosyalarını okur (araclar/unity/veri_aktar.py ile Godot betiklerinden
    /// çıkarıldılar). Unity'de Resources.Load ile, testlerde dosyadan okunur: Yukleyici bunu seçer.
    /// </summary>
    public static class Veri
    {
        /// <summary>Dosya adı (uzantısız, ör. "bolumler") -> JSON metni.</summary>
        public static Func<string, string> Yukleyici;

        static readonly Dictionary<string, Dictionary<string, object>> _onbellek = new Dictionary<string, Dictionary<string, object>>();

        public static Dictionary<string, object> Dosya(string ad)
        {
            if (!_onbellek.TryGetValue(ad, out var d))
            {
                if (Yukleyici == null) throw new InvalidOperationException("Veri.Yukleyici atanmadı");
                d = Json.Nesne(Json.Oku(Yukleyici(ad)));
                _onbellek[ad] = d;
            }
            return d;
        }

        public static object Al(string dosya, string sabit) => Dosya(dosya)[sabit];
    }
}
