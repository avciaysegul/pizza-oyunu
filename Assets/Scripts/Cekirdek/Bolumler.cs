using System;
using System.Collections.Generic;
using System.Linq;

namespace TasFirin.Cekirdek
{
    /// <summary>Kitaptaki 100 bölüm, 14 mutfak ve malzeme adları (bolumler.json).</summary>
    public static class Bolumler
    {
        public const int GunlukNo = 1000;
        public const int OzelNo = 1001;

        public class Bilgi
        {
            public int Mutfak;
            public string Ad;
            public List<string> Tarif;
            public int EnKisa;
            public List<string> Harita;
            public string Cozum = "";
            /// <summary>Özel bölümde oyuncunun en iyisi (0: henüz yok).</summary>
            public int EnIyi;
        }

        /// <summary>Düzenleyiciden oynanan özel bölüm (OzelNo).</summary>
        public static Bilgi Ozel;
        /// <summary>Bugünün bölümünü veren işlev (Gunluk); GunlukNo için kullanılır.</summary>
        public static Func<Bilgi> Gunluk = () => TasFirin.Cekirdek.Gunluk.Bolum();

        static List<Bilgi> _liste;

        public static List<Bilgi> Liste => _liste ?? (_liste = Json.Dizi(Veri.Al("bolumler", "LISTE")).Select(BilgiOku).ToList());

        public static Bilgi BilgiOku(object o)
        {
            var d = Json.Nesne(o);
            return new Bilgi
            {
                Mutfak = d.TryGetValue("mutfak", out var m) ? Json.Tam(m) : 0,
                Ad = (string)d["ad"],
                Tarif = Json.Metinler(d["tarif"]),
                EnKisa = Json.Tam(d["en_kisa"]),
                Harita = Json.Metinler(d["harita"]),
                Cozum = d.TryGetValue("cozum", out var c) ? (string)c : "",
            };
        }

        public static List<string> Mutfaklar => Json.Metinler(Veri.Al("bolumler", "MUTFAKLAR"));
        public static List<string> MutfakNotlari => Json.Metinler(Veri.Al("bolumler", "MUTFAK_NOTLARI"));
        public static Dictionary<string, object> MalzemeAdlari => Json.Nesne(Veri.Al("bolumler", "MALZEME_ADLARI"));
        public static List<string> KatmanSirasi => Json.Metinler(Veri.Al("bolumler", "KATMAN_SIRASI"));
        public static Dictionary<string, object> Etiketler => Json.Nesne(Veri.Al("bolumler", "ETIKETLER"));
        public static Dictionary<string, object> MutfakTanitimlari => Json.Nesne(Veri.Al("bolumler", "MUTFAK_TANITIMLARI"));

        public static int Sayi => Liste.Count;

        /// <summary>no: 1..Sayi, GunlukNo ya da OzelNo.</summary>
        public static Bilgi BilgiAl(int no)
        {
            if (no == GunlukNo) return Gunluk();
            if (no == OzelNo) return Ozel;
            return Liste[no - 1];
        }

        public static string BolumAdi(int no)
        {
            if (no == GunlukNo) return Dil.Bicimle(Dil.Tr("Günün Pizzası: %s"), Dil.Tr(BilgiAl(no).Ad));
            if (no == OzelNo) return Ozel.Ad;
            return Dil.Tr(BilgiAl(no).Ad);
        }

        public static string MutfakAdi(int mutfak) => Dil.Tr(Mutfaklar[mutfak - 1]);
        public static string MutfakNotu(int mutfak) => Dil.Tr(MutfakNotlari[mutfak - 1]);

        public static string MalzemeAdi(string ad) =>
            Dil.Tr(MalzemeAdlari.TryGetValue(ad, out var t) ? (string)t : char.ToUpper(ad[0]) + ad.Substring(1));

        public static string HaritaMetni(int no) => string.Join("\n", BilgiAl(no).Harita);
        public static string Cozum(int no) => BilgiAl(no).Cozum ?? "";
        public static Bolum Yukle(int no) => Harita.Oku(HaritaMetni(no), BilgiAl(no).Tarif);

        /// <summary>Haritada geçen araçlar ve engeller, ETIKETLER sırasıyla: ör. ["rende", "çöp"].</summary>
        public static List<string> EtiketListesi(int no)
        {
            var metin = HaritaMetni(no);
            return Etiketler.Where(kv => metin.Contains(kv.Key)).Select(kv => (string)kv.Value).ToList();
        }

        /// <summary>Pişmiş pizzanın üstündeki malzeme çizimleri (sos en altta).</summary>
        public static List<string> PizzaKatmanlari(IEnumerable<string> malzemeler, IEnumerable<string> tarif)
        {
            var m = new HashSet<string>(malzemeler);
            var liste = new List<string>();
            foreach (var ad in KatmanSirasi)
                if (m.Contains(ad))
                    liste.Add(ad == "sos" ? (tarif.Contains("mayonez") ? "ustu_sos_zikzak" : "ustu_sos") : "ustu_" + ad);
            return liste;
        }

        /// <summary>Bu bölüm bir mutfağın ilk bölümüyse o mutfağın tanıtımı; değilse null.</summary>
        public static Dictionary<string, object> Tanitim(int no)
        {
            if (no < 1 || no > Sayi) return null;
            int mutfak = Liste[no - 1].Mutfak;
            if (no > 1 && Liste[no - 2].Mutfak == mutfak) return null;
            return MutfakTanitimlari.TryGetValue(mutfak.ToString(), out var t) ? Json.Nesne(t) : null;
        }

        /// <summary>Bölüm sonunda verilen yıldız (1-3). En kısa çözüm kadar hamle 3 yıldız; en kısa çözümün
        /// yarısından (yukarı yuvarlanır) fazla olmayan fazlalık 2 yıldız; daha fazlası 1 yıldız.</summary>
        public static int Yildiz(int no, int hamle)
        {
            if (hamle <= BilgiAl(no).EnKisa) return 3;
            if (hamle <= IkiYildizSiniri(no)) return 2;
            return 1;
        }

        public static int IkiYildizSiniri(int no)
        {
            int enKisa = BilgiAl(no).EnKisa;
            return enKisa + (enKisa + 1) / 2;
        }
    }
}
