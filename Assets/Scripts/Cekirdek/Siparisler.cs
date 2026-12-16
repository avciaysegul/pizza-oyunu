using System;
using System.Collections.Generic;
using System.Linq;

namespace TasFirin.Cekirdek
{
    /// <summary>Basit rastgele sayı kaynağı (testlerde tohumla aynı sonuç).</summary>
    public class Zar
    {
        readonly Random _r;
        public Zar(int? tohum = null) { _r = tohum.HasValue ? new Random(tohum.Value) : new Random(); }
        public float Ondalik() => (float)_r.NextDouble();
        /// <summary>a ile b arasında (ikisi de dahil).</summary>
        public int Aralik(int a, int b) => _r.Next(a, b + 1);
    }

    /// <summary>Dükkân: tahtadaki müşteriler bahşiş bırakır, bahşişle yükseltme ve süs alınır.</summary>
    public static class Dukkan
    {
        static Dictionary<string, object> V => Veri.Dosya("dukkan");
        public static int TabureSabri => Json.Tam(V["TABURE_SABRI"]);
        public static int UstaHamlesi => Json.Tam(V["USTA_HAMLESI"]);
        public static float TabelaAceleci => (float)Json.Ondalik(V["TABELA_ACELECI"]);
        public static int KavanozBahsisi => Json.Tam(V["KAVANOZ_BAHSISI"]);
        public static float CayliDakika => (float)Json.Ondalik(V["CAYLI_DAKIKA"]);
        public static int KurekBahsisi => Json.Tam(V["KUREK_BAHSISI"]);
        public static List<string> Sayfalar => Json.Metinler(V["SAYFALAR"]);
        public static string SayfaAdi(string sayfa) => Dil.Tr((string)Json.Nesne(V["SAYFA_ADLARI"])[sayfa]);

        static List<Dictionary<string, object>> _urunler;
        public static List<Dictionary<string, object>> Urunler =>
            _urunler ?? (_urunler = Json.Dizi(V["URUNLER"]).Select(Json.Nesne).ToList());

        public static int ToplamYildiz(Ilerleme i)
        {
            int t = 0;
            for (int no = 1; no <= Bolumler.Sayi; no++)
                if (i.BittiMi(no)) t += Bolumler.Yildiz(no, i.EnIyi(no));
            return t;
        }

        public static Dictionary<string, object> Urun(string id) => Urunler.FirstOrDefault(u => (string)u["id"] == id);
        public static int Fiyat(string id) => Json.Tam(Urun(id)["fiyat"]);
        public static string Tur(string id) => (string)Urun(id)["tur"];

        public static bool YerindeMi(Ilerleme i, string id) => i.AlindiMi(id) && !i.Depodakiler.Contains(id);

        /// <summary>Süsü depoya kaldırır ya da yerine koyar; yerine konduysa true.</summary>
        public static bool SusDegistir(Ilerleme i, string id)
        {
            if (!SusMu(id) || !i.AlindiMi(id)) return false;
            if (i.Depodakiler.Remove(id)) return true;
            i.Depodakiler.Add(id);
            return false;
        }

        public static bool SusMu(string id) { var u = Urun(id); return u != null && (string)u["tur"] != "yukseltme"; }

        public static List<Dictionary<string, object>> AlinanSusler(Ilerleme i) =>
            Urunler.Where(u => (string)u["tur"] != "yukseltme" && i.AlindiMi((string)u["id"])).ToList();

        public static bool AlinabilirMi(Ilerleme i, string id)
        {
            var u = Urun(id);
            if (u == null || i.AlindiMi(id)) return false;
            if (u.ContainsKey("yildiz")) return ToplamYildiz(i) >= Json.Tam(u["yildiz"]);
            return i.Bahsis >= Json.Tam(u["fiyat"]);
        }

        public static bool SatinAl(Ilerleme i, string id)
        {
            if (!AlinabilirMi(i, id)) return false;
            i.Bahsis -= Fiyat(id);
            i.Alinanlar.Add(id);
            foreach (var s in i.Siparisler)
            {
                if (id == "tabure") s.Sabir += TabureSabri;
                else if (id == "usta") s.EkHamle += UstaHamlesi;
            }
            if (id == "tabela" && i.Gun["no"] > 0 && i.Gun["kuyruk"] + i.Siparisler.Count > 0)
                i.Gun["kuyruk"] += 1;
            return true;
        }
    }

