using System;
using System.Collections.Generic;
using System.Linq;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Ayarlar ekranı (Godot'daki betikler/ayarlar_ekrani.gd): müzik ve efekt sesi, dil, tam ekran, sade zemin, az hareket.
    /// Mutfağın fayanslı duvarına raptiyeyle tutturulmuş krem bir kart; kaydırıcıların tutamağı dönen bir pizza.
    /// Soldaki rafta müzik açıldıkça nota saçan bir radyo, sağdaki rafta dükkânın kedisi.
    /// </summary>
    public class AyarlarEkrani : Ekran
    {
        static readonly Color Fayans = Renk.Hex("f4efe6"), Derz = Renk.Hex("d8cdbb"), Raf = Renk.Hex("8a5a32"), KartRengi = Renk.Hex("fff8ec");
        const float RafY = 206;
        static readonly Rect KediYeri = new Rect(392, RafY - 42, 46, 42);
        static readonly string[] Diller = { "tr", "en" };
        static readonly Dictionary<string, string> DilAdlari = new Dictionary<string, string> { ["tr"] = "Türkçe", ["en"] = "English" };
        static bool _dilSecili;
        static bool _fareyle;  // son girdi fare ya da parmak mıydı (öyleyse odak çerçevesi görünmez)

        float _zaman;
        bool _fareKedide;
        readonly Sevme _sevme = new Sevme();

        static Ayarlar A => Ses.Ayarlar;

        public override void Hazirla()
        {
            var orta = Ekle(new Ortala { TamKapla = true, Fare = FareFiltresi.Yoksay });
            var kagit = KutuStili.Yap(KartRengi, Renk.Kontur);
            kagit.KoseYaricapi = 3;
            kagit.Sol = 18; kagit.Sag = 18; kagit.Ust = Tema.Dokunmatik ? 6 : 10; kagit.Alt = Tema.Dokunmatik ? 6 : 12;  // telefonda kart ekrana sığsın
            var kart = orta.Ekle(new Panel(kagit));
            kart.Cizim = (t, n) => Raptiye(t, n);
            var kutu = kart.Ekle(new Kutu(true, Tema.Dokunmatik ? 3 : 4));  // telefonda satırlar daha yüksek

            var baslik = kutu.Ekle(new Etiket(Dil.Tr("Ayarlar")) { Renk = Renk.Kirmizi, Boy = 16, Yazi = Yazitipi.Logo, YatayHiza = Hiza.Orta });
            var muzik = Kaydirac(kutu, "muzik", Dil.Tr("Müzik"), A.Muzik, d => { A.Muzik = d; Ses.Uygula(); });
            Kaydirac(kutu, "efekt", Dil.Tr("Efektler"), A.Efekt, d => { A.Efekt = d; Ses.Uygula(); Ses.Cal("itme"); });

            // Ses ile görünüm ayarlarının arasında ince bir çizgi: göz ekranı iki grup olarak tarar.
            kutu.Ekle(new RenkliAlan(Renk.Acik(Renk.Kontur, 0.7f)) { EnAz = new Vector2(0, 1), Fare = FareFiltresi.Yoksay });

            // Dil: iki parçalı seçici. İki dil de görünür; seçili olan kırmızı, ötekine basınca o dile geçilir.
            var dilSirasi = kutu.Ekle(new Kutu(false, 8) { Hiza = KutuHizasi.Bas });
            dilSirasi.Ekle(new Simge("dil"));
            var dilYazisi = dilSirasi.Ekle(Tema.Yazi(Dil.Tr("Dil"), Renk.Kontur));
            dilYazisi.EnAz = new Vector2(AdEni, 0);
            dilYazisi.YatayHiza = Hiza.Sol;
            dilYazisi.DikeyHiza = KutuHizasi.Orta;
            // Anahtarla aynı aileden bir hap: aynı kontur, yuvarlak uçlar; seçili yarısı anahtarın açık hâli gibi
            // domates kırmızısı. Hapı seçicinin kendisi çizer, düğmeler yalnızca yazı ve basılacak yer.
            var secici = dilSirasi.Ekle(new Kutu(false, 0) { EnAz = new Vector2(KontrolEni, SatirBoyu) });
            Dugme dil = null;
            var bos = KutuStili.Bos(0);
            var odak = KutuStili.Yap(Renk.Saydam, Renk.Kirmizi);
            odak.IcCiz = false; odak.KenarKalinligi = 2; odak.KoseYaricapi = Mathf.RoundToInt(SatirBoyu / 2);
            var dugmeler = new List<Dugme>();
            foreach (var kod in Diller)
            {
                string k = kod;
                var d = Tema.Dugme(DilAdlari[k], () => DiliSec(k));
                d.YatayGenisle = true;
                d.YaziBoyu = 9;
                d.EnAz = new Vector2(0, SatirBoyu);
                d.Normal = bos; d.Ustunde = bos; d.Basili = bos; d.KapaliStil = bos; d.OdakStil = odak;
                bool secili = k == A.Dil;
                d.YaziRengi = secili ? Renk.UnBeyazi : Renk.Kontur;
                d.UstundeYaziRengi = d.YaziRengi;
                if (secili) dil = d;
                dugmeler.Add(d);
                secici.Ekle(d);
            }
            secici.Cizim = (t, n) =>
            {
                var a = new Rect(Vector2.zero, n.Boyut);
                float orta = a.width / 2;
                OnayDugmesi.Hap(t, a, Renk.Kontur);
                var ic = new Rect(2, 2, a.width - 4, a.height - 4);
                OnayDugmesi.Hap(t, ic, KartRengi);
                float ri = ic.height / 2;
                for (int i = 0; i < dugmeler.Count; i++)
                {
                    var d = dugmeler[i];
                    bool secili = Diller[i] == A.Dil;
                    var renk = secili ? Renk.Kirmizi : d.FareUstunde && !Tema.Dokunmatik ? Renk.Hex("efe2cb") : KartRengi;
                    if (i == 0)
                    {
                        t.Daire(new Vector2(ic.x + ri, ic.center.y), ri, renk);
                        t.Dikdortgen(new Rect(ic.x + ri, ic.y, orta - ic.x - ri, ic.height), renk);
                    }
                    else
                    {
                        t.Dikdortgen(new Rect(orta, ic.y, ic.xMax - ri - orta, ic.height), renk);
                        t.Daire(new Vector2(ic.xMax - ri, ic.center.y), ri, renk);
                    }
                }
                t.Dikdortgen(new Rect(orta - 1, 0, 2, a.height), Renk.Kontur);
            };

            // Web'de tam ekranı tarayıcı (ya da itch.io'nun düğmesi) yönetir.
            if (Application.platform != RuntimePlatform.WebGLPlayer && !Application.isMobilePlatform)
                kutu.Ekle(Secenek("ekran", Dil.Tr("Tam ekran"), null, A.TamEkran, acik => { A.TamEkran = acik; Ses.Uygula(); }));
            kutu.Ekle(Secenek("goz", Dil.Tr("Sade zemin"), Dil.Tr("Kırmızı malzemeler daha kolay seçilir."),
                A.SadeZemin, acik => A.SadeZemin = acik));
            kutu.Ekle(Secenek("hareket", Dil.Tr("Az hareket"), Dil.Tr("Sarsıntı ve zıplama olmaz."),
                A.AzHareket, acik => A.AzHareket = acik));

            kutu.Ekle(new Dugum { EnAz = new Vector2(0, 2) });
            var alt = kutu.Ekle(new Kutu(false) { Hiza = KutuHizasi.Orta });
            var geri = Tema.Dugme(Dil.Tr("Geri"), Geri);
            geri.YaziBoyu = 9;
            Tema.ParmagaGore(geri, 12, 32);
            alt.Ekle(geri);
            if (_dilSecili) { _dilSecili = false; OdakVer(dil); }
            else OdakVer(muzik);
            OdakGorunur = !_fareyle;
        }

        // Her satır aynı üç sütun: simge | ad (AdEni) | kontrol (KontrolEni). Telefonda satırlar parmak boyunda.
        const float AdEni = 60, KontrolEni = 120;
        static float SatirBoyu => Tema.Dokunmatik ? 24 : 18;

        /// <summary>Simgeli, açılıp kapanan bir ayar satırı: adı öteki satırlardaki adlarla aynı sütunda, anahtarı
        /// kaydırıcıların sağ ucunda; kutusu yok. Satırın tamamı (adı da) basılabilir. Açıklama adın altında küçük
        /// yazıyla hep görünür (telefonda fareyle üstüne gelinemez).</summary>
        Dugum Secenek(string simge, string ad, string aciklama, bool acik, Action<bool> degisince)
        {
            var sira = new Kutu(false, 8);
            var simgeSutunu = sira.Ekle(new Kutu(true, 0));
            simgeSutunu.Ekle(new Simge(simge) { EnAz = new Vector2(16, SatirBoyu) });  // simge adın hizasında
            var sag = sira.Ekle(new Kutu(true, 1) { YatayGenisle = true });  // odak çerçevesi açıklamanın üstünden geçmesin
            var bos = KutuStili.Bos(0);
            bos.Sag = 36;  // anahtar düğmenin sağ ucunda çizilir
            var d = new OnayDugmesi(ad, acik, degisince)
            {
                YaziRengi = Renk.Kontur, UstundeYaziRengi = Tema.Dokunmatik ? Renk.Kontur : Renk.Kirmizi, YaziBoyu = Tema.YaziBoyu,
                Normal = bos, Ustunde = bos, Basili = bos, KapaliStil = bos, EnAz = new Vector2(0, SatirBoyu),
            };
            sag.Ekle(d);
            if (!string.IsNullOrEmpty(aciklama))
                sag.Ekle(Tema.Yazi(aciklama, Renk.Acik(Renk.Kontur, 0.25f), 8)).YatayHiza = Hiza.Sol;
            return sira;
        }

        void DiliSec(string kod)
        {
            if (kod == A.Dil) return;
            A.Dil = kod;
            Ses.Uygula();
            _dilSecili = true;
            Genel.EkranaGit(Genel.AyarlarEkrani);
        }

        PizzaKaydirac Kaydirac(Kutu kutu, string simge, string ad, float deger, Action<float> degisince)
        {
            var sira = kutu.Ekle(new Kutu(false, 8));
            sira.Ekle(new Simge(simge));
            var yazi = sira.Ekle(Tema.Yazi(ad, Renk.Kontur));
            yazi.EnAz = new Vector2(AdEni, 0);
            yazi.YatayHiza = Hiza.Sol;
            yazi.DikeyHiza = KutuHizasi.Orta;
            var k = new PizzaKaydirac { En = 0, EnCok = 1, Adim = 0.1f, EnAz = new Vector2(KontrolEni, Tema.Dokunmatik ? 24 : 16) };
            k.SessizAta(deger);
            k.Degisti = degisince;
            sira.Ekle(k);
            return k;
        }

        void Geri()
        {
            A.Kaydet();
            Genel.EkranaGit(Genel.AnaMenu);
        }

        public override bool Girdi(Olay o)
        {
            // Kırmızı odak çerçevesi yalnızca klavyeyle gezinene: fareyle ya da parmakla basınca gizlenir, bir tuşa
            // basınca yine görünür (web'deki :focus-visible gibi). Dil değişip ekran yeniden kurulunca da sürer.
            if (o.Tur == OlayTuru.FareBas) _fareyle = true;
            else if (o.Tur == OlayTuru.Tus) _fareyle = false;
            OdakGorunur = !_fareyle;
            if (o.Tur == OlayTuru.FareBas && Atlas.VarMi("kedi") && KediYeri.Contains(o.Konum))
            {
                _sevme.Sev();
                Ses.Cal("miyav");
                _fareKedide = true;
            }
            return false;
        }

        public override void IslenmemisGirdi(Olay o)
        {
            if (o.Iptal) Geri();
        }

        public override void Guncelle(float dt)
        {
            _zaman += dt;
            _sevme.Ilerlet(dt);
            bool kedide = Atlas.VarMi("kedi") && KediYeri.Contains(FareKonumu);
            if (kedide && !_fareKedide) Ses.Cal("miyav");
            _fareKedide = kedide;
        }

        static void Raptiye(Tuval t, Dugum kart)
        {
            var m = new Vector2(kart.Boyut.x / 2, 2);
            t.Daire(m + new Vector2(1, 2), 4.5f, new Color(0, 0, 0, 0.25f));
            t.Daire(m, 4.5f, Renk.Kirmizi);
            t.Yay(m, 4.5f, 0, M.Tau, 12, Renk.Kontur, 1);
            t.Daire(m + new Vector2(-1.5f, -1.5f), 1.4f, new Color(1, 1, 1, 0.6f));
        }

        public override void KendiniCiz(Tuval a)
        {
            var ekran = new Vector2(480, 270);
            a.Dikdortgen(new Rect(Vector2.zero, ekran), Fayans);
            int satir = 0;
            for (int y = 0; y < (int)RafY + 40; y += 12)
            {
                a.Cizgi(new Vector2(0, y), new Vector2(ekran.x, y), Derz, 1);
                int kay = satir % 2 == 1 ? 12 : 0;
                for (int x = -kay; x < (int)ekran.x; x += 24) a.Cizgi(new Vector2(x, y), new Vector2(x, y + 12), Derz, 1);
                satir++;
            }
            a.Dikdortgen(new Rect(0, 228, ekran.x, 6), Renk.Kirmizi);
            a.Dikdortgen(new Rect(0, 234, ekran.x, ekran.y - 234), Renk.Hex("c9a77c"));
            a.Cizgi(new Vector2(0, 234), new Vector2(ekran.x, 234), Renk.Kontur, 1);
            foreach (var raf in new[] { new Rect(10, RafY, 112, 6), new Rect(358, RafY, 112, 6) })
            {
                a.Dikdortgen(raf, Raf);
                a.Dikdortgen(raf, Renk.Kontur, false, 1);
                foreach (var x in new[] { raf.x + 14, raf.xMax - 14 })
                    a.Cokgen(new[] { new Vector2(x - 3, raf.yMax), new Vector2(x + 3, raf.yMax), new Vector2(x, raf.yMax + 10) }, Renk.Koyu(Raf, 0.2f));
            }
            Radyo(a, new Vector2(66, RafY));
            if (Atlas.VarMi("kedi"))
            {
                bool az = A.AzHareket;
                // çizimin üst kenarındaki gölgesiz kısmı al: kedi rafa otursun
                a.ResimBolgesi("kedi", _sevme.Alan(KediYeri, az), new Rect(0, 10, 128, 118));
                _sevme.KalpleriCiz(a, new Vector2(KediYeri.center.x, KediYeri.y + 4), 9, az);
            }
        }

        void Radyo(Tuval a, Vector2 taban)
        {
            float muzik = A.Muzik;
            var govde = new Rect(taban + new Vector2(-30, -36), new Vector2(60, 36));
            a.Cizgi(govde.position + new Vector2(44, 0), govde.position + new Vector2(56, -20), Renk.Kontur, 1.5f);
            a.Daire(govde.position + new Vector2(56, -20), 1.6f, Renk.Kontur);
            a.Dikdortgen(govde, Renk.Hex("9b3b2a"));
            a.Dikdortgen(M.Buyut(govde, -3), Renk.Hex("b5523c"), false, 1);
            a.Dikdortgen(govde, Renk.Kontur, false, 1.5f);
            var hoparlor = govde.position + new Vector2(18, 18);
            float titre = 1 + Mathf.Sin(_zaman * 18) * 0.6f * muzik;
            a.Daire(hoparlor, 11, Renk.Hex("e6d3b3"));
            foreach (var r in new[] { 3f, 6f, 9f }) a.Yay(hoparlor, r + titre * 0.3f, 0, M.Tau, 16, Renk.Hex("a8916c"), 1);
            a.Yay(hoparlor, 11, 0, M.Tau, 20, Renk.Kontur, 1.2f);
            var ayar = new Rect(govde.position + new Vector2(33, 7), new Vector2(22, 10));
            a.Dikdortgen(ayar, Renk.Hex("ffe9a8"));
            a.Dikdortgen(ayar, Renk.Kontur, false, 1);
            a.Cizgi(ayar.position + new Vector2(4 + 14 * muzik, 1), ayar.position + new Vector2(4 + 14 * muzik, 9), Renk.Kirmizi, 1.2f);
            for (int i = 0; i < 2; i++)
            {
                var d = govde.position + new Vector2(38 + i * 12, 27);
                a.Daire(d, 3.5f, Renk.Hex("e8c45a"));
                a.Yay(d, 3.5f, 0, M.Tau, 10, Renk.Kontur, 1);
            }
            if (muzik <= 0) return;
            int sayi = 2 + (int)(muzik * 3);
            for (int i = 0; i < sayi; i++)
            {
                float t = M.PozMod(_zaman * 0.45f + i / (float)sayi, 1);
                var yer = hoparlor + new Vector2(Mathf.Sin(t * 6 + i) * 10 + (i % 2) * 8 - 4, -14 - t * 52);
                var renk = i % 2 == 0 ? Renk.Kirmizi : Renk.FeslegenYesili;
                renk.a = (1 - t) * Mathf.Clamp(muzik * 1.5f, 0.3f, 1);
                NotaCiz(a, yer, i % 2 == 1, renk, Mathf.Sin(_zaman * 3 + i) * 0.25f);
            }
        }

        /// <summary>Elle çizilmiş nota. yer: yuvarlak başının ortası; cift: iki notalı, bağlı.</summary>
        public static void NotaCiz(Tuval a, Vector2 yer, bool cift, Color renk, float aci)
        {
            void Bas(Vector2 m)
            {
                a.Donusum(yer + M.Dondur(m, aci), aci - 0.35f, new Vector2(1, 0.75f));
                a.Daire(Vector2.zero, 2.6f, renk);
                a.Donusum(yer, aci);
            }
            a.Donusum(yer, aci);
            Bas(Vector2.zero);
            a.Cizgi(new Vector2(2.2f, -0.6f), new Vector2(2.2f, -10), renk, 1.3f);
            if (cift)
            {
                Bas(new Vector2(7, -2));
                a.Cizgi(new Vector2(9.2f, -2.6f), new Vector2(9.2f, -12), renk, 1.3f);
                a.Cokgen(new[] { new Vector2(2.2f, -10), new Vector2(9.2f, -12), new Vector2(9.2f, -9.8f), new Vector2(2.2f, -7.8f) }, renk);
            }
            else a.CokluCizgi(new[] { new Vector2(2.2f, -10), new Vector2(5.6f, -7.2f), new Vector2(5, -3.6f) }, renk, 1.4f);
            a.DonusumSifirla();
        }

        /// <summary>Ahşap oluklu, dolan kısmı domates kırmızısı, tutamağı dönen bir pizza olan kaydırıcı.</summary>
        class PizzaKaydirac : Kaydirac
        {
            const float PizzaBoyu = 20;
            static readonly string[] Pizza = { "hamur", "ustu_sos", "ustu_peynir", "ustu_sucuk", "ustu_feslegen" };

            public override void KendiniCiz(Tuval t)
            {
                bool ustunde = Ekran.Simdiki != null && Ekran.Simdiki.Ustteki == this;
                float orta = Boyut.y / 2;
                var oluk = KutuStili.Yap(Renk.Hex("e6d3b3"), Renk.Kontur);
                oluk.KenarKalinligi = 1; oluk.KoseYaricapi = 4;
                oluk.Ciz(t, new Rect(0, orta - 4, Boyut.x, 8));
                float oran = EnCok > En ? (Deger - En) / (EnCok - En) : 0;
                var dolu = KutuStili.Yap(ustunde ? Renk.Acik(Renk.Kirmizi, 0.15f) : Renk.Kirmizi, Renk.Saydam);
                dolu.KenarKalinligi = 0; dolu.KoseYaricapi = 4;
                float m = PizzaBoyu / 2 + oran * (Boyut.x - PizzaBoyu);
                dolu.Ciz(t, new Rect(0, orta - 4, Mathf.Max(m, 4), 8));
                float boy = PizzaBoyu * (ustunde || Odakta ? 1.15f : 1);
                var merkez = new Vector2(m, orta);
                t.Daire(merkez + new Vector2(1, 1.5f), boy / 2, new Color(0.17f, 0.11f, 0.09f, 0.3f));
                t.Donusum(merkez, oran * M.Tau, Vector2.one * boy / 128f);
                foreach (var katman in Pizza) t.Resim(katman, new Rect(-64, -64, 128, 128));
                t.DonusumSifirla();
            }

            public override void FareSurukle(Vector2 yerel) =>
                Deger = En + (EnCok - En) * Mathf.Clamp01((yerel.x - PizzaBoyu / 2) / Mathf.Max(Boyut.x - PizzaBoyu, 1));
        }

        /// <summary>Satırların başındaki küçük simgeler.</summary>
        class Simge : Dugum
        {
            readonly string _tur;

            public Simge(string tur) { _tur = tur; EnAz = new Vector2(16, 16); Fare = FareFiltresi.Yoksay; }

            public override void KendiniCiz(Tuval t)
            {
                var m = Boyut / 2;
                var k = Renk.Kontur;
                switch (_tur)
                {
                    case "muzik":
                        t.Cizgi(m + new Vector2(-2, 5), m + new Vector2(-2, -6), k, 1.5f);
                        t.Cizgi(m + new Vector2(-2, -6), m + new Vector2(5, -4), k, 2);
                        t.Cizgi(m + new Vector2(5, -4), m + new Vector2(5, 3), k, 1.5f);
                        t.Daire(m + new Vector2(-4, 5), 2.5f, Renk.Kirmizi);
                        t.Daire(m + new Vector2(3, 3), 2.5f, Renk.Kirmizi);
                        break;
                    case "efekt":
                        t.Cokgen(new[] { m + new Vector2(-7, -2), m + new Vector2(-4, -2), m + new Vector2(0, -6), m + new Vector2(0, 6), m + new Vector2(-4, 2), m + new Vector2(-7, 2) }, Renk.Kirmizi);
                        t.Yay(m, 4, -0.8f, 0.8f, 6, k, 1.2f);
                        t.Yay(m, 7, -0.8f, 0.8f, 8, k, 1.2f);
                        break;
                    case "dil":
                        t.Daire(m, 6.5f, Renk.Hex("6bb8e8"));
                        t.Yay(m, 6.5f, 0, M.Tau, 16, k, 1.2f);
                        t.Cizgi(m + new Vector2(-6.5f, 0), m + new Vector2(6.5f, 0), k, 1);
                        t.Yay(m, 6.5f, Mathf.PI * 0.5f, Mathf.PI * 1.5f, 10, k, 0.8f);
                        t.Cizgi(m + new Vector2(0, -6.5f), m + new Vector2(0, 6.5f), k, 1);
                        t.Yay(m + new Vector2(-3, 0), 6, -0.9f, 0.9f, 8, k, 0.8f);
                        break;
                    case "ekran":
                        t.Dikdortgen(new Rect(m + new Vector2(-7, -5), new Vector2(14, 10)), Renk.Hex("ffe9a8"));
                        t.Dikdortgen(new Rect(m + new Vector2(-7, -5), new Vector2(14, 10)), k, false, 1.2f);
                        foreach (var kose in new[] { new Vector2(-5, -3), new Vector2(5, -3), new Vector2(5, 3), new Vector2(-5, 3) })
                        {
                            var ic = new Vector2(-Mathf.Sign(kose.x), -Mathf.Sign(kose.y)) * 2.5f;
                            t.Cizgi(m + kose, m + kose + new Vector2(ic.x, 0), Renk.Kirmizi, 1.2f);
                            t.Cizgi(m + kose, m + kose + new Vector2(0, ic.y), Renk.Kirmizi, 1.2f);
                        }
                        break;
                    case "goz":
                        for (int i = 0; i < 4; i++)
                            t.Dikdortgen(new Rect(m + new Vector2(-7 + (i % 2) * 7, -7 + (i / 2) * 7), new Vector2(7, 7)), i % 3 == 0 ? Renk.Hex("efe3cc") : Renk.Hex("dcc9a6"));
                        t.Dikdortgen(new Rect(m - new Vector2(7, 7), new Vector2(14, 14)), k, false, 1.2f);
                        t.Daire(m + new Vector2(3.5f, 3.5f), 2.2f, Renk.Kirmizi);
                        break;
                    case "hareket":
                        t.Yay(m, 6, Mathf.PI * 0.15f, Mathf.PI * 1.85f, 14, k, 1.4f);
                        t.Cizgi(m + new Vector2(-2, -3), m + new Vector2(-2, 3), Renk.Kirmizi, 1.6f);
                        t.Cizgi(m + new Vector2(2, -3), m + new Vector2(2, 3), Renk.Kirmizi, 1.6f);
                        break;
                }
            }
        }
    }
}
