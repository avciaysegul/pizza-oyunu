using System;
using System.Collections.Generic;
using System.Linq;

namespace TasFirin.Cekirdek
{
    /// <summary>
    /// Oyuncunun ilerlemesi: hangi bölümler bitti ve her bölümdeki en iyi (en az) hamle sayısı;
    /// sipariş tahtasındaki siparişler, bahşiş, dükkândan alınanlar, başarımlar, Günün Pizzası rekorları
    /// ve oynanış istatistikleri. Bölümler sırayla açılır: 1. bölüm hep açık, sonrakiler bir öncekini
    /// bitirince açılır. JSON olarak kaydedilir (Kayit.Yaz / Kayit.Oku, Unity'de PlayerPrefs).
    /// </summary>
    public class Ilerleme
    {
        public const string Dosya = "ilerleme";
        public const int Surum = 2;

        public class Siparis
        {
            public int Musteri, Bolum, Yer, Sabir = 60, Bekledi, EkHamle;
            public bool Aceleci, Yeni;
            public Siparis Kopya() => (Siparis)MemberwiseClone();
        }

        readonly Dictionary<int, int> _enIyi = new Dictionary<int, int>();
        public List<Siparis> Siparisler = new List<Siparis>();
        /// <summary>Dükkânın iş günü: no, kuyruk, teslim, kacan, bahsis, gunluk.</summary>
        public Dictionary<string, int> Gun = BosGun();
        /// <summary>Az önce gidenlerin bölümleri ve müşterileri (hemen geri gelmesinler).</summary>
        public List<int> SonGidenBolumler = new List<int>(), SonGidenMusteriler = new List<int>();
        public List<string> Alinanlar = new List<string>();
        public List<string> Depodakiler = new List<string>();
        public int Bahsis, TeslimSayisi, UstaIsi;
        public Dictionary<string, string> Basarimlar = new Dictionary<string, string>();
        public Dictionary<string, int> Gunluk = new Dictionary<string, int>();
        public Dictionary<int, Dictionary<string, float>> Istatistik = new Dictionary<int, Dictionary<string, float>>();
        public static readonly string[] IstatistikAlanlari = { "deneme", "bitis", "geri", "ipucu", "sure" };

        public static Dictionary<string, int> BosGun() => new Dictionary<string, int>
            { ["no"] = 0, ["kuyruk"] = 0, ["teslim"] = 0, ["kacan"] = 0, ["bahsis"] = 0, ["gunluk"] = 0 };

        public bool BittiMi(int no) => _enIyi.ContainsKey(no);
        public bool AcikMi(int no) => no == 1 || BittiMi(no - 1);
        public int EnIyi(int no) => _enIyi.TryGetValue(no, out var h) ? h : -1;
        public IEnumerable<int> BitenBolumler => _enIyi.Keys;

        /// <summary>Hamle sayısı öncekinden azsa (ya da ilk kezse) kaydeder ve true döner.</summary>
        public bool BolumBitti(int no, int hamle)
        {
            if (BittiMi(no) && EnIyi(no) <= hamle) return false;
            _enIyi[no] = hamle;
            return true;
        }

        public void Say(int no, string alan, float miktar = 1f)
        {
            if (!Istatistik.TryGetValue(no, out var d)) Istatistik[no] = d = new Dictionary<string, float>();
            d[alan] = (d.TryGetValue(alan, out var v) ? v : 0f) + miktar;
        }

        public Dictionary<string, float> Istatistigi(int no)
        {
            var sonuc = new Dictionary<string, float>();
            Istatistik.TryGetValue(no, out var d);
            foreach (var alan in IstatistikAlanlari)
                sonuc[alan] = d != null && d.TryGetValue(alan, out var v) ? v : 0f;
            return sonuc;
        }

        public bool GunlukBitti(string tarih, int hamle)
        {
            if (Gunluk.TryGetValue(tarih, out var h) && h <= hamle) return false;
            Gunluk[tarih] = hamle;
            return true;
        }

