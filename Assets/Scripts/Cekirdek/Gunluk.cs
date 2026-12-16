using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

namespace TasFirin.Cekirdek
{
    /// <summary>Günün Pizzası: her gün herkese aynı bölüm (gunluk.json'daki havuzdan sırayla), seri ve paylaşım.</summary>
    public static class Gunluk
    {
        static Dictionary<string, object> V => Veri.Dosya("gunluk");
        public static string Adres => (string)V["ADRES"];
        public static int SeriBahsisiTek => Json.Tam(V["SERI_BAHSISI"]);
        public static int SeriTavani => Json.Tam(V["SERI_TAVANI"]);
        public static string Baslangic => (string)V["BASLANGIC"];

        static List<Bolumler.Bilgi> _liste;
        public static List<Bolumler.Bilgi> Liste => _liste ?? (_liste = Json.Dizi(V["LISTE"]).Select(Bolumler.BilgiOku).ToList());

        /// <summary>Bugünün tarihi ("2026-12-15"); testler değiştirebilir.</summary>
        public static Func<string> Bugun = () => DateTime.Now.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);

        static DateTime Tarih(string t) => DateTime.ParseExact(t, "yyyy-MM-dd", CultureInfo.InvariantCulture);

        public static int GunSirasi(string tarih) => (int)Math.Round((Tarih(tarih) - Tarih(Baslangic)).TotalDays);

