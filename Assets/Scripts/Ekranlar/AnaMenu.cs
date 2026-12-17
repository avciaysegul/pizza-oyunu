using System;
using System.Collections.Generic;
using System.Linq;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Ana menü (Godot'daki betikler/menu.gd): akşam saatinde pizzacının dükkân önü. Kapı kısa bir beklemeden
    /// sonra açılır; ardında Oyuna başla, Siparişler, Ayarlar (ve masaüstünde Çıkış). Dükkândan alınan süsler
    /// dükkânın önünde görünür.
    /// </summary>
    public class AnaMenu : Ekran
    {
        const float KapiBekleme = 1f, KapiSuresi = 0.9f, BalonBekleme = 0.25f, GulmeSuresi = 1.5f, KapiBoslugu = 23f, ZeminY = 238f;
        // Üç düğmeli kapı: düğmeler kanatlara daha yakın; kapının üstünden içerideki zemine kadar; telefonda düğme boyu.
        const float KapiBosluguUclu = 17f, KapiIciBoyu = 126f, ParmakDugmeBoyu = 30f;
        static readonly Rect AsciYeri = new Rect(74, 148, 60, 60), Vitrin = new Rect(56, 98, 214, 112), KapiYeri = new Rect(318, 94, 104, 144);
        static readonly Vector2 Boy = new Vector2(480, 270);
        static readonly string[] Selamlar = { "Bugün nasıl bir pizza yapalım?", "Fırın hazır, hamur hazır. Ya sen?",
            "Bugün hangi pizzayı pişiriyoruz?", "Taş fırın kızdı, haydi başlayalım!" };
        const string DukkanAdi = "Taş Fırın Pizzacısı";
        static readonly Color Gok = Renk.Hex("243039"), Cephe = Renk.Hex("ead9bd"), CepheAlt = Renk.Hex("c9a77c"), Tabela = Renk.Hex("1f5a33"),
            Altin = Renk.Hex("e8c45a"), Ahsap = Renk.Hex("4a2a18"), Kapi = Renk.Hex("7a3b22"), VitrinIsigi = Renk.Hex("f6b14a"),
            Iceri = Renk.Hex("f7c873"), Kaldirim = Renk.Hex("8f989e"), Kirmizi = Renk.Kirmizi, Krem = Renk.Hex("fff8ec"),
            Kontur = Renk.Kontur, Ten = Renk.Hex("f6c7a1");

        float _kapi, _balon, _zaman, _gulme = -1;
        bool _kapiAciliyor, _fareKedide, _fareAscida;
        readonly Sevme _sevme = new Sevme();
        string _selam = "";
        Kutu _dugmeler;
        Dugum _kapiAlani;
        Tuval _t;

        static Ilerleme I => Genel.Ilerleme;
        static bool Yerinde(string id) => Dukkan.YerindeMi(I, id);

        public override void Hazirla()
        {
            if (Genel.GelenKod != "" && Genel.GelenKoduAc != null && Genel.GelenKoduAc()) return;
            _selam = Dil.Tr(Selamlar[UnityEngine.Random.Range(0, Selamlar.Length)]);

            _dugmeler = Ekle(new Kutu(true, 5));
            _dugmeler.Konum = KapiYeri.position + new Vector2(KapiBoslugu, 30);
            _dugmeler.EnAz = new Vector2(KapiYeri.width - KapiBoslugu * 2, 0);
            _dugmeler.Saydamlik = 0;
            _dugmeler.Gorunur = false;
            var basla = Tema.Dugme(Dil.Tr("Oyuna başla"), () => Genel.EkranaGit(Genel.BolumSecme));
            Tema.BirincilYap(basla);
            basla.YaziBoyu = 9;
            basla.Normal = DarYap(basla.Normal); basla.Ustunde = DarYap(basla.Ustunde); basla.Basili = DarYap(basla.Basili);
            basla.EnAz = new Vector2(0, 21);
            _dugmeler.Ekle(basla);
            _dugmeler.Ekle(SiparislerDugmesi());
            _dugmeler.Ekle(Tema.Dugme(Dil.Tr("Ayarlar"), () => Genel.EkranaGit(Genel.AyarlarEkrani)));
            // Web'de oyunu kapatmak tarayıcı sekmesinin, telefonda telefonun işi.
            if (!Uclu)
                _dugmeler.Ekle(Tema.Dugme(Dil.Tr("Çıkış"), Application.Quit));
            float ikincil = 18;
            if (Uclu)
            {
                // Üç düğme: açık kanatların arasına (kanatlar ~14.5 piksel) sığacak kadar geniş, hepsi aynı
                // boyda, üçü birlikte kapının içinde dikey olarak ortada. Telefonda parmak boyunda.
                ikincil = Tema.Dokunmatik ? ParmakDugmeBoyu : 23;
                basla.EnAz = new Vector2(0, ikincil);
                basla.YaziBoyu = Tema.Dokunmatik ? 10 : 9;
                _dugmeler.Aralik = 6;
                _dugmeler.Konum = new Vector2(KapiYeri.x + KapiBosluguUclu,
                    KapiYeri.y + (KapiIciBoyu - (ikincil * 3 + 6 * 2)) / 2);
                _dugmeler.EnAz = new Vector2(KapiYeri.width - KapiBosluguUclu * 2, 0);
            }
            foreach (var d in _dugmeler.Cocuklar.Skip(1).OfType<Dugme>())
            {
                d.YaziBoyu = Uclu && Tema.Dokunmatik ? 10 : 9;
                d.EnAz = new Vector2(0, ikincil);
                d.Normal = Ince(d.Normal); d.Ustunde = Ince(d.Ustunde); d.Basili = Ince(d.Basili);
            }
            // Yazısı geniş gelen düğme (yazı tipi, dil) kapıdan taşmasın: yazısı sığana dek küçülür.
            float en = _dugmeler.EnAz.x;
            foreach (var d in _dugmeler.Cocuklar.OfType<Dugme>())
                while (d.EnAzBoyut().x > en && d.YaziBoyu > 7) d.YaziBoyu--;

            // Fare kapalı kapının üstüne gelince kapı beklemeden açılır.
            _kapiAlani = Ekle(new Dugum { Konum = KapiYeri.position, EnAz = KapiYeri.size, Fare = FareFiltresi.Durdur });
            _kapiAlani.FareGirdi = KapiyiAc;
            _kapiAlani.TiklandiOlayi = _ => KapiyiAc();

            Gecis.Yeni(this).Bekle(BalonBekleme).Cagir(Gul).Degistir(0.45f, t => _balon = t, true);
            Zamanlayici.Sonra(KapiBekleme, KapiyiAc, this);
        }

        /// <summary>Kapıda üç düğme var (Çıkış yok): web'de ve telefonda.</summary>
        static bool Uclu => Application.platform == RuntimePlatform.WebGLPlayer || Application.isMobilePlatform;

        static KutuStili DarYap(KutuStili s) { var k = s.Kopya(); k.Sol = 4; k.Sag = 4; return k; }
        static KutuStili Ince(KutuStili s) { var k = s.Kopya(); k.Ust = 2; k.Alt = 2; return k; }

        void KapiyiAc()
        {
            if (_kapiAciliyor) return;
            _kapiAciliyor = true;
            _kapiAlani.Fare = FareFiltresi.Yoksay;
            Gecis.Yeni(this).Degistir(KapiSuresi, t => _kapi = t, true).Cagir(DugmeleriGoster);
        }

        /// <summary>Peynir sarısı Siparişler düğmesi; sağ kenarında bugün bekleyen müşteri sayısı.</summary>
        Dugme SiparislerDugmesi()
        {
            if (Siparisler.TahtayiDoldur(I, new Zar())) I.Kaydet();
            var d = Tema.Dugme(Dil.Tr("Siparişler"), () => Genel.TahtayaGit(Genel.AnaMenu));
            var sari = Renk.PeynirSarisi;
            int sayi = Siparisler.Bekleyen(I);
            // Üç düğmeli kapıda düğmeler kanatlara yakın: rozet düğmenin dışına taşmasın, içinde yazının sağında dursun.
            bool iceride = Uclu && sayi > 0;
            KutuStili Stil(Color c) { var k = KutuStili.Yap(c, Kontur); k.Sol = 4; k.Sag = iceride ? 16 : 4; k.Ust = 2; k.Alt = 2; return k; }
            d.Normal = Stil(sari); d.Ustunde = Stil(Renk.Acik(sari, 0.15f)); d.Basili = Stil(Renk.Koyu(sari, 0.1f));
            d.YaziRengi = Kontur; d.UstundeYaziRengi = Kontur;
            if (sayi > 0)
            {
                d.Ipucu = Dil.Bicimle(Dil.Tr("Bugün %d müşteri bekliyor"), sayi);
                d.Cizim = (t, n) =>
                {
                    var m = new Vector2(n.Boyut.x - (iceride ? 9 : 1), n.Boyut.y / 2);
                    t.Daire(m, 6.5f, Kontur);
                    t.Daire(m, 5.3f, Kirmizi);
                    t.Yazi(Yazitipi.Baslik, m + new Vector2(-6, 3.2f), sayi.ToString(), Hiza.Orta, 12, 9, Krem);
                };
            }
            return d;
        }

        void DugmeleriGoster()
        {
            _dugmeler.Gorunur = true;
            Gecis.Yeni(_dugmeler).Degistir(0.25f, t => _dugmeler.Saydamlik = Mathf.Clamp01(t), false);
            ((Dugme)_dugmeler.Cocuklar[0]).OdakAl();
        }

        public override bool Girdi(Olay o)
        {
            // Kediye dokunmak onu sever; olay işlenmiş sayılmaz, kapı yine açılır.
            if (o.Tur == OlayTuru.FareBas && Atlas.VarMi("kedi") && M.Buyut(KediYeri(), 4).Contains(o.Konum))
            {
                _sevme.Sev();
                Ses.Cal("miyav");
                _fareKedide = true;
            }
            return false;
        }

        public override void IslenmemisGirdi(Olay o)
        {
            if (_dugmeler.Gorunur) return;
            if ((o.Tur == OlayTuru.Tus && !o.Tekrar) || o.Tur == OlayTuru.FareBas) KapiyiAc();
        }

        public override void Guncelle(float dt)
        {
            _zaman += dt;
            _sevme.Ilerlet(dt);
            if (_gulme >= 0) { _gulme += dt; if (_gulme > GulmeSuresi) _gulme = -1; }
            bool ustunde = AsciYeri.Contains(FareKonumu);
            if (ustunde && !_fareAscida) Gul();
            _fareAscida = ustunde;
            bool kedide = Atlas.VarMi("kedi") && M.Buyut(KediYeri(), 2).Contains(FareKonumu);
            if (kedide && !_fareKedide) Ses.Cal("miyav");
            _fareKedide = kedide;
        }

        Rect KediYeri() => new Rect(Yerinde("saksi") ? 446 : 430, ZeminY - 22, 30, 30);

        void Gul() { if (_gulme < 0) _gulme = 0; }

        // --- Çizim ---

        public override void KendiniCiz(Tuval t)
        {
            _t = t;
            t.Dikdortgen(new Rect(Vector2.zero, Boy), Gok);
            t.Dikdortgen(new Rect(36, 30, 408, ZeminY - 30), Cephe);
            t.Dikdortgen(new Rect(36, ZeminY - 20, 408, 20), CepheAlt);
            t.Cizgi(new Vector2(36, ZeminY - 20), new Vector2(444, ZeminY - 20), Renk.Koyu(CepheAlt, 0.2f), 1);
            TabelaCiz();
            Tente();
            VitrinArkasi();
            AtesCiz();
            OnCiz();
            CanliCiz();
        }

        void AtesCiz()
        {
            var firin = new Vector2(Vitrin.x + 150, Vitrin.yMax - 4);
            float isik = 0.5f + 0.3f * Mathf.Sin(_zaman * 3.1f) + 0.2f * Mathf.Sin(_zaman * 7.7f);
            YarimDaire(firin, 30, Color.Lerp(Renk.Hex("2b120a"), Renk.Hex("5a240e"), isik * 0.6f));
            Alev.Ciz(_t, firin, 46, 27, _zaman);
        }

        void OnCiz()
        {
            VitrinOnu();
            if (Yerinde("cicek")) Ciceklik();
            KapiCiz();
            KaldirimCiz();
            if (Yerinde("paspas"))
            {
                var paspas = new Rect(KapiYeri.x + 14, ZeminY + 1, KapiYeri.width - 28, 7);
                _t.Dikdortgen(paspas, Renk.Koyu(Kirmizi, 0.1f));
                _t.Dikdortgen(M.Buyut(paspas, -1.5f), Renk.Acik(Kirmizi, 0.15f), false, 1);
                _t.Dikdortgen(paspas, Kontur, false, 1);
            }
            if (Yerinde("bisiklet")) Bisiklet(new Vector2(30, ZeminY + 26));
            if (Yerinde("masa")) Masa(new Vector2(120, ZeminY + 28));
            if (Yerinde("vespa")) Vespa(new Vector2(180, ZeminY + 27));
            if (Yerinde("pano")) Pano(new Vector2(236, ZeminY + 30));
            if (Yerinde("saksi")) { Saksi(new Vector2(296, ZeminY)); Saksi(new Vector2(436, ZeminY)); }
            if (!Atlas.VarMi("kedi")) return;
            var kedi = KediYeri();
            var govde = _sevme.Alan(kedi, Ses.Ayarlar.AzHareket);
            bool sepet = Yerinde("yatak");
            if (sepet) KediSepeti(new Vector2(kedi.center.x, ZeminY + 5), true);
            if (Yerinde("balik")) OyuncakBalik(new Vector2(kedi.x - 15, ZeminY + 24));
            if (Yerinde("mama")) MamaKabi(new Vector2(kedi.x - 2, ZeminY + 21));
            if (Yerinde("yumak")) Yumak(new Vector2(kedi.xMax - 4, ZeminY + 23));
            _t.Resim("kedi", govde);
            if (sepet) KediSepeti(new Vector2(kedi.center.x, ZeminY + 5), false);
            if (Yerinde("fiyonk"))
            {
                _t.Donusum(govde.position, 0, govde.size / 128f);
                Fiyonk(new Vector2(100, 22));
                _t.DonusumSifirla();
            }
            if (Yerinde("tasma"))
            {
                _t.Donusum(govde.position, 0, govde.size / 128f);
                _t.Yay(new Vector2(64, 30), 52, Mathf.PI * 0.36f, Mathf.PI * 0.64f, 14, Kontur, 9);
                _t.Yay(new Vector2(64, 30), 52, Mathf.PI * 0.36f, Mathf.PI * 0.64f, 14, Kirmizi, 6);
                _t.Daire(new Vector2(64, 90), 7, Kontur);
                _t.Daire(new Vector2(64, 90), 5.5f, Altin);
                _t.Cizgi(new Vector2(59, 91), new Vector2(69, 91), Kontur, 1.5f);
                _t.DonusumSifirla();
            }
            _sevme.KalpleriCiz(_t, new Vector2(kedi.center.x, kedi.y + 2), 8, Ses.Ayarlar.AzHareket);
        }

        void CanliCiz()
        {
            if (I.AlindiMi("tabela")) TabelaAmpulleri();
            if (Yerinde("saat")) DuvarSaati(new Vector2(424, 39));
            if (Yerinde("guvercin")) { Guvercin(new Vector2(370, 48), 1, 0); Guvercin(new Vector2(390, 48), -1, 1.7f); }
            if (Yerinde("neon")) NeonDilim(new Vector2(79, 37));
            if (Yerinde("can")) KapiCani(new Vector2(KapiYeri.center.x, KapiYeri.y));
            if (Yerinde("bayrak")) Bayrak(new Vector2(441, 124));
            if (Yerinde("fener")) FenerDizisi();
            if (Yerinde("lamba")) SokakLambasi(new Vector2(14, ZeminY + 24));
            if (Atlas.VarMi("kedi") && Yerinde("kelebek"))
                Kelebek(KediYeri().center + new Vector2(Mathf.Sin(_zaman * 1.1f) * 16, -24 + Mathf.Sin(_zaman * 2.3f) * 5));
        }

        static Color A(Color c, float a) => new Color(c.r, c.g, c.b, a);
        void Kapali(Vector2[] p, Color c, float k) => _t.CokluCizgi(M.Kapat(p), c, k);

        void FenerDizisi()
        {
            var renkler = new[] { Renk.Hex("ff6b6b"), Renk.Hex("ffd23f"), Renk.Hex("6bd4ff"), Renk.Hex("8be07a") };
            var onceki = Vector2.zero;
            for (int i = 0; i < 41; i++)
            {
                float x = 40 + i * 10;
                float y = 86 + Mathf.Sin(M.PozMod(x - 40, 100) / 100 * Mathf.PI) * 7;
                var nokta = new Vector2(x, y);
                if (i > 0) _t.Cizgi(onceki, nokta, Kontur, 1);
                onceki = nokta;
                if (i % 2 == 1)
                {
                    var renk = renkler[(i / 2) % renkler.Length];
                    float parlak = 0.6f + 0.4f * Mathf.Sin(_zaman * 2 + i * 0.7f);
                    _t.Daire(nokta + new Vector2(0, 3), 4, A(renk, 0.25f * parlak));
                    _t.Daire(nokta + new Vector2(0, 3), 2.2f, Color.Lerp(renk, Color.white, 0.3f * parlak));
                }
            }
        }

        void Bisiklet(Vector2 taban)
        {
            var arka = taban + new Vector2(0, -8);
            var on = arka + new Vector2(30, 0);
            foreach (var teker in new[] { arka, on })
            {
                _t.Yay(teker, 8, 0, M.Tau, 20, Kontur, 2.5f);
                _t.Yay(teker, 6.5f, 0, M.Tau, 20, Renk.Hex("5a5f68"), 1);
            }
            var sele = arka + new Vector2(8, -13);
            var gidon = on + new Vector2(-4, -17);
            var c13 = arka + new Vector2(13, 0);
            var s2 = sele + new Vector2(2, 2);
            var g4 = gidon + new Vector2(1, 4);
            foreach (var (a, b) in new[] { (arka, s2), (arka, c13), (c13, s2), (c13, g4), (s2, g4), (on, gidon) })
            {
                _t.Cizgi(a, b, Kontur, 3.5f);
                _t.Cizgi(a, b, Kirmizi, 2);
            }
            _t.Cizgi(sele + new Vector2(-3, 0), sele + new Vector2(5, 0), Kontur, 2.5f);
            _t.Cizgi(gidon, gidon + new Vector2(-5, -1), Kontur, 2);
            var sepet = new Rect(on + new Vector2(-3, -22), new Vector2(12, 8));
            _t.Dikdortgen(sepet, Renk.Hex("c99a5a"));
            _t.Dikdortgen(sepet, Kontur, false, 1);
            var kutu = new Rect(sepet.position + new Vector2(1, -3), new Vector2(10, 3));
            _t.Dikdortgen(kutu, Krem);
            _t.Dikdortgen(kutu, Kontur, false, 1);
        }

        void Pano(Vector2 taban)
        {
            _t.Cizgi(taban + new Vector2(-22, 0), taban + new Vector2(-16, -34), Ahsap, 2.5f);
            _t.Cizgi(taban + new Vector2(22, 0), taban + new Vector2(16, -34), Ahsap, 2.5f);
            var tahta = new[] { taban + new Vector2(-20, -6), taban + new Vector2(-15, -33), taban + new Vector2(15, -33), taban + new Vector2(20, -6) };
            _t.Cokgen(tahta, Renk.Hex("2f3b33"));
            Kapali(tahta, Ahsap, 1.5f);
            var satirlar = new[] {
                (Yazitipi.Metin, Dil.Tr("Günün pizzası"), 6, -24f, Renk.Hex("f6d86b")),
                (Yazitipi.Baslik, Dil.Tr(Gunluk.Bolum().Ad), 7, -14f, Renk.Hex("eef0e8")) };
            foreach (var (yazi, metin, b, y, renk) in satirlar)
            {
                int boy = b;
                while (boy > 3 && Yazitipleri.Genislik(yazi, metin, boy) > 30) boy--;
                _t.Yazi(yazi, taban + new Vector2(-19, y), metin, Hiza.Orta, 38, boy, renk);
            }
        }

        void Saksi(Vector2 taban)
        {
            foreach (var y in new[] { new Vector2(-6, -15), new Vector2(6, -15), new Vector2(0, -19) }) _t.Daire(taban + y, 4.5f, Renk.Hex("2e6b34"));
            foreach (var c in new[] { new Vector2(-5, -20), new Vector2(5, -21), new Vector2(0, -25), new Vector2(-1, -17) })
            {
                _t.Daire(taban + c, 3.2f, Renk.Hex("e2384d"));
                _t.Daire(taban + c, 1.1f, Renk.Hex("ffd8a0"));
            }
            var saksi = new[] { taban + new Vector2(-8, -12), taban + new Vector2(8, -12), taban + new Vector2(6, 0), taban + new Vector2(-6, 0) };
            _t.Cokgen(saksi, Renk.Hex("c0623a"));
            Kapali(saksi, Kontur, 1);
            _t.Dikdortgen(new Rect(taban + new Vector2(-9, -14), new Vector2(18, 3)), Renk.Hex("a24f2c"));
        }

        void TabelaCiz()
        {
            var alan = new Rect(124, 6, 232, 42);
            _t.Dikdortgen(M.Buyut(alan, 2), Altin);
            _t.Dikdortgen(alan, Tabela);
            _t.Dikdortgen(M.Buyut(alan, -3), Altin, false, 1);
            TabelaYazisi(alan);
        }

        void TabelaAmpulleri()
        {
            var alan = new Rect(124, 6, 232, 42);
            int adim = 0;
            foreach (var (a, b) in new[] { (alan.position, new Vector2(alan.xMax, alan.y)), (new Vector2(alan.x, alan.yMax), alan.max) })
                for (int i = 0; i < 15; i++)
                {
                    var m = Vector2.Lerp(a, b, (i + 0.5f) / 15);
                    bool yanik = (adim + (int)(_zaman * 4)) % 3 != 0;
                    if (yanik) _t.Daire(m, 3.4f, new Color(1, 0.85f, 0.4f, 0.3f));
                    _t.Daire(m, 1.7f, yanik ? Renk.Hex("fff3b0") : Renk.Hex("8a7a4a"));
                    adim++;
                }
        }

        /// <summary>Tabela Lilita One ile yazılır; onda ş yok: s yazılıp çengeli elle çizilir.</summary>
        void TabelaYazisi(Rect alan)
        {
            var yazi = Yazitipi.Logo;
            var ad = Dil.Tr(DukkanAdi);
            var metin = ad.Replace("ş", "s");
            int boy = 26;
            while (boy > 12 && Yazitipleri.Genislik(yazi, metin, boy) > alan.width - 18) boy--;
            float sol = alan.center.x - Yazitipleri.Genislik(yazi, metin, boy) / 2;
            float taban = alan.center.y + Yazitipleri.Yukselti(yazi, boy) * 0.36f;
            var cengeller = new List<float>();
            for (int i = 0; i < ad.Length; i++)
                if (ad[i] == 'ş')
                    cengeller.Add(sol + Yazitipleri.Genislik(yazi, metin.Substring(0, i), boy) + Yazitipleri.Genislik(yazi, "s", boy) / 2);
            foreach (var (kay, renk) in new[] { (new Vector2(1, 2), Renk.Koyu(Tabela, 0.5f)), (Vector2.zero, Renk.Hex("f4d46a")) })
            {
                _t.Yazi(yazi, new Vector2(sol, taban) + kay, metin, Hiza.Sol, 0, boy, renk);
                float k = boy / 26f;
                foreach (var x in cengeller)
                {
                    var u = new Vector2(x, taban) + kay;
                    var cengel = new[] { new Vector2(0, -1.5f), new Vector2(0.4f, 1.6f), new Vector2(2.1f, 3), new Vector2(1.6f, 4.9f), new Vector2(-1.8f, 5.6f) }
                        .Select(n => u + n * k).ToArray();
                    _t.CokluCizgi(cengel, renk, 2.6f * k);
                }
            }
        }

        void Tente()
        {
            const float Ust = 56, Alt = 78, Serit = 20;
            float x = 28; int i = 0;
            bool italyan = Yerinde("tente");
            while (x < 452)
            {
                var renk = i % 2 == 0 ? Kirmizi : Krem;
                if (italyan) renk = new[] { Renk.Hex("1f8a4c"), Krem, Kirmizi }[i % 3];
                _t.Dikdortgen(new Rect(x, Ust, Serit, Alt - Ust), renk);
                _t.Daire(new Vector2(x + Serit / 2, Alt), Serit / 2, renk);
                x += Serit; i++;
            }
            _t.Dikdortgen(new Rect(26, Ust - 4, 428, 5), Renk.Koyu(italyan ? Renk.Hex("1f8a4c") : Kirmizi, 0.35f));
        }

        void VitrinArkasi()
        {
            _t.Dikdortgen(M.Buyut(Vitrin, 5), Ahsap);
            _t.Dikdortgen(Vitrin, VitrinIsigi);
            YarimDaire(new Vector2(Vitrin.x + 150, Vitrin.yMax - 4), 46, Renk.Hex("8a3b22"));
        }

        void VitrinOnu()
        {
            var cam = Vitrin;
            _t.Dikdortgen(new Rect(cam.x, cam.yMax - 4, cam.width, 4), Renk.Hex("8a3b22"));
            if (Yerinde("sarimsak")) Sarimsak(cam.position + new Vector2(10, 0));
            Oduller(cam);
            if (Atlas.VarMi("asci"))
            {
                // Gülerken her "ha"da hafifçe yukarı esner ve başını geriye atar; ayakları yerinde kalır.
                float ha = _gulme >= 0 ? Mathf.Abs(Mathf.Sin(_gulme / GulmeSuresi * Mathf.PI * 3)) : 0;
                var ayak = new Vector2(AsciYeri.center.x, AsciYeri.yMax);
                float olcek = AsciYeri.width / 128f;
                var donus = Matrix4x4.TRS(ayak + new Vector2(0, -1.5f * ha), Quaternion.Euler(0, 0, -0.06f * ha * Mathf.Rad2Deg),
                    new Vector3(1 - 0.02f * ha, 1 + 0.05f * ha, 1));
                var yerel = Matrix4x4.TRS(new Vector3(-AsciYeri.width / 2, -AsciYeri.height, 0), Quaternion.identity, new Vector3(olcek, olcek, 1));
                _t.Itele(donus * yerel);
                _t.Resim("asci", new Rect(0, 0, 128, 128));
                AsciKiyafeti();
                if (Yerinde("sapka")) AltinSapka();
                if (_gulme >= 0) GulenYuz(ha);
                _t.Cek();
            }
            var yansima = new Color(1, 1, 1, 0.22f);
            _t.Cizgi(cam.position + new Vector2(150, 24), cam.position + new Vector2(120, 70), yansima, 6);
            _t.Cizgi(cam.position + new Vector2(176, 24), cam.position + new Vector2(156, 54), yansima, 3);
            _t.Dikdortgen(cam, Ahsap, false, 2);
            KonusmaBalonu(cam);
        }

        void Oduller(Rect cam)
        {
            var kupalar = new[] { "kupa_bronz", "kupa_gumus", "kupa_altin" }.Where(Yerinde).ToList();
            bool diploma = Yerinde("diploma");
            if (kupalar.Count == 0 && !diploma) return;
            var raf = new Vector2(cam.xMax - 52, cam.y + 40);
            if (kupalar.Count > 0)
            {
                _t.Dikdortgen(new Rect(raf, new Vector2(46, 3)), Ahsap);
                _t.Dikdortgen(new Rect(raf, new Vector2(46, 3)), Kontur, false, 1);
                var renkler = new Dictionary<string, Color> { ["kupa_bronz"] = Renk.Hex("c27a3a"), ["kupa_gumus"] = Renk.Hex("c9d1d8"), ["kupa_altin"] = UrunResmi.Altin };
                for (int i = 0; i < kupalar.Count; i++)
                {
                    _t.Donusum(raf + new Vector2(9 + i * 14, 0), 0, new Vector2(0.4f, 0.4f));
                    UrunResmi.Kupa(_t, Vector2.zero, renkler[kupalar[i]]);
                }
                _t.DonusumSifirla();
            }
            if (diploma) UrunResmi.Diploma(_t, raf + new Vector2(23, kupalar.Count > 0 ? -28 : 4), 0.5f);
        }

        void KonusmaBalonu(Rect cam)
        {
            if (_balon <= 0.01f) return;
            const int YaziBoy = 10;
            float genislik = Yazitipleri.Genislik(Yazitipi.Metin, _selam, YaziBoy) + 16;
            var kuyruk = new Vector2(cam.x + 56, cam.yMax - 60);
            var alan = new Rect(cam.x + 30, cam.y + 10, genislik, 24);
            float olcek = Mathf.Clamp(_balon, 0, 1.2f);
            _t.Donusum(kuyruk * (1 - olcek), 0, new Vector2(olcek, olcek));
            var uc = new[] { new Vector2(alan.x + 18, alan.yMax - 1), new Vector2(alan.x + 32, alan.yMax - 1), kuyruk };
            _t.Cokgen(uc, Krem);
            _t.CokluCizgi(new[] { uc[0], uc[2], uc[1] }, Kontur, 1);
            var kutu = KutuStili.Yap(Krem, Kontur);
            kutu.KenarKalinligi = 1;
            kutu.KoseYaricapi = 10;
            var golge = KutuStili.Yap(new Color(0, 0, 0, 0.18f), Renk.Saydam);
            golge.KoseYaricapi = 10;
            golge.Ciz(_t, new Rect(alan.position + new Vector2(1, 2), alan.size));
            kutu.Ciz(_t, alan);
            _t.Cizgi(uc[0] + new Vector2(1, 0), uc[1] - new Vector2(1, 0), Krem, 2);
            _t.Yazi(Yazitipi.Metin, new Vector2(alan.x, alan.y + 16), _selam, Hiza.Orta, alan.width, YaziBoy, Kontur);
            _t.DonusumSifirla();
        }

        void GulenYuz(float ha)
        {
            foreach (float x in new[] { 52f, 76f })
            {
                _t.Daire(new Vector2(x, 57), 6.5f, Ten);
                _t.Yay(new Vector2(x, 61), 5, Mathf.PI * 1.12f, Mathf.PI * 1.88f, 10, Kontur, 2.6f);
            }
            foreach (float x in new[] { 44f, 84f }) _t.Daire(new Vector2(x, 66), 6, Renk.Hex("f49a8a", 0.25f + 0.3f * ha));
            float derinlik = 3.5f + 5 * ha;
            var agiz = new List<Vector2> { new Vector2(55, 75), new Vector2(73, 75) };
            for (int i = 1; i < 12; i++)
            {
                float aci = Mathf.PI * i / 12f;
                agiz.Add(new Vector2(64 + Mathf.Cos(aci) * 9, 75 + Mathf.Sin(aci) * derinlik));
            }
            _t.Cokgen(agiz, Renk.Hex("7a1f1f"));
            _t.Dikdortgen(new Rect(57.5f, 75, 13, Mathf.Min(2.2f, derinlik * 0.4f)), Renk.Hex("fff8ec"));
            _t.CokluCizgi(M.Kapat(agiz), Kontur, 1.2f);
        }

        void AsciKiyafeti()
        {
            if (Yerinde("onluk"))
            {
                var onluk = new[] { new Vector2(46, 88), new Vector2(82, 88), new Vector2(86, 124), new Vector2(42, 124) };
                _t.Cokgen(onluk, Kirmizi);
                Kapali(onluk, Kontur, 2);
                _t.Daire(new Vector2(64, 106), 9, Renk.Hex("e8a24a"));
                _t.Daire(new Vector2(64, 106), 7, Renk.Hex("f6d26b"));
                foreach (var c in new[] { new Vector2(61, 103), new Vector2(67, 105), new Vector2(62, 109) }) _t.Daire(c, 1.8f, Kirmizi);
            }
            if (Yerinde("fular"))
            {
                var fular = new[] { new Vector2(50, 84), new Vector2(78, 84), new Vector2(64, 100) };
                _t.Cokgen(fular, Renk.Hex("1f8a4c"));
                Kapali(fular, Kontur, 2);
                _t.Daire(new Vector2(64, 86), 4.5f, Renk.Hex("1f8a4c"));
                _t.Yay(new Vector2(64, 86), 4.5f, 0, M.Tau, 12, Kontur, 1.5f);
            }
            if (Yerinde("rozet"))
            {
                var yildiz = Enumerable.Range(0, 10).Select(i => new Vector2(50, 97) + M.Aci(-Mathf.PI / 2 + Mathf.PI * i / 5f) * (i % 2 == 0 ? 7 : 3.2f)).ToArray();
                _t.Cokgen(yildiz, Altin);
                Kapali(yildiz, Kontur, 1.5f);
            }
            if (Yerinde("gozluk"))
            {
                foreach (var g in new[] { new Vector2(52, 56), new Vector2(76, 56) })
                {
                    _t.Yay(g, 8, 0, M.Tau, 18, Kontur, 2.5f);
                    _t.Daire(g + new Vector2(-3, -3), 1.6f, new Color(1, 1, 1, 0.6f));
                }
                _t.Yay(new Vector2(64, 58), 4, Mathf.PI * 1.15f, Mathf.PI * 1.85f, 6, Kontur, 2);
            }
            if (Yerinde("elde_kurek"))
            {
                _t.Cizgi(new Vector2(104, 112), new Vector2(116, 30), Renk.Hex("6b4226"), 5);
                _t.Cizgi(new Vector2(104, 112), new Vector2(116, 30), Renk.Hex("a8743f"), 3);
                var kurek = new Rect(106, 2, 22, 26);
                _t.Dikdortgen(kurek, Renk.Hex("c99556"));
                _t.Dikdortgen(kurek, Kontur, false, 2);
                _t.Daire(new Vector2(104, 106), 8, Ten);
                _t.Yay(new Vector2(104, 106), 8, 0, M.Tau, 14, Kontur, 2);
            }
            if (Yerinde("dilim"))
            {
                _t.Cokgen(new[] { new Vector2(10, 82), new Vector2(34, 82), new Vector2(22, 104) }, Renk.Hex("ffd23f"));
                _t.Dikdortgen(new Rect(9, 78, 26, 5), Renk.Hex("e0a04a"));
                foreach (var c in new[] { new Vector2(17, 87), new Vector2(26, 89), new Vector2(21, 95) }) _t.Daire(c, 2.5f, Kirmizi);
                _t.CokluCizgi(new[] { new Vector2(9, 78), new Vector2(35, 78), new Vector2(35, 83), new Vector2(22, 104), new Vector2(9, 83), new Vector2(9, 78) }, Kontur, 1.8f);
                _t.Daire(new Vector2(24, 104), 8, Ten);
                _t.Yay(new Vector2(24, 104), 8, 0, M.Tau, 14, Kontur, 2);
            }
            if (Yerinde("biyik"))
                foreach (float yon in new[] { -1f, 1f })
                {
                    var uc = new Vector2(64 + 21 * yon, 69);
                    _t.Yay(uc + new Vector2(4 * yon, -4), 5, yon > 0 ? Mathf.PI * 0.5f : 0, yon > 0 ? Mathf.PI * 2 : Mathf.PI * 1.5f, 12, Renk.Hex("5a3320"), 4);
                }
        }

        void DuvarSaati(Vector2 m)
        {
            var simdi = DateTime.Now;
            _t.Daire(m, 8.5f, Kontur);
            _t.Daire(m, 7.2f, Krem);
            for (int i = 0; i < 12; i++) _t.Cizgi(m + M.Aci(M.Tau * i / 12) * 5.6f, m + M.Aci(M.Tau * i / 12) * 6.6f, Kontur, 0.8f);
            float dakika = simdi.Minute + simdi.Second / 60f;
            float saat = simdi.Hour % 12 + dakika / 60f;
            _t.Cizgi(m, m + M.Aci(M.Tau * saat / 12 - Mathf.PI / 2) * 3.6f, Kontur, 1.5f);
            _t.Cizgi(m, m + M.Aci(M.Tau * dakika / 60 - Mathf.PI / 2) * 5.4f, Kontur, 1);
            _t.Cizgi(m, m + M.Aci(M.Tau * simdi.Second / 60f - Mathf.PI / 2) * 5.8f, Kirmizi, 0.6f);
            _t.Daire(m, 1, Kirmizi);
        }

        void Guvercin(Vector2 ayak, float yon, float faz)
        {
            bool gaga = M.PozMod(_zaman * 1.3f + faz, 3) < 0.35f;
            var bas = ayak + new Vector2(5 * yon, -9 + (gaga ? 4 : 0));
            var govde = new[] { ayak + new Vector2(-7 * yon, -6), ayak + new Vector2(-2 * yon, -10), ayak + new Vector2(5 * yon, -7),
                ayak + new Vector2(4 * yon, -2), ayak + new Vector2(-3 * yon, -1) };
            _t.Cokgen(govde, Renk.Hex("8d95a8"));
            Kapali(govde, Kontur, 1);
            _t.Cizgi(ayak + new Vector2(-1 * yon, -6), ayak + new Vector2(3 * yon, -5), Renk.Hex("6b7284"), 1.5f);
            _t.Daire(bas, 2.6f, Renk.Hex("7d8598"));
            _t.Yay(bas, 2.6f, 0, M.Tau, 10, Kontur, 0.8f);
            _t.Daire(bas + new Vector2(0.8f * yon, -0.6f), 0.6f, Kontur);
            _t.Cizgi(bas + new Vector2(2.4f * yon, 0.4f), bas + new Vector2(4 * yon, 1), Renk.Hex("e0a04a"), 1.2f);
            _t.Cizgi(ayak + new Vector2(-1, -1), ayak + new Vector2(-1, 0), Renk.Hex("e07a5f"), 1);
            _t.Cizgi(ayak + new Vector2(1, -1), ayak + new Vector2(1, 0), Renk.Hex("e07a5f"), 1);
        }

        void KapiCani(Vector2 tepe)
        {
            float sallanma = Mathf.Sin(Mathf.Clamp01(_kapi) * Mathf.PI) * 0.5f * Mathf.Sin(_zaman * 14) + Mathf.Sin(_zaman * 1.4f) * 0.04f;
            _t.Cizgi(tepe, tepe + new Vector2(0, 4), Kontur, 1);
            _t.Donusum(tepe + new Vector2(0, 4), sallanma);
            var can = new[] { new Vector2(-2.5f, 0), new Vector2(2.5f, 0), new Vector2(4, 6), new Vector2(6, 9), new Vector2(-6, 9), new Vector2(-4, 6) };
            _t.Cokgen(can, Altin);
            Kapali(can, Kontur, 1);
            _t.Cizgi(new Vector2(-1.5f, 2), new Vector2(-2.5f, 7), new Color(1, 1, 1, 0.5f), 1);
            _t.Daire(new Vector2(0, 10), 1.5f, Kontur);
            _t.DonusumSifirla();
        }

        void Bayrak(Vector2 dip)
        {
            var uc = dip + new Vector2(26, -20);
            _t.Cizgi(dip, uc, Kontur, 1.8f);
            _t.Daire(uc, 1.6f, Altin);
            var renkler = new[] { Renk.Hex("1f8a4c"), Krem, Kirmizi };
            for (int i = 0; i < 3; i++)
            {
                var ust = Vector2.Lerp(dip, uc, 0.35f + i * 0.2f);
                var altUst = Vector2.Lerp(dip, uc, 0.55f + i * 0.2f);
                float dalga = Mathf.Sin(_zaman * 3 + i * 0.9f) * 1.5f;
                _t.Cokgen(new[] { ust, altUst, altUst + new Vector2(dalga, 16), ust + new Vector2(dalga * 0.6f, 16) }, renkler[i]);
            }
            var ilk = Vector2.Lerp(dip, uc, 0.35f);
            var son = Vector2.Lerp(dip, uc, 0.95f);
            _t.CokluCizgi(new[] { ilk, son, son + new Vector2(Mathf.Sin(_zaman * 3 + 1.8f) * 1.5f, 16), ilk + new Vector2(Mathf.Sin(_zaman * 3) * 0.9f, 16), ilk }, Kontur, 1);
        }

        void Sarimsak(Vector2 tepe)
        {
            _t.Cizgi(tepe, tepe + new Vector2(0, 34), Renk.Hex("c9a86a"), 2);
            for (int i = 0; i < 6; i++)
            {
                var m = tepe + new Vector2(i % 2 == 0 ? -3 : 3, 7 + i * 5);
                _t.Daire(m, 4, Renk.Hex("f5efe0"));
                _t.Yay(m, 4, 0, M.Tau, 12, Kontur, 0.8f);
                _t.Cizgi(m + new Vector2(0, -3), m + new Vector2(0, 3), Renk.Hex("d9c9a8"), 0.8f);
            }
        }

        void OyuncakBalik(Vector2 m)
        {
            var govde = new[] { m + new Vector2(-6, 0), m + new Vector2(-1, -3.5f), m + new Vector2(5, -1), m + new Vector2(8, -4),
                m + new Vector2(8, 4), m + new Vector2(5, 1), m + new Vector2(-1, 3.5f) };
            _t.Cokgen(govde, Renk.Hex("6bd4ff"));
            Kapali(govde, Kontur, 1);
            _t.Daire(m + new Vector2(-3, -0.5f), 0.9f, Kontur);
        }

        void Fiyonk(Vector2 m)
        {
            var pembe = Renk.Hex("ff6fae");
            foreach (float yon in new[] { -1f, 1f })
            {
                var kanat = new[] { m, m + new Vector2(14 * yon, -9), m + new Vector2(14 * yon, 9) };
                _t.Cokgen(kanat, pembe);
                Kapali(kanat, Kontur, 3);
            }
            _t.Daire(m, 5, Renk.Koyu(pembe, 0.15f));
            _t.Yay(m, 5, 0, M.Tau, 12, Kontur, 3);
        }

        void Kelebek(Vector2 m)
        {
            float cirp = 0.35f + 0.65f * Mathf.Abs(Mathf.Sin(_zaman * 12));
            foreach (float yon in new[] { -1f, 1f })
            {
                _t.Donusum(m, 0, new Vector2(cirp * yon, 1));
                _t.Cokgen(new[] { Vector2.zero, new Vector2(4, -4), new Vector2(5, 0), new Vector2(0, 1) }, Renk.Hex("ffb347"));
                _t.Cokgen(new[] { Vector2.zero, new Vector2(4, 1), new Vector2(3, 4) }, Renk.Hex("ff7f50"));
            }
            _t.DonusumSifirla();
            _t.Cizgi(m + new Vector2(0, -2), m + new Vector2(0, 2), Kontur, 1);
        }

        void SokakLambasi(Vector2 taban)
        {
            var tepe = taban + new Vector2(0, -140);
            float isik = 0.85f + Mathf.Sin(_zaman * 7) * 0.04f + Mathf.Sin(_zaman * 2.3f) * 0.05f;
            _t.Daire(tepe + new Vector2(8, 6), 26, new Color(1, 0.85f, 0.45f, 0.10f * isik));
            _t.Daire(tepe + new Vector2(8, 6), 14, new Color(1, 0.85f, 0.45f, 0.16f * isik));
            _t.Dikdortgen(new Rect(taban.x - 2, tepe.y, 4, taban.y - tepe.y), Kontur);
            _t.Dikdortgen(new Rect(taban.x - 5, taban.y - 6, 10, 6), Kontur);
            _t.Yay(tepe + new Vector2(5, 0), 5, Mathf.PI, M.Tau, 8, Kontur, 2);
            var fener = new[] { tepe + new Vector2(3, 3), tepe + new Vector2(13, 3), tepe + new Vector2(11, 13), tepe + new Vector2(5, 13) };
            _t.Cokgen(fener, Color.Lerp(Renk.Hex("ffe08a"), Renk.Hex("fff6d0"), isik - 0.8f));
            Kapali(fener, Kontur, 1.5f);
            _t.Dikdortgen(new Rect(tepe + new Vector2(2, 1), new Vector2(12, 3)), Kontur);
            _t.Cizgi(tepe + new Vector2(8, 3), tepe + new Vector2(8, 13), Kontur, 1);
        }

        void KediSepeti(Vector2 m, bool arka)
        {
            if (arka)
            {
                _t.Cokgen(M.Elips(m, new Vector2(15, 6), 0, M.Tau, 16), Renk.Hex("a8743f"));
                _t.Cokgen(M.Elips(m, new Vector2(12.5f, 4), 0, M.Tau, 16), Kirmizi);
                return;
            }
            var on = M.Elips(m, new Vector2(15, 6), 0, Mathf.PI, 16);
            var govde = new List<Vector2> { m + new Vector2(15, 0) };
            govde.AddRange(on.Select(p => p + new Vector2(0, 3)));
            govde.Add(m + new Vector2(-15, 0));
            _t.Cokgen(govde, Renk.Hex("c99556"));
            for (int x = -12; x < 14; x += 4)
                _t.Cizgi(m + new Vector2(x, 1), m + new Vector2(x - 1, 8.5f - Mathf.Abs(x) * 0.2f), Renk.Hex("8a5a2b"), 1);
            _t.CokluCizgi(govde, Kontur, 1.2f);
            _t.CokluCizgi(on, Renk.Hex("e2b77a"), 1.5f);
        }

        void MamaKabi(Vector2 m)
        {
            var kap = new[] { m + new Vector2(-7, -3), m + new Vector2(7, -3), m + new Vector2(5, 3), m + new Vector2(-5, 3) };
            foreach (var c in new[] { new Vector2(-4, -4), new Vector2(-1, -5), new Vector2(2, -4.5f), new Vector2(4.5f, -3.5f), new Vector2(0.5f, -3.5f) })
                _t.Daire(m + c, 1.6f, Renk.Hex("b5713a"));
            _t.Cokgen(kap, Renk.Hex("4a8fd6"));
            Kapali(kap, Kontur, 1.2f);
            _t.Cizgi(m + new Vector2(-6, -1.5f), m + new Vector2(6, -1.5f), Renk.Hex("8fc8ff"), 1);
        }

        void Yumak(Vector2 m)
        {
            var pembe = Renk.Hex("ff8ac0");
            _t.CokluCizgi(new[] { m + new Vector2(-4, 3), m + new Vector2(-9, 5), m + new Vector2(-13, 2), m + new Vector2(-17, 5) }, Renk.Koyu(pembe, 0.15f), 1);
            _t.Daire(m, 4.5f, pembe);
            _t.Yay(m + new Vector2(-1.5f, 0.5f), 3, -0.6f, 1.8f, 6, Renk.Koyu(pembe, 0.25f), 1);
            _t.Yay(m + new Vector2(2, -1), 3, 2.2f, 4.6f, 6, Renk.Koyu(pembe, 0.25f), 1);
            _t.Yay(m, 4.5f, 0, M.Tau, 14, Kontur, 1);
        }

        void NeonDilim(Vector2 m)
        {
            bool yanik = M.PozMod(_zaman, 3) > 0.25f;
            var pembe = yanik ? Renk.Hex("ff5fa2") : Renk.Hex("7a3a55");
            var sari = yanik ? Renk.Hex("ffd23f") : Renk.Hex("7a6a3a");
            var dilim = new[] { m + new Vector2(-12, -9), m + new Vector2(12, -9), m + new Vector2(0, 12) };
            _t.Dikdortgen(new Rect(m + new Vector2(-16, -12), new Vector2(32, 26)), Renk.Hex("2b1d16"));
            if (yanik) _t.Cokgen(dilim, new Color(1, 0.37f, 0.64f, 0.18f));
            Kapali(dilim, pembe, 2);
            _t.Cizgi(m + new Vector2(-12, -6), m + new Vector2(12, -6), sari, 2);
            foreach (var c in new[] { new Vector2(-4, -2), new Vector2(3, 0), new Vector2(-1, 5) }) _t.Yay(m + c, 1.8f, 0, M.Tau, 8, pembe, 1.2f);
        }

        void Ciceklik()
        {
            var kutu = new Rect(Vitrin.x + 6, Vitrin.yMax + 4, Vitrin.width - 12, 7);
            var renkler = new[] { Renk.Hex("e2384d"), Renk.Hex("ffd23f"), Renk.Hex("ff8ac0"), Renk.Hex("f5f0e6") };
            for (int i = 0; i < 22; i++)
            {
                float x = kutu.x + 5 + i * (kutu.width - 10) / 21f;
                _t.Daire(new Vector2(x, kutu.y - 1), 3, Renk.Hex("2e6b34"));
                _t.Daire(new Vector2(x + 1, kutu.y - 4 - (i % 3)), 2.2f, renkler[i % renkler.Length]);
            }
            _t.Dikdortgen(kutu, Renk.Hex("8a5a32"));
            _t.Dikdortgen(kutu, Kontur, false, 1);
        }

        void Masa(Vector2 taban)
        {
            foreach (float yon in new[] { -1f, 1f })
            {
                var s = taban + new Vector2(17 * yon, 0);
                _t.Cizgi(s + new Vector2(-4, 0), s + new Vector2(-4, -9), Ahsap, 2);
                _t.Cizgi(s + new Vector2(4, 0), s + new Vector2(4, -9), Ahsap, 2);
                _t.Dikdortgen(new Rect(s + new Vector2(-5, -10), new Vector2(10, 2.5f)), Ahsap);
                _t.Cizgi(s + new Vector2(5 * yon, -10), s + new Vector2(5 * yon, -19), Ahsap, 2);
            }
            _t.Cizgi(taban, taban + new Vector2(0, -42), Renk.Hex("cfcfcf"), 1.5f);
            _t.Dikdortgen(new Rect(taban + new Vector2(-11, -15), new Vector2(22, 3)), Krem);
            _t.Dikdortgen(new Rect(taban + new Vector2(-11, -15), new Vector2(22, 3)), Kontur, false, 1);
            _t.Cizgi(taban + new Vector2(-1, -12), taban + new Vector2(-1, 0), Kontur, 2);
            var semsiye = new[] { taban + new Vector2(-24, -33), taban + new Vector2(0, -43), taban + new Vector2(24, -33) };
            for (int i = 0; i < 4; i++)
            {
                var a = Vector2.Lerp(semsiye[0], semsiye[2], i / 4f);
                var b = Vector2.Lerp(semsiye[0], semsiye[2], (i + 1) / 4f);
                _t.Cokgen(new[] { semsiye[1], a, b }, i % 2 == 0 ? Kirmizi : Krem);
            }
            Kapali(semsiye, Kontur, 1);
        }

        void Vespa(Vector2 taban)
        {
            foreach (var teker in new[] { taban + new Vector2(-13, -5), taban + new Vector2(14, -5) })
            {
                _t.Daire(teker, 5.5f, Kontur);
                _t.Daire(teker, 2.5f, Renk.Hex("9a9a9a"));
            }
            var govde = new[] { taban + new Vector2(-20, -8), taban + new Vector2(-18, -17), taban + new Vector2(-4, -18),
                taban + new Vector2(-2, -10), taban + new Vector2(8, -10), taban + new Vector2(13, -28), taban + new Vector2(17, -28),
                taban + new Vector2(18, -9), taban + new Vector2(-20, -8) };
            _t.Cokgen(govde.Take(8).ToArray(), Kirmizi);
            _t.CokluCizgi(govde, Kontur, 1.2f);
            _t.Dikdortgen(new Rect(taban + new Vector2(-17, -21), new Vector2(12, 3.5f)), Renk.Hex("5a3320"));
            _t.Cizgi(taban + new Vector2(10, -30), taban + new Vector2(21, -30), Kontur, 2);
            _t.Daire(taban + new Vector2(18, -24), 2.2f, Renk.Hex("fff3b0"));
        }

        void AltinSapka()
        {
            var koyu = Renk.Hex("b8902e");
            var toplar = new[] { (new Vector2(45, 19), 15f), (new Vector2(83, 19), 15f), (new Vector2(64, 13), 17f) };
            foreach (var (m, r) in toplar) _t.Daire(m, r + 2, Kontur);
            _t.Dikdortgen(new Rect(34, 24, 60, 22), Kontur);
            foreach (var (m, r) in toplar) _t.Daire(m, r, Altin);
            _t.Dikdortgen(new Rect(36, 26, 56, 18), Altin);
            _t.Dikdortgen(new Rect(36, 36, 56, 8), koyu);
            _t.Daire(new Vector2(56, 8), 4, Renk.Hex("fff3b0"));
            _t.Cizgi(new Vector2(76, 30), new Vector2(80, 30), Renk.Hex("fff3b0"), 2);
        }

        void YarimDaire(Vector2 merkez, float r, Color renk) =>
            _t.Cokgen(Enumerable.Range(0, 25).Select(i => merkez + M.Aci(Mathf.PI + Mathf.PI * i / 24f) * r).ToArray(), renk);

        void KapiCiz()
        {
            var yer = KapiYeri;
            _t.Dikdortgen(M.Buyut(yer, 5), Ahsap);
            _t.Dikdortgen(yer, Iceri);
            _t.Dikdortgen(new Rect(yer.x, yer.yMax - 18, yer.width, 18), Renk.Hex("d99a4e"));
            for (int x = (int)yer.x + 10; x < (int)yer.xMax; x += 14)
                _t.Cizgi(new Vector2(x, yer.yMax - 18), new Vector2(x - 6, yer.yMax), Renk.Hex("c2833a"), 1);
            // Çift kanatlı kapı: iki kanat menteşelerinden içeri döner, açıldıkça daralır ve kararır.
            float k = Mathf.Max(_kapi, 0);
            float yari = yer.width / 2;
            float genislik = Mathf.Max(yari * Mathf.Cos(Mathf.Min(k, 1.06f) * Mathf.PI * 0.41f), 2);
            float daralma = 9 * Mathf.Min(k, 1);
            var renk = Renk.Koyu(Kapi, 0.3f * Mathf.Min(k, 1));
            var camRengi = Color.Lerp(VitrinIsigi, renk, 0.25f + 0.5f * Mathf.Min(k, 1));
            foreach (float yon in new[] { 1f, -1f })
            {
                float mentese = yon > 0 ? yer.x : yer.xMax;
                Vector2 Nokta(float u, float v) => new Vector2(mentese + yon * genislik * u, Mathf.Lerp(yer.y + daralma * u, yer.yMax - daralma * u, v));
                Vector2[] Dortgen(float u0, float v0, float u1, float v1) => new[] { Nokta(u0, v0), Nokta(u1, v0), Nokta(u1, v1), Nokta(u0, v1) };
                var kanat = Dortgen(0, 0, 1, 1);
                _t.Cokgen(kanat, renk);
                Kapali(kanat, Kontur, 1.2f);
                if (genislik < 5) continue;
                var cam = Dortgen(0.18f, 12 / yer.height, 0.82f, 66 / yer.height);
                _t.Cokgen(cam, camRengi);
                Kapali(cam, Kontur, 1);
                Kapali(Dortgen(0.18f, 80 / yer.height, 0.82f, 130 / yer.height), Renk.Koyu(renk, 0.25f), 1.5f);
                var kol = Nokta(0.88f, 73 / yer.height);
                float r = 2.4f * Mathf.Lerp(1, 0.7f, Mathf.Min(k, 1));
                _t.Daire(kol, r, Altin);
                _t.Yay(kol, r, 0, M.Tau, 10, Kontur, 0.8f);
            }
            if (k < 0.2f)
            {
                float a = 1 - k / 0.2f;
                var levha = new Rect(yer.center.x - 24, yer.y + 30, 48, 20);
                var ip = new Vector2(yer.center.x, yer.y + 18);
                _t.Cizgi(ip, levha.position + new Vector2(6, 0), A(Kontur, a), 1);
                _t.Cizgi(ip, levha.position + new Vector2(levha.width - 6, 0), A(Kontur, a), 1);
                _t.Dikdortgen(levha, A(Kirmizi, a));
                _t.Dikdortgen(levha, A(Kontur, a), false, 1);
                _t.Yazi(Yazitipi.Logo, new Vector2(levha.x, levha.y + 15), Dil.Tr("Açık"), Hiza.Orta, levha.width, 13, A(Krem, a));
            }
        }

        void KaldirimCiz()
        {
            _t.Dikdortgen(new Rect(0, ZeminY, Boy.x, Boy.y - ZeminY), Kaldirim);
            _t.Cizgi(new Vector2(0, ZeminY), new Vector2(Boy.x, ZeminY), Renk.Koyu(Kaldirim, 0.3f), 2);
            for (int x = 30; x < (int)Boy.x; x += 90) _t.Cizgi(new Vector2(x, ZeminY), new Vector2(x - 10, Boy.y), Renk.Koyu(Kaldirim, 0.15f), 1);
        }
    }
}
