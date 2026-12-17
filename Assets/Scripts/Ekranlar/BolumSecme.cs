using System.Collections.Generic;
using System.Linq;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Bölüm seçme ekranı (Godot'daki betikler/bolum_secme.gd): masada açık duran, deri kapaklı bir pizzacı menüsü.
    /// Her sayfa bir mutfak (çok bölümlü mutfaklar karşılıklı iki sayfa), her satır bir bölüm. Sayfalar oklarla,
    /// sol/sağ tuşlarıyla ya da parmakla kaydırarak çevrilir; çevrilen yaprak sırtın üstünden geçer.
    /// </summary>
    public class BolumSecme : Ekran
    {
        static readonly Color Masa = Renk.Hex("7a1020"), Kagit = Renk.Hex("fbf4e4"), Yaldiz = Renk.Hex("c9a96e"), Yesil = Renk.Hex("1f5a33"),
            Soluk = Renk.Hex("9a8c7c"), Kapak = Renk.Hex("24402e"), Muhur = Renk.Hex("a3141f");
        static readonly Rect Kart = new Rect(22, 30, 436, 222);
        const float UstDugmeBoyu = 27f;  // telefonda üstteki düğmeler: kitabın (y 30) üstünde biter, ona binmez
        const float AltSerit = 16, SatirBoyu = 33, CevirmeSuresi = 0.38f;
        const int SayfaBasina = 5;
        static readonly Color KagitCizgisi = new Color(0.55f, 0.47f, 0.38f, 0.8f);

        int _yaprak, _yaprakSayisi = 1;
        readonly List<Dugum> _sayfalar = new List<Dugum>();
        readonly Dictionary<int, int> _sayfaNo = new Dictionary<int, int>();
        readonly Dictionary<int, MenuSatiri> _satirlar = new Dictionary<int, MenuSatiri>();
        string _toplamMetni = "";
        readonly Kaydirma _kaydirma = new Kaydirma();
        Pencere _istatistik;
        Dugme _onceki, _sonraki;
        float _cevirme = -1;
        int _cevirmeYonu = 1;

        public override void Hazirla()
        {
            foreach (var sayfa in SayfalaraBol()) _sayfalar.Add(SayfaOlustur(sayfa, _sayfalar.Count));
            _yaprakSayisi = Mathf.CeilToInt(_sayfalar.Count / 2f);

            float ustY = Tema.Dokunmatik ? 0 : 2;
            var geri = Tema.Dugme(Dil.Tr("Ana menü"), Geri);
            geri.Konum = new Vector2(Kart.x - 6, ustY);
            geri.OdakAlir = false;
            geri.YaziBoyu = 9;
            Tema.ParmagaGore(geri, 11, UstDugmeBoyu);
            Ekle(geri);
            var siparisler = Tema.Dugme(Dil.Tr("Siparişler"), () => Genel.TahtayaGit(Genel.BolumSecme));
            Tema.BirincilYap(siparisler);
            int bugunRekor = Genel.EnIyi(Bolumler.GunlukNo);
            var gunluk = Tema.Dugme(Dil.Tr("Günün Pizzası") + (bugunRekor > 0 ? $"  ✓ {bugunRekor}" : ""), Genel.GununPizzasi);
            gunluk.Ipucu = Dil.Bicimle(Dil.Tr("Her gün yeni, kısa bir bölüm: %s"), Dil.Tr(Gunluk.Bolum().Ad));
            int seri = Gunluk.Seri(Genel.Ilerleme.Gunluk, Gunluk.Bugun());
            if (seri > 0) gunluk.Ipucu += "\n" + Dil.Bicimle(Dil.Tr("Seri: %d gün üst üste!"), seri);
            KutuStili Sari(float acik) { var k = gunluk.Normal.Kopya(); k.Ic = Renk.Acik(Renk.PeynirSarisi, acik); k.Kenar = Renk.Kontur; k.KenarKalinligi = 2; return k; }
            gunluk.Normal = Sari(0); gunluk.Ustunde = Sari(0.15f); gunluk.Basili = Sari(0);
            var atolye = Tema.Dugme(Dil.Tr("Mutfağını kur"), () => Genel.EkranaGit(Genel.Duzenleyici));
            atolye.Ipucu = Dil.Tr("Kendi bölümünü çiz, pişir, arkadaşına gönder");
            var dugmeler = new[] { siparisler, gunluk, atolye };
            foreach (var d in dugmeler) { d.OdakAlir = false; d.YaziBoyu = 9; Tema.ParmagaGore(d, 11, UstDugmeBoyu); Ekle(d); }
            float x = dugmeler.Sum(d => d.EnAzBoyut().x + 6);
            x = (480 - x + 6) / 2;
            foreach (var d in dugmeler) { d.Konum = new Vector2(x, ustY); x += d.EnAzBoyut().x + 6; }

            int toplam = 0;
            for (int no = 1; no <= Bolumler.Sayi; no++)
                if (Genel.Ilerleme.BittiMi(no)) toplam += Bolumler.Yildiz(no, Genel.Ilerleme.EnIyi(no));
            _toplamMetni = $"{toplam} / {Bolumler.Sayi * 3}";
            var toplamYazi = Ekle(Tema.Yazi(_toplamMetni, Renk.PeynirSarisi, 11, true));
            toplamYazi.YatayHiza = Hiza.Sag;
            toplamYazi.Konum = new Vector2(Kart.xMax - 80, 2);
            toplamYazi.EnAz = new Vector2(80, 20);
            var istDugme = Ekle(new Dugme { OdakAlir = false, Ipucu = Dil.Tr("İstatistiklerin"), Normal = KutuStili.Bos(), Ustunde = KutuStili.Bos(), Basili = KutuStili.Bos() });
            istDugme.Konum = new Vector2(Kart.xMax - 96, 0);
            istDugme.EnAz = new Vector2(100, 26);
            istDugme.Tiklaninca = IstatistikleriAc;

            _onceki = OkDugmesi(Dil.Tr("◀ önceki sayfa"), -1);
            _sonraki = OkDugmesi(Dil.Tr("sonraki sayfa ▶"), 1);
            foreach (var ok in new[] { _onceki, _sonraki }) ok.EnAz = new Vector2(ok.IcEnAz().x + 10, 26);
            float okY = Kart.yMax + AltSerit / 2 + 2 - 13;
            _onceki.Konum = new Vector2(Kart.x - 5, okY);
            _sonraki.Konum = new Vector2(Kart.xMax + 5 - _sonraki.EnAzBoyut().x, okY);

            var ust = Ekle(new Dugum { TamKapla = true, Fare = FareFiltresi.Yoksay, Z = 5 });
            ust.Cizim = (t, n) => UstuCiz(t);

            _istatistik = Ekle(Tema.Pencere());
            _istatistik.Z = 10;
            _istatistik.Gizle();

            int odak = Genel.SeciliBolum;
            if (odak < 1 || odak > Bolumler.Sayi || !Genel.Ilerleme.AcikMi(odak)) odak = Genel.Ilerleme.SonAcik(Bolumler.Sayi);
            YapragiGoster(_sayfaNo[odak] / 2);
            OdakVer(_satirlar[odak]);
        }

        Dugme OkDugmesi(string metin, int yon)
        {
            var d = new Dugme(metin, () => Cevir(yon))
            {
                OdakAlir = false, Yazi = Yazitipi.Metin, YaziBoyu = 9, YaziRengi = Yaldiz, UstundeYaziRengi = Renk.PeynirSarisi,
                Normal = KutuStili.Bos(), Ustunde = KutuStili.Bos(), Basili = KutuStili.Bos(),
            };
            Ekle(d);
            return d;
        }

        /// <summary>Bölümleri sayfalara böler: her mutfak yeni bir sayfada başlar; çok bölümlü mutfak eşit parçalara yayılır.</summary>
        public static List<List<int>> SayfalaraBol()
        {
            var mutfaklar = new List<(int mutfak, List<int> nolar)>();
            for (int no = 1; no <= Bolumler.Sayi; no++)
            {
                int m = Bolumler.Liste[no - 1].Mutfak;
                var kayit = mutfaklar.FirstOrDefault(k => k.mutfak == m);
                if (kayit.nolar == null) { kayit = (m, new List<int>()); mutfaklar.Add(kayit); }
                kayit.nolar.Add(no);
            }
            var sayfalar = new List<List<int>>();
            foreach (var (_, nolar) in mutfaklar)
            {
                int parca = Mathf.CeilToInt(nolar.Count / (float)SayfaBasina);
                int boy = Mathf.CeilToInt(nolar.Count / (float)parca);
                for (int i = 0; i < parca; i++) sayfalar.Add(nolar.Skip(i * boy).Take(boy).ToList());
            }
            return sayfalar;
        }

        Dugum SayfaOlustur(List<int> nolar, int sira)
        {
            int mutfak = Bolumler.Liste[nolar[0] - 1].Mutfak;
            float yari = Kart.width / 2;
            var sayfa = Ekle(new Dugum { Konum = Kart.position + new Vector2(sira % 2 == 0 ? 0 : yari, 0), EnAz = new Vector2(yari, Kart.height), Fare = FareFiltresi.Yoksay });
            var baslik = sayfa.Ekle(Tema.Yazi(Bolumler.MutfakAdi(mutfak), Yesil, 15, true));
            baslik.YatayHiza = Hiza.Sol;
            baslik.Konum = new Vector2(16, 6);
            var notMetni = Bolumler.MutfakNotu(mutfak);
            int boy = 8;
            while (boy > 6 && Yazitipleri.Genislik(Yazitipi.Metin, notMetni, boy) > yari - 34) boy--;
            var notYazisi = sayfa.Ekle(Tema.Yazi(notMetni, Renk.Koyu(Soluk, 0.2f), boy));
            notYazisi.YatayHiza = Hiza.Sol;
            notYazisi.Konum = new Vector2(16, 27);
            float y = 42;
            foreach (int no in nolar)
            {
                _sayfaNo[no] = sira;
                int n = no;
                var satir = sayfa.Ekle(new MenuSatiri(no) { Konum = new Vector2(8, y), EnAz = new Vector2(yari - 16, SatirBoyu - 2) });
                satir.Tiklaninca = () => Oyna(n);
                _satirlar[no] = satir;
                y += SatirBoyu;
            }
            return sayfa;
        }

        void YapragiGoster(int yaprak)
        {
            _yaprak = Mathf.Clamp(yaprak, 0, _yaprakSayisi - 1);
            for (int i = 0; i < _sayfalar.Count; i++) _sayfalar[i].Gorunur = i / 2 == _yaprak;
            _onceki.Gorunur = _yaprak > 0;
            _sonraki.Gorunur = _yaprak < _yaprakSayisi - 1;
        }

        void Cevir(int yon, bool sagSayfa = false)
        {
            int yeni = _yaprak + yon;
            if (yeni < 0 || yeni >= _yaprakSayisi) return;
            YapragiGoster(yeni);
            Ses.Cal("kayma");
            _cevirme = 0;
            _cevirmeYonu = yon;
            int hedef = yeni * 2 + (sagSayfa ? 1 : 0);
            if (hedef >= _sayfalar.Count) hedef = yeni * 2;
            var acik = _satirlar.Where(kv => kv.Value.AgactaGorunur && !kv.Value.Kapali).OrderBy(kv => kv.Key).ToList();
            var secilen = acik.Where(kv => _sayfaNo[kv.Key] == hedef).Select(kv => kv.Value).FirstOrDefault()
                ?? acik.Select(kv => kv.Value).FirstOrDefault();
            if (secilen != null) OdakVer(secilen); else OdagiBirak();
        }

        void Oyna(int no)
        {
            Genel.SeciliBolum = no;
            Genel.EkranaGit(Genel.Oyun);
        }

        void Geri()
        {
            if (_istatistik.Gorunur) { _istatistik.Gizle(); return; }
            Genel.EkranaGit(Genel.AnaMenu);
        }

        static void Bosalt(Kutu icerik) => icerik.Temizle();

        void BasarimlariAc()
        {
            var icerik = _istatistik.Icerik;
            Bosalt(icerik);
            var kazanilan = Genel.Ilerleme.Basarimlar;
            var liste = Basarimlar.Liste;
            icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("Başarımlar: %d / %d"), kazanilan.Count, liste.Count), Renk.Kirmizi, 14, true));
            var izgara = icerik.Ekle(new TasFirin.Arayuz.Izgara { Sutun = 2, YatayAralik = 10, DikeyAralik = 1 });
            foreach (var b in liste)
            {
                var id = (string)b["id"];
                bool varMi = kazanilan.ContainsKey(id);
                var satir = new Kutu(false, 4) { EnAz = new Vector2(150, 0) };
                var kupa = satir.Ekle(new Dugum { EnAz = new Vector2(12, 16), Fare = FareFiltresi.Yoksay });
                kupa.Cizim = (t, n) => KupaCiz(t, varMi);
                var yazilar = satir.Ekle(new Kutu(true, -4));
                var ad = yazilar.Ekle(Tema.Yazi(Dil.Tr((string)b["ad"]), varMi ? Renk.Kontur : Soluk, 9, true));
                ad.YatayHiza = Hiza.Sol;
                var aciklama = yazilar.Ekle(Tema.Yazi(Dil.Tr((string)b["aciklama"]), varMi ? Renk.Kontur : Soluk, 7));
                aciklama.YatayHiza = Hiza.Sol;
                if (varMi) satir.Ipucu = Dil.Bicimle(Dil.Tr("Kazanıldı: %s"), kazanilan[id]);
                izgara.Ekle(satir);
            }
            var sira = icerik.Ekle(new Kutu(false, 6) { Hiza = KutuHizasi.Orta });
            var geri = Tema.Dugme(Dil.Tr("İstatistikler"), IstatistikleriAc);
            var kapat = Tema.Dugme(Dil.Tr("Kapat"), () => _istatistik.Gizle());
            Tema.BirincilYap(kapat);
            foreach (var d in new[] { geri, kapat }) { d.YaziBoyu = 9; sira.Ekle(d); }
            _istatistik.Hazirla();
            kapat.OdakAl();
        }

        static void KupaCiz(Tuval t, bool varMi)
        {
            var altin = varMi ? Renk.Hex("e0a82e") : Renk.Hex("cfc4b4");
            var kontur = varMi ? Renk.Kontur : Soluk;
            var govde = new[] { new Vector2(2, 3), new Vector2(10, 3), new Vector2(9, 8), new Vector2(6, 10), new Vector2(3, 8) };
            t.Cokgen(govde, altin);
            t.CokluCizgi(M.Kapat(govde), kontur, 1);
            t.Dikdortgen(new Rect(5, 10, 2, 3), kontur);
            t.Dikdortgen(new Rect(3, 13, 6, 2), kontur);
        }

        void IstatistikleriAc()
        {
            var icerik = _istatistik.Icerik;
            Bosalt(icerik);
            icerik.Aralik = 3;
            var ilerleme = Genel.Ilerleme;
            var top = Istatistik.Toplam(ilerleme);
            icerik.Ekle(Tema.Yazi(Dil.Tr("İstatistiklerin"), Renk.Kirmizi, 15, true));
            foreach (var satir in new[] {
                Dil.Bicimle(Dil.Tr("Oynanan süre: %s"), Istatistik.SureMetni(top["sure"])),
                Dil.Bicimle(Dil.Tr("Biten bölüm: %d / %d"), (int)top["biten"], Bolumler.Sayi),
                Dil.Bicimle(Dil.Tr("Deneme: %d   Geri alma: %d   İpucu: %d"), (int)top["deneme"], (int)top["geri"], (int)top["ipucu"]) })
                icerik.Ekle(Tema.Yazi(satir, Renk.Kontur, 10));
            var zorlar = Istatistik.EnZorlar(ilerleme);
            if (zorlar.Count > 0)
            {
                icerik.Ekle(Tema.Yazi(Dil.Tr("En çok uğraştıranlar:"), Renk.Kontur, 10, true));
                foreach (int no in zorlar)
                {
                    var i = ilerleme.Istatistigi(no);
                    icerik.Ekle(Tema.Yazi($"{no}. {Bolumler.BolumAdi(no)}: {Istatistik.SureMetni(i["sure"])}, {(int)i["deneme"]} {Dil.Tr("deneme")}", Renk.Kontur, 9));
                }
            }
            icerik.Ekle(Tema.Yazi(Dil.Tr("Bu sayılar yalnızca bu cihazdaki kayıtta durur."), Renk.Acik(Renk.Kontur, 0.4f), 8));
            var sira = icerik.Ekle(new Kutu(false, 6) { Hiza = KutuHizasi.Orta });
            var basarim = Tema.Dugme(Dil.Bicimle(Dil.Tr("Başarımlar: %d / %d"), ilerleme.Basarimlar.Count, Basarimlar.Liste.Count), BasarimlariAc);
            var kopyala = Tema.Dugme(Dil.Tr("CSV olarak kopyala"), null);
            kopyala.Tiklaninca = () => { Pano.Kopyala(Istatistik.Csv(ilerleme)); kopyala.Metin = Dil.Tr("Kopyalandı!"); };
            var kapat = Tema.Dugme(Dil.Tr("Kapat"), () => _istatistik.Gizle());
            Tema.BirincilYap(kapat);
            foreach (var d in new[] { basarim, kopyala, kapat }) { d.YaziBoyu = 9; sira.Ekle(d); }
            _istatistik.Goster();
            _istatistik.Hazirla();
            kapat.OdakAl();
        }

        public override bool Girdi(Olay o)
        {
            if (_istatistik.Gorunur) return false;
            int kayma = _kaydirma.Olay(o);
            if (kayma != 0) { Cevir(kayma, kayma < 0); return true; }
            if (o.Tur != OlayTuru.Tus) return false;
            var odak = Odak as MenuSatiri;
            bool sag = o.Tus == KeyCode.RightArrow || o.Tus == KeyCode.D;
            bool sol = o.Tus == KeyCode.LeftArrow || o.Tus == KeyCode.A;
            bool yukari = o.Tus == KeyCode.UpArrow || o.Tus == KeyCode.W;
            bool asagi = o.Tus == KeyCode.DownArrow || o.Tus == KeyCode.S;
            if (odak == null)
            {
                if (sag) { Cevir(1); return true; }
                if (sol) { Cevir(-1, true); return true; }
                return false;
            }
            int sira = _sayfaNo[odak.No];
            bool sagSayfada = sira % 2 == 1;
            var buSayfa = AcikSatirlar(sira);
            int i = buSayfa.IndexOf(odak);
            if (yukari || asagi)
            {
                OdakVer(buSayfa[(i + (asagi ? 1 : -1) + buSayfa.Count) % buSayfa.Count]);
                return true;
            }
            if (sag && (sagSayfada || sira == _sayfalar.Count - 1)) { Cevir(1); return true; }
            if (sol && !sagSayfada) { Cevir(-1, true); return true; }
            if (sag || sol)
            {
                var karsi = AcikSatirlar(sagSayfada ? sira - 1 : sira + 1);
                if (karsi.Count > 0) OdakVer(karsi[Mathf.Min(i, karsi.Count - 1)]);
                return true;
            }
            return false;
        }

        List<MenuSatiri> AcikSatirlar(int sayfa) =>
            _satirlar.Where(kv => _sayfaNo[kv.Key] == sayfa && !kv.Value.Kapali).OrderBy(kv => kv.Key).Select(kv => kv.Value).ToList();

        public override void IslenmemisGirdi(Olay o)
        {
            if (o.Iptal) Geri();
        }

        public override void Guncelle(float dt)
        {
            if (_cevirme >= 0) { _cevirme += dt / CevirmeSuresi; if (_cevirme >= 1) _cevirme = -1; }
        }

        static Vector2[] SayfaKagidi(int yan)
        {
            float orta = Kart.center.x, dis = yan < 0 ? Kart.x : Kart.xMax;
            return new[] { new Vector2(dis, Kart.y), new Vector2(orta, Kart.y + 4), new Vector2(orta, Kart.yMax + 3), new Vector2(dis, Kart.yMax) };
        }

        public override void KendiniCiz(Tuval t)
        {
            t.Dikdortgen(new Rect(0, 0, 480, 270), Masa);
            for (int x = 0; x < 480; x += 12) t.Cizgi(new Vector2(x, 0), new Vector2(x, 270), Renk.Koyu(Masa, 0.08f), 1);
            float orta = Kart.center.x;
            var kapak = Rect.MinMaxRect(Kart.xMin - 9, Kart.yMin - 5, Kart.xMax + 9, Kart.yMax + AltSerit);
            t.Dikdortgen(new Rect(kapak.position + new Vector2(3, 6), kapak.size), Renk.Koyu(Masa, 0.5f));
            t.Dikdortgen(kapak, Kapak);
            t.Dikdortgen(M.Buyut(kapak, -3), Renk.Acik(Kapak, 0.25f), false, 0.6f);
            t.Dikdortgen(kapak, Renk.Kontur, false, 1.5f);
            t.Dikdortgen(new Rect(orta - 5, kapak.y, 10, Kart.yMax + 6 - kapak.y), Renk.Koyu(Kapak, 0.3f));
            for (int i = 5; i > 0; i--)
                foreach (int yan in new[] { -1, 1 })
                {
                    var kagit = SayfaKagidi(yan);
                    for (int k = 0; k < 4; k++) kagit[k] += new Vector2(k == 0 || k == 3 ? yan * i * 1.1f : 0, i);
                    t.Cokgen(kagit, Renk.Koyu(Kagit, 0.05f + i * 0.03f));
                    t.CokluCizgi(new[] { kagit[0], kagit[3], kagit[2] }, new Color(0.55f, 0.47f, 0.38f, 0.6f), 0.5f);
                }
            foreach (int yan in new[] { -1, 1 })
            {
                var kagit = SayfaKagidi(yan);
                t.Cokgen(kagit, Kagit);
                t.CokluCizgi(M.Kapat(kagit), KagitCizgisi, 0.8f);
                var ic = new Rect(yan < 0 ? Kart.x + 6 : orta + 8, Kart.y + 8, Kart.width / 2 - 14, Kart.height - 14);
                t.Dikdortgen(ic, Yaldiz, false, 1.2f);
                t.Dikdortgen(M.Buyut(ic, -3), Yaldiz, false, 0.5f);
            }
            for (int i = 0; i < 12; i++)
            {
                float a = 0.16f * Mathf.Pow(1 - i / 12f, 2);
                t.Dikdortgen(new Rect(orta - i - 1, Kart.y + 4, 1, Kart.height - 1), new Color(0.25f, 0.15f, 0.08f, a));
                t.Dikdortgen(new Rect(orta + i, Kart.y + 4, 1, Kart.height - 1), new Color(0.25f, 0.15f, 0.08f, a));
            }
            foreach (int yan in new[] { -1, 1 })
                t.Dikdortgen(new Rect(yan < 0 ? Kart.x + 1 : Kart.xMax - 4, Kart.y + 1, 3, Kart.height - 1), new Color(1, 1, 1, 0.35f));
            if (_yaprak < _yaprakSayisi - 1) KivrikKose(t, new Vector2(Kart.xMax, Kart.yMax), -1);
            if (_yaprak > 0) KivrikKose(t, new Vector2(Kart.x, Kart.yMax), 1);
            float yaziEni = Yazitipleri.Genislik(Yazitipi.Baslik, _toplamMetni, 11);
            var yildiz = Enumerable.Range(0, 10).Select(i => new Vector2(Kart.xMax - yaziEni - 10, 12) + M.Aci(-Mathf.PI / 2 + Mathf.PI * i / 5f) * (i % 2 == 0 ? 6 : 2.6f)).ToArray();
            t.Cokgen(yildiz, Renk.PeynirSarisi);
            t.CokluCizgi(M.Kapat(yildiz), Renk.Kontur, 1);
            if (_yaprakSayisi > 1)
                t.Yazi(Yazitipi.Metin, new Vector2(Kart.x, Kart.yMax + AltSerit - 3), Dil.Bicimle(Dil.Tr("sayfa %d / %d"), _yaprak + 1, _yaprakSayisi), Hiza.Orta, Kart.width, 8, Yaldiz);
        }

        static void KivrikKose(Tuval t, Vector2 kose, int yon)
        {
            const float b = 13;
            t.Cokgen(new[] { kose, kose + new Vector2(yon * b, 0), kose + new Vector2(0, -b) }, Renk.Koyu(Masa, 0.2f));
            var kivrim = new[] { kose + new Vector2(yon * b, 0), kose + new Vector2(0, -b), kose + new Vector2(yon * b * 0.85f, -b * 0.85f) };
            t.Cokgen(kivrim, Renk.Koyu(Kagit, 0.12f));
            t.CokluCizgi(M.Kapat(kivrim), new Color(0.55f, 0.47f, 0.38f, 0.9f), 0.8f);
        }

        /// <summary>Godot'daki ease(x, eğri) eğri &lt; 0 için: yavaş başlar, ortada hızlanır, yavaş iner.</summary>
        static float Yumusat(float x, float egri)
        {
            x = Mathf.Clamp01(x);
            float e = -egri;
            return x < 0.5f ? Mathf.Pow(x * 2, e) * 0.5f : (1 - Mathf.Pow(1 - (x - 0.5f) * 2, e)) * 0.5f + 0.5f;
        }

        void UstuCiz(Tuval t)
        {
            if (_cevirme >= 0)
            {
                float u = Yumusat(_cevirme, -1.8f);
                float aci = Mathf.PI * u;
                float orta = Kart.center.x, yari = Kart.width / 2;
                float x = orta + _cevirmeYonu * yari * Mathf.Cos(aci);
                float kalk = Mathf.Sin(aci);
                float ust = Kart.y - kalk * 12, alt = Kart.yMax + kalk * 6;
                var yaprak = new[] { new Vector2(orta, Kart.y + 4), new Vector2(x, ust), new Vector2(x, alt), new Vector2(orta, Kart.yMax + 3) };
                t.Cokgen(new[] { yaprak[0] + new Vector2(0, 4), yaprak[1] + new Vector2(6 * _cevirmeYonu, 10), yaprak[2] + new Vector2(6 * _cevirmeYonu, 4), yaprak[3] },
                    new Color(0.2f, 0.1f, 0.05f, 0.18f * kalk));
                float golge = Mathf.Abs(Mathf.Cos(aci));
                t.Cokgen(yaprak, Renk.Koyu(Kagit, 0.18f * (1 - golge)));
                for (int i = 0; i < 7; i++)
                {
                    float f = 0.18f + i * 0.1f;
                    t.Cizgi(new Vector2(Mathf.Lerp(orta, x, 0.15f), Mathf.Lerp(Kart.y, Kart.yMax, f)), new Vector2(Mathf.Lerp(orta, x, 0.8f), Mathf.Lerp(ust, alt, f)),
                        new Color(0.6f, 0.53f, 0.44f, 0.35f * golge), 2);
                }
                t.CokluCizgi(M.Kapat(yaprak), new Color(0.55f, 0.47f, 0.38f, 0.9f), 1);
            }
            MumMuhur(t, new Vector2(Kart.xMax - 3, Kart.y + 3));
        }

        static void MumMuhur(Tuval u, Vector2 m)
        {
            var kenar = Enumerable.Range(0, 22).Select(i =>
            {
                float a = M.Tau * i / 22f;
                return m + M.Aci(a) * (13 + Mathf.Sin(a * 5 + 1.3f) * 0.9f + Mathf.Sin(a * 3) * 0.6f);
            }).ToArray();
            u.Cokgen(kenar.Select(n => n + new Vector2(1.2f, 2)).ToArray(), new Color(0.2f, 0.05f, 0.03f, 0.35f));
            u.Cokgen(kenar, Muhur);
            u.CokluCizgi(M.Kapat(kenar), Renk.Koyu(Muhur, 0.45f), 1);
            u.Cokgen(new[] { m + new Vector2(-3, 12), m + new Vector2(2, 12.5f), m + new Vector2(0, 17) }, Muhur);
            u.Yay(m, 9.5f, 0, M.Tau, 24, Renk.Koyu(Muhur, 0.3f), 1.4f);
            u.Yay(m, 8.3f, 0, M.Tau, 24, Renk.Acik(Muhur, 0.18f), 0.7f);
            var acik = Renk.Acik(Muhur, 0.35f);
            u.Yay(m + new Vector2(0, 4), 6, Mathf.PI, M.Tau, 12, acik, 1.4f);
            u.Cizgi(m + new Vector2(-6, 4), m + new Vector2(-6, 5.5f), acik, 1.4f);
            u.Cizgi(m + new Vector2(6, 4), m + new Vector2(6, 5.5f), acik, 1.4f);
            u.Cizgi(m + new Vector2(-8, 5.5f), m + new Vector2(8, 5.5f), acik, 1.4f);
            u.Yazi(Yazitipi.Baslik, m + new Vector2(-8, 3.6f), "TF", Hiza.Orta, 16, 7, acik);
            u.Yay(m + new Vector2(-1, -1), 11, Mathf.PI * 1.05f, Mathf.PI * 1.45f, 6, new Color(1, 1, 1, 0.35f), 1.2f);
        }

        /// <summary>Menüdeki bir pizza satırı (bir bölüm). İçini kendisi çizer; fareyle ya da odakla sarı yanar.</summary>
        class MenuSatiri : Dugme
        {
            static readonly Dictionary<string, string> AracResimleri = new Dictionary<string, string>
            {
                ["rende"] = "rende", ["bıçak"] = "bicak", ["soyacak"] = "soyacak", ["tava"] = "tava", ["ızgara"] = "izgara",
                ["havan"] = "havan", ["çöp"] = "cop", ["yağlı zemin"] = "yagli", ["kedi"] = "kedi",
            };
            static readonly Color SolukYazi = Renk.Hex("b3a593"), Yanan = Renk.Hex("ffe89a");

            public readonly int No;
            readonly bool _bitti, _acik;
            readonly List<string> _resimler, _araclar;

            public MenuSatiri(int no)
            {
                No = no;
                var ilerleme = Genel.Ilerleme;
                _bitti = ilerleme.BittiMi(no);
                _acik = ilerleme.AcikMi(no);
                Kapali = !_acik;
                OdakStil = null;
                _resimler = Bolumler.Liste[no - 1].Tarif.Where(Atlas.VarMi).ToList();
                _araclar = Bolumler.EtiketListesi(no).Where(AracResimleri.ContainsKey).Select(a => AracResimleri[a]).Where(Atlas.VarMi).ToList();
                if (_bitti)
                {
                    Ipucu = Dil.Bicimle(Dil.Tr("En iyi: %d hamle"), ilerleme.EnIyi(no));
                    Ekle(new Yildizlar(Bolumler.Yildiz(no, ilerleme.EnIyi(no)), 4.5f));
                }
            }

            public override void Yerlestir()
            {
                base.Yerlestir();
                foreach (var y in Cocuklar.OfType<Yildizlar>())
                {
                    var b = y.EnAzBoyut();
                    y.Konum = new Vector2(Boyut.x - b.x - 6, 3);
                    y.Boyut = b;
                }
            }

            public override void KendiniCiz(Tuval t)
            {
                if (_acik && (FareUstunde || Odakta || Basiliyor))
                {
                    var s = KutuStili.Yap(Yanan, Renk.Saydam);
                    s.KenarKalinligi = 0;
                    s.KoseYaricapi = 4;
                    s.Ciz(t, Alan);
                }
                var koyu = _acik ? Renk.Kontur : SolukYazi;
                var kirmizi = _acik ? Renk.Kirmizi : Renk.Hex("d2b2a8");
                t.Yazi(Yazitipi.Baslik, new Vector2(1, No >= 100 ? 22 : 23), No.ToString(), Hiza.Orta, 26, No >= 100 ? 12 : 16, kirmizi);
                t.Yazi(Yazitipi.Baslik, new Vector2(30, 14), Bolumler.BolumAdi(No), Hiza.Sol, 0, 11, koyu);
                float x = 30;
                if (_acik)
                {
                    foreach (var r in _resimler) { t.Resim(r, new Rect(x, 17, 13, 13)); x += 14; }
                    if (_araclar.Count > 0)
                    {
                        t.Cizgi(new Vector2(x + 2, 18), new Vector2(x + 2, 29), Renk.Hex("d9c7a0"), 1);
                        x += 6;
                        foreach (var r in _araclar) { t.Resim(r, new Rect(x, 17, 13, 13)); x += 14; }
                    }
                }
                else
                {
                    var adlar = Bolumler.Liste[No - 1].Tarif.Select(a => Bolumler.MalzemeAdi(a).ToLower()).ToList();
                    float yer = Boyut.x - 6 - 58 - 30;
                    int boy = 8;
                    var yazi = string.Join(", ", adlar);
                    if (Yazitipleri.Genislik(Yazitipi.Metin, yazi, boy) > yer) boy = 7;
                    while (adlar.Count > 1 && Yazitipleri.Genislik(Yazitipi.Metin, yazi, boy) > yer)
                    {
                        adlar.RemoveAt(adlar.Count - 1);
                        yazi = string.Join(", ", adlar) + "…";
                    }
                    t.Yazi(Yazitipi.Metin, new Vector2(30, 27), yazi, Hiza.Sol, 0, boy, koyu);
                }
                float sag = Boyut.x - 6;
                if (_bitti)
                    t.Yazi(Yazitipi.Metin, new Vector2(sag - 60, 27), Dil.Bicimle(Dil.Tr("%d hamle"), Genel.Ilerleme.EnIyi(No)), Hiza.Sag, 60, 8, Renk.Hex("8a7a6a"));
                else if (_acik) EgikEtiket(t, new Vector2(sag - 32, 23), Dil.Tr("Şefin önerisi"), Renk.FeslegenYesili, Renk.UnBeyazi, true);
                else EgikEtiket(t, new Vector2(sag - 26, 23), Dil.Tr("Bugün yok"), Renk.Saydam, Renk.Hex("b5485a"), false);
            }

            public override void UstunuCiz(Tuval t) { }

            static void EgikEtiket(Tuval t, Vector2 merkez, string yazi, Color zemin, Color renk, bool dolu)
            {
                float en = Yazitipleri.Genislik(Yazitipi.Baslik, yazi, 9);
                var kutu = new Rect(-en / 2 - 5, -8, en + 10, 15);
                t.Itele(merkez, (dolu ? 5f : -6f) * Mathf.Deg2Rad);
                if (dolu) t.Dikdortgen(kutu, zemin); else t.Dikdortgen(kutu, renk, false, 1.5f);
                t.Yazi(Yazitipi.Baslik, new Vector2(-en / 2, 4), yazi, Hiza.Sol, 0, 9, renk);
                t.Cek();
            }
        }
    }
}