    /// <summary>
    /// Sipariş tahtası: dükkânın iş günü boyunca müşteriler gelir, açık bölümlerden pizza ister.
    /// Pizza hamle sınırı içinde teslim edilirse bahşiş bırakır; bekleyenlerin sabrı her hamlede azalır.
    /// </summary>
    public static class Siparisler
    {
        static Dictionary<string, object> V => Veri.Dosya("siparisler");
        static int T(string ad) => Json.Tam(V[ad]);
        static float O(string ad) => (float)Json.Ondalik(V[ad]);
        public static int Masa_ => T("MASA");
        public static int GunlukMusteri_ => T("GUNLUK_MUSTERI");
        public static float HamleDakikasi => O("HAMLE_DAKIKASI");
        public static int SabirSapmasi => T("SABIR_SAPMASI");
        public static float Sikilma => O("SIKILMA");
        public static float Kizma => O("KIZMA");
        public static int NormalBahsis => T("NORMAL_BAHSIS");
        public static int AceleciBahsis => T("ACELECI_BAHSIS");
        public static int UstaIsiBahsisi => T("USTA_ISI_BAHSISI");
        public static int GunlukSiparisAcik => T("GUNLUK_SIPARIS_ACIK");

        static List<Dictionary<string, object>> _musteriler;
        public static List<Dictionary<string, object>> Musteriler =>
            _musteriler ?? (_musteriler = Json.Dizi(V["MUSTERILER"]).Select(Json.Nesne).ToList());

        /// <summary>Siparişin hamle sınırı: aceleci müşteride en kısanın %10 fazlası, değilse iki yıldız sınırı.</summary>
        public static int Sinir(Ilerleme.Siparis s)
        {
            if (s.Aceleci)
            {
                int enKisa = Bolumler.BilgiAl(s.Bolum).EnKisa;
                return enKisa + (int)Math.Ceiling(enKisa / 10.0) + s.EkHamle;
            }
            return Bolumler.IkiYildizSiniri(s.Bolum) + s.EkHamle;
        }

        public static int Dakika(int hamle, Ilerleme i = null)
        {
            float hiz = i != null && i.AlindiMi("cay") ? Dukkan.CayliDakika : HamleDakikasi;
            return (int)Math.Ceiling(hamle * hiz - 1e-6);
        }

        /// <summary>"mutlu", "sikkin" ya da "kizgin".</summary>
        public static string Hal(Ilerleme.Siparis s)
        {
            float oran = s.Bekledi / Math.Max((float)s.Sabir, 1f);
            if (oran >= Kizma) return "kizgin";
            if (oran >= Sikilma) return "sikkin";
            return "mutlu";
        }

        public static int Kalan(Ilerleme.Siparis s) => Math.Max(s.Sabir - s.Bekledi, 0);
        public static int Masa(Ilerleme i) => Masa_ + (i.AlindiMi("dorduncu") ? 1 : 0);
        public static int GunlukMusteri(Ilerleme i) =>
            GunlukMusteri_ + (i.AlindiMi("tabela") ? 1 : 0) + (i.AlindiMi("defter") ? 1 : 0);

        public static int Bahsis(Ilerleme.Siparis s, Ilerleme i = null)
        {
            int ek = 0;
            if (i != null)
            {
                if (i.AlindiMi("kavanoz")) ek += Dukkan.KavanozBahsisi;
                if (i.AlindiMi("kurek") && s.Aceleci) ek += Dukkan.KurekBahsisi;
            }
            return (s.Aceleci ? AceleciBahsis : NormalBahsis) + ek;
        }

        public static Dictionary<string, object> Musteri(Ilerleme.Siparis s) => Musteriler[s.Musteri];
        public static string Ad(Ilerleme.Siparis s) => Dil.Tr((string)Musteri(s)["ad"]);
        public static string Cizim(Ilerleme.Siparis s) => (string)Musteri(s)["cizim"];
        public static string Istek(Ilerleme.Siparis s) =>
            Dil.Bicimle(Dil.Tr((string)Musteri(s)["soz"]), Dil.Tr(Bolumler.BilgiAl(s.Bolum).Ad));
        public static bool GunlukMu(Ilerleme.Siparis s) => s.Bolum == Bolumler.GunlukNo;