        public int GunlukEnIyi(string tarih) => Gunluk.TryGetValue(tarih, out var h) ? h : -1;

        public int SonAcik(int bolumSayisi)
        {
            int no = 1;
            while (no < bolumSayisi && AcikMi(no + 1)) no++;
            return no;
        }

        public bool AlindiMi(string id) => Alinanlar.Contains(id);

        public Dictionary<string, object> Sozluk()
        {
            var gun = Gun.ToDictionary(kv => kv.Key, kv => (object)kv.Value);
            gun["son_gidenler"] = new Dictionary<string, object>
            {
                ["bolumler"] = SonGidenBolumler.Cast<object>().ToList(),
                ["musteriler"] = SonGidenMusteriler.Cast<object>().ToList(),
            };
            return new Dictionary<string, object>
            {
                ["surum"] = Surum,
                ["en_iyi"] = _enIyi.ToDictionary(kv => kv.Key.ToString(), kv => (object)kv.Value),
                ["siparisler"] = Siparisler.Select(s => (object)new Dictionary<string, object>
                {
                    ["musteri"] = s.Musteri, ["bolum"] = s.Bolum, ["aceleci"] = s.Aceleci, ["yer"] = s.Yer,
                    ["sabir"] = s.Sabir, ["bekledi"] = s.Bekledi, ["ek_hamle"] = s.EkHamle, ["yeni"] = s.Yeni,
                }).ToList(),
                ["bahsis"] = Bahsis, ["teslim_sayisi"] = TeslimSayisi, ["usta_isi"] = UstaIsi,
                ["basarimlar"] = Basarimlar.ToDictionary(kv => kv.Key, kv => (object)kv.Value),
                ["gun"] = gun,
                ["alinanlar"] = Alinanlar.Cast<object>().ToList(),
                ["depodakiler"] = Depodakiler.Cast<object>().ToList(),
                ["gunluk"] = Gunluk.ToDictionary(kv => kv.Key, kv => (object)kv.Value),
                ["istatistik"] = Istatistik.ToDictionary(kv => kv.Key.ToString(),
                    kv => (object)kv.Value.ToDictionary(a => a.Key, a => (object)(double)a.Value)),
            };
        }

        static int Sayi(object o, int yedek = 0)
        {
            if (o is long l && l >= 0) return (int)l;
            if (o is double d && d >= 0) return (int)d;
            return yedek;
        }

