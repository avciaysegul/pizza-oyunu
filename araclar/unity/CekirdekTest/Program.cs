using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using TasFirin.Cekirdek;

namespace TasFirin.Test
{
    /// <summary>Unity'deki kural çekirdeğinin testleri (Godot'daki testler/test_*.gd'nin karşılıkları).
    /// Çalıştırma: dotnet run --project araclar/unity/CekirdekTest</summary>
    static class Program
    {
        static int _toplam, _kalan;
        static string _test = "";

        static void Dogru(bool kosul, string mesaj)
        {
            _toplam++;
            if (!kosul)
            {
                _kalan++;
                Console.Error.WriteLine($"  KALDI  {_test}: {mesaj}");
            }
        }

        static void Esit<T>(T bulunan, T beklenen, string mesaj) =>
            Dogru(EqualityComparer<T>.Default.Equals(bulunan, beklenen), $"{mesaj}: {bulunan} != {beklenen}");

        static int Main()
        {
            var kok = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "../../../../../.."));
            var veri = Path.Combine(kok, "Assets/Resources/Veri");
            Veri.Yukleyici = ad => File.ReadAllText(Path.Combine(veri, ad + ".json"));

            var testler = typeof(Program).GetMethods(System.Reflection.BindingFlags.Static | System.Reflection.BindingFlags.NonPublic)
                .Where(m => m.Name.StartsWith("Test_")).OrderBy(m => m.MetadataToken);
            foreach (var t in testler)
            {
                _test = t.Name.Substring(5);
                int once = _kalan;
                try { t.Invoke(null, null); }
                catch (Exception e)
                {
                    _kalan++;
                    _toplam++;
                    Console.Error.WriteLine($"  KALDI  {_test}: hata {e.InnerException ?? e}");
                }
                if (_kalan == once) Console.WriteLine($"  geçti  {_test}");
            }
            Console.WriteLine($"{_toplam} denetimden {_kalan} tanesi kaldı.");
            return _kalan == 0 ? 0 : 1;
        }

        static readonly Kare SAG = Kare.Sag, SOL = Kare.Sol, YUKARI = Kare.Yukari, ASAGI = Kare.Asagi;

        static Bolum Mutfak(int g, int y)
        {
            var b = new Bolum(g, y);
            for (int x = 0; x < g; x++) { b.DuvarEkle(new Kare(x, 0)); b.DuvarEkle(new Kare(x, y - 1)); }
            for (int j = 0; j < y; j++) { b.DuvarEkle(new Kare(0, j)); b.DuvarEkle(new Kare(g - 1, j)); }
            return b;
        }

        static Bolum Satir(string satir)
        {
            int g = satir.Length + 2;
            var metin = new string('#', g) + "\n#" + satir + "#\n#D" + new string('.', g - 4) + "F#\n" + new string('#', g);
            return Harita.Oku(metin, new List<string>());
        }

        static bool Oyna(Bolum b, string cozum)
        {
            foreach (char ok in cozum)
                if (b.HamleYap(Kare.Oktan(ok)) == Sonuc.Gecersiz) return false;
            return true;
        }

        // --- Bölümler ---

        static void Test_yuz_bolum_ve_on_dort_mutfak()
        {
            Esit(Bolumler.Sayi, 100, "bölüm sayısı");
            Esit(Bolumler.Mutfaklar.Count, 14, "mutfak sayısı");
            Esit(Bolumler.MutfakNotlari.Count, 14, "mutfak notu sayısı");
        }

        static void Test_haritalar_gecerli()
        {
            for (int no = 1; no <= Bolumler.Sayi; no++)
                Esit(Harita.Denetle(Bolumler.HaritaMetni(no)), "", $"{no}. bölüm");
        }

        static void Test_tarifteki_malzemeler_haritada_var()
        {
            for (int no = 1; no <= Bolumler.Sayi; no++)
            {
                var b = Bolumler.Yukle(no);
                var var_ = new HashSet<string>();
                foreach (var ad in b.Malzemeler.Values)
                {
                    var_.Add(ad);
                    foreach (var islem in Bolum.Islemler.Values)
                        if (islem.TryGetValue(ad, out var son)) var_.Add(son);
                }
                foreach (var ad in b.Tarif) Dogru(var_.Contains(ad), $"{no}. bölüm: {ad}");
            }
        }

        static void Test_her_bolum_kayitli_cozumle_en_kisa_yoldan_biter()
        {
            for (int no = 1; no <= Bolumler.Sayi; no++)
            {
                var b = Bolumler.Yukle(no);
                Dogru(Oyna(b, Bolumler.Cozum(no)), $"{no}. bölüm: çözümde geçersiz hamle yok");
                Dogru(b.Bitti, $"{no}. bölüm bitti");
                Esit(b.Hamle, Bolumler.BilgiAl(no).EnKisa, $"{no}. bölüm hamle sayısı");
                Esit(Bolumler.Yildiz(no, b.Hamle), 3, $"{no}. bölüm üç yıldız");
            }
        }

        static void Test_gunun_pizzasi_bolumleri_cozulur()
        {
            var liste = Json.Dizi(Veri.Al("gunluk", "LISTE")).Select(Bolumler.BilgiOku).ToList();
            Dogru(liste.Count >= 4, "havuzda bölüm var");
            for (int i = 0; i < liste.Count; i++)
            {
                var g = liste[i];
                var b = Harita.Oku(g.Harita, g.Tarif);
                Dogru(Oyna(b, g.Cozum) && b.Bitti, $"günlük {i}: çözüm biter");
                Esit(b.Hamle, g.EnKisa, $"günlük {i}: en kısa");
            }
        }

        static void Test_yildizlar()
        {
            int enKisa = Bolumler.BilgiAl(2).EnKisa;
            Esit(Bolumler.Yildiz(2, enKisa), 3, "en kısa");
            Esit(Bolumler.Yildiz(2, Bolumler.IkiYildizSiniri(2)), 2, "sınırda iki");
            Esit(Bolumler.Yildiz(2, Bolumler.IkiYildizSiniri(2) + 1), 1, "fazlası bir");
        }

        static void Test_katman_sirasinda_her_malzeme_var()
        {
            foreach (var ad in Bolumler.MalzemeAdlari.Keys) Dogru(Bolumler.KatmanSirasi.Contains(ad), ad);
        }

        static void Test_her_malzemenin_ve_istasyonun_cizimi_var()
        {
            var kok = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "../../../../../.."));
            var adlar = new List<string>(Bolumler.MalzemeAdlari.Keys);
            foreach (var islem in Bolum.Islemler.Values) adlar.AddRange(islem.Keys);
            adlar.AddRange(Bolumler.MalzemeAdlari.Keys.Select(a => "ustu_" + a));
            adlar.AddRange(Bolum.Islemler.Keys);
            foreach (var ad in adlar)
                Dogru(File.Exists(Path.Combine(kok, "Assets/Resources/Cizimler", ad + ".png")), ad + " çizimi");
        }

        static void Test_ceviriler()
        {
            var metinler = new List<string>();
            metinler.AddRange(Bolumler.Mutfaklar);
            metinler.AddRange(Bolumler.MutfakNotlari);
            metinler.AddRange(Bolumler.MalzemeAdlari.Values.Cast<string>());
            foreach (var t in Bolumler.MutfakTanitimlari.Values.Select(Json.Nesne))
            {
                metinler.Add((string)t["metin"]);
                metinler.AddRange(Json.Dizi(t["resimler"]).Select(r => (string)Json.Dizi(r)[1]));
            }
            foreach (var m in metinler) Dogru(Dil.CevirisiVarMi(m), $"\"{m}\" için İngilizce");
            Dil.Secili = "en";
            Esit(Bolumler.MalzemeAdi("misir"), "Corn", "malzeme adı");
            Dil.Secili = "tr";
            Esit(Bolumler.MalzemeAdi("misir"), "Mısır", "Türkçe");
        }

        // --- Kurallar ---

        static void Test_yurur_ve_hamle_sayilir()
        {
            var b = Mutfak(5, 5);
            b.Asci = new Kare(1, 1);
            Esit(b.HamleYap(SAG), Sonuc.Yurudu, "sonuç");
            Esit(b.Asci, new Kare(2, 1), "konum");
            Esit(b.Hamle, 1, "hamle");
            Esit(b.HamleYap(YUKARI), Sonuc.Gecersiz, "duvar");
            Esit(b.Hamle, 1, "duvar sayılmaz");
        }

        static void Test_malzeme_hamura_eklenir_yanlis_malzeme_bozar()
        {
            var b = Harita.Oku("#######\n#@s.D.#\n#....F#\n#######", new List<string> { "sos" });
            Esit(b.HamleYap(SAG), Sonuc.MalzemeItti, "itti");
            Esit(b.HamleYap(SAG), Sonuc.HamuraEkledi, "ekledi");
            Dogru(b.TarifTamamMi(), "tarif tamam");
            b = Harita.Oku("#######\n#@m.D.#\n#....F#\n#######", new List<string> { "sos" });
            b.HamleYap(SAG);
            Esit(b.HamleYap(SAG), Sonuc.PizzaBozuldu, "tarifte yok");
            Dogru(b.Bozuk, "bozuk");
        }

        static void Test_istasyonlar_isler()
        {
            var ornekler = new[] {
                ("P", "R", "peynir"), ("M", "B", "mantar"), ("N", "S", "sogan"), ("X", "V", "yumurta"),
                (")", "I", "kofte"), ("`", "I", "sosis"), ("=", "0", "sarimsak"), ("(", "V", "kiyma"),
                ("{", "R", "kasar"), ("}", "R", "cheddar"), ("|", "S", "midye") };
            foreach (var (ham, ist, son) in ornekler)
            {
                var b = Satir("@" + ham + ist + ".");
                Esit(b.HamleYap(SAG), Sonuc.Islendi, son);
                Dogru(b.Malzemeler.Count == 1 && b.Malzemeler[new Kare(3, 1)] == son, son + " istasyonda");
                Esit(b.Asci, new Kare(2, 1), son + ": aşçı malzemenin yerine geçer");
            }
            foreach (var satir in new[] { "@MR.", "@pR.", "@MI.", "@(I.", "@)0.", "@=I.", "@6I.", "@)V.", "@=B." })
                Esit(Satir(satir).HamleYap(SAG), Sonuc.Gecersiz, satir);
            foreach (var h in new[] { "R", "B", "S", "V", "I", "0", "C" })
                Esit(Satir("@" + h + ".").HamleYap(SAG), Sonuc.Gecersiz, h + ": istasyona yürünmez");
        }

        static void Test_cop_malzemeyi_yok_eder()
        {
            var b = Satir("@mC.");
            Esit(b.HamleYap(SAG), Sonuc.CopeAtildi, "çöp");
            Esit(b.Malzemeler.Count, 0, "yok oldu");
        }

        static void Test_yagli_zeminde_kayar()
        {
            var b = Harita.Oku("########\n#@s~~..#\n#D....F#\n########", new List<string>());
            Esit(b.HamleYap(SAG), Sonuc.Kaydi, "kaydı");
            Dogru(b.Malzemeler.ContainsKey(new Kare(6, 1)), "duvara kadar");
        }

        static void Test_kedi_yurur_ve_doner()
        {
            var b = Harita.Oku("#######\n#@....#\n#.K::.#\n#D...F#\n#######", new List<string>());
            Esit(b.KediKonumu(0), new Kare(2, 2), "başta");
            b.HamleYap(SAG);
            Esit(b.KediKonumu(0), new Kare(3, 2), "bir kare");
            b.HamleYap(SAG);
            b.HamleYap(SAG);
            Esit(b.KediKonumu(0), new Kare(3, 2), "uçta döndü");
        }

        static void Test_geri_al_ve_bastan_basla()
        {
            var b = Bolumler.Yukle(1);
            var bas = b.Anahtar();
            var c = Bolumler.Cozum(1);
            b.HamleYap(Kare.Oktan(c[0]));
            b.HamleYap(Kare.Oktan(c[1]));
            Dogru(b.GeriAl(), "geri alındı");
            Esit(b.Hamle, 1, "hamle düştü");
            Dogru(b.YenidenBasla(), "baştan");
            Esit(b.Anahtar(), bas, "başlangıçta");
            Dogru(!b.YenidenBasla(), "zaten baştaysa olmaz");
            Dogru(b.GeriAl(), "baştan başlamak geri alınır");
            Esit(b.Hamle, 1, "eski hâline döndü");
        }

        static void Test_firina_tarifsiz_hamur_girmez()
        {
            var b = Harita.Oku("######\n#@DF.#\n#s...#\n######", new List<string> { "sos" });
            Esit(b.HamleYap(SAG), Sonuc.Gecersiz, "tarif tamam değil");
            b = Harita.Oku("######\n#@DF.#\n#....#\n######", new List<string>());
            Esit(b.HamleYap(SAG), Sonuc.Pisti, "boş tarifle pişer");
            Dogru(b.Bitti, "bitti");
        }

        static void Test_harita_hatalari()
        {
            Dogru(Harita.Denetle("") != "", "boş");
            Dogru(Harita.Denetle("#@DF[#") != "", "bilinmeyen karakter");
            Dogru(Harita.Denetle("#@@DF#") != "", "iki aşçı");
            Dogru(Harita.Denetle("#@D#") != "", "fırın yok");
            Esit(Harita.Denetle("#@DFF#"), "", "iki fırın olur");
            Esit(Harita.Denetle("#######\n#@.D.F#\n#.sK:K#\n#######"), "bir kedi yolunda iki kedi var (3. satır)", "iki kedi");
        }

        static void Test_json_gidip_gelir()
        {
            var o = new Dictionary<string, object> { ["a"] = new List<object> { 1L, "ş\"\n", true, null }, ["b"] = 2.5 };
            var geri = Json.Nesne(Json.Oku(Json.Yaz(o)));
            Esit(Json.Yaz(geri), Json.Yaz(o), "aynı");
        }

        // --- İlerleme, Günün Pizzası, başarımlar, ipucu ---

        static void Test_ilerleme_kaydedilip_yuklenir()
        {
            var i = new Ilerleme();
            Dogru(i.AcikMi(1) && !i.AcikMi(2), "yalnız ilk bölüm açık");
            Dogru(i.BolumBitti(1, 20), "ilk bitiş rekor");
            Dogru(!i.BolumBitti(1, 25), "daha çok hamle rekor değil");
            Dogru(i.AcikMi(2), "ikinci açıldı");
            i.Bahsis = 7;
            i.Siparisler.Add(new Ilerleme.Siparis { Musteri = 2, Bolum = 5, Yer = 1, Aceleci = true });
            i.Say(1, "geri", 3);
            i.GunlukBitti("2026-12-15", 30);
            i.Alinanlar.Add("saksi");
            i.Depodakiler.Add("saksi");
            i.Kaydet();
            var j = new Ilerleme();
            j.Yukle();
            Esit(Json.Yaz(j.Sozluk()), Json.Yaz(i.Sozluk()), "aynı kayıt");
            Esit(j.EnIyi(1), 20, "en iyi");
            j.Sozlukten(Json.Oku("{\"surum\": 1, \"en_iyi\": {\"1\": 3}}"));
            Esit(j.EnIyi(1), -1, "eski sürüm yok sayılır");
            Kayit.Yaz(Ilerleme.Dosya, "bozuk"); j.Yukle(); Esit(j.EnIyi(1), -1, "bozuk dosya");
        }

        static void Test_ayarlar_sinirlanir()
        {
            var a = new Ayarlar();
            a.Sozlukten(Json.Oku("{\"muzik\": 3, \"efekt\": -1, \"dil\": \"de\", \"az_hareket\": true}"));
            Esit(a.Muzik, 1f, "müzik en çok 1");
            Esit(a.Efekt, 0f, "efekt en az 0");
            Esit(a.Dil, "tr", "bilinmeyen dil");
            Dogru(a.AzHareket, "az hareket");
        }

        static void Test_gunun_pizzasi_ve_seri()
        {
            Esit(Gunluk.Numara(Gunluk.Baslangic), 1, "ilk gün 1");
            Esit(Gunluk.Kaydir("2026-12-31", 1), "2027-01-01", "yıl dönümü");
            var a = Gunluk.Bolum("2026-12-15");
            var b = Gunluk.Bolum(Gunluk.Kaydir("2026-12-15", Gunluk.Liste.Count));
            Esit(a.Ad, b.Ad, "havuz döner");
            Esit(Gunluk.Bolum("2000-01-01").Mutfak, 0, "eski tarih de olur");
            var r = new Dictionary<string, int> { ["2026-12-13"] = 5, ["2026-12-14"] = 5, ["2026-12-15"] = 5 };
            Esit(Gunluk.Seri(r, "2026-12-15"), 3, "bugün dahil");
            Esit(Gunluk.Seri(r, "2026-12-16"), 3, "bugün oynanmadıysa dünden");
            Esit(Gunluk.Seri(r, "2026-12-17"), 0, "seri koptu");
            Esit(Gunluk.SeriBahsisi(1000), Gunluk.SeriBahsisiTek * Gunluk.SeriTavani, "tavan");
            Dogru(Gunluk.PaylasimMetni("2026-12-15", "X", 10, 8, 2, 3).Contains(Gunluk.Adres), "paylaşımda adres");
        }

        static void Test_basarimlar()
        {
            var i = new Ilerleme();
            Esit(Basarimlar.Guncelle(i, "2026-12-15").Count, 0, "boşta yok");
            for (int no = 1; no <= 10; no++) i.BolumBitti(no, Bolumler.BilgiAl(no).EnKisa);
            var yeni = Basarimlar.Guncelle(i, "2026-12-15");
            Dogru(yeni.Contains("ilk_pizza") && yeni.Contains("on_bolum") && yeni.Contains("uc_yildiz_10") && yeni.Contains("ipucusuz"), string.Join(",", yeni));
            Esit(Basarimlar.Guncelle(i, "2026-12-15").Count, 0, "ikinci kez yok");
            Esit(Basarimlar.Liste.Count, 13, "13 başarım");
        }

        static void Test_ipucu()
        {
            var b = Bolumler.Yukle(8);
            var c = Bolumler.Cozum(8);
            Esit(Ipucu.Bul(8, b).Yon, (Kare?)Kare.Oktan(c[0]), "ilk hamle");
            b.HamleYap(Kare.Oktan(c[0]));
            Esit(Ipucu.Bul(8, b).Yon, (Kare?)Kare.Oktan(c[1]), "ikinci hamle");
            foreach (var y in Kare.Yonler)
            {
                var d = Bolumler.Yukle(8);
                d.HamleYap(Kare.Oktan(c[0]));
                if (d.HamleYap(y) == Sonuc.Gecersiz || Ipucu.Bul(8, d).Yon != null) continue;
                var ip = Ipucu.Bul(8, d);
                Dogru(ip.Geri >= 1 || ip.Bastan, "yoldan çıkınca geri");
            }
        }

        static void Test_istatistik()
        {
            var i = new Ilerleme();
            i.Say(3, "sure", 75);
            i.Say(4, "sure", 10);
            Esit(string.Join(",", Istatistik.EnZorlar(i)), "3,4", "en zorlar");
            Esit(Istatistik.SureMetni(40), "40 sn", "saniye");
            Esit(Istatistik.SureMetni(4000), "1 sa 6 dk", "saat");
            Esit(Istatistik.Csv(i).Split('\n').Length, 101, "satır");
        }

        // --- Siparişler ve dükkân ---

        static Ilerleme Biten(int n)
        {
            var i = new Ilerleme();
            for (int no = 1; no <= n; no++) i.BolumBitti(no, Bolumler.BilgiAl(no).EnKisa);
            return i;
        }

        static Ilerleme Acilmis(int bitenler = 6, int tohum = 1)
        {
            var i = Biten(bitenler);
            Siparisler.TahtayiDoldur(i, new Zar(tohum));
            return i;
        }

        static void Test_ilk_gun_acilir()
        {
            var i = Biten(5);
            Dogru(Siparisler.TahtayiDoldur(i, new Zar(1)), "tahta değişti");
            Esit(i.Gun["no"], 1, "1. gün");
            Esit(i.Siparisler.Count, Siparisler.Masa_, "tezgâh dolu");
            Esit(Siparisler.Bekleyen(i), Siparisler.GunlukMusteri_, "bütün müşteriler");
            foreach (var s in i.Siparisler)
            {
                Dogru(Math.Abs(s.Sabir - Json.Tam(Siparisler.Musteri(s)["sabir"])) <= Siparisler.SabirSapmasi, "kendi sabrı");
                Esit(Siparisler.Hal(s), "mutlu", "mutlu gelir");
                Dogru(s.Yeni, "yeni");
            }
            Dogru(!Siparisler.TahtayiDoldur(i, new Zar(2)), "dolu tahtaya dokunulmaz");
        }

        static void Test_tek_bolum_acikken_tek_musteri()
        {
            var i = Biten(0);
            Siparisler.TahtayiDoldur(i, new Zar(1));
            Esit(i.Siparisler.Count, 1, "tek müşteri");
            Esit(i.Siparisler[0].Bolum, 1, "1. bölüm");
            Dogru(!i.Siparisler[0].Aceleci, "aceleci yok");
        }

        static void Test_ayni_bolum_musteri_ve_yer_tekrarlanmaz()
        {
            for (int t = 0; t < 30; t++)
            {
                var i = Acilmis(4, t);
                Esit(i.Siparisler.Select(s => s.Bolum).Distinct().Count(), Siparisler.Masa_, $"bölümler ({t})");
                Esit(i.Siparisler.Select(s => s.Musteri).Distinct().Count(), Siparisler.Masa_, $"müşteriler ({t})");
                Esit(i.Siparisler.Select(s => s.Yer).Distinct().Count(), Siparisler.Masa_, $"yerler ({t})");
                foreach (var s in i.Siparisler) Dogru(Siparisler.GunlukMu(s) || i.AcikMi(s.Bolum), "açık bölüm");
            }
        }

        static void Test_hamle_siniri_ve_hal()
        {
            int enKisa = Bolumler.BilgiAl(2).EnKisa;
            Esit(Siparisler.Sinir(new Ilerleme.Siparis { Bolum = 2 }), Bolumler.IkiYildizSiniri(2), "normal");
            Esit(Siparisler.Sinir(new Ilerleme.Siparis { Bolum = 2, Aceleci = true }), enKisa + (int)Math.Ceiling(enKisa / 10.0), "aceleci");
            Esit(Siparisler.Dakika(41), 21, "yarım dakika");
            var s = new Ilerleme.Siparis { Sabir = 60, Bekledi = 39 };
            Esit(Siparisler.Hal(s), "mutlu", "39");
            s.Bekledi = 40; Esit(Siparisler.Hal(s), "sikkin", "40");
            s.Bekledi = 50; Esit(Siparisler.Hal(s), "kizgin", "50");
            Esit(Siparisler.Kalan(s), 10, "kalan");
            Dogru(Siparisler.AceleciOlasiligi(1) < Siparisler.AceleciOlasiligi(4), "artar");
        }

        static void Test_teslim_ve_sabir()
        {
            var i = Acilmis();
            var teslim = i.Siparisler[1];
            var digerleri = new[] { i.Siparisler[0], i.Siparisler[2] };
            foreach (var d in digerleri) d.Sabir = 200;
            int sinir = Siparisler.Sinir(teslim);
            Esit(Siparisler.TeslimEt(i, 1, sinir + 1, new Zar(1)).Bahsis, 0, "sınır aşıldı");
            Esit(i.Siparisler[1], teslim, "yerinde");
            var sonuc = Siparisler.TeslimEt(i, 1, sinir, new Zar(1));
            Esit(sonuc.Bahsis, Siparisler.Bahsis(teslim), "tam sınırda");
            Esit(i.Bahsis, sonuc.Bahsis, "eklendi");
            Dogru(!i.Siparisler.Contains(teslim), "çıktı");
            foreach (var d in digerleri) Esit(d.Bekledi, Siparisler.Dakika(sinir), "beklediler");
            Esit(i.Siparisler.Count, Siparisler.Masa_, "yeni müşteri");
            var gelen = i.Siparisler.First(x => !digerleri.Contains(x));
            Esit(gelen.Yer, teslim.Yer, "boşalan yer");
            Dogru(gelen.Bolum != teslim.Bolum, "az önceki pizza değil");
        }

        static void Test_sabri_biten_gider()
        {
            var i = Acilmis();
            i.Siparisler[0].Bekledi = i.Siparisler[0].Sabir - 1;
            i.Siparisler[2].Sabir = 200;
            var sabirsiz = i.Siparisler[0];
            var sonuc = Siparisler.TeslimEt(i, 1, 1, new Zar(1));
            Esit(string.Join(",", sonuc.Gidenler), Siparisler.Ad(sabirsiz), "gitti");
            Esit(i.Gun["kacan"], 1, "kaçan");
            Esit(i.Siparisler.Count, Siparisler.Masa_, "iki yere müşteri");
            Esit(i.Gun["kuyruk"], 0, "sıra bitti");
        }

        static void Test_gun_biter_ve_yeni_gun_baslar()
        {
            var i = Acilmis();
            foreach (var s in i.Siparisler) s.Sabir = 500;
            int n = 0;
            while (i.Siparisler.Count > 0 && n < 20) { Siparisler.TeslimEt(i, 0, 1, new Zar(n)); n++; }
            Dogru(Siparisler.GunBittiMi(i), "bitti");
            Esit(i.Gun["teslim"] + i.Gun["kacan"], Siparisler.GunlukMusteri_, "hepsi");
            Dogru(!Siparisler.TahtayiDoldur(i, new Zar(1)), "kendiliğinden gelmez");
            Siparisler.YeniGun(i, new Zar(1));
            Esit(i.Gun["no"], 2, "2. gün");
            Esit(Siparisler.Bekleyen(i), Siparisler.GunlukMusteri_, "yeni müşteriler");
        }

        static void Test_her_gun_bir_musteri_gunun_pizzasini_ister()
        {
            for (int t = 0; t < 10; t++)
            {
                var i = Acilmis(6, t);
                bool vardi = i.Siparisler.Any(Siparisler.GunlukMu);
                foreach (var s in i.Siparisler) s.Sabir = 500;
                int n = 0;
                while (i.Siparisler.Count > 0 && n < 20)
                {
                    vardi |= i.Siparisler.Any(Siparisler.GunlukMu);
                    Siparisler.TeslimEt(i, 0, 1, new Zar(n + t * 50));
                    n++;
                }
                Dogru(vardi, $"tohum {t}");
                Esit(i.Gun["gunluk"], 1, "işaretlendi");
            }
            var az = Acilmis(1);
            Dogru(!az.Siparisler.Any(Siparisler.GunlukMu), "az bölümle istenmez");
        }

        static void Test_siparis_kaydi_gidip_gelir()
        {
            var i = Acilmis();
            i.Kaydet();
            var j = new Ilerleme();
            j.Yukle();
            Esit(Json.Yaz(j.Sozluk()), Json.Yaz(i.Sozluk()), "aynı");
        }

        static void Test_dukkan()
        {
            Esit(Dukkan.Urunler.Count, 43, "43 ürün");
            Esit(Dukkan.Urunler.Select(u => (string)u["id"]).Distinct().Count(), 43, "kimlikler tek");
            foreach (var u in Dukkan.Urunler) Dogru(Dukkan.Sayfalar.Contains((string)u["tur"]), (string)u["id"]);
            var i = Acilmis();
            Dogru(!Dukkan.SatinAl(i, "tabure"), "para yok");
            i.Bahsis = 1000;
            var sabirlar = i.Siparisler.Select(s => s.Sabir).ToList();
            Dogru(Dukkan.SatinAl(i, "tabure"), "alındı");
            Esit(i.Bahsis, 1000 - Dukkan.Fiyat("tabure"), "ödendi");
            Esit(i.Siparisler[0].Sabir, sabirlar[0] + Dukkan.TabureSabri, "sabır arttı");
            Dogru(!Dukkan.SatinAl(i, "tabure"), "iki kez alınmaz");
            Dogru(Dukkan.SatinAl(i, "usta"), "usta");
            Esit(i.Siparisler[0].EkHamle, Dukkan.UstaHamlesi, "ek hamle");
            Dogru(Dukkan.SatinAl(i, "saksi") && Dukkan.YerindeMi(i, "saksi"), "süs yerinde");
            Dogru(!Dukkan.SusDegistir(i, "saksi") && !Dukkan.YerindeMi(i, "saksi"), "depoya");
            Dogru(Dukkan.SusDegistir(i, "saksi"), "yerine");
            Dogru(!Dukkan.AlinabilirMi(i, "kupa_bronz"), "yıldız yetmez");
            var hepsi = Biten(Bolumler.Sayi);
            Esit(Dukkan.ToplamYildiz(hepsi), 300, "300 yıldız");
            Dogru(Dukkan.AlinabilirMi(hepsi, "diploma"), "diploma");
            Dogru(Dukkan.SatinAl(i, "dorduncu"), "dördüncü");
            Siparisler.TahtayiDoldur(i, new Zar(3));
            Esit(i.Siparisler.Count, 4, "dört müşteri");
        }
    }
}
