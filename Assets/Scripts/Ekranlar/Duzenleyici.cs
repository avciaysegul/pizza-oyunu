using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Bölüm düzenleyici (Godot'daki betikler/duzenleyici.gd): oyuncu kendi mutfağını çizer, pişirip dener,
    /// bağlantısını arkadaşına gönderir. Solda ızgara, sağda malzeme paleti. Sol tık seçili şeyi koyar
    /// (sürükleyerek boyanır), sağ tık kareyi boş zemine çevirir. Aşçı ve hamur tek olur. Tarif haritadaki
    /// malzemelerden çıkar. Geri al (Ctrl+Z) son fırça darbesini, temizlemeyi ya da boyut değişikliğini geri alır.
    /// Paylaşmak için önce yapanın kendisi pizzayı pişirmeli.
    /// </summary>
    public class Duzenleyici : Ekran
    {
        const int Genislik = 12, Yukseklik = 8, EnAzEn = 5, EnAzBoy = 4, GecmisSiniri = 50, Kare = 22;
        static readonly Vector2 IzgaraYeri = new Vector2(10, 34), PaletYeri = new Vector2(290, 34);
        const int PaletKare = 16, PaletSutun = 11;
        const string KodOneki = "PZ1.";
        static readonly Color Kontur = Renk.Hex("2b1d16"), SeciliRenk = Renk.Hex("ffd23f");
        const float SuruklemeEsigi = 10;

        static readonly char[] Araclar = { '#', '.', '@', 'D', 'F', '~', 'R', 'B', 'S', 'V', 'I', '0', 'C', 'K', ':' };
        static readonly Dictionary<char, string> AracCizimleri = new Dictionary<char, string>
        {
            ['#'] = "duvar", ['.'] = "zemin_beyaz", ['@'] = "asci", ['D'] = "hamur", ['F'] = "firin", ['~'] = "yagli",
            ['R'] = Bolum.Rende, ['B'] = Bolum.Bicak, ['S'] = Bolum.Soyacak, ['V'] = Bolum.Tava, ['I'] = Bolum.IzgaraIst,
            ['0'] = Bolum.Havan, ['C'] = Bolum.Cop, ['K'] = "kedi",
        };
        static readonly Dictionary<char, string> AracAdlari = new Dictionary<char, string>
        {
            ['#'] = "Duvar", ['.'] = "Zemin", ['@'] = "Aşçı", ['D'] = "Hamur", ['F'] = "Fırın", ['~'] = "Yağlı zemin",
            ['R'] = "Rende", ['B'] = "Bıçak", ['S'] = "Soyacak", ['V'] = "Tava", ['I'] = "Izgara", ['0'] = "Havan",
            ['C'] = "Çöp", ['K'] = "Kedi", [':'] = "Kedi yolu",
        };
        /// <summary>Zorluk tahmini: yapanın hamle sayısı kitaptaki bölümlerin en kısa çözümleri arasında nereye düşüyor.</summary>
        static readonly (float oran, string ad)[] Zorluklar = { (0.25f, "Kolay"), (0.5f, "Orta"), (0.8f, "Zor"), (1.01f, "Çok zor") };

        readonly List<char> _palet = new List<char>();
        readonly Dictionary<char, string> _cizimler = new Dictionary<char, string>();
        char _secili = '#';
        char _boyuyor;  // sürüklerken konan harf; boyamıyorsa '\0'
        Etiket _durum, _sayfaYazisi;
        Dugme _paylas, _geriAl;
        readonly List<Etiket> _boyutYazilari = new List<Etiket>();
        readonly List<Dugme> _sayfaDugmeleri = new List<Dugme>();
        readonly List<(List<string> harita, int rekor)> _gecmis = new List<(List<string>, int)>();
        Vector2 _paletYeri = PaletYeri;
        int _paletKare = PaletKare, _paletSutun = PaletSutun, _sayfaBoyu, _sayfa;
        Vector2 _basNoktasi;
        bool _sagBasili;

        static List<string> H { get => Genel.Duzenlenen; set => Genel.Duzenlenen = value; }

        /// <summary>Paylaşılan koduyla gelindiyse o mutfağı açar (ana menü çağırır).</summary>
        public static bool GelenKoduAc()
        {
            var kod = Genel.GelenKod;
            Genel.GelenKod = "";
            var gelen = Koddan(kod);
            if (gelen == null) return false;
            Genel.OzelOyna(OzelBolum(gelen.Value.harita, gelen.Value.rekor, Dil.Tr("Arkadaşının pizzası")), false);
            return true;
        }

        public override void Hazirla()
        {
            _palet.AddRange(Araclar);
            _palet.AddRange(Harita.Malzemeler.Keys);
            foreach (var c in _palet)
            {
                var ad = AracCizimleri.TryGetValue(c, out var a) ? a : Harita.Malzemeler.TryGetValue(c, out var m) ? m : "";
                if (ad != "" && Atlas.VarMi(ad)) _cizimler[c] = ad;
            }
            if (H.Count == 0) H = BosHarita();
            bool dokunmatik = Tema.Dokunmatik;
            if (dokunmatik)  // 7 sütun x 4 satır büyük kutu; altında sayfa düğmeleri
            {
                _paletYeri = new Vector2(284, 28);
                _paletKare = 26;
                _paletSutun = 7;
                _sayfaBoyu = _paletSutun * 4;
            }

            var baslik = Tema.Yazi(Dil.Tr("Mutfağını kur"), Renk.PeynirSarisi, 14, true);
            baslik.Konum = new Vector2(10, 4);
            Ekle(baslik);
            _durum = Tema.Yazi("", Renk.UnBeyazi, 9);
            _durum.YatayHiza = Hiza.Sol;
            _durum.Sar = true;
            _durum.Konum = new Vector2(PaletYeri.x, 214);
            _durum.EnAz = new Vector2(PaletSutun * PaletKare, 24);
            if (dokunmatik)
            {
                _durum.Konum = new Vector2(10, 214);
                _durum.EnAz = new Vector2(Genislik * Kare, 20);
            }
            _durum.Boyut = _durum.EnAz;
            Ekle(_durum);
            if (_sayfaBoyu > 0)
            {
                _sayfa = _palet.IndexOf(_secili) / _sayfaBoyu;
                var sira = new Kutu(false, 4) { Konum = new Vector2(_paletYeri.x, _paletYeri.y + 4 * _paletKare + 4) };
                Ekle(sira);
                foreach (var yon in new[] { -1, 1 })
                {
                    var d = Tema.Dugme(yon < 0 ? "◀" : "▶", () => SayfayiCevir(yon));
                    d.OdakAlir = false;
                    d.EnAz = new Vector2(56, 30);
                    d.YaziBoyu = 12;
                    _sayfaDugmeleri.Add(d);
                    sira.Ekle(d);
                    if (yon < 0)
                    {
                        _sayfaYazisi = Tema.Yazi("", Renk.UnBeyazi, 10, true);
                        _sayfaYazisi.EnAz = new Vector2(_paletSutun * _paletKare - 2 * 56 - 8, 30);
                        _sayfaYazisi.YatayHiza = Hiza.Orta;
                        _sayfaYazisi.DikeyHiza = KutuHizasi.Orta;
                        sira.Ekle(_sayfaYazisi);
                    }
                }
                sira.BoyutuSifirla();
            }

            // Boyut: paletin altında iki satır, "Genişlik  −  12  +" ve "Yükseklik  −  7  +".
            foreach (var (adi, yonX, yonY) in new[] { ("Genişlik", 1, 0), ("Yükseklik", 0, 1) })
            {
                var kutu = new Kutu(false, 6) { Konum = new Vector2(PaletYeri.x, 166 + yonY * 25), Hiza = KutuHizasi.Orta };
                if (dokunmatik) kutu.Konum = new Vector2(_paletYeri.x, 168 + yonY * 34);
                Ekle(kutu);
                var ad = Tema.Yazi(Dil.Tr(adi), Renk.UnBeyazi, 9, true);
                ad.YatayHiza = Hiza.Sol;
                ad.DikeyHiza = KutuHizasi.Orta;
                ad.EnAz = new Vector2(62, 0);
                kutu.Ekle(ad);
                var sayi = Tema.Yazi("", Renk.PeynirSarisi, 10, true);
                sayi.EnAz = new Vector2(18, 0);
                sayi.YatayHiza = Hiza.Orta;
                sayi.DikeyHiza = KutuHizasi.Orta;
                foreach (var fark in new[] { -1, 1 })
                {
                    int fx = yonX * fark, fy = yonY * fark;
                    var d = Tema.Dugme(fark < 0 ? "−" : "+", () => Boyutlandir(fx, fy));
                    d.YaziBoyu = 9;
                    d.EnAz = new Vector2(26, d.EnAz.y);
                    if (dokunmatik)
                    {
                        d.EnAz = new Vector2(44, 32);
                        d.YaziBoyu = 14;
                    }
                    d.OdakAlir = false;
                    kutu.Ekle(d);
                    if (fark < 0) kutu.Ekle(sayi);
                }
                kutu.BoyutuSifirla();
                _boyutYazilari.Add(sayi);
            }

            var alt = new Kutu(false, 5) { Konum = new Vector2(10, dokunmatik ? 235 : 240) };
            Ekle(alt);
            var pisir = Tema.Dugme(Dil.Tr("Pişir ve dene"), Pisir);
            Tema.BirincilYap(pisir);
            _geriAl = Tema.Dugme(Dil.Tr("Geri al"), GeriAl);
            _geriAl.Ipucu = "Ctrl+Z";
            _paylas = Tema.Dugme(Dil.Tr("Paylaş"), PaylasBas);
            foreach (var d in new[] { Tema.Dugme(Dil.Tr("Ana menü"), () => Genel.EkranaGit(Genel.AnaMenu)), pisir, Tema.Dugme(Dil.Tr("Temizle"), Temizle), _geriAl, _paylas })
            {
                d.YaziBoyu = 9;
                d.OdakAlir = false;
                Tema.ParmagaGore(d, 11, 34);
                alt.Ekle(d);
            }
            alt.BoyutuSifirla();
            Guncelle_();
        }

        /// <summary>Kenarları duvar, içi boş zemin bir harita: satırlar.</summary>
        public static List<string> BosHarita()
        {
            var satirlar = new List<string>();
            for (int y = 0; y < Yukseklik; y++)
            {
                var sb = new StringBuilder();
                for (int x = 0; x < Genislik; x++) sb.Append(x == 0 || y == 0 || x == Genislik - 1 || y == Yukseklik - 1 ? '#' : '.');
                satirlar.Add(sb.ToString());
            }
            return satirlar;
        }

        /// <summary>Haritadaki malzemelerin işlenmiş hâlleri, pizzanın katman sırasıyla: tarif.</summary>
        public static List<string> TarifBul(List<string> satirlar)
        {
            var islenmis = new Dictionary<string, string>();
            foreach (var ist in Bolum.Islemler.Values) foreach (var kv in ist) islenmis[kv.Key] = kv.Value;
            var bulunan = new HashSet<string>();
            foreach (var satir in satirlar)
                foreach (var c in satir)
                    if (Harita.Malzemeler.TryGetValue(c, out var ad)) bulunan.Add(islenmis.TryGetValue(ad, out var i) ? i : ad);
            return Bolumler.KatmanSirasi.Where(bulunan.Contains).ToList();
        }

        /// <summary>Haritanın oynanabilir olup olmadığı: "" ya da oyuncuya gösterilecek sorun (çevrilmemiş).</summary>
        public static string Sorun(List<string> satirlar)
        {
            var metin = string.Join("\n", satirlar);
            if (!metin.Contains('@')) return "Aşçıyı koy.";
            if (!metin.Contains('D')) return "Hamuru koy.";
            if (!metin.Contains('F')) return "Fırını koy.";
            if (TarifBul(satirlar).Count == 0) return "En az bir malzeme koy.";
            var hata = Harita.Denetle(metin);
            if (hata.StartsWith("kedi yolu dallanıyor")) return "Kedi yolu dallanmamalı.";
            if (hata.StartsWith("kedi yolu kapalı")) return "Kedi yolu halka olmamalı: iki ucu olsun.";
            if (hata.StartsWith("bir kedi yolunda iki kedi")) return "Bir yolda tek kedi olmalı.";
            if (hata.StartsWith("kedisiz kedi yolu")) return "Kedi yoluna bir kedi koy.";
            if (hata != "") return "Harita kurallara uymuyor.";
            return "";
        }

        /// <summary>Yapanın hamle sayısına göre zorluk (çevrilmemiş).</summary>
        public static string Zorluk(int rekor)
        {
            int dahaKisa = Bolumler.Liste.Count(b => b.EnKisa < rekor);
            float oran = (float)dahaKisa / Bolumler.Liste.Count;
            foreach (var z in Zorluklar) if (oran < z.oran) return z.ad;
            return Zorluklar[Zorluklar.Length - 1].ad;
        }

        /// <summary>Haritayı en x boy yapar: kenarlar duvar, eski iç kareler yerinde kalır, yeni yerler boş zemin.</summary>
        public static List<string> Boyutlandir(List<string> satirlar, int en, int boy)
        {
            int eskiEn = satirlar[0].Length;
            var yeni = new List<string>();
            for (int y = 0; y < boy; y++)
            {
                var sb = new StringBuilder();
                for (int x = 0; x < en; x++)
                {
                    if (x == 0 || y == 0 || x == en - 1 || y == boy - 1) sb.Append('#');
                    else if (x < eskiEn - 1 && y < satirlar.Count - 1) sb.Append(satirlar[y][x]);
                    else sb.Append('.');
                }
                yeni.Add(sb.ToString());
            }
            return yeni;
        }

        /// <summary>Paylaşma kodu: "PZ1." ve haritayla yapanın hamle sayısı, URL'de bozulmayan base64 ile.</summary>
        public static string Kod(List<string> satirlar, int rekor)
        {
            var veri = Json.Yaz(new Dictionary<string, object> { ["h"] = string.Join("\n", satirlar), ["r"] = (long)rekor });
            return KodOneki + Convert.ToBase64String(Encoding.UTF8.GetBytes(veri)).Replace("+", "-").Replace("/", "_").Replace("=", "");
        }

        /// <summary>Kod()'un tersi; kod bozuksa ya da harita oynanamazsa null.</summary>
        public static (List<string> harita, int rekor)? Koddan(string metin)
        {
            metin = (metin ?? "").Trim();
            int i = metin.IndexOf(KodOneki, StringComparison.Ordinal);
            if (i == -1) return null;
            var govde = metin.Substring(i + KodOneki.Length).Replace("-", "+").Replace("_", "/");
            int son = govde.IndexOf('&');
            if (son != -1) govde = govde.Substring(0, son);
            if (govde.Length == 0 || !Regex.IsMatch(govde, "^[A-Za-z0-9+/]+$")) return null;
            while (govde.Length % 4 != 0) govde += "=";
            try
            {
                var veri = Json.Oku(Encoding.UTF8.GetString(Convert.FromBase64String(govde))) as Dictionary<string, object>;
                if (veri == null || !(veri.TryGetValue("h", out var ho) && ho is string h)) return null;
                var satirlar = h.Split(h.Contains('\n') ? '\n' : '/').ToList();
                if (satirlar.Count > 12 || satirlar.Any(s => s.Length > 16) || Sorun(satirlar) != "") return null;
                int rekor = 0;
                if (veri.TryGetValue("r", out var r) && (r is long || r is double)) rekor = Math.Max(Json.Tam(r), 0);
                return (satirlar, rekor);
            }
            catch (Exception) { return null; }
        }

        /// <summary>Oynanacak özel bölüm.</summary>
        public static Bolumler.Bilgi OzelBolum(List<string> satirlar, int rekor, string ad) => new Bolumler.Bilgi
        {
            Ad = ad, Tarif = TarifBul(satirlar), Harita = new List<string>(satirlar), EnKisa = rekor, Cozum = "", Mutfak = 0,
        };

        void Pisir()
        {
            var s = Sorun(H);
            if (s != "")
            {
                _durum.Metin = Dil.Tr(s);
                Ses.Cal("bozuldu");
                return;
            }
            Genel.OzelOyna(OzelBolum(H, 0, Dil.Tr("Senin pizzan")), true);
        }

        /// <summary>Değişiklikten önce çağrılır: geri al bu hâle döner.</summary>
        void Hatirla()
        {
            _gecmis.Add((new List<string>(H), Genel.DuzenlenenRekor));
            if (_gecmis.Count > GecmisSiniri) _gecmis.RemoveAt(0);
        }

        public void GeriAl()
        {
            if (_gecmis.Count == 0) return;
            var son = _gecmis[_gecmis.Count - 1];
            _gecmis.RemoveAt(_gecmis.Count - 1);
            H = son.harita;
            Genel.DuzenlenenRekor = son.rekor;
            Ses.Cal("tik");
            Guncelle_();
        }

        void Boyutlandir(int fx, int fy)
        {
            int en = H[0].Length + fx, boy = H.Count + fy;
            if (en < EnAzEn || boy < EnAzBoy || en > Genislik || boy > Yukseklik)
            {
                Ses.Cal("bozuldu");
                return;
            }
            Hatirla();
            H = Boyutlandir(H, en, boy);
            Genel.DuzenlenenRekor = 0;
            Ses.Cal("tik");
            Guncelle_();
        }

        void Temizle()
        {
            Hatirla();
            H = BosHarita();
            Genel.DuzenlenenRekor = 0;
            Guncelle_();
        }

        void PaylasBas()
        {
            // Bağlantı her zaman web oyununa gider (bilgisayar sürümünde de): açan, mutfağı tarayıcıda oynar.
            var adres = Gunluk.Adres;
            var burasi = Application.absoluteURL;
            if (Application.platform == RuntimePlatform.WebGLPlayer && !string.IsNullOrEmpty(burasi))
            {
                int s = burasi.IndexOfAny(new[] { '?', '#' });
                adres = s >= 0 ? burasi.Substring(0, s) : burasi;
            }
            Pano.Kopyala(adres + "?harita=" + Kod(H, Genel.DuzenlenenRekor));
            _durum.Metin = Dil.Tr("Bağlantı kopyalandı: arkadaşına gönder.");
            Ses.Cal("tik");
        }

        void Guncelle_()
        {
            var tarif = TarifBul(H);
            var s = Sorun(H);
            if (s != "") _durum.Metin = Dil.Tr(s);
            else if (Genel.DuzenlenenRekor > 0)
                _durum.Metin = Dil.Bicimle(Dil.Tr("Senin rekorun: %d hamle. Zorluk tahmini: %s. Paylaşabilirsin."), Genel.DuzenlenenRekor, Dil.Tr(Zorluk(Genel.DuzenlenenRekor)));
            else
                _durum.Metin = Dil.Bicimle(Dil.Tr("Tarif: %s. Paylaşmak için önce kendin pişir."), string.Join(", ", tarif.Select(Bolumler.MalzemeAdi)));
            _paylas.Kapali = Genel.DuzenlenenRekor == 0;
            _geriAl.Kapali = _gecmis.Count == 0;
            _boyutYazilari[0].Metin = H[0].Length.ToString();
            _boyutYazilari[1].Metin = H.Count.ToString();
            if (_sayfaYazisi != null)
            {
                _sayfaYazisi.Metin = $"{_sayfa + 1} / {SayfaSayisi()}";
                _sayfaDugmeleri[0].Kapali = _sayfa == 0;
                _sayfaDugmeleri[1].Kapali = _sayfa == SayfaSayisi() - 1;
            }
        }

        Vector2Int KareBul(Vector2 nokta)
        {
            var k = new Vector2Int(Mathf.FloorToInt((nokta.x - IzgaraYeri.x) / Kare), Mathf.FloorToInt((nokta.y - IzgaraYeri.y) / Kare));
            if (k.x < 0 || k.y < 0 || k.y >= H.Count || k.x >= H[0].Length) return new Vector2Int(-1, -1);
            return k;
        }

        int PaletSirasi(Vector2 nokta)
        {
            int kx = Mathf.FloorToInt((nokta.x - _paletYeri.x) / _paletKare), ky = Mathf.FloorToInt((nokta.y - _paletYeri.y) / _paletKare);
            if (kx < 0 || ky < 0 || kx >= _paletSutun) return -1;
            int i = ky * _paletSutun + kx;
            if (_sayfaBoyu > 0)
            {
                if (i >= _sayfaBoyu) return -1;
                i += _sayfa * _sayfaBoyu;
            }
            return i < _palet.Count ? i : -1;
        }

        void SayfayiCevir(int yon)
        {
            _sayfa = Mathf.Clamp(_sayfa + yon, 0, SayfaSayisi() - 1);
            Ses.Cal("kayma");
            Guncelle_();
        }

        int SayfaSayisi() => _sayfaBoyu == 0 ? 1 : Mathf.CeilToInt(_palet.Count / (float)_sayfaBoyu);

        void Koy(Vector2Int kare, char c)
        {
            var satirlar = H;
            if (satirlar[kare.y][kare.x] == c) return;
            if (c == '@' || c == 'D')  // tek olanlar: eskisi kalkar
                for (int y = 0; y < satirlar.Count; y++) satirlar[y] = satirlar[y].Replace(c, '.');
            var satir = satirlar[kare.y];
            satirlar[kare.y] = satir.Substring(0, kare.x) + c + satir.Substring(kare.x + 1);
            Genel.DuzenlenenRekor = 0;  // harita değişti: yeniden pişirilmeli
            Guncelle_();
        }

        void BoyamayaBasla(Vector2 konum, char c)
        {
            var kare = KareBul(konum);
            if (kare.x == -1) return;
            _basNoktasi = konum;
            _boyuyor = c;
            Hatirla();  // bir sürükleme tek adımda geri alınır
            Koy(kare, _boyuyor);
            if (H.SequenceEqual(_gecmis[_gecmis.Count - 1].harita))
            {
                _gecmis.RemoveAt(_gecmis.Count - 1);  // hiçbir şey değişmediyse geçmişe yazılmaz
                Guncelle_();
            }
        }

        void Surukle(Vector2 konum)
        {
            if (_boyuyor == '\0' || _boyuyor == '@' || _boyuyor == 'D' || _boyuyor == 'K') return;
            if (Tema.Dokunmatik && Vector2.Distance(konum, _basNoktasi) < SuruklemeEsigi) return;  // parmağın titremesi
            var kare = KareBul(konum);
            if (kare.x != -1) Koy(kare, _boyuyor);
        }

        public override bool Girdi(Olay o)
        {
            switch (o.Tur)
            {
                case OlayTuru.FareBas:
                {
                    int i = PaletSirasi(o.Konum);
                    if (i != -1)
                    {
                        _secili = _palet[i];
                        Ses.Cal("tik");
                        return true;
                    }
                    if (KareBul(o.Konum).x == -1) return false;
                    BoyamayaBasla(o.Konum, _secili);
                    return true;
                }
                case OlayTuru.FareBirak:
                    if (!_sagBasili) _boyuyor = '\0';
                    return false;
                case OlayTuru.FareHareket:
                    Surukle(o.Konum);
                    return false;
                case OlayTuru.Tus:
                    if (o.Tus == KeyCode.Z && (Input.GetKey(KeyCode.LeftControl) || Input.GetKey(KeyCode.RightControl)
                                               || Input.GetKey(KeyCode.LeftCommand) || Input.GetKey(KeyCode.RightCommand)))
                    {
                        GeriAl();
                        return true;
                    }
                    return false;
            }
            return false;
        }

        public override void Guncelle(float dt)
        {
            // Sağ tık: kareyi boş zemine çevirir (sürükleyerek de).
            if (Input.GetMouseButtonDown(1))
            {
                _sagBasili = true;
                BoyamayaBasla(FareKonumu, '.');
            }
            else if (Input.GetMouseButtonUp(1) && _sagBasili)
            {
                _sagBasili = false;
                _boyuyor = '\0';
            }
            else if (_sagBasili) Surukle(FareKonumu);
        }

        public override void KendiniCiz(Tuval t)
        {
            t.Dikdortgen(new Rect(0, 0, 480, 270), Renk.Hex("7a1020"));
            var satirlar = H;
            int en = satirlar[0].Length;
            t.Dikdortgen(new Rect(IzgaraYeri - new Vector2(3, 3), new Vector2(en, satirlar.Count) * Kare + new Vector2(6, 6)), Kontur);
            for (int y = 0; y < satirlar.Count; y++)
                for (int x = 0; x < en; x++)
                {
                    char c = satirlar[y][x];
                    var yer = new Rect(IzgaraYeri + new Vector2(x, y) * Kare, new Vector2(Kare, Kare));
                    string zemin = (x + y) % 2 == 0 ? "zemin_kirmizi" : "zemin_beyaz";
                    if (c == '#') zemin = "duvar";
                    else if (c == '~') zemin = "yagli";
                    if (Ses.Ayarlar.SadeZemin && c != '#' && c != '~')
                        t.Dikdortgen(yer, (x + y) % 2 == 0 ? Renk.Hex("dcc9a6") : Renk.Hex("efe3cc"));
                    else t.Resim(zemin, yer);
                    if (c == 'K' || c == ':') YoluCiz(t, satirlar, new Vector2Int(x, y), yer);
                    if ("#.~:".IndexOf(c) < 0 && _cizimler.TryGetValue(c, out var ad)) t.Resim(ad, yer);
                }
            // Palet
            int ilk = _sayfa * _sayfaBoyu;
            int son = _sayfaBoyu == 0 ? _palet.Count : Mathf.Min(ilk + _sayfaBoyu, _palet.Count);
            for (int i = ilk; i < son; i++)
            {
                char c = _palet[i];
                int j = i - ilk;
                var yer = new Rect(_paletYeri + new Vector2(j % _paletSutun, j / _paletSutun) * _paletKare, new Vector2(_paletKare, _paletKare));
                t.Dikdortgen(yer, c != _secili ? Renk.UnBeyazi : SeciliRenk);
                t.Dikdortgen(yer, Kontur, false, 1);
                if (_cizimler.TryGetValue(c, out var ad)) t.Resim(ad, M.Buyut(yer, -2));
                else if (c == ':') YoluCiz(t, new List<string> { "...", ".:.", "..." }, new Vector2Int(1, 1), M.Buyut(yer, -2));
            }
            var secAd = AracAdlari.TryGetValue(_secili, out var a) ? Dil.Tr(a) : Bolumler.MalzemeAdi(Harita.Malzemeler[_secili]);
            t.Yazi(Yazitipi.Baslik, new Vector2(_paletYeri.x, 24), Dil.Bicimle(Dil.Tr("Seçili: %s"), secAd), Hiza.Sol, 182, 10, Renk.UnBeyazi);
        }

        /// <summary>Kedi yolunun karesi: komşu yol karelerine uzanan kesik çizgi ve ortada bir pati izi.</summary>
        static void YoluCiz(Tuval t, List<string> satirlar, Vector2Int kare, Rect yer)
        {
            var renk = new Color(Kontur.r, Kontur.g, Kontur.b, 0.45f);
            var orta = yer.center;
            foreach (var yon in new[] { Vector2Int.right, Vector2Int.up, Vector2Int.left, Vector2Int.down })
            {
                var k = kare + yon;
                if (k.y >= 0 && k.y < satirlar.Count && k.x >= 0 && k.x < satirlar[k.y].Length && "K:".IndexOf(satirlar[k.y][k.x]) >= 0)
                    t.KesikCizgi(orta, orta + (Vector2)yon * yer.width / 2, renk, 2, 3);
            }
            t.Daire(orta + new Vector2(0, 1.5f), yer.width * 0.14f, renk);
            for (int i = 0; i < 3; i++) t.Daire(orta + new Vector2((i - 1) * yer.width * 0.16f, -yer.width * 0.17f), yer.width * 0.06f, renk);
        }
    }
}
