using System.Collections.Generic;
using System.Linq;

namespace TasFirin.Cekirdek
{
    /// <summary>HamleYap'ın sonucu; ses ve efekt seçmek için.</summary>
    public enum Sonuc { Gecersiz, Yurudu, MalzemeItti, HamuraEkledi, PizzaBozuldu, HamurItti, Pisti, Islendi, CopeAtildi, Kaydi }

    /// <summary>
    /// Bir bölümün oyun kuralları: aşçı, malzemeler, hamur, tarif, fırın, hamle sayısı ve geri alma.
    /// Çizimden bağımsızdır; sahne yalnızca HamleYap / GeriAl / YenidenBasla çağırıp sonucu çizer.
    ///
    /// Kurallar:
    /// - Aşçı duvardan ve fırından geçemez. Malzemeye ya da hamura yürüyünce onu bir kare iter; çekemez.
    /// - Malzeme yalnızca boş kareye ya da hamura itilebilir. Hamura itilen malzeme hamura eklenir;
    ///   tarifte yoksa ya da tarifteki bir malzemenin ikincisiyse pizza bozulur.
    /// - Rende, bıçak, soyacak, tava, ızgara ve havan uygun malzemeyi işler; işlenen malzeme istasyonun
    ///   üstünde kalır. Uygun olmayan malzeme ya da istasyonda zaten bir malzeme varsa itilemez.
    /// - Çöp kutusuna itilen malzeme yok olur (oyundaki obje yok etme).
    /// - Aşçı istasyonların üstüne yürüyemez; istasyondaki malzemeyi iterken aşçı yerinde kalır.
    /// - Hamur yalnızca boş kareye ya da fırına itilebilir. Fırına yalnızca tarifi tamamlanmış,
    ///   bozulmamış hamur girer; girince bölüm biter.
    /// - Yağlı zemine itilen malzeme bir şeye çarpana kadar kayar.
    /// - Kedi, yolu üzerinde her hamleden sonra bir kare yürür; yolun ucunda döner. Önü doluysa bekler.
    /// - Hiçbir şeyin kıpırdamadığı hamle sayılmaz. Geri alınan hamle sayıdan düşer; baştan başlamak da
    ///   geri alınabilir.
    /// </summary>
    public class Bolum
    {
        public const string Rende = "rende", Bicak = "bicak", Soyacak = "soyacak", Tava = "tava",
            IzgaraIst = "izgara", Havan = "havan", Cop = "cop";

        /// <summary>Her istasyonun hangi malzemeyi neye çevirdiği (araclar/cozucu ile aynı olmalı).</summary>
        public static readonly Dictionary<string, Dictionary<string, string>> Islemler = new Dictionary<string, Dictionary<string, string>>
        {
            [Rende] = new Dictionary<string, string> {
                ["blok_peynir"] = "peynir", ["blok_parmesan"] = "parmesan", ["blok_beyaz_peynir"] = "beyaz_peynir",
                ["blok_kasar"] = "kasar", ["blok_cheddar"] = "cheddar" },
            [Bicak] = new Dictionary<string, string> {
                ["butun_mantar"] = "mantar", ["butun_sucuk"] = "sucuk", ["butun_zeytin"] = "zeytin",
                ["butun_biber"] = "biber", ["butun_domates"] = "domates", ["butun_salam"] = "salam",
                ["butun_jalapeno"] = "jalapeno", ["butun_patlican"] = "patlican", ["butun_enginar"] = "enginar" },
            [Soyacak] = new Dictionary<string, string> {
                ["butun_sogan"] = "sogan", ["butun_ananas"] = "ananas", ["butun_karides"] = "karides", ["butun_midye"] = "midye" },
            [Tava] = new Dictionary<string, string> { ["butun_yumurta"] = "yumurta", ["butun_tavuk"] = "tavuk", ["cig_kiyma"] = "kiyma" },
            [IzgaraIst] = new Dictionary<string, string> { ["cig_kofte"] = "kofte", ["cig_sosis"] = "sosis" },
            [Havan] = new Dictionary<string, string> { ["butun_sarimsak"] = "sarimsak" },
        };

        public class Kedi
        {
            public int Sira;
            public int Yon;
            public Kedi Kopya() => new Kedi { Sira = Sira, Yon = Yon };
        }

        /// <summary>Geri alma için saklanan anlık durum.</summary>
        public class Durum
        {
            public Kare Asci, Hamur;
            public Dictionary<Kare, string> Malzemeler;
            public List<string> Hamurdakiler;
            public bool Bozuk, Bitti;
            public int Hamle;
            public List<Kedi> Kediler;
        }

        public readonly Izgara Izgara;
        public List<string> Tarif = new List<string>();
        public Kare Asci = Kare.Yok;
        public Kare Hamur = Kare.Yok;
        public Dictionary<Kare, string> Malzemeler = new Dictionary<Kare, string>();
        public List<string> Hamurdakiler = new List<string>();
        public bool Bozuk, Bitti;
        public int Hamle;
        public List<Kedi> Kediler = new List<Kedi>();