        /// <summary>Sozluk'ün tersi. Bozuk ya da eksik değerler atlanır; başka sürümün kayıtları yok sayılır.</summary>
        public void Sozlukten(object veri)
        {
            _enIyi.Clear(); Siparisler.Clear(); Bahsis = 0; TeslimSayisi = 0; UstaIsi = 0;
            Basarimlar = new Dictionary<string, string>(); Gun = BosGun(); Alinanlar = new List<string>();
            Depodakiler = new List<string>(); Gunluk = new Dictionary<string, int>();
            Istatistik = new Dictionary<int, Dictionary<string, float>>();
            SonGidenBolumler = new List<int>(); SonGidenMusteriler = new List<int>();
            if (!(veri is Dictionary<string, object> v) || !(v.TryGetValue("en_iyi", out var ei) && ei is Dictionary<string, object> enIyi)) return;
            if (!v.TryGetValue("surum", out var s) || Sayi(s, -1) != Surum) return;
            foreach (var kv in enIyi)
                if (int.TryParse(kv.Key, out int no) && Sayi(kv.Value) > 0) _enIyi[no] = Sayi(kv.Value);
            Bahsis = Sayi(v.GetValueOrDefault("bahsis"));
            TeslimSayisi = Sayi(v.GetValueOrDefault("teslim_sayisi"));
            UstaIsi = Sayi(v.GetValueOrDefault("usta_isi"));
            if (v.GetValueOrDefault("basarimlar") is Dictionary<string, object> b)
                foreach (var kv in b) if (kv.Value is string t) Basarimlar[kv.Key] = t;
            if (v.GetValueOrDefault("siparisler") is List<object> sl)
                foreach (var o in sl)
                    if (o is Dictionary<string, object> d && d.GetValueOrDefault("aceleci") is bool acel
                        && Sayi(d.GetValueOrDefault("musteri"), -1) >= 0 && Sayi(d.GetValueOrDefault("bolum"), -1) >= 1
                        && Sayi(d.GetValueOrDefault("yer"), -1) >= 0)
                    {
                        var sp = new Siparis
                        {
                            Musteri = Sayi(d["musteri"]), Bolum = Sayi(d["bolum"]), Aceleci = acel, Yer = Sayi(d["yer"]),
                            Sabir = Sayi(d.GetValueOrDefault("sabir"), 60), Bekledi = Sayi(d.GetValueOrDefault("bekledi")),
                            EkHamle = Sayi(d.GetValueOrDefault("ek_hamle")), Yeni = d.GetValueOrDefault("yeni") is bool y && y,
                        };
                        if (sp.Sabir < 10) sp.Sabir = 60;
                        Siparisler.Add(sp);
                    }
            if (v.GetValueOrDefault("alinanlar") is List<object> al)
                foreach (var o in al) if (o is string id && !Alinanlar.Contains(id)) Alinanlar.Add(id);
            if (v.GetValueOrDefault("gunluk") is Dictionary<string, object> g)
                foreach (var kv in g) if (kv.Key.Length == 10 && Sayi(kv.Value) > 0) Gunluk[kv.Key] = Sayi(kv.Value);
            if (v.GetValueOrDefault("istatistik") is Dictionary<string, object> ist)
                foreach (var kv in ist)
                    if (int.TryParse(kv.Key, out int no) && kv.Value is Dictionary<string, object> alanlar)
                        foreach (var alan in IstatistikAlanlari)
                        {
                            var deger = alanlar.GetValueOrDefault(alan);
                            float f = deger is long l ? l : deger is double dd ? (float)dd : 0f;
                            if (f > 0) Say(no, alan, f);
                        }
            if (v.GetValueOrDefault("depodakiler") is List<object> dp)
                foreach (var o in dp) if (o is string id && Alinanlar.Contains(id) && !Depodakiler.Contains(id)) Depodakiler.Add(id);
            if (v.GetValueOrDefault("gun") is Dictionary<string, object> gd)
            {
                foreach (var ad in Gun.Keys.ToList()) Gun[ad] = Sayi(gd.GetValueOrDefault(ad));
                if (gd.GetValueOrDefault("son_gidenler") is Dictionary<string, object> son
                    && son.GetValueOrDefault("bolumler") is List<object> sb && son.GetValueOrDefault("musteriler") is List<object> sm)
                {
                    SonGidenBolumler = sb.Select(x => Sayi(x)).ToList();
                    SonGidenMusteriler = sm.Select(x => Sayi(x)).ToList();
                }
            }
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

    /// <summary>Kayıtların yazıldığı yer. Unity'de PlayerPrefs (web'de tarayıcının IndexedDB'si), testlerde bellek.</summary>
    public static class Kayit
    {
        static readonly Dictionary<string, string> _bellek = new Dictionary<string, string>();
        public static Func<string, string> Okuyucu = ad => _bellek.TryGetValue(ad, out var m) ? m : null;
        public static Action<string, string> Yazici = (ad, metin) => _bellek[ad] = metin;
        public static string Oku(string ad) => Okuyucu(ad);
        public static void Yaz(string ad, string metin) => Yazici(ad, metin);
    }

    internal static class SozlukUzanti
    {
        public static object GetValueOrDefault(this Dictionary<string, object> d, string k) => d.TryGetValue(k, out var v) ? v : null;
    }
}
