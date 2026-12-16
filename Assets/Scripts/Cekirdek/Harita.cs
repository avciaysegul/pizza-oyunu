using System.Collections.Generic;
using System.Linq;

namespace TasFirin.Cekirdek
{
    /// <summary>
    /// Bölüm haritalarını okur. Her karakter bir kare:
    ///   # duvar   . boş zemin   @ aşçı   D hamur   F fırın   ~ yağlı zemin   K kedi   : kedinin yolu
    ///   küçük harfler ve işaretler işlenmiş malzemeler (s sos, p peynir ...), büyük harfler ve bazı
    ///   işaretler işlenmemiş malzemeler (P blok peynir ...); R rende, B bıçak, S soyacak, V tava,
    ///   I ızgara, 0 havan, C çöp kutusu. Kedinin karesi ve ona bağlı : kareleri dallanmayan bir yol olmalı.
    /// </summary>
    public static class Harita
    {
        public static readonly Dictionary<char, string> Malzemeler = new Dictionary<char, string>
        {
            ['s'] = "sos",
            ['y'] = "mayonez",
            ['p'] = "peynir",
            ['m'] = "mantar",
            ['u'] = "sucuk",
            ['P'] = "blok_peynir",
            ['M'] = "butun_mantar",
            ['U'] = "butun_sucuk",
            ['z'] = "zeytin",
            ['b'] = "biber",
            ['t'] = "domates",
            ['i'] = "misir",
            ['l'] = "feslegen",
            ['Z'] = "butun_zeytin",
            ['G'] = "butun_biber",
            ['T'] = "butun_domates",
            ['v'] = "pesto",
            ['x'] = "bbq",
            ['w'] = "parmesan",
            ['g'] = "gorgonzola",
            ['3'] = "beyaz_peynir",
            ['e'] = "salam",
            ['j'] = "jambon",
            ['a'] = "tavuk",
            ['o'] = "ton",
            ['k'] = "karides",
            ['c'] = "kavurma",
            ['f'] = "pastirma",
            ['n'] = "sogan",
            ['h'] = "ananas",
            ['r'] = "roka",
            ['q'] = "jalapeno",
            ['d'] = "ispanak",
            ['4'] = "yumurta",
            ['1'] = "patlican",
            ['2'] = "enginar",
            ['W'] = "blok_parmesan",
            ['Y'] = "blok_beyaz_peynir",
            ['E'] = "butun_salam",
            ['Q'] = "butun_jalapeno",
            ['L'] = "butun_patlican",
            ['O'] = "butun_enginar",
            ['N'] = "butun_sogan",
            ['H'] = "butun_ananas",
            ['J'] = "butun_karides",
            ['X'] = "butun_yumurta",
            ['A'] = "butun_tavuk",
            ['5'] = "kiyma",
            ['6'] = "kofte",
            ['7'] = "sosis",
            ['8'] = "hindi",
            ['9'] = "pepperoni",
            ['!'] = "kasar",
            ['$'] = "cheddar",
            ['%'] = "bufala",
            ['&'] = "ricotta",
            ['*'] = "kabak",
            ['+'] = "brokoli",
            ['-'] = "kurudomates",
            ['/'] = "kozbiber",
            [';'] = "sarimsak",
            ['<'] = "kirmizisogan",
            ['>'] = "somon",
            ['?'] = "kalamar",
            ['^'] = "midye",
            ['_'] = "ancuez",
            ['{'] = "blok_kasar",
            ['}'] = "blok_cheddar",
            ['|'] = "butun_midye",
            ['('] = "cig_kiyma",
            [')'] = "cig_kofte",
            ['`'] = "cig_sosis",
            ['='] = "butun_sarimsak"
        };

        public static readonly Dictionary<char, string> Istasyonlar = new Dictionary<char, string>
        {
            ['R'] = Bolum.Rende, ['B'] = Bolum.Bicak, ['S'] = Bolum.Soyacak, ['V'] = Bolum.Tava,
            ['I'] = Bolum.IzgaraIst, ['0'] = Bolum.Havan, ['C'] = Bolum.Cop,
        };

        public class KediBilgisi
        {
            public List<Kare> Yol;
            public int Sira;
        }

        /// <summary>Haritada bir sorun varsa açıklaması, yoksa "".</summary>
        public static string Denetle(string metin)
        {
            var satirlar = Satirlar(metin);
            if (satirlar.Count == 0) return "harita boş";
            var sayilar = new Dictionary<char, int> { ['@'] = 0, ['D'] = 0, ['F'] = 0 };
            for (int y = 0; y < satirlar.Count; y++)
                for (int x = 0; x < satirlar[y].Length; x++)
                {
                    char c = satirlar[y][x];
                    if (sayilar.ContainsKey(c)) sayilar[c]++;
                    else if ("#.~K:".IndexOf(c) < 0 && !Malzemeler.ContainsKey(c) && !Istasyonlar.ContainsKey(c))
                        return $"bilinmeyen karakter '{c}' ({y + 1}. satır, {x + 1}. sütun)";
                }
            if (sayilar['@'] != 1) return $"tam bir aşçı (@) olmalı, {sayilar['@']} tane var";
            if (sayilar['D'] != 1) return $"tam bir hamur (D) olmalı, {sayilar['D']} tane var";
            if (sayilar['F'] == 0) return "fırın (F) yok";
            Kediler(satirlar, out var hata);
            return hata;
        }