        readonly HashSet<Kare> _firinlar = new HashSet<Kare>();
        readonly Dictionary<Kare, string> _istasyonlar = new Dictionary<Kare, string>();
        readonly HashSet<Kare> _yaglilar = new HashSet<Kare>();
        readonly List<List<Kare>> _kediYollari = new List<List<Kare>>();
        readonly List<Durum> _gecmis = new List<Durum>();
        Durum _baslangic;

        public Bolum(int genislik, int yukseklik) { Izgara = new Izgara(genislik, yukseklik); }

        public void DuvarEkle(Kare k) => Izgara.DuvarEkle(k);
        public void FirinEkle(Kare k) => _firinlar.Add(k);
        public bool FirinMi(Kare k) => _firinlar.Contains(k);
        public IEnumerable<Kare> Firinlar => _firinlar;
        public void IstasyonEkle(Kare k, string tur) => _istasyonlar[k] = tur;
        /// <summary>Karedeki istasyonun türü; istasyon yoksa "".</summary>
        public string Istasyon(Kare k) => _istasyonlar.TryGetValue(k, out var t) ? t : "";
        public IReadOnlyDictionary<Kare, string> Istasyonlar => _istasyonlar;
        public void YagliEkle(Kare k) => _yaglilar.Add(k);
        public bool YagliMi(Kare k) => _yaglilar.Contains(k);

        /// <summary>yol: kedinin ileri-geri yürüdüğü kareler, bir uçtan öbür uca. sira: yoldaki yeri.</summary>
        public void KediEkle(List<Kare> yol, int sira, int yon = 1)
        {
            _kediYollari.Add(new List<Kare>(yol));
            Kediler.Add(new Kedi { Sira = sira, Yon = yon });
        }

        public List<Kare> KediYolu(int i) => _kediYollari[i];
        public Kare KediKonumu(int i) => _kediYollari[i][Kediler[i].Sira];

        public bool KediMi(Kare k)
        {
            for (int i = 0; i < Kediler.Count; i++)
                if (KediKonumu(i) == k) return true;
            return false;
        }

        public void MalzemeEkle(Kare k, string ad) => Malzemeler[k] = ad;

        public bool TarifTamamMi() => !Bozuk && Tarif.All(ad => Hamurdakiler.Contains(ad));

        /// <summary>Aşçıyı bir kare yürütür, önünde malzeme ya da hamur varsa iter.
        /// Hiçbir şey kıpırdamazsa Gecersiz döner ve hamle sayılmaz.</summary>
        public Sonuc HamleYap(Kare yon)
        {
            BaslangiciKaydet();
            if (Bitti) return Sonuc.Gecersiz;
            var hedef = Asci + yon;
            var oteki = hedef + yon;
            var once = AnlikDurum();
            var sonuc = Sonuc.Gecersiz;
            if (Malzemeler.ContainsKey(hedef)) sonuc = MalzemeIt(hedef, yon);
            else if (hedef == Hamur) sonuc = HamurIt(oteki);
            else if (BosMu(hedef)) sonuc = Sonuc.Yurudu;
            if (sonuc == Sonuc.Gecersiz) return sonuc;
            _gecmis.Add(once);
            if (Istasyon(hedef) == "") Asci = hedef;  // istasyondaki malzemeyi iten aşçı yerinde kalır
            Hamle++;
            if (!Bitti) KedileriYurut();
            return sonuc;
        }

        /// <summary>Son hamleyi (ya da baştan başlamayı) geri alır.</summary>
        public bool GeriAl()
        {
            if (_gecmis.Count == 0) return false;
            DurumuYukle(_gecmis[_gecmis.Count - 1]);
            _gecmis.RemoveAt(_gecmis.Count - 1);
            return true;
        }

        /// <summary>Bölümü başlangıç durumuna döndürür; bu da geri alınabilir. Zaten baştaysa false.</summary>
        public bool YenidenBasla()
        {
            BaslangiciKaydet();
            var simdi = AnlikDurum();
            if (DurumAnahtari(simdi) == DurumAnahtari(_baslangic) && simdi.Hamle == _baslangic.Hamle) return false;
            _gecmis.Add(simdi);
            DurumuYukle(_baslangic);
            return true;
        }

        public int GecmisSayisi => _gecmis.Count;

        bool BosMu(Kare k) => Izgara.GecilebilirMi(k) && !FirinMi(k) && Istasyon(k) == ""
            && !Malzemeler.ContainsKey(k) && k != Hamur && k != Asci && !KediMi(k);

        Sonuc MalzemeIt(Kare kare, Kare yon)
        {
            var ad = Malzemeler[kare];
            Malzemeler.Remove(kare);
            var sonuc = MalzemeyiBirak(ad, kare + yon);
            if (sonuc == Sonuc.Gecersiz)
            {
                Malzemeler[kare] = ad;
                return sonuc;
            }
            if (sonuc == Sonuc.MalzemeItti && YagliMi(kare + yon)) return Kaydir(kare + yon, yon);
            return sonuc;
        }

