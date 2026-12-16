using System.Collections.Generic;
using System.Linq;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Dükkân ekranı (Godot'daki betikler/dukkan_ekrani.gd): ahşap raflı küçük bir dükkânın içi. Üstte iplerle
    /// asılı tabelalar sayfaları gösterir; sağda Depo yazan karton koli. Her sayfanın ürünleri iki rafta, altlarında
    /// iple asılı kâğıt fiyat etiketi. Ürünün üstüne gelince ya da seçince alttaki kâğıt şeritte adı, ne işe yaradığı
    /// ve fiyatı yazar; basınca (bahşiş yetiyorsa) alınır. Depo'da alınan süslere basınca dükkânın önünden
    /// kaldırılır ya da yerine konur. Q/E ya da Tab: sayfalar arasında. Esc ya da Geri: sipariş tahtası.
    /// </summary>
    public class DukkanEkrani : Ekran
    {
        static readonly Color DuvarRengi = Renk.Hex("e9d2a8"), TahtaRengi = Renk.Hex("8a5a32"), Kagit = Renk.Hex("fbf4e4");
        static readonly float[] Raflar = { 112, 182 };
        const float RafSol = 12, RafSag = 468;
        const int Rafta = 4;
        static readonly Rect Serit = new Rect(12, 214, 456, 50);
        static readonly string[] Sekmeler = { "yukseltme", "sus", "kaldirim", "asci", "kedi", "odul", "depo" };

        readonly List<Urun> _urunler = new List<Urun>();
        readonly List<(Vector2 konum, string metin, float yas)> _kayanYazilar = new List<(Vector2, string, float)>();
        readonly Kaydirma _kaydirma = new Kaydirma();
        readonly List<Tabela> _depoOklari = new List<Tabela>();
        readonly Dictionary<string, Tabela> _sekmeler = new Dictionary<string, Tabela>();
        int _depoSayfasi;
        string _sekme = "yukseltme";

        static Ilerleme I => Genel.Ilerleme;

        public override void Hazirla()
        {
            var geri = Tema.Dugme(Dil.Tr("Geri"), Geri);
            geri.Konum = new Vector2(8, 3);
            geri.OdakAlir = false;
            geri.YaziBoyu = 9;
            Tema.ParmagaGore(geri, 11, 24);  // altındaki tabelalara (y 27) değmesin
            Ekle(geri);
            float x = 14;
            foreach (var tur in Sekmeler)
            {
                bool depo = tur == "depo";
                var tabela = new Tabela(depo ? Dil.Tr("Depo") : Dukkan.SayfaAdi(tur), depo);
                tabela.Konum = new Vector2(depo ? RafSag - tabela.Boyut.x : x, 27);
                var t = tur;
                tabela.Tiklaninca = () => SekmeyiAc(t);
                Ekle(tabela);
                _sekmeler[tur] = tabela;
                x += tabela.Boyut.x + 8;
            }
            foreach (var yon in new[] { -1, 1 })  // Depo'nun sayfaları arasında
            {
                var ok = new Tabela(yon < 0 ? "◀" : "▶", false);
                ok.Konum = new Vector2(Serit.xMax - (yon < 0 ? 50 : 26), Serit.yMax - 24);
                ok.Tiklaninca = () =>
                {
                    _depoSayfasi += yon;
                    Ses.Cal("kayma");
                    SekmeyiAc("depo");
                };
                Ekle(ok);
                _depoOklari.Add(ok);
            }
            SekmeyiAc("yukseltme");
        }

        /// <summary>Bir sayfanın ürünlerini raflara dizer: üst rafta ilk dördü, alt rafta kalanlar.</summary>
        void SekmeyiAc(string tur)
        {
            _sekme = tur;
            foreach (var kv in _sekmeler) kv.Value.Secili = kv.Key == tur;
            foreach (var eski in _urunler) eski.Sil();
            _urunler.Clear();
            bool depo = tur == "depo";
            int sayfaSayisi = 1;
            List<Dictionary<string, object>> liste;
            int sayfada = Rafta * Raflar.Length;
            if (depo)
            {
                var hepsi = Dukkan.AlinanSusler(I);
                sayfaSayisi = Mathf.Max(1, Mathf.CeilToInt(hepsi.Count / (float)sayfada));
                _depoSayfasi = Mathf.Clamp(_depoSayfasi, 0, sayfaSayisi - 1);
                liste = hepsi.Skip(_depoSayfasi * sayfada).Take(sayfada).ToList();
            }
            else liste = Dukkan.Urunler.Where(u => (string)u["tur"] == tur).ToList();
            float en = (RafSag - RafSol) / Rafta;
            for (int i = 0; i < liste.Count; i++)
            {
                var u = new Urun(liste[i], depo);
                float raf = Raflar[i / Rafta];
                u.Konum = new Vector2(RafSol + (i % Rafta) * en + 4, raf - Urun.Yukseklik);
                u.EnAz = new Vector2(en - 8, Urun.Yukseklik + 24);
                u.Boyut = u.EnAz;
                var bu = u;
                u.Tiklaninca = () => Bas(bu);
                Ekle(u);
                _urunler.Add(u);
            }
            _depoOklari[0].Gorunur = depo && _depoSayfasi > 0;
            _depoOklari[1].Gorunur = depo && _depoSayfasi < sayfaSayisi - 1;
            if (_urunler.Count > 0) OdakVer(_urunler[0]);
            else OdakVer(_sekmeler[tur]);
        }

        void Bas(Urun u)
        {
            var id = (string)u.Veri["id"];
            if (u.Depo)  // depodaki süs: dükkânın önünden kaldır ya da yerine koy
            {
                bool yerinde = Dukkan.SusDegistir(I, id);
                I.Kaydet();
                Ses.Cal(yerinde ? "itme" : "geri");
                return;
            }
            if (I.AlindiMi(id)) return;
            if (!Dukkan.SatinAl(I, id))
            {
                u.Salla();
                Ses.Cal("carpma");
                return;
            }
            I.Kaydet();
            Ses.Cal((string)u.Veri["tur"] == "kedi" ? "miyav" : "bitti");
            u.YeniAlindi();
            int fiyat = Json.Tam(u.Veri["fiyat"]);
            if (fiyat > 0) _kayanYazilar.Add((u.Konum + new Vector2(u.Boyut.x / 2 + 10, 6), "-" + fiyat, 0));
        }

        void Geri() => Genel.EkranaGit(Genel.Siparisler_);

        /// <summary>Telefonda parmakla sola ya da sağa kaydırınca sonraki ya da önceki sekmeye (Depo'da sayfaya) geçilir.</summary>
        public override bool Girdi(Olay o)
        {
            int kayma = _kaydirma.Olay(o);
            if (kayma != 0) { Kaydir(kayma); return true; }
            return false;
        }

        void Kaydir(int yon)
        {
            if (_sekme == "depo" && _depoOklari[yon < 0 ? 0 : 1].Gorunur) _depoSayfasi += yon;
            else
            {
                int sira = System.Array.IndexOf(Sekmeler, _sekme) + yon;
                if (sira < 0 || sira >= Sekmeler.Length) return;
                _sekme = Sekmeler[sira];
                _depoSayfasi = 0;
            }
            Ses.Cal("kayma");
            SekmeyiAc(_sekme);
        }

        public override void IslenmemisGirdi(Olay o)
        {
            if (o.Iptal) { Geri(); return; }
            if (o.Tur == OlayTuru.Tus && !o.Tekrar && (o.Tus == KeyCode.Q || o.Tus == KeyCode.E || o.Tus == KeyCode.Tab))
            {
                bool shift = Input.GetKey(KeyCode.LeftShift) || Input.GetKey(KeyCode.RightShift);
                int yon = o.Tus == KeyCode.Q || shift ? -1 : 1;
                SekmeyiAc(Sekmeler[(System.Array.IndexOf(Sekmeler, _sekme) + yon + Sekmeler.Length) % Sekmeler.Length]);
            }
        }

        public override void Guncelle(float dt)
        {
            for (int i = _kayanYazilar.Count - 1; i >= 0; i--)
            {
                var k = _kayanYazilar[i];
                k.yas += dt;
                if (k.yas >= 1) _kayanYazilar.RemoveAt(i);
                else _kayanYazilar[i] = k;
            }
        }

        Urun Secili() => Odak as Urun;

        public override void KendiniCiz(Tuval t)
        {
            // Ahşap kaplama duvar
            t.Dikdortgen(new Rect(0, 0, 480, 270), DuvarRengi);
            for (int x = 0; x < 480; x += 30)
            {
                t.Cizgi(new Vector2(x, 0), new Vector2(x, 270), Renk.Koyu(DuvarRengi, 0.08f), 1);
                t.Daire(new Vector2(x + 15, 60 + (x * 7) % 90), 1.2f, Renk.Koyu(DuvarRengi, 0.12f));
            }
            t.Yazi(Yazitipi.Baslik, new Vector2(0, 19), Dil.Tr("Dükkân"), Hiza.Orta, 480, 17, Renk.Kirmizi);
            var bahsis = I.Bahsis.ToString();
            float eni = Yazitipleri.Genislik(Yazitipi.Baslik, bahsis, 12);
            t.Yazi(Yazitipi.Baslik, new Vector2(480 - 10 - eni, 18), bahsis, Hiza.Sol, 0, 12, Renk.Kontur);
            BozukPara(t, new Vector2(480 - 20 - eni, 14), 6);
            // Tabelaların asıldığı çıta
            t.Dikdortgen(new Rect(RafSol - 4, 25, RafSag - RafSol + 8, 3), Renk.Koyu(TahtaRengi, 0.2f));
            foreach (var y in Raflar)
            {
                t.Dikdortgen(new Rect(RafSol, y + 7, RafSag - RafSol, 4), new Color(0.2f, 0.12f, 0.06f, 0.18f));
                t.Dikdortgen(new Rect(RafSol, y, RafSag - RafSol, 6), TahtaRengi);
                t.Cizgi(new Vector2(RafSol, y + 1), new Vector2(RafSag, y + 1), Renk.Acik(TahtaRengi, 0.25f), 1);
                t.Dikdortgen(new Rect(RafSol, y, RafSag - RafSol, 6), Renk.Kontur, false, 1);
                foreach (var x in new[] { RafSol + 18, RafSag - 18 })  // demir raf ayakları
                {
                    float yon = x < 240 ? 8 : -8;
                    t.CokluCizgi(new[] { new Vector2(x, y + 6), new Vector2(x, y + 16), new Vector2(x + yon, y + 6) }, Renk.Hex("4a3a30"), 2);
                }
            }
            if (_sekme == "depo" && _urunler.Count == 0)
                t.Yazi(Yazitipi.Metin, new Vector2(0, Raflar[0] - 20), Dil.Tr("Depo boş. Aldığın süsler burada durur."), Hiza.Orta, 480, 11, Renk.Acik(Renk.Kontur, 0.3f));
        }

        public override void UstunuCiz(Tuval t)
        {
            SeridiCiz(t);
            foreach (var k in _kayanYazilar)
            {
                var renk = Renk.Kirmizi;
                renk.a = 1 - k.yas;
                t.Yazi(Yazitipi.Baslik, k.konum + new Vector2(0, -14 * k.yas), k.metin, Hiza.Sol, 0, 12, renk);
            }
        }

        /// <summary>Alttaki kâğıt şerit: seçili ürünün adı, açıklaması ve durumu; seçili ürün yoksa sayfanın ipucu.</summary>
        void SeridiCiz(Tuval t)
        {
            t.Dikdortgen(new Rect(Serit.position + new Vector2(2, 3), Serit.size), new Color(0.2f, 0.12f, 0.06f, 0.2f));
            t.Dikdortgen(Serit, Kagit);
            t.Dikdortgen(Serit, Renk.Kontur, false, 1.2f);
            var u = Secili();
            var sol = Serit.position + new Vector2(12, 0);
            if (u == null)
            {
                var ipucu = Dil.Tr("Bahşişini dükkânına yatır. Bölümler yalnızca pizza yaparak açılır.");
                if (_sekme == "depo") ipucu = Dil.Tr("Bir süse basınca dükkânın önünden kaldırılır ya da yerine konur.");
                else if (_sekme == "odul") ipucu = Dil.Tr("Ödüller bahşişle alınmaz: bölümlerde yıldız topladıkça açılır.");
                else if (_sekme != "yukseltme") ipucu = Dil.Tr("Alınan süs hemen dükkânın önüne konur. Depodan istediğin zaman kaldırabilirsin.");
                t.Yazi(Yazitipi.Metin, new Vector2(Serit.x, Serit.center.y + 3), ipucu, Hiza.Orta, Serit.width, 9, Renk.Acik(Renk.Kontur, 0.3f));
            }
            else
            {
                var id = (string)u.Veri["id"];
                t.Yazi(Yazitipi.Baslik, sol + new Vector2(0, 18), Dil.Tr((string)u.Veri["ad"]), Hiza.Sol, 290, 12, Renk.Kontur);
                t.Yazi(Yazitipi.Metin, sol + new Vector2(0, 35), Dil.Tr((string)u.Veri["aciklama"]), Hiza.Sol, 300, 9, Renk.Acik(Renk.Kontur, 0.3f));
                string durum;
                var renk = Renk.Kontur;
                int fiyat = Json.Tam(u.Veri["fiyat"]);
                if (u.Depo)
                {
                    bool yerinde = Dukkan.YerindeMi(I, id);
                    durum = yerinde ? Dil.Tr("Dükkânın önünde") : Dil.Tr("Depoda");
                    renk = yerinde ? Renk.FeslegenYesili : Renk.Kirmizi;
                }
                else if (I.AlindiMi(id))
                {
                    durum = Dil.Tr("Alındı");
                    renk = Renk.FeslegenYesili;
                }
                else if (u.Veri.ContainsKey("yildiz"))
                {
                    int eksik = Json.Tam(u.Veri["yildiz"]) - Dukkan.ToplamYildiz(I);
                    durum = eksik <= 0 ? Dil.Tr("Al: ödülün hazır") : Dil.Bicimle(Dil.Tr("%d yıldız daha gerek"), eksik);
                    renk = eksik <= 0 ? Renk.Kirmizi : Renk.Acik(Renk.Kontur, 0.35f);
                }
                else if (I.Bahsis >= fiyat)
                {
                    durum = Dil.Bicimle(Dil.Tr("Satın al: %d"), fiyat);
                    renk = Renk.Kirmizi;
                }
                else
                {
                    durum = Dil.Bicimle(Dil.Tr("Bahşiş yetmiyor: %d daha gerek"), fiyat - I.Bahsis);
                    renk = Renk.Acik(Renk.Kontur, 0.35f);
                }
                float w = Yazitipleri.Genislik(Yazitipi.Baslik, durum, 11);
                t.Yazi(Yazitipi.Baslik, new Vector2(Serit.xMax - 12 - w, Serit.y + 18), durum, Hiza.Sol, 0, 11, renk);
                if (!u.Depo && I.AlindiMi(id)) Tik(t, new Vector2(Serit.xMax - 20 - w, Serit.y + 14), 4, renk);
            }
            if (_sekme == "depo")
            {
                int sayfa = Mathf.CeilToInt(Dukkan.AlinanSusler(I).Count / (float)(Rafta * Raflar.Length));
                if (sayfa > 1)
                    for (int i = 0; i < sayfa; i++)
                    {
                        var m = new Vector2(Serit.xMax - 62 - (sayfa - 1 - i) * 9, Serit.yMax - 12);
                        if (i == _depoSayfasi) t.Daire(m, 3, Renk.Kirmizi);
                        t.Yay(m, 3, 0, M.Tau, 12, Renk.Kontur, 1);
                    }
            }
        }

        /// <summary>Elle çizilmiş tik işareti.</summary>
        public static void Tik(Tuval t, Vector2 m, float r, Color renk) =>
            t.CokluCizgi(new[] { m + new Vector2(-r, 0), m + new Vector2(-r * 0.3f, r * 0.7f), m + new Vector2(r, -r * 0.8f) }, renk, 1.6f);

        public static void BozukPara(Tuval t, Vector2 m, float r)
        {
            t.Daire(m, r, Renk.Hex("b8902e"));
            t.Daire(m, r - 1.2f, Renk.PeynirSarisi);
            t.Yay(m, r - 3, 0, M.Tau, 12, Renk.Hex("b8902e"), 1);
            t.Yay(m, r, 0, M.Tau, 16, Renk.Kontur, 1);
        }

        /// <summary>İplerle çıtaya asılı ahşap tabela (sayfa adı); seçiliyken kırmızı ve biraz aşağıda. Depo: karton koli.</summary>
        class Tabela : Dugme
        {
            public bool Secili;
            readonly string _metin;
            readonly bool _koli;

            public Tabela(string metin, bool koli)
            {
                _metin = metin;
                _koli = koli;
                Normal = Ustunde = Basili = KutuStili.Bos();
                OdakStil = null;
                float en = Yazitipleri.Genislik(Yazitipi.Baslik, metin, 10);
                EnAz = new Vector2(en + (koli ? 30 : 14), 26);
                Boyut = EnAz;
            }

            public override void KendiniCiz(Tuval t)
            {
                bool ustunde = FareUstunde || Odakta;
                float in_ = Secili ? 3 : ustunde ? 1.5f : 0;
                var kontur = Renk.Kontur;
                if (_koli)  // karton koli: kapakları ve bandı
                {
                    var koli = Secili ? Renk.Hex("dcae72") : Renk.Hex("c99556");
                    var k = new Rect(1, 6 + in_, Boyut.x - 2, 18);
                    t.Dikdortgen(new Rect(k.position + new Vector2(1, 2), k.size), new Color(0.2f, 0.12f, 0.06f, 0.25f));
                    t.Dikdortgen(k, koli);
                    t.Cokgen(new[] { k.position, k.position + new Vector2(6, -5), new Vector2(k.center.x, k.y - 5), new Vector2(k.center.x, k.y) }, Renk.Acik(koli, 0.12f));
                    t.Cokgen(new[] { new Vector2(k.center.x, k.y), new Vector2(k.center.x, k.y - 5), new Vector2(k.xMax - 6, k.y - 5), new Vector2(k.xMax, k.y) }, Renk.Acik(koli, 0.12f));
                    t.Dikdortgen(new Rect(k.position + new Vector2(5, 0), new Vector2(6, k.height)), Renk.Hex("efe4c8"));
                    t.Dikdortgen(k, kontur, false, 1);
                    t.Yazi(Yazitipi.Baslik, new Vector2(k.x + 14, k.y + 13), _metin, Hiza.Sol, 0, 10, Secili ? Renk.Kirmizi : kontur);
                    return;
                }
                var r = new Rect(1, 7 + in_, Boyut.x - 2, 15);
                t.Cizgi(new Vector2(Boyut.x / 2, 0), r.position + new Vector2(5, 0), kontur, 1);
                t.Cizgi(new Vector2(Boyut.x / 2, 0), new Vector2(r.xMax - 5, r.y), kontur, 1);
                t.Daire(new Vector2(Boyut.x / 2, 0), 1.5f, kontur);
                var renk = Secili ? Renk.Kirmizi : Renk.Acik(Renk.Hex("a8743f"), ustunde ? 0.12f : 0);
                t.Dikdortgen(new Rect(r.position + new Vector2(1, 2), r.size), new Color(0.2f, 0.12f, 0.06f, 0.25f));
                t.Dikdortgen(r, renk);
                t.Cizgi(r.position + new Vector2(2, 2), new Vector2(r.xMax - 2, r.y + 2), Renk.Acik(renk, 0.2f), 1);
                t.Dikdortgen(r, kontur, false, 1);
                t.Yazi(Yazitipi.Baslik, new Vector2(r.x, r.y + 11.5f), _metin, Hiza.Orta, r.width, 10, Secili ? Renk.PeynirSarisi : Renk.Hex("fff8ec"));
            }

            public override void UstunuCiz(Tuval t) { }
        }

        /// <summary>Raftaki bir ürün: renkli resmi ve rafın önünden iple sarkan kâğıt etiketi (Depo'da aç/kapa anahtarı).</summary>
        class Urun : Dugme
        {
            public const float Yukseklik = 50;  // rafın üstündeki kısım; etiket bunun altında
            public readonly Dictionary<string, object> Veri;
            public readonly bool Depo;
            float _salla = -1, _parilti = -1, _zaman, _anahtar = -1;
            bool _fareyleSecildi;

            public Urun(Dictionary<string, object> u, bool depodaki)
            {
                Veri = u;
                Depo = depodaki;
                Normal = Ustunde = Basili = KutuStili.Bos();
                OdakStil = null;
                // Seçim fareyi ve parmağı izler; fare çıkınca seçim de kalkar.
                FareGirdi = () => { OdakAl(); _fareyleSecildi = true; };
            }

            public void Salla() => _salla = 0;
            public void YeniAlindi() => _parilti = 0;

            bool Secili => Ekran.Simdiki != null && Ekran.Simdiki.Odak == this;

            public override void KendiniCiz(Tuval t)
            {
                float dt = Time.unscaledDeltaTime;
                _zaman += dt;
                if (_salla >= 0) { _salla += dt; if (_salla > 0.35f) _salla = -1; }
                if (_parilti >= 0) { _parilti += dt; if (_parilti > 0.9f) _parilti = -1; }
                if (_fareyleSecildi && !FareUstunde)
                {
                    _fareyleSecildi = false;
                    if (Secili) Ekran.Simdiki.OdagiBirak();
                }
                var id = (string)Veri["id"];
                bool alindi = I.AlindiMi(id);
                bool secili = Secili;
                float kay = _salla >= 0 ? Mathf.Sin(_salla * 50) * 2.5f * (1 - _salla / 0.35f) : 0;
                var orta = new Vector2(Boyut.x / 2 + kay, Yukseklik);
                if (secili) t.Cokgen(UrunResmi.Elips(orta + new Vector2(0, -1), new Vector2(30, 5), 0, M.Tau), new Color(1, 0.85f, 0.4f, 0.5f));
                bool depoda = Depo && I.Depodakiler.Contains(id);
                t.SaydamlikItele(depoda ? 0.55f : 1);  // depodaki süs soluk durur
                UrunResmi.Ciz(t, id, orta + new Vector2(0, secili ? -2 : 0), _zaman);
                if (_parilti >= 0)  // yeni alındı: dağılan yıldızlar
                    for (int i = 0; i < 6; i++)
                    {
                        float a = M.Tau * i / 6 + _parilti * 3;
                        var p = orta + new Vector2(0, -22) + M.Aci(a) * (10 + _parilti * 22);
                        t.Daire(p, 2.2f * (1 - _parilti / 0.9f), Renk.Hex("fff3b0"));
                    }
                Etiket(t, alindi, depoda, secili);
                t.SaydamlikCek();
            }

            public override void UstunuCiz(Tuval t) { }

            /// <summary>Depo'da etiketin yerine aç/kapa anahtarı: açık (yeşil, topuz sağda) süs dükkânın önünde.</summary>
            void AnahtarCiz(Tuval t, bool depoda, bool secili)
            {
                float hedef = depoda ? 0 : 1;
                _anahtar = _anahtar < 0 ? hedef : Mathf.MoveTowards(_anahtar, hedef, Time.unscaledDeltaTime / 0.15f);
                var r = new Rect(Boyut.x / 2 - 13, Yukseklik + 11, 26, 13);
                var renk = Color.Lerp(Renk.Hex("b9ad9a"), Renk.FeslegenYesili, _anahtar);
                if (secili) Kapsul(t, M.Buyut(r, 3), new Color(1, 0.85f, 0.4f, 0.5f));
                Kapsul(t, M.Buyut(r, 1), Renk.Kontur);
                Kapsul(t, r, renk);
                var topuz = new Vector2(Mathf.Lerp(r.x + 6.5f, r.xMax - 6.5f, _anahtar), r.center.y);
                t.Daire(topuz + new Vector2(0, 1), 5, new Color(0, 0, 0, 0.2f));
                t.Daire(topuz, 5, Renk.Hex("fff8ec"));
                t.Yay(topuz, 5, 0, M.Tau, 14, Renk.Kontur, 1);
            }

            static void Kapsul(Tuval t, Rect r, Color renk)
            {
                float y = r.height / 2;
                t.Dikdortgen(new Rect(r.x + y, r.y, r.width - 2 * y, r.height), renk);
                t.Daire(new Vector2(r.x + y, r.center.y), y, renk);
                t.Daire(new Vector2(r.xMax - y, r.center.y), y, renk);
            }

            /// <summary>Rafın önünden iple sarkan kraft kâğıt etiket.</summary>
            void Etiket(Tuval t, bool alindi, bool depoda, bool secili)
            {
                if (Depo) { AnahtarCiz(t, depoda, secili); return; }
                string yazi;
                var renk = Renk.Kontur;
                bool fiyat = !alindi;
                if (alindi)
                {
                    yazi = Dil.Tr("Alındı");
                    renk = Renk.FeslegenYesili;
                }
                else if (Veri.ContainsKey("yildiz"))
                {
                    yazi = Json.Tam(Veri["yildiz"]).ToString();
                    renk = Dukkan.AlinabilirMi(I, (string)Veri["id"]) ? Renk.Kontur : Renk.Koyu(Renk.Kirmizi, 0.1f);
                }
                else
                {
                    int f = Json.Tam(Veri["fiyat"]);
                    yazi = f.ToString();
                    renk = I.Bahsis >= f ? Renk.Kontur : Renk.Koyu(Renk.Kirmizi, 0.1f);
                }
                int boy = fiyat ? 10 : 9;
                float en = Yazitipleri.Genislik(Yazitipi.Baslik, yazi, boy) + 20;
                var r = new Rect(Boyut.x / 2 - en / 2, Yukseklik + 10, en, 13);
                t.Cizgi(new Vector2(Boyut.x / 2, Yukseklik + 6), r.position + new Vector2(r.width / 2, 0), Renk.Kontur, 0.8f);
                var kagit = secili ? Renk.Hex("f6e2b6") : Renk.Hex("e8cf9f");
                var kose = new[] { r.position + new Vector2(4, 0), new Vector2(r.xMax, r.y), r.max, new Vector2(r.x + 4, r.yMax), r.position + new Vector2(0, r.height / 2) };
                t.Cokgen(kose, kagit);
                t.CokluCizgi(M.Kapat(kose), Renk.Kontur, 0.8f);
                t.Daire(r.position + new Vector2(4, r.height / 2), 1.2f, Renk.Kontur);  // ipin deliği
                float x = r.x + 8;
                if (fiyat && Veri.ContainsKey("yildiz"))  // bahşiş parası yerine yıldız
                {
                    var m = new Vector2(x + 3, r.center.y);
                    var yildiz = Enumerable.Range(0, 10).Select(i =>
                    {
                        float a = -Mathf.PI / 2 + i * Mathf.PI / 5;
                        return m + new Vector2(Mathf.Cos(a), Mathf.Sin(a)) * (i % 2 == 0 ? 4 : 1.8f);
                    }).ToArray();
                    t.Cokgen(yildiz, Renk.PeynirSarisi);
                    t.CokluCizgi(M.Kapat(yildiz), Renk.Hex("b8902e"), 0.8f);
                }
                else if (fiyat)
                {
                    var para = new Vector2(x + 3, r.center.y);
                    t.Daire(para, 3.5f, Renk.Hex("b8902e"));
                    t.Daire(para, 2.6f, Renk.PeynirSarisi);
                }
                else
                {
                    var tk = new Vector2(x + 3, r.center.y);
                    t.CokluCizgi(new[] { tk + new Vector2(-3, 0), tk + new Vector2(-0.9f, 2.1f), tk + new Vector2(3, -2.4f) }, renk, 1.6f);
                }
                x += 8;
                t.Yazi(Yazitipi.Baslik, new Vector2(x, r.y + 10), yazi, Hiza.Sol, 0, boy, renk);
            }
        }
    }
}