        /// <summary>Haritayı bölüme çevirir. Haritanın Denetle ile geçerli olduğu varsayılır.</summary>
        public static Bolum Oku(string metin, IEnumerable<string> tarif)
        {
            var satirlar = Satirlar(metin);
            int genislik = satirlar.Count == 0 ? 0 : satirlar.Max(s => s.Length);
            var bolum = new Bolum(genislik, satirlar.Count);
            bolum.Tarif = tarif.ToList();
            for (int y = 0; y < satirlar.Count; y++)
                for (int x = 0; x < genislik; x++)
                {
                    var kare = new Kare(x, y);
                    char c = x < satirlar[y].Length ? satirlar[y][x] : '#';
                    switch (c)
                    {
                        case '#': bolum.DuvarEkle(kare); break;
                        case '@': bolum.Asci = kare; break;
                        case 'D': bolum.Hamur = kare; break;
                        case 'F': bolum.FirinEkle(kare); break;
                        case '~': bolum.YagliEkle(kare); break;
                        default:
                            if (Malzemeler.TryGetValue(c, out var ad)) bolum.MalzemeEkle(kare, ad);
                            else if (Istasyonlar.TryGetValue(c, out var tur)) bolum.IstasyonEkle(kare, tur);
                            break;
                    }
                }
            foreach (var kedi in Kediler(satirlar, out _))
            {
                int sira = kedi.Sira;
                bolum.KediEkle(kedi.Yol, sira, sira == kedi.Yol.Count - 1 && sira > 0 ? -1 : 1);
            }
            return bolum;
        }

        public static Bolum Oku(IEnumerable<string> satirlar, IEnumerable<string> tarif) => Oku(string.Join("\n", satirlar), tarif);

        /// <summary>Kedileri ve yollarını bulur. Yol okuma sırasında (yukarıdan aşağı, soldan sağa) ilk
        /// gelen ucundan başlar. Hata varsa boş liste ve hata metni döner.</summary>
        static List<KediBilgisi> Kediler(List<string> satirlar, out string hata)
        {
            hata = "";
            var yolKareleri = new HashSet<Kare>();
            for (int y = 0; y < satirlar.Count; y++)
                for (int x = 0; x < satirlar[y].Length; x++)
                    if (satirlar[y][x] == 'K' || satirlar[y][x] == ':') yolKareleri.Add(new Kare(x, y));
            var sonuc = new List<KediBilgisi>();
            var gorulen = new HashSet<Kare>();
            for (int y = 0; y < satirlar.Count; y++)
                for (int x = 0; x < satirlar[y].Length; x++)
                {
                    var bas = new Kare(x, y);
                    if (!yolKareleri.Contains(bas) || gorulen.Contains(bas)) continue;
                    var parca = new List<Kare> { bas };
                    gorulen.Add(bas);
                    for (int i = 0; i < parca.Count; i++)
                        foreach (var k in Komsular(parca[i], yolKareleri))
                            if (gorulen.Add(k)) parca.Add(k);
                    var uclar = new List<Kare>();
                    foreach (var k in parca)
                    {
                        int n = Komsular(k, yolKareleri).Count;
                        if (n > 2) { hata = $"kedi yolu dallanıyor ({k.Y + 1}. satır, {k.X + 1}. sütun)"; return new List<KediBilgisi>(); }
                        if (n <= 1) uclar.Add(k);
                    }
                    if (uclar.Count == 0) { hata = $"kedi yolu kapalı bir halka ({bas.Y + 1}. satır)"; return new List<KediBilgisi>(); }
                    uclar.Sort();
                    var yol = new List<Kare> { uclar[0] };
                    while (yol.Count < parca.Count)
                        foreach (var k in Komsular(yol[yol.Count - 1], yolKareleri))
                            if (!yol.Contains(k)) { yol.Add(k); break; }
                    int kediSirasi = -1;
                    for (int j = 0; j < yol.Count; j++)
                        if (satirlar[yol[j].Y][yol[j].X] == 'K')
                        {
                            if (kediSirasi != -1) { hata = $"bir kedi yolunda iki kedi var ({yol[j].Y + 1}. satır)"; return new List<KediBilgisi>(); }
                            kediSirasi = j;
                        }
                    if (kediSirasi == -1) { hata = $"kedisiz kedi yolu ({bas.Y + 1}. satır)"; return new List<KediBilgisi>(); }
                    sonuc.Add(new KediBilgisi { Yol = yol, Sira = kediSirasi });
                }
            return sonuc;
        }

        static List<Kare> Komsular(Kare kare, HashSet<Kare> kareler)
        {
            var sonuc = new List<Kare>();
            foreach (var yon in Kare.Yonler)
                if (kareler.Contains(kare + yon)) sonuc.Add(kare + yon);
            return sonuc;
        }

        /// <summary>Baştaki ve sondaki boş satırları atar; satır sonlarındaki boşlukları ve \r'leri kırpar.</summary>
        public static List<string> Satirlar(string metin)
        {
            var sonuc = metin.Replace("\r", "").Split('\n').Select(s => s.TrimEnd()).ToList();
            while (sonuc.Count > 0 && sonuc[0] == "") sonuc.RemoveAt(0);
            while (sonuc.Count > 0 && sonuc[sonuc.Count - 1] == "") sonuc.RemoveAt(sonuc.Count - 1);
            return sonuc;
        }
    }
}