        public static float AceleciOlasiligi(int gun, bool tabela = false) =>
            Math.Min(O("ACELECI_ILK") + O("ACELECI_ARTIS") * (gun - 1), O("ACELECI_EN_COK")) + (tabela ? Dukkan.TabelaAceleci : 0f);

        public static bool GunBittiMi(Ilerleme i) => i.Gun["no"] > 0 && i.Siparisler.Count == 0 && i.Gun["kuyruk"] <= 0;
        public static int Bekleyen(Ilerleme i) => i.Siparisler.Count + Math.Max(i.Gun["kuyruk"], 0);

        public static void YeniGun(Ilerleme i, Zar zar)
        {
            var yeni = Ilerleme.BosGun();
            yeni["no"] = i.Gun["no"] + 1;
            yeni["kuyruk"] = GunlukMusteri(i);
            i.Gun = yeni;
            i.SonGidenBolumler.Clear();
            i.SonGidenMusteriler.Clear();
            i.Siparisler.Clear();
            TahtayiDoldur(i, zar);
        }

        /// <summary>Geçersiz siparişleri atar ve tezgâhta yer varsa kapıdaki sıradan müşteri alır.
        /// Hiç gün açılmadıysa ilk gün açılır. Tahta değiştiyse true.</summary>
        public static bool TahtayiDoldur(Ilerleme i, Zar zar)
        {
            if (i.Gun["no"] <= 0) { YeniGun(i, zar); return true; }
            bool degisti = false;
            int masa = Masa(i);
            var gecerli = new List<Ilerleme.Siparis>();
            foreach (var s in i.Siparisler)
            {
                int no = s.Bolum;
                bool bolumVar = no == Bolumler.GunlukNo || (no >= 1 && no <= Bolumler.Sayi && i.AcikMi(no));
                if (s.Yer >= 0 && s.Yer < masa && !gecerli.Any(g => g.Yer == s.Yer) && bolumVar
                    && s.Musteri < Musteriler.Count && !gecerli.Any(g => g.Bolum == no) && !gecerli.Any(g => g.Musteri == s.Musteri))
                    gecerli.Add(s);
                else degisti = true;
            }
            i.Siparisler = gecerli;
            var acik = Enumerable.Range(1, Bolumler.Sayi).Where(i.AcikMi).ToList();
            while (i.Gun["kuyruk"] > 0 && i.Siparisler.Count < Math.Min(masa, acik.Count))
            {
                i.Siparisler.Add(YeniSiparis(i, acik, zar));
                i.Gun["kuyruk"] -= 1;
                degisti = true;
            }
            return degisti;
        }