        public static string Kaydir(string tarih, int n) =>
            Tarih(tarih).AddDays(n).ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);

        public static int Numara(string tarih) => GunSirasi(tarih) + 1;

        /// <summary>Tarihe kadar (dahil) üst üste bitirilen gün sayısı; tarih bitmediyse dünden geriye sayılır.</summary>
        public static int Seri(Dictionary<string, int> rekorlar, string tarih)
        {
            var gun = rekorlar.ContainsKey(tarih) ? tarih : Kaydir(tarih, -1);
            int n = 0;
            while (rekorlar.ContainsKey(gun)) { n++; gun = Kaydir(gun, -1); }
            return n;
        }

        public static int SeriBahsisi(int n) => SeriBahsisiTek * Math.Clamp(n, 0, SeriTavani);

        public static string PaylasimMetni(string tarih, string ad, int hamle, int enKisa, int yildiz, int seri)
        {
            var satirlar = new List<string>
            {
                $"🍕 {Dil.Tr("Günün Pizzası")} #{Numara(tarih)} · {ad}",
                Dil.Bicimle(Dil.Tr("%d hamle (en kısa: %d)"), hamle, enKisa) + " " + new string('★', yildiz) + new string('☆', 3 - yildiz),
            };
            if (seri > 1) satirlar.Add("🔥 " + Dil.Bicimle(Dil.Tr("%d gün üst üste"), seri));
            satirlar.Add(Adres);
            return string.Join("\n", satirlar);
        }

        /// <summary>O günün bölümü (mutfak 0).</summary>
        public static Bolumler.Bilgi Bolum(string tarih = null)
        {
            tarih = tarih ?? Bugun();
            int n = Liste.Count;
            var b = Liste[((GunSirasi(tarih) % n) + n) % n];
            return new Bolumler.Bilgi { Mutfak = 0, Ad = b.Ad, Tarif = b.Tarif, EnKisa = b.EnKisa, Harita = b.Harita, Cozum = b.Cozum };
        }
    }

    /// <summary>13 başarım ve koşulları (basarimlar.json).</summary>
    public static class Basarimlar
    {
        public static List<Dictionary<string, object>> Liste => Json.Dizi(Veri.Al("basarimlar", "LISTE")).Select(Json.Nesne).ToList();

        public static Dictionary<string, object> Bilgi(string id) => Liste.FirstOrDefault(b => (string)b["id"] == id);

        public static bool SaglandiMi(string id, Ilerleme i, string bugun)
        {
            var biten = Enumerable.Range(1, Bolumler.Sayi).Where(i.BittiMi).ToList();
            switch (id)
            {
                case "ilk_pizza": return biten.Count >= 1;
                case "on_bolum": return biten.Count >= 10;
                case "yarisi": return biten.Count >= Bolumler.Sayi / 2;
                case "hepsi": return biten.Count == Bolumler.Sayi;
                case "uc_yildiz_10":
                case "kusursuz":
                    int uc = biten.Count(no => Bolumler.Yildiz(no, i.EnIyi(no)) == 3);
                    return uc >= (id == "uc_yildiz_10" ? 10 : Bolumler.Sayi);
                case "ipucusuz": return biten.Count(no => i.Istatistigi(no)["ipucu"] == 0) >= 10;
                case "kedi": return biten.Any(no => Bolumler.HaritaMetni(no).Contains("K"));
                case "gunluk": return i.Gunluk.Count > 0;
                case "seri_7": return Gunluk.Seri(i.Gunluk, bugun) >= 7;
                case "teslim_10": return i.TeslimSayisi >= 10;
                case "teslim_50": return i.TeslimSayisi >= 50;
                case "usta_isi": return i.UstaIsi > 0;
            }
            return false;
        }

        /// <summary>Koşulu yeni sağlanan başarımları kazanılmış yazar; id'lerini liste sırasıyla döndürür.</summary>
        public static List<string> Guncelle(Ilerleme i, string bugun)
        {
            var yeniler = new List<string>();
            foreach (var b in Liste)
            {
                var id = (string)b["id"];
                if (!i.Basarimlar.ContainsKey(id) && SaglandiMi(id, i, bugun))
                {
                    i.Basarimlar[id] = bugun;
                    yeniler.Add(id);
                }
            }
            return yeniler;
        }
    }

    /// <summary>Oynanış istatistiklerinin özeti ve CSV'si.</summary>
    public static class Istatistik
    {
        public static string Csv(Ilerleme i)
        {
            var satirlar = new List<string> { "bolum,ad,deneme,bitis,geri_al,ipucu,sure_sn,en_iyi,en_kisa" };
            for (int no = 1; no <= Bolumler.Sayi; no++)
            {
                var s = i.Istatistigi(no);
                int enIyi = i.EnIyi(no);
                var b = Bolumler.Liste[no - 1];
                satirlar.Add($"{no},{b.Ad},{(int)s["deneme"]},{(int)s["bitis"]},{(int)s["geri"]},{(int)s["ipucu"]},{(int)Math.Round(s["sure"])},{(enIyi > 0 ? enIyi.ToString() : "")},{b.EnKisa}");
            }
            return string.Join("\n", satirlar);
        }

        public static Dictionary<string, float> Toplam(Ilerleme i)
        {
            var t = new Dictionary<string, float> { ["biten"] = 0 };
            foreach (var alan in Ilerleme.IstatistikAlanlari) t[alan] = 0;
            for (int no = 1; no <= Bolumler.Sayi; no++)
            {
                foreach (var kv in i.Istatistigi(no)) t[kv.Key] += kv.Value;
                if (i.BittiMi(no)) t["biten"] += 1;
            }
            return t;
        }

        public static List<int> EnZorlar(Ilerleme i, int n = 3) =>
            Enumerable.Range(1, Bolumler.Sayi).Where(no => i.Istatistigi(no)["sure"] > 0)
                .OrderByDescending(no => i.Istatistigi(no)["sure"]).Take(n).ToList();

        public static string SureMetni(float saniye)
        {
            int s = (int)Math.Round(saniye);
            if (s < 60) return Dil.Bicimle(Dil.Tr("%d sn"), s);
            if (s < 3600) return Dil.Bicimle(Dil.Tr("%d dk"), s / 60);
            return Dil.Bicimle(Dil.Tr("%d sa %d dk"), s / 3600, (s % 3600) / 60);
        }
    }

    /// <summary>İpucu: bölümün kayıtlı en kısa çözümüne göre sıradaki hamle.</summary>
    public static class Ipucu
    {
        /// <summary>İpucu almanın bedeli: hamle sayısına eklenir.</summary>
        public const int Bedel = 3;

        public class Sonucu
        {
            public Kare? Yon;
            public int Geri;
            public bool Bastan;
        }

        /// <summary>Çözüm yolundaki durumların anahtarı -> o durumdan sonraki hamle.</summary>
        public static Dictionary<string, Kare> Yol(int no)
        {
            var cozum = Bolumler.Cozum(no);
            var b = Bolumler.Yukle(no);
            var sonraki = new Dictionary<string, Kare>();
            foreach (char ok in cozum)
            {
                sonraki[b.Anahtar()] = Kare.Oktan(ok);
                b.HamleYap(Kare.Oktan(ok));
            }
            return sonraki;
        }

        public static Sonucu Bul(int no, Bolum bolum, Dictionary<string, Kare> yol = null)
        {
            var sonraki = yol != null && yol.Count > 0 ? yol : Yol(no);
            if (sonraki.TryGetValue(bolum.Anahtar(), out var yon)) return new Sonucu { Yon = yon };
            var gecmis = bolum.GecmisAnahtarlari();
            for (int i = 0; i < gecmis.Count; i++)
                if (sonraki.ContainsKey(gecmis[i])) return new Sonucu { Geri = i + 1 };
            return new Sonucu { Bastan = true };
        }
    }
}