        /// <summary>Yerde olmayan bir malzemeyi hedef kareye koymayı dener: hamura eklenir, çöpe düşer,
        /// istasyonda işlenir ya da boş kareye konur. Olmuyorsa hiçbir şeyi değiştirmeden Gecersiz döner.</summary>
        Sonuc MalzemeyiBirak(string ad, Kare hedef)
        {
            if (hedef == Hamur)
            {
                bool uygun = Tarif.Contains(ad) && !Hamurdakiler.Contains(ad);
                Hamurdakiler.Add(ad);
                if (!uygun)
                {
                    Bozuk = true;
                    return Sonuc.PizzaBozuldu;
                }
                return Sonuc.HamuraEkledi;
            }
            var tur = Istasyon(hedef);
            if (tur == Cop) return Sonuc.CopeAtildi;
            if (tur != "")
            {
                var islem = Islemler[tur];
                if (Malzemeler.ContainsKey(hedef) || !islem.ContainsKey(ad)) return Sonuc.Gecersiz;
                Malzemeler[hedef] = islem[ad];
                return Sonuc.Islendi;
            }
            if (BosMu(hedef))
            {
                Malzemeler[hedef] = ad;
                return Sonuc.MalzemeItti;
            }
            return Sonuc.Gecersiz;
        }

        Sonuc Kaydir(Kare konum, Kare yon)
        {
            var ad = Malzemeler[konum];
            while (true)
            {
                Malzemeler.Remove(konum);
                var sonuc = MalzemeyiBirak(ad, konum + yon);
                if (sonuc == Sonuc.Gecersiz)
                {
                    Malzemeler[konum] = ad;
                    return Sonuc.Kaydi;
                }
                if (sonuc != Sonuc.MalzemeItti) return sonuc;
                konum = konum + yon;
            }
        }

        void KedileriYurut()
        {
            for (int i = 0; i < Kediler.Count; i++)
            {
                var yol = _kediYollari[i];
                if (yol.Count < 2) continue;
                var kedi = Kediler[i];
                int sonraki = kedi.Sira + kedi.Yon;
                if (sonraki < 0 || sonraki >= yol.Count)
                {
                    kedi.Yon = -kedi.Yon;
                    sonraki = kedi.Sira + kedi.Yon;
                }
                if (BosMu(yol[sonraki])) kedi.Sira = sonraki;
            }
        }

        Sonuc HamurIt(Kare oteki)
        {
            if (FirinMi(oteki))
            {
                if (!TarifTamamMi()) return Sonuc.Gecersiz;
                Hamur = oteki;
                Bitti = true;
                return Sonuc.Pisti;
            }
            if (BosMu(oteki))
            {
                Hamur = oteki;
                return Sonuc.HamurItti;
            }
            return Sonuc.Gecersiz;
        }

        /// <summary>Şimdiki durumun anahtarı: hamle sayısı dışında her şey.</summary>
        public string Anahtar() => DurumAnahtari(AnlikDurum());

        /// <summary>Geri al ile dönülebilecek durumların anahtarları, en yeniden en eskiye.</summary>
        public List<string> GecmisAnahtarlari()
        {
            var liste = new List<string>();
            for (int i = _gecmis.Count - 1; i >= 0; i--) liste.Add(DurumAnahtari(_gecmis[i]));
            return liste;
        }

        public static string DurumAnahtari(Durum d)
        {
            var mal = d.Malzemeler.Select(kv => $"{kv.Key.X},{kv.Key.Y}={kv.Value}").OrderBy(s => s, System.StringComparer.Ordinal);
            var eklenen = d.Hamurdakiler.OrderBy(s => s, System.StringComparer.Ordinal);
            var kediler = string.Join(";", d.Kediler.Select(k => k.Sira + ":" + k.Yon));
            return $"{d.Asci}|{d.Hamur}|{string.Join(";", mal)}|{string.Join(",", eklenen)}|{d.Bozuk}|{d.Bitti}|{kediler}";
        }

        void BaslangiciKaydet()
        {
            if (_baslangic == null) _baslangic = AnlikDurum();
        }

        public Durum AnlikDurum() => new Durum
        {
            Asci = Asci, Hamur = Hamur,
            Malzemeler = new Dictionary<Kare, string>(Malzemeler),
            Hamurdakiler = new List<string>(Hamurdakiler),
            Bozuk = Bozuk, Bitti = Bitti, Hamle = Hamle,
            Kediler = Kediler.Select(k => k.Kopya()).ToList(),
        };

        void DurumuYukle(Durum d)
        {
            Asci = d.Asci; Hamur = d.Hamur;
            Malzemeler = new Dictionary<Kare, string>(d.Malzemeler);
            Hamurdakiler = new List<string>(d.Hamurdakiler);
            Bozuk = d.Bozuk; Bitti = d.Bitti; Hamle = d.Hamle;
            Kediler = d.Kediler.Select(k => k.Kopya()).ToList();
        }
    }
}
