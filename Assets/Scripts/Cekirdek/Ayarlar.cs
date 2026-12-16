using System;
using System.Collections.Generic;

namespace TasFirin.Cekirdek
{
    /// <summary>Oyuncunun ayarları: müzik ve efekt sesi (0-1), tam ekran, dil, sade zemin ve az hareket.
    /// Ayarları uygulayan (sesi kısan, pencereyi büyüten) SesYoneticisi'dir; bu sınıf yalnızca değerler.</summary>
    public class Ayarlar
    {
        public const string Dosya = "ayarlar";
        public const float MuzikVarsayilan = 0.6f, EfektVarsayilan = 0.8f;

        public float Muzik = MuzikVarsayilan;
        public float Efekt = EfektVarsayilan;
        public bool TamEkran;
        public string Dil = VarsayilanDil();
        /// <summary>Zemin kırmızı-beyaz kareli yerine iki açık bej tonunda.</summary>
        public bool SadeZemin;
        /// <summary>Ekran sarsıntısı, zıplayan ipucu oku, un bulutu ve açılan kartların büyümesi olmaz.</summary>
        public bool AzHareket;

        /// <summary>Sistem dili Türkçeyse "tr", değilse "en".</summary>
        public static Func<string> SistemDili = () => "tr";
        public static string VarsayilanDil() => SistemDili() == "tr" ? "tr" : "en";

        public Dictionary<string, object> Sozluk() => new Dictionary<string, object>
        {
            ["muzik"] = (double)Muzik, ["efekt"] = (double)Efekt, ["tam_ekran"] = TamEkran, ["dil"] = Dil,
            ["sade_zemin"] = SadeZemin, ["az_hareket"] = AzHareket,
        };

        static float Ses(object o, float yedek) =>
            o is double d ? Math.Clamp((float)d, 0f, 1f) : o is long l ? Math.Clamp(l, 0f, 1f) : yedek;

        public void Sozlukten(object veri)
        {
            Muzik = MuzikVarsayilan; Efekt = EfektVarsayilan; TamEkran = false; Dil = VarsayilanDil();
            SadeZemin = false; AzHareket = false;
            if (!(veri is Dictionary<string, object> v)) return;
            Muzik = Ses(v.GetValueOrDefault("muzik"), Muzik);
            Efekt = Ses(v.GetValueOrDefault("efekt"), Efekt);
            if (v.GetValueOrDefault("tam_ekran") is bool t) TamEkran = t;
            if (v.GetValueOrDefault("dil") is string d && (d == "tr" || d == "en")) Dil = d;
            if (v.GetValueOrDefault("sade_zemin") is bool s) SadeZemin = s;
            if (v.GetValueOrDefault("az_hareket") is bool a) AzHareket = a;
        }

        public void Kaydet() => Kayit.Yaz(Dosya, Json.Yaz(Sozluk()));

        public void Yukle()
        {
            Sozlukten(null);
            var metin = Kayit.Oku(Dosya);
            if (string.IsNullOrEmpty(metin)) return;
            try { Sozlukten(Json.Oku(metin)); }
            catch (Exception) { Sozlukten(null); }
        }
    }
}
