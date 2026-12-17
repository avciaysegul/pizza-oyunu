using System.Collections.Generic;
using System.Linq;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Sipariş tahtası (Godot'daki betikler/siparis_tahtasi.gd): tezgâhta bekleyen müşteriler; arkalarında saate göre
    /// değişen cadde. Yeni gelenler tezgâhın arkasından çıkar, el sallar, sonra sipariş balonu açılır. Balona (ya da
    /// müşteriye) basınca o bölüm sipariş olarak açılır. Gün bitince gün sonu özeti.
    /// </summary>
    public class SiparisTahtasi : Ekran
    {
        static readonly Color Duvar = Renk.Hex("ead9bd"), DuvarAlti = Renk.Hex("d9bf94");
        const float TezgahY = 206, GelisArasi = 0.3f;

        readonly List<MusteriYeri> _yerler = new List<MusteriYeri>();
        readonly Zar _zar = new Zar();
        Tezgah _tezgah;
        float _dukkanX = 480;
        Dugme _geriDugmesi;  // kapıdaki sıra bu düğmenin sağında başlar, hiçbir zaman üstüne binmez

        static Ilerleme I => Genel.Ilerleme;

        public override void Hazirla()
        {
            Genel.AktifSiparis = -1;
            if (Siparisler.TahtayiDoldur(I, _zar)) I.Kaydet();
            Ekle(new Cadde());

            float ustY = Tema.Dokunmatik ? 1 : 3;
            var geri = Tema.Dugme(Dil.Tr("Geri"), Geri);
            geri.Konum = new Vector2(8, ustY);
            geri.OdakAlir = false;
            geri.YaziBoyu = 9;
            Tema.ParmagaGore(geri, 11, 31);
            Ekle(geri);
            _geriDugmesi = geri;
            var dukkan = Tema.Dugme(Dil.Tr("Dükkân"), () => Genel.EkranaGit(Genel.Dukkan_));
            dukkan.OdakAlir = false;
            dukkan.YaziBoyu = 9;
            dukkan.Ipucu = Dil.Tr("Bahşişlerle dükkânı büyüt");
            Tema.ParmagaGore(dukkan, 11, 31);
            Ekle(dukkan);
            dukkan.Konum = new Vector2(480 - 8 - dukkan.EnAzBoyut().x, ustY);
            _dukkanX = dukkan.Konum.x;

            var siralar = Enumerable.Range(0, I.Siparisler.Count).OrderBy(i => I.Siparisler[i].Yer).ToList();
            int gelen = 0;
            foreach (int sira in siralar)
            {
                var s = I.Siparisler[sira];
                if (s.Yeni) { YeriKur(sira, 0.25f + gelen * GelisArasi); gelen++; s.Yeni = false; }
                else YeriKur(sira, -10);
            }
            if (gelen > 0) I.Kaydet();
            _tezgah = Ekle(new Tezgah { Z = 1 });
            SabriBitenleriSoyle();
            if (Siparisler.GunBittiMi(I)) GunSonunuGoster();
            else if (_yerler.Count > 0) OdakVer(_yerler.OrderBy(y => y.Konum.x).First());
        }

        void SabriBitenleriSoyle()
        {
            var adlar = Genel.SabriBitenler;
            Genel.SabriBitenler = new List<string>();
            if (adlar.Count == 0) return;
            var metin = adlar.Count == 1 ? Dil.Bicimle(Dil.Tr("%s beklemekten sıkılıp gitti."), adlar[0])
                : Dil.Bicimle(Dil.Tr("%s ve %s beklemekten sıkılıp gitti."), adlar[0], adlar[1]);
            var zemin = KutuStili.Yap(Renk.Kirmizi, Renk.Kontur);
            zemin.Sol = 8; zemin.Sag = 8; zemin.Ust = 2; zemin.Alt = 2;
            var kutu = Ekle(new Panel(zemin) { Z = 2, Fare = FareFiltresi.Yoksay });
            kutu.Ekle(Tema.Yazi(metin, Renk.UnBeyazi, 10, true));
            kutu.BoyutuSifirla();
            kutu.Konum = new Vector2((480 - kutu.Boyut.x) / 2, TezgahY + 41);
            _tezgah.Ipucu_ = false;
            Gecis.Yeni(kutu).Bekle(3.5f).Degistir(0.5f, t => kutu.Saydamlik = 1 - t, false).Cagir(() => { kutu.Sil(); _tezgah.Ipucu_ = true; });
        }

        void GunSonunuGoster()
        {
            var gun = I.Gun;
            var pencere = Ekle(Tema.Pencere(0.35f));
            pencere.Z = 3;
            var icerik = pencere.Icerik;
            icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("%d. gün bitti!"), gun["no"]), Renk.Kirmizi, 16, true));
            var satirlar = new TasFirin.Arayuz.Izgara { Sutun = 2, YatayAralik = 16 };
            foreach (var (ad, deger, renk) in new[] {
                (Dil.Tr("Teslim edilen pizza"), gun["teslim"].ToString(), Renk.Kontur),
                (Dil.Tr("Kaçan müşteri"), gun["kacan"].ToString(), gun["kacan"] > 0 ? Renk.Kirmizi : Renk.Kontur),
                (Dil.Tr("Toplanan bahşiş"), "+" + gun["bahsis"], Renk.FeslegenYesili) })
            {
                var a = satirlar.Ekle(Tema.Yazi(ad, Renk.Kontur));
                a.YatayHiza = Hiza.Sol;
                var d = satirlar.Ekle(Tema.Yazi(deger, renk, 11, true));
                d.YatayHiza = Hiza.Sag;
            }
            var orta = icerik.Ekle(new Ortala());
            orta.Ekle(satirlar);
            icerik.Ekle(Tema.Yazi(gun["kacan"] == 0 ? Dil.Tr("Bütün müşteriler mutlu ayrıldı!") : Dil.Tr("Yarın sabrı azalanların siparişine önce bak."),
                Renk.Acik(Renk.Kontur, 0.2f), 9));
            var yeni = Tema.Dugme(Dil.Tr("Dükkânı yeni güne aç"), () =>
            {
                Siparisler.YeniGun(I, _zar);
                I.Kaydet();
                Genel.EkranaGit(Genel.Siparisler_);
            });
            Tema.BirincilYap(yeni);
            icerik.Ekle(yeni);
            var alt = icerik.Ekle(new Kutu(false, 6));
            foreach (var d in new[] { Tema.Dugme(Dil.Tr("Dükkân"), () => Genel.EkranaGit(Genel.Dukkan_)), Tema.Dugme(Dil.Tr("Geri"), Geri) })
            {
                d.YatayGenisle = true;
                alt.Ekle(d);
            }
            pencere.Goster();
            pencere.Hazirla();
            yeni.OdakAl();
        }

        static float YerEni() => 480f / Siparisler.Masa(I);

        void YeriKur(int sira, float bekleme)
        {
            var s = I.Siparisler[sira];
            float eni = YerEni();
            float olcek = Mathf.Min(eni / 160f, 1);
            float orta = eni / 2 + s.Yer * eni;
            var yer = new MusteriYeri(s, bekleme) { EnAz = new Vector2(144, TezgahY - 38), Olcek = new Vector2(olcek, olcek) };
            yer.Konum = new Vector2(orta - 72 * olcek, TezgahY - yer.EnAz.y * olcek);
            yer.Tiklaninca = () => Genel.SiparisAl(sira);
            Ekle(yer);
            _yerler.Add(yer);
        }

        void Geri() => Genel.EkranaGit(Genel.TahtadanDonus);

        public override bool Girdi(Olay o)
        {
            // Sol/sağ ok tuşları yan yana müşteriler arasında, uçlarda başa dönerek gezer.
            if (o.Tur != OlayTuru.Tus || _yerler.Count == 0 || Ustteki is Pencere || Odak != null && !(Odak is MusteriYeri)) return false;
            bool sag = o.Tus == KeyCode.RightArrow || o.Tus == KeyCode.D, sol = o.Tus == KeyCode.LeftArrow || o.Tus == KeyCode.A;
            if (!sag && !sol) return false;
            var dizi = _yerler.OrderBy(y => y.Konum.x).ToList();
            int i = Odak is MusteriYeri m ? dizi.IndexOf(m) : -1;
            OdakVer(dizi[((i + (sag ? 1 : -1)) % dizi.Count + dizi.Count) % dizi.Count]);
            return true;
        }

        public override void IslenmemisGirdi(Olay o)
        {
            if (o.Iptal) Geri();
        }

        public override void KendiniCiz(Tuval t)
        {
            t.Dikdortgen(new Rect(0, 0, 480, 270), Duvar);
            t.Dikdortgen(new Rect(0, TezgahY - 46, 480, 46), DuvarAlti);
            t.Cizgi(new Vector2(0, TezgahY - 46), new Vector2(480, TezgahY - 46), Renk.Acik(Renk.Kontur, 0.45f), 1);
        }

        public override void UstunuCiz(Tuval t)
        {
            // Başlık, bahşiş ve kapıdaki sıra: caddenin penceresinin üstünde (y < 36) kalır.
            t.Yazi(Yazitipi.Baslik, new Vector2(0, 21), Dil.Tr("Siparişler"), Hiza.Orta, 480, 17, Renk.Kirmizi);
            var bahsis = I.Bahsis.ToString();
            float eni = Yazitipleri.Genislik(Yazitipi.Baslik, bahsis, 12);
            t.Yazi(Yazitipi.Baslik, new Vector2(_dukkanX - 6 - eni, 20), bahsis, Hiza.Sol, 0, 12, Renk.Kontur);
            BozukPara(t, new Vector2(_dukkanX - 16 - eni, 16), 6);
            int kuyruk = I.Gun["kuyruk"];
            if (kuyruk > 0)
            {
                // Geri düğmesinin sağında (telefonda düğme parmak boyunda, daha geniş), ortadaki başlığa da
                // değmeden. Yazı sığmazsa yalnızca sayı kalır.
                float x = 50;
                if (_geriDugmesi != null) x = Mathf.Max(x, _geriDugmesi.Konum.x + _geriDugmesi.Boyut.x + 4);
                float baslikSolu = (480 - Yazitipleri.Genislik(Yazitipi.Baslik, Dil.Tr("Siparişler"), 17)) / 2;
                var renk = Renk.Acik(Renk.Kontur, 0.25f);
                for (int i = 0; i < Mathf.Min(kuyruk, 4); i++)
                {
                    var bas = new Vector2(x + 4 + i * 8, 14);
                    t.Daire(bas, 3.2f, renk);
                    t.Dikdortgen(new Rect(bas.x - 3.5f, bas.y + 3, 7, 4), renk);
                }
                float yaziX = x + 4 + Mathf.Min(kuyruk, 4) * 8;
                var yazi = Dil.Bicimle(Dil.Tr("Kapıda %d kişi"), kuyruk);
                if (yaziX + Yazitipleri.Genislik(Yazitipi.Metin, yazi, 9) > baslikSolu - 6) yazi = kuyruk.ToString();
                t.Yazi(Yazitipi.Metin, new Vector2(yaziX, 19), yazi, Hiza.Sol, 0, 9, renk);
            }
        }

        public static void BozukPara(Tuval t, Vector2 merkez, float r)
        {
            t.Daire(merkez, r + 1, Renk.Kontur);
            t.Daire(merkez, r, Renk.PeynirSarisi);
            t.Yay(merkez, r * 0.6f, 0, M.Tau, 16, Renk.Koyu(Renk.PeynirSarisi, 0.25f), 1);
        }

        /// <summary>Tezgâh, müşterilerin önünde (alt kısımlarını örter).</summary>
        class Tezgah : Dugum
        {
            static readonly Color TezgahUst = Renk.Hex("6b3f22"), TezgahRengi = Renk.Hex("a0703c");
            public bool Ipucu_ = true;

            public Tezgah() { TamKapla = true; Fare = FareFiltresi.Yoksay; }

            public override void KendiniCiz(Tuval t)
            {
                var ekran = new Vector2(480, 270);
                t.Dikdortgen(new Rect(0, TezgahY, ekran.x, ekran.y - TezgahY), TezgahRengi);
                for (int x = 0; x < 480; x += 40) t.Cizgi(new Vector2(x, TezgahY + 8), new Vector2(x, ekran.y), Renk.Koyu(TezgahRengi, 0.15f), 1);
                t.Dikdortgen(new Rect(0, TezgahY, ekran.x, 8), TezgahUst);
                var dolu = new HashSet<int>();
                float eni = 480f / Siparisler.Masa(I);
                foreach (var s in I.Siparisler)
                {
                    dolu.Add(s.Yer);
                    t.Yazi(Yazitipi.Baslik, new Vector2(s.Yer * eni, TezgahY + 26), Siparisler.Ad(s), Hiza.Orta, eni, 10, Renk.UnBeyazi);
                }
                int acik = Enumerable.Range(1, Bolumler.Sayi).Count(I.AcikMi);
                int masa = Siparisler.Masa(I);
                if (dolu.Count < masa && acik < masa && dolu.Count > 0)
                {
                    float bosX = dolu.Count * eni;
                    var renk = Renk.Acik(Renk.Kontur, 0.2f);
                    var kart = new Rect(bosX + (ekran.x - bosX) / 2 - 70, TezgahY - 84, 140, 34);
                    t.Dikdortgen(kart, Renk.Hex("fffaf0", 0.92f));
                    t.Dikdortgen(kart, Renk.Kontur, false, 1);
                    t.Yazi(Yazitipi.Metin, new Vector2(bosX, TezgahY - 70), Dil.Tr("Yeni bölümler açtıkça"), Hiza.Orta, ekran.x - bosX, 10, renk);
                    t.Yazi(Yazitipi.Metin, new Vector2(bosX, TezgahY - 57), Dil.Tr("yeni müşteriler gelir."), Hiza.Orta, ekran.x - bosX, 10, renk);
                }
                if (Ipucu_)
                    t.Yazi(Yazitipi.Metin, new Vector2(0, ekran.y - 14), Dil.Tr("Fırın boş durmasın, bekleyen müşteriler acıkıyor!"), Hiza.Orta, ekran.x, 9, Renk.Hex("f3dfbf"));
            }
        }

        /// <summary>Bir müşteri ve konuşma balonu. Geliş: tezgâhın arkasından yükselir, el sallar, sonra balonu açılır.</summary>
        class MusteriYeri : Dugme
        {
            static readonly Rect Balon = new Rect(2, 0, 140, 88), Portre = new Rect(34, 98, 76, 76);
            static readonly Color Kagit = Renk.Hex("fffaf0"), Soluk = Renk.Hex("8a7a6a");
            /// <summary>Gülümserken: ten rengi, gözlerin yüksekliği, iki gözün ortadan uzaklığı, kol rengi (128'lik çizimde).</summary>
            static readonly Dictionary<string, (Color ten, float y, float ara, Color kol)> Yuzler = new Dictionary<string, (Color, float, float, Color)>
            {
                ["musteri_teyze"] = (Renk.Hex("f6c7a1"), 56, 13, Renk.Hex("7b4fa0")),
                ["musteri_amca"] = (Renk.Hex("dfa77c"), 59, 13, Renk.Hex("f2ede4")),
                ["musteri_ogrenci"] = (Renk.Hex("f6c7a1"), 58, 12, Renk.Hex("f2b632")),
                ["musteri_cocuk"] = (Renk.Hex("c98b5e"), 62, 12, Renk.Hex("3d7fd1")),
                ["musteri_memur"] = (Renk.Hex("dfa77c"), 57, 13, Renk.Hex("2c3e66")),
                ["musteri_ressam"] = (Renk.Hex("f6c7a1"), 59, 12, Renk.Hex("f5f0e6")),
                ["musteri_isci"] = (Renk.Hex("dfa77c"), 61, 13, Renk.Hex("8f989e")),
                ["musteri_zeynep"] = (Renk.Hex("f6c7a1"), 59, 12, Renk.Hex("e9b949")),
                ["musteri_kerem"] = (Renk.Hex("8d5a3b"), 61, 12, Renk.Hex("3a9d5d")),
                ["musteri_doktor"] = (Renk.Hex("dfa77c"), 58, 12, Renk.Hex("f7f7f2")),
            };
            const float Yukselme = 0.45f, SallamaBasi = 0.3f, SallamaSonu = 1.25f, BalonBasi = 1.05f, BalonSuresi = 0.3f;

            readonly Ilerleme.Siparis _siparis;
            readonly string _musteri, _hal;
            readonly (Color ten, float y, float ara, Color kol)? _yuz;
            readonly List<string> _katmanlar;
            readonly string _istek;
            float _zaman, _kalkma;

            public MusteriYeri(Ilerleme.Siparis s, float bekleme)
            {
                _siparis = s;
                _zaman = -bekleme;
                OdakStil = null;
                Normal = Ustunde = Basili = KutuStili.Bos();
                FareGirdi = OdakAl;  // seçim fareyi izler
                var ad = Siparisler.Cizim(s);
                _hal = Siparisler.Hal(s);
                _musteri = _hal != "mutlu" && Atlas.VarMi(ad + "_" + _hal) ? ad + "_" + _hal : ad;
                if (Yuzler.TryGetValue(ad, out var y)) _yuz = y;
                var bilgi = Bolumler.BilgiAl(s.Bolum);
                _katmanlar = new List<string> { "hamur" };
                _katmanlar.AddRange(Bolumler.PizzaKatmanlari(bilgi.Tarif, bilgi.Tarif));
                Ipucu = Dil.Tr("Siparişi al") + "\n" + Dil.Bicimle(Dil.Tr("%d dakika daha bekler"), Siparisler.Kalan(s));
                if (Siparisler.GunlukMu(s)) Ipucu += "\n" + Dil.Tr("Günün Pizzası: bugünün seri günü de sayılır");
                _istek = Siparisler.Istek(s);
            }

            bool Secili => FareUstunde || (Ekran.Simdiki != null && Ekran.Simdiki.Odak == this);

            float Inis()
            {
                float derin = Portre.height * 0.9f;
                if (_zaman <= 0) return derin;
                return derin * (1 - GeriTepme(Mathf.Clamp01(_zaman / Yukselme)));
            }

            float BalonOlcegi() => GeriTepme(Mathf.Clamp01((_zaman - BalonBasi) / BalonSuresi));

            float? Sallama()
            {
                if (_zaman < SallamaBasi || _zaman > SallamaSonu) return null;
                float t = (_zaman - SallamaBasi) / (SallamaSonu - SallamaBasi);
                float acilis = Mathf.Min(t * 5, 1) * Mathf.Min((1 - t) * 5, 1);
                return -0.35f * acilis + Mathf.Sin(t * M.Tau * 2) * 0.38f * acilis;
            }

            bool Gulumsuyor() => _hal == "mutlu" && (Sallama() != null || (Secili && BalonOlcegi() >= 1));

            static float GeriTepme(float t)
            {
                const float c = 1.70158f;
                float u = t - 1;
                return 1 + (c + 1) * u * u * u + c * u * u;
            }

            public override void KendiniCiz(Tuval t)
            {
                float dt = Time.unscaledDeltaTime;
                _zaman += dt;
                _kalkma = Mathf.MoveTowards(_kalkma, Secili ? 3 : 0, dt * 30);
                MusteriyiCiz(t, Inis());
                float olcek = BalonOlcegi();
                if (olcek <= 0.01f) return;
                var kuyruk = new Vector2(70, Balon.yMax);
                t.Itele(kuyruk + new Vector2(0, -_kalkma), 0, new Vector2(olcek, olcek));
                BalonuCiz(t, -kuyruk, olcek);
                t.Cek();
            }

            public override void UstunuCiz(Tuval t) { }

            void MusteriyiCiz(Tuval t, float inis)
            {
                if (!Atlas.VarMi(_musteri)) return;
                float ust = Portre.y + inis;
                float gorunen = Boyut.y - ust;
                if (gorunen <= 0) return;
                float oran = 128f / Portre.width;
                t.ResimBolgesi(_musteri, new Rect(Portre.x, ust, Portre.width, gorunen), new Rect(0, 0, 128, Mathf.Min(gorunen * oran, 128)));
                t.Itele(new Vector2(Portre.x, ust), 0, Vector2.one / oran);
                if (Gulumsuyor() && _yuz.HasValue && gorunen > 40) GulenGozler(t);
                var aci = Sallama();
                if (aci.HasValue && _yuz.HasValue) ElSalla(t, aci.Value, gorunen * oran);
                t.Cek();
            }

            void GulenGozler(Tuval t)
            {
                var y = _yuz.Value;
                foreach (var gx in new[] { 64 - y.ara, 64 + y.ara })
                {
                    t.Daire(new Vector2(gx, y.y), 5.6f, y.ten);
                    t.CokluCizgi(new[] { new Vector2(gx - 4.5f, y.y + 2), new Vector2(gx, y.y - 2.5f), new Vector2(gx + 4.5f, y.y + 2) }, Renk.Kontur, 2.4f);
                }
            }

            void ElSalla(Tuval t, float aci, float gorunen)
            {
                var omuz = new Vector2(104, 112);
                var el = omuz + M.Dondur(new Vector2(0, -34), aci + 0.25f);
                if (el.y > gorunen - 6) return;
                var y = _yuz.Value;
                t.Cizgi(omuz, el, Renk.Kontur, 15);
                t.Cizgi(omuz, el, y.kol, 10);
                t.Daire(el, 9.5f, Renk.Kontur);
                t.Daire(el, 7.5f, y.ten);
                t.Cizgi(el + M.Dondur(new Vector2(-3, -5), aci), el + M.Dondur(new Vector2(-3, -9), aci), Renk.Kontur, 1.6f);
            }

            void BalonuCiz(Tuval t, Vector2 o, float olcek)
            {
                bool secili = Secili;
                var balon = new Rect(Balon.position + o, Balon.size);
                var kenar = secili ? Renk.Koyu(Renk.PeynirSarisi, 0.15f) : Renk.Kontur;
                float kalinlik = secili ? 2 : 1.5f;
                var kuyruk = new[] { new Vector2(62, Balon.yMax - 1) + o, new Vector2(80, Balon.yMax - 1) + o, new Vector2(70, Portre.y + 2) + o };
                t.Dikdortgen(new Rect(balon.position + new Vector2(2, 3), balon.size), new Color(0, 0, 0, 0.18f));
                t.Cokgen(kuyruk, Kagit);
                t.CokluCizgi(new[] { kuyruk[0], kuyruk[2], kuyruk[1] }, kenar, kalinlik);
                t.Dikdortgen(balon, Kagit);
                t.Dikdortgen(balon, kenar, false, kalinlik);
                t.Cizgi(kuyruk[0] + new Vector2(1.5f, 0), kuyruk[1] - new Vector2(1.5f, 0), Kagit, 2);
                var pizza = new Rect(balon.position + new Vector2(6, 5), new Vector2(32, 32));
                for (int i = 0; i < _katmanlar.Count; i++) t.Resim(_katmanlar[i], pizza, i == 0 ? Renk.Hex("ffd9a8") : Color.white);
                bool gunluk = Siparisler.GunlukMu(_siparis);
                t.Yazi(Yazitipi.Baslik, balon.position + new Vector2(42, 19), Dil.Tr(Bolumler.BilgiAl(_siparis.Bolum).Ad), Hiza.Sol, 0, 12, Renk.Kirmizi);
                SabriCiz(t, new Vector2(balon.xMax - 7, balon.y + 31));
                t.Yazi(gunluk ? Yazitipi.Baslik : Yazitipi.Metin, balon.position + new Vector2(42, 31),
                    gunluk ? Dil.Tr("Günün Pizzası") : Dil.Bicimle(Dil.Tr("%d. bölüm"), _siparis.Bolum), Hiza.Sol, 0, 8, gunluk ? Renk.Hex("c99a1e") : Soluk);
                // İstek: balonun ortasında, sarılı.
                t.SaydamlikItele(Mathf.Clamp01(olcek * 1.5f - 0.5f));
                t.Yazi(Yazitipi.Metin, new Vector2(balon.x + 8, balon.y + 37 + Yazitipleri.Yukselti(Yazitipi.Metin, 9)), _istek, Hiza.Sol, 0, 9, Renk.Kontur, balon.width - 16, 0.8f);
                t.SaydamlikCek();
                float alt = balon.y + balon.height - 8;
                t.Cizgi(new Vector2(balon.x + 6, alt - 12), new Vector2(balon.xMax - 6, alt - 12), Renk.Hex("eadcc4"), 1);
                t.Yazi(Yazitipi.Baslik, new Vector2(balon.x + 8, alt), Dil.Bicimle(Dil.Tr("En çok %d hamle"), Siparisler.Sinir(_siparis)), Hiza.Sol, 0, 9, Renk.Kontur);
                var kazanc = "+" + Siparisler.Bahsis(_siparis, I);
                float eni = Yazitipleri.Genislik(Yazitipi.Baslik, kazanc, 10);
                t.Yazi(Yazitipi.Baslik, new Vector2(balon.xMax - 8 - eni, alt), kazanc, Hiza.Sol, 0, 10, Renk.FeslegenYesili);
                BozukPara(t, new Vector2(balon.xMax - 16 - eni, alt - 3.5f), 4.5f);
                if (_siparis.Aceleci) AceleEtiketi(t, new Vector2(balon.x + 30, balon.y - 2));
            }

            static void AceleEtiketi(Tuval t, Vector2 merkez)
            {
                var yazi = Dil.Tr("Acelesi var!");
                float en = Yazitipleri.Genislik(Yazitipi.Baslik, yazi, 9);
                t.Itele(merkez, -6 * Mathf.Deg2Rad);
                t.Dikdortgen(new Rect(-en / 2 - 5, -8, en + 10, 15), Renk.Kirmizi);
                t.Yazi(Yazitipi.Baslik, new Vector2(-en / 2, 4), yazi, Hiza.Sol, 0, 9, Renk.UnBeyazi);
                t.Cek();
            }

            /// <summary>Kalan sabır: küçük bir kronometre ve kalan dakika; kadranda kalan süre saat yönünde boşalır.</summary>
            void SabriCiz(Tuval t, Vector2 sag)
            {
                var renk = _hal == "sikkin" ? Renk.Hex("d9822b") : _hal == "kizgin" ? Renk.Kirmizi : Renk.Kontur;
                var metin = Dil.Bicimle(Dil.Tr("%d dk"), Siparisler.Kalan(_siparis));
                float eni = Yazitipleri.Genislik(Yazitipi.Baslik, metin, 8);
                t.Yazi(Yazitipi.Baslik, sag - new Vector2(eni, 0), metin, Hiza.Sol, 0, 8, renk);
                var m = sag - new Vector2(eni + 7.5f, 2.5f);
                const float r = 4.6f;
                float oran = Mathf.Clamp01(Siparisler.Kalan(_siparis) / Mathf.Max(_siparis.Sabir, 1f));
                t.Dikdortgen(new Rect(m + new Vector2(-1.2f, -r - 3), new Vector2(2.4f, 2.2f)), renk);
                t.Cizgi(m + M.Aci(-Mathf.PI * 0.25f) * (r + 0.4f), m + M.Aci(-Mathf.PI * 0.25f) * (r + 2.2f), renk, 1.6f);
                t.Daire(m, r + 1, renk);
                t.Daire(m, r, Renk.Hex("fbf4e4"));
                if (oran > 0)
                {
                    var nokta = new List<Vector2> { m };
                    for (int k = 0; k < 17; k++) nokta.Add(m + M.Dondur(Vector2.down, M.Tau * (1 - oran) + M.Tau * oran * k / 16f) * r);
                    t.Cokgen(nokta, _hal == "mutlu" ? Renk.Acik(Renk.FeslegenYesili, 0.35f) : Renk.Acik(renk, 0.45f));
                }
                for (int i = 0; i < 4; i++)
                {
                    var y = M.Dondur(Vector2.down, M.Tau * i / 4f);
                    t.Cizgi(m + y * (r - 1.4f), m + y * r, renk, 0.8f);
                }
                float hiz = _hal == "kizgin" ? 1.6f : 0.8f;
                var ibre = M.Dondur(Vector2.down, M.Tau * M.PozMod(Mathf.Max(_zaman, 0) * hiz, 1));
                t.Cizgi(m, m + ibre * (r - 0.8f), _hal != "kizgin" ? Renk.Kirmizi : Renk.Kontur, 0.9f);
                t.Daire(m, 0.9f, renk);
            }
        }
    }
}