        static Ilerleme.Siparis YeniSiparis(Ilerleme i, List<int> acik, Zar zar)
        {
            var doluBolum = i.Siparisler.Select(s => s.Bolum).ToList();
            var doluMusteri = i.Siparisler.Select(s => s.Musteri).ToList();
            var doluYer = i.Siparisler.Select(s => s.Yer).ToList();
            var bolumler = acik.Where(no => !doluBolum.Contains(no)).ToList();
            var musteriler = Enumerable.Range(0, Musteriler.Count).Where(m => !doluMusteri.Contains(m)).ToList();
            if (i.SonGidenBolumler.Count + i.SonGidenMusteriler.Count > 0)
            {
                var baskaB = bolumler.Where(no => !i.SonGidenBolumler.Contains(no)).ToList();
                var baskaM = musteriler.Where(m => !i.SonGidenMusteriler.Contains(m)).ToList();
                if (baskaB.Count > 0) bolumler = baskaB;
                if (baskaM.Count > 0) musteriler = baskaM;
            }
            int sonMutfak = bolumler.Max(n => Bolumler.Liste[n - 1].Mutfak);
            var yeniler = bolumler.Where(n => Bolumler.Liste[n - 1].Mutfak == sonMutfak).ToList();
            if (yeniler.Count < bolumler.Count && zar.Ondalik() < O("YENI_PIZZA_OLASILIGI")) bolumler = yeniler;
            int no_ = bolumler[zar.Aralik(0, bolumler.Count - 1)];
            if (i.Gun["gunluk"] == 0 && acik.Count >= GunlukSiparisAcik && !doluBolum.Contains(Bolumler.GunlukNo)
                && (i.Gun["kuyruk"] <= 1 || zar.Ondalik() < O("GUNLUK_SIPARIS_OLASILIGI")))
            {
                no_ = Bolumler.GunlukNo;
                i.Gun["gunluk"] = 1;
            }
            bool aceleci = i.BittiMi(no_) && zar.Ondalik() < AceleciOlasiligi(i.Gun["no"], i.AlindiMi("tabela"));
            int kim = musteriler[zar.Aralik(0, musteriler.Count - 1)];
            int sabir = Json.Tam(Musteriler[kim]["sabir"]) + zar.Aralik(-1, 1) * SabirSapmasi;
            if (i.AlindiMi("tabure")) sabir += Dukkan.TabureSabri;
            return new Ilerleme.Siparis
            {
                Musteri = kim, Bolum = no_, Aceleci = aceleci,
                Yer = Enumerable.Range(0, Masa(i)).First(y => !doluYer.Contains(y)),
                Sabir = sabir, Bekledi = 0, EkHamle = i.AlindiMi("usta") ? Dukkan.UstaHamlesi : 0, Yeni = true,
            };
        }

        public class Teslim
        {
            public int Bahsis;
            public bool UstaIsi;
            public List<string> Gidenler = new List<string>();
        }

        /// <summary>Siparişi teslim eder. Sınır aşıldıysa ya da sipariş yoksa hiçbir şey değişmez, bahşiş 0.</summary>
        public static Teslim TeslimEt(Ilerleme i, int sira, int hamle, Zar zar)
        {
            if (sira < 0 || sira >= i.Siparisler.Count || hamle > Sinir(i.Siparisler[sira])) return new Teslim();
            var s = i.Siparisler[sira];
            int kazanc = Bahsis(s, i);
            bool usta = hamle <= Bolumler.BilgiAl(s.Bolum).EnKisa;
            if (usta) { kazanc += UstaIsiBahsisi; i.UstaIsi += 1; }
            i.Bahsis += kazanc;
            i.TeslimSayisi += 1;
            i.Gun["teslim"] += 1;
            i.Gun["bahsis"] += kazanc;
            return new Teslim { Bahsis = kazanc, UstaIsi = usta, Gidenler = SiparisBitti(i, sira, Dakika(hamle, i), zar) };
        }

        /// <summary>Müşteri hamle sınırı dolduğu için kaçar; sabrı bitip gidenlerin adlarını döndürür.</summary>
        public static List<string> Kacir(Ilerleme i, int sira, Zar zar)
        {
            if (sira < 0 || sira >= i.Siparisler.Count) return new List<string>();
            i.Gun["kacan"] += 1;
            return SiparisBitti(i, sira, Dakika(Sinir(i.Siparisler[sira]), i), zar);
        }

        static List<string> SiparisBitti(Ilerleme i, int sira, int gecen, Zar zar)
        {
            var giden = i.Siparisler[sira];
            i.Siparisler.RemoveAt(sira);
            var sabriBiten = new List<Ilerleme.Siparis>();
            foreach (var s in i.Siparisler)
            {
                s.Bekledi += gecen;
                if (s.Bekledi >= s.Sabir) sabriBiten.Add(s);
            }
            foreach (var s in sabriBiten) { i.Siparisler.Remove(s); i.Gun["kacan"] += 1; }
            var gidenler = new List<Ilerleme.Siparis> { giden };
            gidenler.AddRange(sabriBiten);
            i.SonGidenBolumler = gidenler.Select(s => s.Bolum).ToList();
            i.SonGidenMusteriler = gidenler.Select(s => s.Musteri).ToList();
            TahtayiDoldur(i, zar);
            return sabriBiten.Select(Ad).ToList();
        }
    }
}
