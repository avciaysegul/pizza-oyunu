using System.Collections.Generic;
using System.Linq;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Oyun ekranı (Godot'daki betikler/oyun.gd): Genel.SeciliBolum'u yükler, çizer ve tuşları kurallara
    /// (Bolum) iletir. Kurallar burada değil; bu dosya yalnızca girdi, çizim ve menüler.
    /// </summary>
    public class OyunEkrani : Ekran
    {
        const int KareBoy = 32;
        static readonly Color[] SadeZemin = { Renk.Hex("dcc9a6"), Renk.Hex("efe3cc") };
        const float PofSuresi = 0.4f, IslemeSuresi = 0.7f, GeriSarmaSuresi = 0.25f, SarsintiSuresi = 0.18f,
            PismeSuresi = 0.9f, IzlemeAdimi = 0.22f, GitmeBeklemesi = 0.5f;
        const int AzKaldi = 5, YaziBoy = 10;
        static readonly Color PismisHamur = Renk.Hex("ffd9a8");
        static readonly Vector2 EkranBoy = new Vector2(480, 270);
        static readonly Dictionary<string, Color> KabukRenkleri = new Dictionary<string, Color>
            { ["sogan"] = Renk.Hex("b0703c"), ["ananas"] = Renk.Hex("8a6a2a"), ["karides"] = Renk.Hex("ff7a52") };
        static readonly Color Hamur = Renk.Hex("e8c98f"), BozukHamur = Renk.Hex("8f8a5c"), Firin = Renk.Hex("3a3a3a"),
            FirinAgzi = Renk.Hex("ff8c1a"), Metal = Renk.Hex("b8bcc2"), Tahta = Renk.Hex("a0703c"), CopYesili = Renk.Hex("3d5a3d"),
            Yag = Renk.Hex("e9b949"), Kedi = Renk.Hex("e08a2e"), KediYolu = new Color(0.17f, 0.11f, 0.09f, 0.45f);
        static readonly Dictionary<string, string> IstasyonSesleri = new Dictionary<string, string> { [Bolum.IzgaraIst] = "tava", [Bolum.Havan] = "bicak" };

        static Dictionary<string, Color> _malzemeRenkleri;
        static Dictionary<string, string> _hamlar;
        public static Dictionary<string, Color> MalzemeRenkleri
        {
            get
            {
                if (_malzemeRenkleri == null)
                    _malzemeRenkleri = Json.Nesne(Veri.Al("oyun", "MALZEME_RENKLERI")).ToDictionary(kv => kv.Key, kv => Renk.Hex((string)kv.Value));
                return _malzemeRenkleri;
            }
        }
        public static Dictionary<string, string> Hamlar =>
            _hamlar ?? (_hamlar = Json.Nesne(Veri.Al("oyun", "HAMLAR")).ToDictionary(kv => kv.Key, kv => (string)kv.Value));

        class Pof { public Kare Kare; public float Zaman; }
        class Isleme { public Kare Kare; public string Tur; public float Zaman; }

        int _bolumNo = 1;
        Bolum _bolum;
        Vector2 _ofset;
        readonly List<Pof> _poflar = new List<Pof>();
        readonly List<Isleme> _islemeler = new List<Isleme>();
        float _sarsinti;
        Vector2 _sarsintiYonu;
        float _zaman;
        YumusakHareket _yerler;
        float _pisme = -1;
        string _izlenen = "";
        int _izlemeSirasi;
        string _yolum = "", _bitisYolu = "";
        bool _kendiIzleme;
        float _izlemeSayaci;
        Vector2? _dokunmaBasi;
        bool _suruklerkenYurudu;
        readonly Dictionary<int, Sevme> _sevmeler = new Dictionary<int, Sevme>();
        bool _cozumIzlendi;
        Pencere _duraklatma, _bolumSonu, _tanitim;
        TasFirin.Cekirdek.Ipucu.Sonucu _ipucu;
        float _ipucuZamani;
        float _sure;
        float _geriSarma = -1, _sonGeri = -10, _geriPerdesi = 1;
        Dugme _ipucuDugmesi;
        int _ipucuSayisi;
        float _bedelZamani = -1;
        Dictionary<string, Kare> _ipucuYolu;
        Ilerleme.Siparis _siparis;
        bool _siparisBitti;
        string _musteriResmi;
        readonly Dictionary<string, string> _musteriYuzleri = new Dictionary<string, string>();

        public override void Hazirla()
        {
            _yerler = new YumusakHareket(Merkez);
            Ekle(DuraklatDugmesi());
            KoseDugmesi(Dil.Tr("Geri al"), Dil.Tr("Hamleyi geri al (Z)"), KeyCode.Z, false);
            KoseDugmesi(Dil.Tr("Baştan"), Dil.Tr("Bölümü baştan başlat (R)"), KeyCode.R, true);
            _ipucuDugmesi = KoseDugmesi(Dil.Tr("İpucu"), Dil.Bicimle(Dil.Tr("Sıradaki hamleyi göster (H). Her ipucu %d hamle sayılır."), TasFirin.Cekirdek.Ipucu.Bedel), KeyCode.H, false, 1);
            _duraklatma = Ekle(Tema.Pencere()); _duraklatma.Gizle();
            _bolumSonu = Ekle(Tema.Pencere());
            _tanitim = Ekle(Tema.Pencere()); _tanitim.Gizle();
            Ses.Ortam(true);
            BolumuYukle(Genel.SeciliBolum);
        }

        void BolumuYukle(int no)
        {
            SureyiYaz();
            _bolumNo = no;
            _ipucuDugmesi.Gorunur = Bolumler.Cozum(no) != "";
            Say("deneme");
            Genel.SeciliBolum = no;
            _bolum = Bolumler.Yukle(no);
            var boyut = new Vector2(_bolum.Izgara.Genislik, _bolum.Izgara.Yukseklik) * KareBoy;
            _ofset = new Vector2(Mathf.Floor((EkranBoy.x - boyut.x) / 2), Mathf.Floor((EkranBoy.y - boyut.y) / 2));
            _duraklatma.Gizle();
            _bolumSonu.Gizle();
            EfektleriSil();
            _sevmeler.Clear();
            _yerler.Esitle(_bolum);
            _izlenen = ""; _cozumIzlendi = false; _kendiIzleme = false; _yolum = ""; _bitisYolu = "";
            SiparisiBul();
            OdagiBirak();
            _tanitim.Gizle();
            _ipucu = null; _ipucuYolu = null; _ipucuSayisi = 0; _bedelZamani = -1;
            var tanitim = Bolumler.Tanitim(no);
            if (tanitim != null && _siparis == null && !Genel.Ilerleme.BittiMi(no)) TanitimiGoster(tanitim);
        }

        void TanitimiGoster(Dictionary<string, object> tanitim)
        {
            var icerik = _tanitim.Icerik;
            icerik.Temizle();
            int mutfak = Bolumler.Liste[_bolumNo - 1].Mutfak;
            icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("Yeni mutfak: %s"), Bolumler.MutfakAdi(mutfak)), Renk.Kirmizi, 15, true));
            var sira = icerik.Ekle(new Kutu(false, 8) { Hiza = KutuHizasi.Orta });
            int i = 0;
            foreach (var cift in Json.Dizi(tanitim["resimler"]))
            {
                var c = Json.Metinler(cift);
                var kutu = sira.Ekle(new Kutu(true, 0));
                var resim = kutu.Ekle(new ResimKutusu(c[0], new Vector2(40, 40)) { OlcekMerkezi = new Vector2(20, 20) });
                kutu.Ekle(Tema.Yazi(Dil.Tr(c[1]), Renk.Kontur, 8));
                if (!Ses.Ayarlar.AzHareket)
                {
                    resim.Olcek = Vector2.zero;
                    Gecis.Yeni(resim).Degistir(0.3f, t => resim.Olcek = Vector2.one * t, true, 0.12f * i);
                }
                i++;
            }
            var metin = icerik.Ekle(Tema.Yazi(Dil.Tr((string)tanitim["metin"]), Renk.Kontur, 10));
            metin.Sar = true;
            metin.EnAz = new Vector2(300, 0);
            var basla = Tema.Dugme(Dil.Tr("Başla"), TanitimiKapat);
            Tema.BirincilYap(basla);
            icerik.Ekle(basla);
            _tanitim.Goster();
            _tanitim.Hazirla();
            basla.OdakAl();
        }

        void TanitimiKapat() { _tanitim.Gizle(); OdagiBirak(); }

        void SiparisiBul()
        {
            _siparis = null;
            _siparisBitti = false;
            int sira = Genel.AktifSiparis;
            var liste = Genel.Ilerleme.Siparisler;
            if (sira >= 0 && sira < liste.Count && liste[sira].Bolum == _bolumNo)
            {
                _siparis = liste[sira];
                var ad = Siparisler.Cizim(_siparis);
                _musteriYuzleri.Clear();
                foreach (var hal in new[] { "mutlu", "sikkin", "kizgin", "uzgun" })
                {
                    var yol = hal == "mutlu" ? ad : ad + "_" + hal;
                    if (Atlas.VarMi(yol)) _musteriYuzleri[hal] = yol;
                }
                _musteriYuzleri.TryGetValue(Siparisler.Hal(_siparis), out _musteriResmi);
            }
            else Genel.AktifSiparis = -1;
        }

        // --- Girdi ---

        public override void IslenmemisGirdi(Olay o)
        {
            if (_izlenen != "")
            {
                if ((o.Tur == OlayTuru.Tus && !o.Tekrar) || o.Tur == OlayTuru.FareBas) { _izlenen = ""; _kendiIzleme = false; }
                return;
            }
            if (_duraklatma.Gorunur) { if (o.Iptal) Devam(); return; }
            if (_tanitim.Gorunur) { if (o.Iptal) TanitimiKapat(); return; }
            if (o.Tur == OlayTuru.FareBas) { _dokunmaBasi = o.Konum; _suruklerkenYurudu = false; return; }
            if (o.Tur == OlayTuru.FareBirak)
            {
                if (!_dokunmaBasi.HasValue) return;
                var yon = Dokunma.Yon(_dokunmaBasi.Value, o.Konum, _yerler.Asci);
                int kedi = _suruklerkenYurudu ? -1 : DokunulanKedi(_dokunmaBasi.Value, o.Konum);
                _dokunmaBasi = null;
                if (kedi >= 0) KediyiSev(kedi);
                else if (yon != default && !_suruklerkenYurudu && !_bolum.Bitti && !_siparisBitti) HamleYap(yon);
                return;
            }
            if (o.Tur == OlayTuru.FareHareket)
            {
                if (!_dokunmaBasi.HasValue || !o.SolBasili) return;
                var yon = Dokunma.Surukleme(_dokunmaBasi.Value, o.Konum);
                if (yon != default)
                {
                    _dokunmaBasi = o.Konum;
                    _suruklerkenYurudu = true;
                    if (!_bolum.Bitti && !_siparisBitti) HamleYap(yon);
                }
                return;
            }
            if (o.Tur == OlayTuru.Tus) Komut(o.Tus, o.Tekrar);
        }

        static Kare? Yon(KeyCode t)
        {
            switch (t)
            {
                case KeyCode.UpArrow: case KeyCode.W: return Kare.Yukari;
                case KeyCode.DownArrow: case KeyCode.S: return Kare.Asagi;
                case KeyCode.LeftArrow: case KeyCode.A: return Kare.Sol;
                case KeyCode.RightArrow: case KeyCode.D: return Kare.Sag;
            }
            return null;
        }

        bool Komut(KeyCode tus, bool tekrar = false)
        {
            if (_siparisBitti) return false;
            if (tus == KeyCode.Z || tus == KeyCode.R) _ipucu = null;
            if (tus == KeyCode.Z)
            {
                EfektleriSil();
                if (_bolum.GeriAl())
                {
                    Say("geri");
                    if (_yolum.Length > 0) _yolum = _yolum.Substring(0, _yolum.Length - 1);
                    _geriPerdesi = _zaman - _sonGeri < 0.7f ? Mathf.Max(_geriPerdesi - 0.06f, 0.7f) : 1f;
                    _sonGeri = _zaman;
                    Ses.Cal("geri", _geriPerdesi);
                    if (!Ses.Ayarlar.AzHareket) _geriSarma = 0;
                    _yerler.Esitle(_bolum);
                }
            }
            else if (tekrar) return false;
            else if (tus == KeyCode.Escape) { if (!_bolum.Bitti) Duraklat(); }
            else if (_bolum.Bitti) return false;
            else if (Yon(tus) is Kare y) HamleYap(y);
            else if (tus == KeyCode.H) IpucuVer();
            else if (tus == KeyCode.R)
            {
                EfektleriSil();
                if (_bolum.YenidenBasla()) { _yolum = ""; Ses.Cal("geri"); _yerler.Esitle(_bolum); }
            }
            else return false;
            if (_bolumSonu.Gorunur && !_bolum.Bitti) { _bolumSonu.Gizle(); OdagiBirak(); }
            return true;
        }

        int DokunulanKedi(Vector2 bas, Vector2 son)
        {
            if ((son - bas).magnitude >= Dokunma.KaydirmaEsigi) return -1;
            for (int i = 0; i < _yerler.Kediler.Count; i++)
            {
                var yer = _yerler.Kediler[i];
                if (Vector2.Distance(yer, bas) <= KareBoy * 0.55f && Vector2.Distance(yer, son) <= KareBoy * 0.55f) return i;
            }
            return -1;
        }

        void KediyiSev(int i)
        {
            if (!_sevmeler.ContainsKey(i)) _sevmeler[i] = new Sevme();
            _sevmeler[i].Sev();
            Ses.Cal("miyav");
        }

        void HamleYap(Kare yon)
        {
            _ipucu = null;
            bool kediOnunde = _bolum.KediMi(_bolum.Asci + yon);
            var onceki = new Dictionary<Kare, string>(_bolum.Malzemeler);
            var sonuc = _bolum.HamleYap(yon);
            if (sonuc != Sonuc.Gecersiz) _yolum += yon.Ok();
            _yerler.HamledenSonra(_bolum, onceki, yon);
            switch (sonuc)
            {
                case Sonuc.Gecersiz:
                    Ses.Cal(kediOnunde ? "miyav" : "carpma");
                    if (!Ses.Ayarlar.AzHareket) { _sarsinti = SarsintiSuresi; _sarsintiYonu = M.V(yon); }
                    break;
                case Sonuc.Yurudu: Ses.Cal("adim"); break;
                case Sonuc.MalzemeItti: case Sonuc.HamurItti: Ses.Cal("itme"); break;
                case Sonuc.HamuraEkledi:
                    Ses.Cal("hamur", 1f + 0.07f * (_bolum.Hamurdakiler.Count - 1));
                    if (!Ses.Ayarlar.AzHareket) _poflar.Add(new Pof { Kare = _bolum.Hamur });
                    break;
                case Sonuc.PizzaBozuldu:
                    Ses.Cal("bozuldu");
                    if (!Ses.Ayarlar.AzHareket) _poflar.Add(new Pof { Kare = _bolum.Hamur });
                    break;
                case Sonuc.Islendi:
                    var isleyen = IsleyenIstasyon(onceki);
                    var kare = IslenenKare(onceki);
                    _islemeler.Add(new Isleme { Kare = kare, Tur = isleyen });
                    Ses.Cal(IstasyonSesleri.TryGetValue(isleyen, out var s) ? s : isleyen);
                    if (isleyen == Bolum.Tava && _bolum.Malzemeler.TryGetValue(kare, out var m) && m == "yumurta") Ses.Cal("yumurta");
                    break;
                case Sonuc.CopeAtildi: Ses.Cal("cop"); break;
                case Sonuc.Kaydi: Ses.Cal("kayma"); break;
                case Sonuc.Pisti: Ses.Cal("firin"); _pisme = 0; break;
            }
            if (_siparis != null && !_bolum.Bitti && Hamle() >= Siparisler.Sinir(_siparis))
            {
                _siparisBitti = true;
                Zamanlayici.Sonra(GitmeBeklemesi, MusteriGitti, this);
            }
        }

        void BasarimlariDuyur()
        {
            var yeniler = Genel.BasarimlariDenetle();
            var seritler = yeniler.Select(id => (Dil.Tr((string)Basarimlar.Bilgi(id)["ad"]), Dil.Tr((string)Basarimlar.Bilgi(id)["aciklama"]))).ToList();
            if (seritler.Count > 3)
                seritler = new List<(string, string)> { seritler[0], seritler[1],
                    (Dil.Bicimle(Dil.Tr("%d başarım daha"), yeniler.Count - 2), Dil.Tr("Hepsi bölüm kitabında, yıldız toplamının altında.")) };
            for (int i = 0; i < seritler.Count; i++)
            {
                var stil = KutuStili.Yap(Renk.PeynirSarisi, Renk.Kontur, 4);
                stil.Sol = 10; stil.Sag = 10;
                var serit = new Panel(stil) { Z = 50, Fare = FareFiltresi.Yoksay };
                var satirlar = serit.Ekle(new Kutu(true, -2));
                satirlar.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("Başarım: %s"), seritler[i].Item1), Renk.Kontur, 11, true));
                satirlar.Ekle(Tema.Yazi(seritler[i].Item2, Renk.Kontur, 8));
                Ekle(serit);
                serit.BoyutuSifirla();
                float x = (Boyut.x - serit.Boyut.x) / 2, h = serit.Boyut.y;
                serit.Konum = new Vector2(x, -h);
                Gecis.Yeni(serit).Bekle(0.4f + i * 3f).Cagir(() => Ses.Cal("tik"))
                    .Degistir(0.35f, t => serit.Konum = new Vector2(x, Mathf.LerpUnclamped(-h, 4, t)), true)
                    .Bekle(2.2f).Degistir(0.3f, t => serit.Konum = new Vector2(x, Mathf.Lerp(4, -h - 4, t)))
                    .Cagir(serit.Sil);
            }
        }

        void Say(string alan, float miktar = 1f)
        {
            if (_bolumNo >= 1 && _bolumNo <= Bolumler.Sayi) Genel.Ilerleme.Say(_bolumNo, alan, miktar);
        }

        void SureyiYaz()
        {
            if (_sure > 0) Say("sure", Mathf.Round(_sure * 10) / 10f);
            _sure = 0;
        }

        public override void Kapaninca()
        {
            Ses.Ortam(false);
            SureyiYaz();
            Genel.Ilerleme.Kaydet();
        }

        int Hamle() => _bolum.Hamle + _ipucuSayisi * TasFirin.Cekirdek.Ipucu.Bedel;

        void IpucuVer()
        {
            if (_izlenen != "" || Bolumler.Cozum(_bolumNo) == "") return;
            if (_ipucuYolu == null) _ipucuYolu = TasFirin.Cekirdek.Ipucu.Yol(_bolumNo);
            _ipucu = TasFirin.Cekirdek.Ipucu.Bul(_bolumNo, _bolum, _ipucuYolu);
            _ipucuZamani = 0;
            _ipucuSayisi++;
            _bedelZamani = 0;
            Say("ipucu");
            Ses.Cal("tik");
        }

        void IpucunuCiz(Tuval t)
        {
            if (_ipucu == null) return;
            if (_ipucu.Yon.HasValue)
            {
                var yon = M.V(_ipucu.Yon.Value);
                float ziplama = Ses.Ayarlar.AzHareket ? 0 : 3f * Mathf.Abs(Mathf.Sin(_ipucuZamani * 6));
                var bas = _yerler.Asci + yon * (12 + ziplama);
                var uc = bas + yon * 12;
                var yan = M.Dik(yon) * 6;
                var ok = new[] { bas + yan * 0.45f, uc - yon * 6 + yan * 0.45f, uc - yon * 6 + yan, uc, uc - yon * 6 - yan, uc - yon * 6 - yan * 0.45f, bas - yan * 0.45f };
                t.Cokgen(ok, Renk.PeynirSarisi);
                t.CokluCizgi(M.Kapat(ok), Renk.Kontur, 1.5f);
                return;
            }
            var metin = _ipucu.Geri > 0 ? Dil.Bicimle(Dil.Tr("Çözüme dönmek için %d hamle geri al (Z)."), _ipucu.Geri)
                : Dil.Tr("Bu yoldan çözüm yok gibi: baştan başla (R).");
            YaziCiz(t, new Vector2(0, 46), metin, Renk.PeynirSarisi, Hiza.Orta, EkranBoy.x);
        }

        string IsleyenIstasyon(Dictionary<Kare, string> onceki)
        {
            foreach (var kv in _bolum.Malzemeler)
            {
                var tur = _bolum.Istasyon(kv.Key);
                if (new[] { Bolum.Rende, Bolum.Bicak, Bolum.Soyacak, Bolum.Tava, Bolum.IzgaraIst, Bolum.Havan }.Contains(tur)
                    && (!onceki.TryGetValue(kv.Key, out var o) || o != kv.Value)) return tur;
            }
            return Bolum.Rende;
        }

        Kare IslenenKare(Dictionary<Kare, string> onceki)
        {
            foreach (var kv in _bolum.Malzemeler)
                if (_bolum.Istasyon(kv.Key) != "" && (!onceki.TryGetValue(kv.Key, out var o) || o != kv.Value)) return kv.Key;
            return _bolum.Asci;
        }

        // --- Menüler ---

        Dugme DuraklatDugmesi()
        {
            float boy = Tema.Dokunmatik ? 38 : 26;
            var d = new Dugme { OdakAlir = false, Ipucu = Dil.Tr("Duraklat (Esc)") };
            d.Konum = new Vector2(EkranBoy.x - boy - 4, boy < 30 ? 3 : 2);
            d.EnAz = new Vector2(boy, boy);
            d.Tiklaninca = () => { if (!_bolum.Bitti && !_duraklatma.Gorunur) Duraklat(); };
            d.Cizim = (t, n) =>
            {
                foreach (var x in new[] { n.Boyut.x / 2 - 4, n.Boyut.x / 2 + 1 })
                    t.Dikdortgen(new Rect(x, n.Boyut.y / 2 - 6, 3, 12), Renk.Kontur);
            };
            return d;
        }

        Dugme KoseDugmesi(string metin, string ipucu, KeyCode tus, bool sagda, int kat = 0)
        {
            var d = Tema.Dugme(metin, () =>
            {
                if (_izlenen != "") { _izlenen = ""; _kendiIzleme = false; }
                else if (!_duraklatma.Gorunur) Komut(tus);
            });
            d.OdakAlir = false;
            d.Ipucu = ipucu;
            d.YaziBoyu = 10;
            d.EnAz = new Vector2(52, 24);
            Tema.ParmagaGore(d, 12);
            Ekle(d);
            var b = d.EnAzBoyut();
            d.Konum = new Vector2(sagda ? EkranBoy.x - 4 - b.x : 4, EkranBoy.y - 4 - b.y - kat * (b.y + 4));
            return d;
        }

        void Duraklat()
        {
            var icerik = _duraklatma.Icerik;
            icerik.Temizle();
            icerik.Aralik = 4;
            icerik.Ekle(Tema.Yazi(BolumBasligi(), Renk.Kirmizi, 15, true));
            var devam = Tema.Dugme(Dil.Tr("Devam et"), Devam);
            Tema.BirincilYap(devam);
            icerik.Ekle(devam);
            icerik.Ekle(Tema.Dugme(Dil.Tr("Baştan başla"), BastanBasla));
            if (_siparis != null)
            {
                icerik.Ekle(Tema.Dugme(Dil.Tr("Siparişi bırak"), () => Genel.EkranaGit(Genel.Siparisler_)));
                icerik.Ekle(Tema.Dugme(Dil.Tr("Ana menü"), () => Genel.EkranaGit(Genel.AnaMenu)));
                _duraklatma.Goster(); _duraklatma.Hazirla();
                devam.OdakAl();
                return;
            }
            if (Bolumler.Cozum(_bolumNo) != "")
                icerik.Ekle(new Dugme(Dil.Tr("Çözümü izle"), CozumuIzle) { Ipucu = Dil.Tr("Bölüm baştan başlar ve en kısa çözüm oynatılır. Bu denemede yıldız verilmez.") });
            if (_bolumNo == Bolumler.OzelNo) icerik.Ekle(Tema.Dugme(Dil.Tr("Düzenleyiciye dön"), () => Genel.EkranaGit(Genel.Duzenleyici)));
            else icerik.Ekle(Tema.Dugme(Dil.Tr("Bölüm seç"), () => Genel.EkranaGit(Genel.BolumSecme)));
            icerik.Ekle(Tema.Dugme(Dil.Tr("Ana menü"), () => Genel.EkranaGit(Genel.AnaMenu)));
            bool oncekiVar = _bolumNo > 1 && _bolumNo <= Bolumler.Sayi;
            bool sonrakiVar = _bolumNo < Bolumler.Sayi && Genel.Ilerleme.AcikMi(_bolumNo + 1);
            if (oncekiVar || sonrakiVar)
            {
                icerik.Ekle(new Ayirici());
                var sira = icerik.Ekle(new Kutu(false, 6));
                foreach (int yon in new[] { -1, 1 })
                {
                    if ((yon == -1 && !oncekiVar) || (yon == 1 && !sonrakiVar)) continue;
                    int no = _bolumNo + yon;
                    var d = Tema.Dugme(yon == -1 ? Dil.Bicimle(Dil.Tr("◀ %d. bölüm"), no) : Dil.Bicimle(Dil.Tr("%d. bölüm ▶"), no), () => BolumuYukle(no));
                    d.YaziBoyu = 10;
                    d.YatayGenisle = true;
                    sira.Ekle(d);
                }
            }
            _duraklatma.Goster(); _duraklatma.Hazirla();
            devam.OdakAl();
        }

        void BastanBasla() { _bolum.YenidenBasla(); _yerler.Esitle(_bolum); Devam(); }

        void CozumuIzle()
        {
            _bolum.YenidenBasla();
            EfektleriSil();
            _yerler.Esitle(_bolum);
            _bolumSonu.Gizle();
            _cozumIzlendi = true;
            _izlenen = Bolumler.Cozum(_bolumNo);
            _izlemeSirasi = 0;
            _izlemeSayaci = -0.4f;
            Devam();
        }

        void KendiCozumunuIzle()
        {
            _bolum.YenidenBasla();
            EfektleriSil();
            _yerler.Esitle(_bolum);
            _bolumSonu.Gizle();
            _kendiIzleme = true;
            _izlenen = _bitisYolu;
            _yolum = "";
            _izlemeSirasi = 0;
            _izlemeSayaci = -0.4f;
            Devam();
        }

        void Devam() { _duraklatma.Gizle(); OdagiBirak(); }

        Kutu PizzaBasligi(string metin)
        {
            var baslik = new Kutu(false, 6) { Hiza = KutuHizasi.Orta };
            baslik.Ekle(PismisPizza());
            baslik.Ekle(new Etiket(metin) { Renk = Renk.Kirmizi, Boy = 16, Yazi = Yazitipi.Baslik, DikeyHiza = KutuHizasi.Orta });
            return baslik;
        }

        void BolumSonunuGoster()
        {
            if (_kendiIzleme) { _kendiIzleme = false; _bolumSonu.Goster(); Ses.Cal("bitti"); return; }
            _bitisYolu = _yolum;
            Zamanlayici.Sonra(0, BasarimlariDuyur, this);
            if (_siparis != null) { SiparisiTeslimEt(); return; }
            if (_cozumIzlendi) { IzlenmisBolumSonu(); return; }
            if (_bolumNo == Bolumler.OzelNo) { OzelBolumSonu(); return; }
            int onceki = Genel.EnIyi(_bolumNo);
            bool rekor = Genel.BolumBitti(_bolumNo, Hamle());
            int enKisa = Bolumler.BilgiAl(_bolumNo).EnKisa;
            bool sonBolum = _bolumNo >= Bolumler.Sayi;
            var icerik = _bolumSonu.Icerik;
            icerik.Temizle();
            icerik.Aralik = 6;
            icerik.Ekle(PizzaBasligi(Dil.Tr("Pizza pişti!")));
            int yildiz = Bolumler.Yildiz(_bolumNo, Hamle());
            var yildizlar = icerik.Ekle(new Yildizlar(yildiz, 9f));
            yildizlar.TekTekGoster();
            icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("%d hamle (en kısa: %d)"), Hamle(), enKisa), Renk.Kontur));
            if (_ipucuSayisi > 0)
                icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("%d ipucu: +%d hamle"), _ipucuSayisi, _ipucuSayisi * TasFirin.Cekirdek.Ipucu.Bedel), Renk.Kirmizi));
            if (yildiz < 3)
            {
                int hedef = yildiz == 2 ? enKisa : Bolumler.IkiYildizSiniri(_bolumNo);
                icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("%d yıldız için en fazla %d hamle"), yildiz + 1, hedef), Renk.Kontur));
            }
            if (rekor && onceki != -1) icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("Yeni rekor! (önceki: %d)"), onceki), Renk.FeslegenYesili));
            Dugme paylas = null;
            if (_bolumNo == Bolumler.GunlukNo)
            {
                var bugun = Gunluk.Bugun();
                int seri = Gunluk.Seri(Genel.Ilerleme.Gunluk, bugun);
                icerik.Aralik = 3;
                var satir = seri > 1 ? Dil.Bicimle(Dil.Tr("Seri: %d gün üst üste!"), seri) : Dil.Tr("Yarın yeni bir Günün Pizzası var.");
                if (Genel.SonSeriBahsisi > 0) satir += "  " + Dil.Bicimle(Dil.Tr("Seri bahşişi: +%d"), Genel.SonSeriBahsisi);
                icerik.Ekle(Tema.Yazi(satir, Renk.FeslegenYesili));
                var metin = Gunluk.PaylasimMetni(bugun, Dil.Tr(Bolumler.BilgiAl(_bolumNo).Ad), Hamle(), enKisa, yildiz, seri);
                paylas = Tema.Dugme(Dil.Tr("Sonucu paylaş"), null);
                var p = paylas;
                paylas.Tiklaninca = () => { Pano.Kopyala(metin); p.Metin = Dil.Tr("Kopyalandı!"); };
                Tema.BirincilYap(paylas);
                icerik.Ekle(paylas);
            }
            else if (sonBolum) icerik.Ekle(Tema.Yazi(Dil.Tr("Bütün bölümler bitti!"), Renk.FeslegenYesili));
            Dugme ilk = null;
            if (!sonBolum)
            {
                ilk = Tema.Dugme(Dil.Tr("Sonraki bölüm"), () => BolumuYukle(_bolumNo + 1));
                Tema.BirincilYap(ilk);
                icerik.Ekle(ilk);
            }
            var tekrar = Tema.Dugme(Dil.Tr("Tekrar oyna"), () => BolumuYukle(_bolumNo));
            var sira = icerik.Ekle(new Kutu(false, 6) { Hiza = KutuHizasi.Orta });
            sira.Ekle(tekrar);
            sira.Ekle(new Dugme(Dil.Tr("Çözümünü izle"), KendiCozumunuIzle) { Ipucu = Dil.Tr("Pizzayı nasıl yaptığını baştan oynatır (geri aldıkların olmadan).") });
            icerik.Ekle(Tema.Dugme(Dil.Tr("Bölüm seç"), () => Genel.EkranaGit(Genel.BolumSecme)));
            _bolumSonu.Goster(); _bolumSonu.Hazirla();
            Ses.Cal("bitti");
            (ilk ?? paylas ?? tekrar).OdakAl();
        }

        void IzlenmisBolumSonu()
        {
            var icerik = _bolumSonu.Icerik;
            icerik.Temizle();
            icerik.Ekle(PizzaBasligi(Dil.Tr("Pizza pişti!")));
            icerik.Ekle(Tema.Yazi(Dil.Tr("Çözümü izlediğin için bu sefer yıldız yok."), Renk.Kontur));
            icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("Şimdi sıra sende: %d hamlede yapabilir misin?"), Hamle()), Renk.Kontur));
            var dene = Tema.Dugme(Dil.Tr("Kendim deneyeyim"), () => BolumuYukle(_bolumNo));
            Tema.BirincilYap(dene);
            icerik.Ekle(dene);
            if (_bolumNo < Bolumler.Sayi && Genel.Ilerleme.AcikMi(_bolumNo + 1))
                icerik.Ekle(Tema.Dugme(Dil.Tr("Sonraki bölüm"), () => BolumuYukle(_bolumNo + 1)));
            icerik.Ekle(Tema.Dugme(Dil.Tr("Bölüm seç"), () => Genel.EkranaGit(Genel.BolumSecme)));
            _bolumSonu.Goster(); _bolumSonu.Hazirla();
            Ses.Cal("bitti");
            dene.OdakAl();
        }

        void SiparisiTeslimEt()
        {
            _siparisBitti = true;
            int sinir = Siparisler.Sinir(_siparis);
            Genel.BolumBitti(_bolumNo, Hamle());
            var sonuc = Siparisler.TeslimEt(Genel.Ilerleme, Genel.AktifSiparis, Hamle(), new Zar());
            Genel.SabriBitenler = sonuc.Gidenler;
            Genel.AktifSiparis = -1;
            Genel.Ilerleme.Kaydet();
            var icerik = _bolumSonu.Icerik;
            icerik.Temizle();
            icerik.Ekle(PizzaBasligi(Dil.Tr("Sipariş teslim edildi!")));
            icerik.Ekle(MusteriSatiri(Dil.Tr("Ellerine sağlık, tam istediğim gibi!")));
            icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("%d hamle (sınır: %d)"), Hamle(), sinir), Renk.Kontur));
            icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("+%d bahşiş"), sonuc.Bahsis), Renk.FeslegenYesili, 12, true));
            if (sonuc.UstaIsi) icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("Usta işi! En kısa yoldan: +%d"), Siparisler.UstaIsiBahsisi), Renk.FeslegenYesili));
            if (Genel.SonSeriBahsisi > 0) icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("Seri bahşişi: +%d"), Genel.SonSeriBahsisi), Renk.FeslegenYesili));
            var tahta = Tema.Dugme(Dil.Tr("Sipariş tahtası"), () => Genel.EkranaGit(Genel.Siparisler_));
            Tema.BirincilYap(tahta);
            icerik.Ekle(tahta);
            icerik.Ekle(Tema.Dugme(Dil.Tr("Bölüm seç"), () => Genel.EkranaGit(Genel.BolumSecme)));
            _bolumSonu.Goster(); _bolumSonu.Hazirla();
            Ses.Cal("bitti");
            tahta.OdakAl();
        }

        void MusteriGitti()
        {
            if (_siparis == null || _bolum.Bitti) return;
            if (_musteriYuzleri.TryGetValue("uzgun", out var u)) _musteriResmi = u;
            Genel.SabriBitenler = Siparisler.Kacir(Genel.Ilerleme, Genel.AktifSiparis, new Zar());
            Genel.AktifSiparis = -1;
            Genel.Ilerleme.Kaydet();
            var icerik = _bolumSonu.Icerik;
            icerik.Temizle();
            icerik.Ekle(Tema.Yazi(Dil.Tr("Müşteri bekleyemedi!"), Renk.Kirmizi, 16, true));
            icerik.Ekle(MusteriSatiri(Dil.Bicimle(Dil.Tr("%d hamle oldu, daha fazla bekleyemem."), Siparisler.Sinir(_siparis))));
            var tahta = Tema.Dugme(Dil.Tr("Sipariş tahtası"), () => Genel.EkranaGit(Genel.Siparisler_));
            Tema.BirincilYap(tahta);
            icerik.Ekle(tahta);
            icerik.Ekle(Tema.Dugme(Dil.Tr("Bölümü siparişsiz oyna"), () => BolumuYukle(_bolumNo)));
            _bolumSonu.Goster(); _bolumSonu.Hazirla();
            Ses.Cal("bozuldu");
            tahta.OdakAl();
        }

        void OzelBolumSonu()
        {
            int yapanin = Bolumler.Ozel.EnKisa;
            Genel.BolumBitti(_bolumNo, Hamle());
            var icerik = _bolumSonu.Icerik;
            icerik.Temizle();
            icerik.Ekle(PizzaBasligi(Dil.Tr("Pizza pişti!")));
            icerik.Ekle(Tema.Yazi(Dil.Bicimle(Dil.Tr("%d hamle"), Hamle()), Renk.Kontur));
            if (Genel.OzelKendi) icerik.Ekle(Tema.Yazi(Dil.Tr("Artık bu mutfağı paylaşabilirsin."), Renk.FeslegenYesili));
            else if (yapanin > 0)
            {
                var kalip = Hamle() < yapanin ? Dil.Tr("Yapanı geçtin! (onun: %d)") : Hamle() == yapanin ? Dil.Tr("Yapanla berabere: %d") : Dil.Tr("Yapan %d hamlede yaptı.");
                icerik.Ekle(Tema.Yazi(Dil.Bicimle(kalip, yapanin), Renk.FeslegenYesili));
            }
            var don = Tema.Dugme(Dil.Tr("Düzenleyiciye dön"), () => Genel.EkranaGit(Genel.Duzenleyici));
            Tema.BirincilYap(don);
            icerik.Ekle(don);
            icerik.Ekle(Tema.Dugme(Dil.Tr("Tekrar oyna"), () => BolumuYukle(_bolumNo)));
            _bolumSonu.Goster(); _bolumSonu.Hazirla();
            Ses.Cal("bitti");
            don.OdakAl();
        }

        Dugum MusteriSatiri(string soz)
        {
            var sira = new Kutu(false, 6);
            sira.Ekle(new ResimKutusu(_musteriResmi, new Vector2(44, 44)));
            var yazilar = sira.Ekle(new Kutu(true, 0) { Hiza = KutuHizasi.Orta });
            var ad = yazilar.Ekle(Tema.Yazi(Siparisler.Ad(_siparis), Renk.Kontur, 10, true));
            ad.YatayHiza = Hiza.Sol;
            var s = yazilar.Ekle(Tema.Yazi("“" + soz + "”", Renk.Kontur));
            s.YatayHiza = Hiza.Sol;
            return sira;
        }

        Dugum PismisPizza()
        {
            var pizza = new Dugum { EnAz = new Vector2(40, 40), OlcekMerkezi = new Vector2(20, 20), Fare = FareFiltresi.Yoksay };
            var katmanlar = new List<string> { "hamur" };
            katmanlar.AddRange(Bolumler.PizzaKatmanlari(_bolum.Hamurdakiler, _bolum.Tarif));
            pizza.Cizim = (t, n) =>
            {
                for (int i = 0; i < katmanlar.Count; i++) t.Resim(katmanlar[i], new Rect(Vector2.zero, n.Boyut), i == 0 ? PismisHamur : Color.white);
            };
            pizza.Olcek = Vector2.one * 0.3f;
            Gecis.Yeni(pizza).Degistir(0.45f, t => pizza.Olcek = Vector2.one * Mathf.LerpUnclamped(0.3f, 1, t), true);
            return pizza;
        }

        // --- Canlılık efektleri ---

        public override void Guncelle(float dt)
        {
            _zaman += dt;
            if (!_bolum.Bitti && _izlenen == "" && !_duraklatma.Gorunur && !_tanitim.Gorunur) _sure += dt;
            foreach (var p in _poflar) p.Zaman += dt;
            _poflar.RemoveAll(p => p.Zaman >= PofSuresi);
            foreach (var i in _islemeler) i.Zaman += dt;
            _islemeler.RemoveAll(i => i.Zaman >= IslemeSuresi);
            if (_ipucu != null) _ipucuZamani += dt;
            if (_geriSarma >= 0) { _geriSarma += dt; if (_geriSarma > GeriSarmaSuresi) _geriSarma = -1; }
            if (_bedelZamani >= 0) { _bedelZamani += dt; if (_bedelZamani > 1) _bedelZamani = -1; }
            _sarsinti = Mathf.Max(_sarsinti - dt, 0);
            foreach (var s in _sevmeler.Values) s.Ilerlet(dt);
            _yerler.Ilerlet(_bolum, dt);
            if (_izlenen != "")
            {
                _izlemeSayaci += dt;
                if (_izlemeSayaci >= IzlemeAdimi)
                {
                    _izlemeSayaci -= IzlemeAdimi;
                    HamleYap(Kare.Oktan(_izlenen[_izlemeSirasi]));
                    _izlemeSirasi++;
                    if (_izlemeSirasi >= _izlenen.Length || _bolum.Bitti) _izlenen = "";
                }
            }
            if (_pisme >= 0)
            {
                float onceki = _pisme;
                _pisme += dt;
                if (onceki < PismeSuresi && _pisme >= PismeSuresi && _bolum.Bitti) BolumSonunuGoster();
            }
        }

        void EfektleriSil() { _poflar.Clear(); _islemeler.Clear(); _sarsinti = 0; _pisme = -1; }

        float Parlama() => _pisme < 0 ? 0 : Mathf.Sin(Mathf.Clamp01(_pisme / PismeSuresi) * Mathf.PI);

        // --- Çizim ---

        bool Cizim(Tuval t, string ad, Vector2 merkez, float olcek = 1f, Color? renk = null)
        {
            if (!Atlas.VarMi(ad)) return false;
            var boy = new Vector2(KareBoy, KareBoy) * olcek;
            var sol = merkez - boy / 2;
            t.Resim(ad, new Rect(new Vector2(Mathf.Round(sol.x), Mathf.Round(sol.y)), boy), renk);
            return true;
        }

        Rect KareAlani(Kare k) => new Rect(_ofset + M.V(k) * KareBoy, new Vector2(KareBoy, KareBoy));
        Vector2 Merkez(Kare k) => KareAlani(k).center;

        void YaziCiz(Tuval t, Vector2 konum, string metin, Color? renk = null, Hiza hiza = Hiza.Sol, float genislik = 0) =>
            t.Yazi(Yazitipi.Metin, konum, metin, hiza, genislik, YaziBoy, renk ?? Renk.UnBeyazi);

        public override void KendiniCiz(Tuval t)
        {
            t.Dikdortgen(new Rect(Vector2.zero, EkranBoy), Renk.ArkaPlan);
            ZeminiCiz(t);
            KediYollariniCiz(t);
            foreach (var kv in _bolum.Malzemeler)
            {
                bool istasyonda = _bolum.Istasyon(kv.Key) != "";
                var yer = _yerler.Malzemeler.TryGetValue(kv.Key, out var y) ? y : Merkez(kv.Key);
                MalzemeCiz(t, yer, kv.Value, istasyonda ? 6 : 9, !istasyonda);
            }
            HamuruCiz(t);
            foreach (var g in _yerler.Kaybolanlar) MalzemeCiz(t, g.Yer, g.Ad, 9, true);
            PoflariCiz(t);
            IslemeleriCiz(t);
            FirinIsiginiCiz(t);
            for (int i = 0; i < _bolum.Kediler.Count; i++)
                KediyiCiz(t, i < _yerler.Kediler.Count ? _yerler.Kediler[i] : Merkez(_bolum.KediKonumu(i)), i);
            AsciyiCiz(t);
            IpucunuCiz(t);
            TarifKartiniCiz(t);
            SagUstuCiz(t);
            GeriSarmayiCiz(t);
            if (_izlenen != "")
            {
                var yazi = _kendiIzleme
                    ? Dil.Bicimle(Dil.Tr("Senin çözümün: %d / %d. Durdurmak için bir tuşa bas ya da dokun."), _izlemeSirasi, _izlenen.Length)
                    : Dil.Tr("Çözüm oynatılıyor. Durdurmak için bir tuşa bas ya da dokun.");
                YaziCiz(t, new Vector2(0, EkranBoy.y - 6), yazi, Renk.PeynirSarisi, Hiza.Orta, EkranBoy.x);
            }
        }

        void ZeminiCiz(Tuval t)
        {
            for (int x = 0; x < _bolum.Izgara.Genislik; x++)
                for (int y = 0; y < _bolum.Izgara.Yukseklik; y++)
                {
                    var kare = new Kare(x, y);
                    var alan = KareAlani(kare);
                    var merkez = alan.center;
                    if (_bolum.Izgara.DuvarMi(kare)) { if (!Cizim(t, "duvar", merkez)) t.Dikdortgen(alan, Renk.Duvar); }
                    else if (_bolum.FirinMi(kare))
                    {
                        if (!Cizim(t, "firin", merkez))
                        {
                            t.Dikdortgen(alan, Firin);
                            t.Dikdortgen(M.Buyut(alan, -6), Renk.Koyu(Firin, 0.4f));
                            t.Dikdortgen(new Rect(alan.position + new Vector2(9, 16), new Vector2(14, 9)), FirinAgzi);
                        }
                        float harl = _bolum.Bitti && kare == _bolum.Hamur ? Parlama() : 0;
                        Alev.Ciz(t, alan.position + new Vector2(16.25f, 28), 15 * (1 + 0.3f * harl), 17 * (1 + 0.8f * harl), _zaman * (1 + harl), x * 3.1f + y * 1.7f);
                    }
                    else
                    {
                        if (_bolum.YagliMi(kare)) { if (!Cizim(t, "yagli", merkez)) YagiCiz(t, alan); }
                        else if (Ses.Ayarlar.SadeZemin) t.Dikdortgen(alan, SadeZemin[(x + y) % 2]);
                        else if (!Cizim(t, (x + y) % 2 == 0 ? "zemin_kirmizi" : "zemin_beyaz", merkez))
                            t.Dikdortgen(alan, (x + y) % 2 == 0 ? Renk.Kirmizi : Renk.UnBeyazi);
                        var istasyon = _bolum.Istasyon(kare);
                        if (istasyon != "" && !Cizim(t, istasyon, merkez)) IstasyonuCiz(t, alan, istasyon);
                    }
                }
        }

        void YagiCiz(Tuval t, Rect alan)
        {
            t.Dikdortgen(alan, Yag);
            var p = alan.position;
            t.Cizgi(p + new Vector2(6, 22), p + new Vector2(14, 14), new Color(1, 1, 1, 0.7f), 1.5f);
            t.Cizgi(p + new Vector2(16, 26), p + new Vector2(26, 16), new Color(1, 1, 1, 0.7f), 1.5f);
        }

        void KediYollariniCiz(Tuval t)
        {
            for (int i = 0; i < _bolum.Kediler.Count; i++)
            {
                var yol = _bolum.KediYolu(i);
                for (int j = 0; j < yol.Count; j++)
                {
                    var m = Merkez(yol[j]);
                    t.Daire(m, 2, KediYolu);
                    if (j > 0) t.KesikCizgi(Merkez(yol[j - 1]), m, KediYolu, 1.5f, 3);
                }
            }
        }

        void KediyiCiz(Tuval t, Vector2 merkez, int i)
        {
            _sevmeler.TryGetValue(i, out var sevme);
            bool az = Ses.Ayarlar.AzHareket;
            var taban = merkez + new Vector2(0, KareBoy * 0.4f);
            t.Donusum(taban, 0, sevme != null ? sevme.Olcek(az) : Vector2.one);
            KediGovdesi(t, merkez - taban);
            t.DonusumSifirla();
            sevme?.KalpleriCiz(t, merkez + new Vector2(0, -KareBoy * 0.42f), 8, az);
        }

        void KediGovdesi(Tuval t, Vector2 m)
        {
            if (Cizim(t, "kedi", m)) return;
            foreach (int yan in new[] { -1, 1 })
            {
                var kulak = new[] { m + new Vector2(yan * 8, -3), m + new Vector2(yan * 7, -12), m + new Vector2(yan * 2, -7) };
                t.Cokgen(kulak, Kedi);
                t.CokluCizgi(M.Kapat(kulak), Renk.Kontur, 1);
            }
            Yuvarlak(t, m, 8.5f, Kedi);
            t.Daire(m + new Vector2(-3, -1), 1.3f, Renk.Kontur);
            t.Daire(m + new Vector2(3, -1), 1.3f, Renk.Kontur);
            foreach (int yan in new[] { -1, 1 })
            {
                t.Cizgi(m + new Vector2(yan * 3, 3), m + new Vector2(yan * 11, 2), Renk.Kontur, 1);
                t.Cizgi(m + new Vector2(yan * 3, 4), m + new Vector2(yan * 11, 6), Renk.Kontur, 1);
            }
        }

        void IstasyonuCiz(Tuval t, Rect alan, string tur)
        {
            if (tur == Bolum.Rende)
            {
                var g = M.Buyut(alan, -4);
                t.Dikdortgen(g, Metal); t.Dikdortgen(g, Renk.Kontur, false, 1.5f);
                for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) t.Daire(g.position + new Vector2(6 + i * 6, 6 + j * 6), 1.3f, Renk.Kontur);
            }
            else if (tur == Bolum.Bicak)
            {
                var g = M.Buyut(alan, -3);
                t.Dikdortgen(g, Tahta); t.Dikdortgen(g, Renk.Kontur, false, 1.5f);
                var o = alan.center;
                t.Cizgi(o + new Vector2(-9, 7), o + new Vector2(4, -6), Metal, 3);
                t.Cizgi(o + new Vector2(4, -6), o + new Vector2(9, -11), Renk.Kontur, 3);
            }
            else if (tur == Bolum.Cop)
            {
                var kova = new Rect(alan.position + new Vector2(7, 9), new Vector2(18, 19));
                t.Dikdortgen(kova, CopYesili); t.Dikdortgen(kova, Renk.Kontur, false, 1.5f);
                var kapak = new Rect(alan.position + new Vector2(5, 5), new Vector2(22, 4));
                t.Dikdortgen(kapak, Renk.Acik(CopYesili, 0.2f)); t.Dikdortgen(kapak, Renk.Kontur, false, 1.5f);
            }
        }

        static void Yuvarlak(Tuval t, Vector2 m, float r, Color renk)
        {
            t.Daire(m, r, renk);
            t.Yay(m, r, 0, M.Tau, 24, Renk.Kontur, 1.5f);
        }

        void MalzemeCiz(Tuval t, Vector2 m, string ad, float r, bool tabak)
        {
            if (Cizim(t, ad, m, tabak ? 0.95f : 0.6f)) return;
            if (tabak) Yuvarlak(t, m, r + 3, Renk.UnBeyazi);
            var islenmis = Hamlar.TryGetValue(ad, out var h) ? h : ad;
            var renk = MalzemeRenkleri.TryGetValue(islenmis, out var c) ? c : Color.magenta;
            if (Hamlar.ContainsKey(ad))
            {
                var blok = new Rect(m - new Vector2(r, r), new Vector2(r, r) * 2);
                t.Dikdortgen(blok, renk); t.Dikdortgen(blok, Renk.Kontur, false, 1.5f);
            }
            else Yuvarlak(t, m, r, renk);
            var harf = islenmis.Length >= 2 ? char.ToUpper(islenmis[0]) + islenmis.Substring(1, 1) : islenmis.ToUpper();
            t.Yazi(Yazitipi.Metin, m + new Vector2(-r, 3), harf, Hiza.Orta, r * 2, 8, Renk.Parlaklik(renk) > 0.5f ? Renk.Kontur : Renk.UnBeyazi);
        }

        void FirinIsiginiCiz(Tuval t)
        {
            float harl = Parlama();
            if (harl <= 0 || !_bolum.Bitti) return;
            var m = Merkez(_bolum.Hamur);
            for (int i = 0; i < 4; i++) t.Daire(m, 14 + i * 9, new Color(1, 0.62f, 0.2f, 0.13f * harl));
        }

        void PoflariCiz(Tuval t)
        {
            foreach (var p in _poflar)
            {
                float u = p.Zaman / PofSuresi;
                var m = Merkez(p.Kare);
                for (int i = 0; i < 6; i++)
                {
                    var yer = m + M.Aci(M.Tau * i / 6 + 0.4f) * (8 + 10 * u);
                    float r = 4 * (1 - u) + 1.5f;
                    t.Daire(yer, r + 1, Renk.A(Renk.Kontur, 0.6f * (1 - u)));
                    t.Daire(yer, r, Renk.A(Renk.UnBeyazi, 1 - u));
                }
            }
        }

        void IslemeleriCiz(Tuval t)
        {
            foreach (var isl in _islemeler)
            {
                float u = isl.Zaman / IslemeSuresi;
                var m = Merkez(isl.Kare);
                _bolum.Malzemeler.TryGetValue(isl.Kare, out var ad);
                ad = ad ?? "";
                var renk = MalzemeRenkleri.TryGetValue(ad, out var c) ? c : Renk.UnBeyazi;
                if (isl.Tur == Bolum.Soyacak)
                {
                    float gecis = Mathf.Sin(u * M.Tau * 2) * 9;
                    if (u < 0.6f)
                    {
                        var ag = m + new Vector2(gecis, -2);
                        t.Cizgi(ag + new Vector2(-5, 0), ag + new Vector2(5, 0), Metal, 2.5f);
                        t.Cizgi(ag, ag + new Vector2(3, -9), Tahta, 2.5f);
                    }
                    var kabuk = KabukRenkleri.TryGetValue(ad, out var k) ? k : Renk.Koyu(renk, 0.3f);
                    for (int i = 0; i < 4; i++)
                    {
                        float yan = i % 2 == 0 ? -1 : 1;
                        float bas = Mathf.Clamp01(u * 1.4f - i * 0.12f);
                        if (bas <= 0) continue;
                        var dus = m + new Vector2(yan * (4 + 12 * bas), -2 + 14 * bas * bas);
                        t.Yay(dus, 3, bas * 5 * yan, bas * 5 * yan + Mathf.PI * 1.3f, 8, Renk.A(kabuk, 1 - Mathf.Clamp01((u - 0.6f) / 0.4f)), 2);
                    }
                }
                else if (isl.Tur == Bolum.Tava || isl.Tur == Bolum.IzgaraIst)
                {
                    float gorunur = 1 - Mathf.Clamp01((u - 0.7f) / 0.3f);
                    if (ad == "yumurta" && u < 0.75f)
                    {
                        float ay = u / 0.75f;
                        foreach (float yan in new[] { -1f, 1f })
                        {
                            var yer = m + new Vector2(yan * (2 + 10 * ay), -8 - 6 * Mathf.Sin(ay * Mathf.PI) + 10 * ay * ay);
                            t.Donusum(yer, yan * ay * 2);
                            var yarim = new List<Vector2>();
                            for (int k2 = 0; k2 < 7; k2++)
                                yarim.Add(M.Dondur(M.Aci(Mathf.PI * (yan > 0 ? 0 : 1) + Mathf.PI * k2 / 6 * yan), -Mathf.PI / 2 * yan) * 3.5f);
                            yarim.Add(new Vector2(0, 1.5f));
                            t.Cokgen(yarim, Renk.Hex("f4ead6", gorunur));
                            t.CokluCizgi(yarim, Renk.A(Renk.Kontur, gorunur), 1);
                            t.DonusumSifirla();
                        }
                    }
                    for (int i = 0; i < 6; i++)
                    {
                        float a = M.Tau * i / 6 + u * 2;
                        t.Daire(m + M.Aci(a) * (6 + 6 * M.PozMod(u * 3 + i * 0.37f, 1)), 1.1f, Renk.A(Renk.Acik(Yag, 0.4f), gorunur));
                    }
                    for (int i = 0; i < 3; i++)
                    {
                        float y = M.PozMod(u * 1.5f + i / 3f, 1);
                        var yer = m + new Vector2(-6 + i * 6 + Mathf.Sin((u + i) * 9) * 2, -6 - 14 * y);
                        t.Daire(yer, 2 + 2 * y, new Color(1, 1, 1, 0.45f * (1 - y) * gorunur));
                    }
                }
                else if (isl.Tur == Bolum.Rende)
                {
                    for (int i = 0; i < 6; i++)
                    {
                        float d = Mathf.Clamp01(u * 1.5f - i * 0.08f);
                        var yer = m + new Vector2(-6 + i * 2.4f, 4 + 12 * d * d);
                        t.Cizgi(yer, yer + new Vector2(1.5f, 2.5f), Renk.A(renk, 1 - u), 1.5f);
                    }
                }
                else if (isl.Tur == Bolum.Bicak || isl.Tur == Bolum.Havan)
                {
                    float inme = Mathf.Abs(Mathf.Sin(u * M.Tau * 1.5f)) * (1 - u);
                    t.Cizgi(m + new Vector2(-7, -10 + 6 * inme), m + new Vector2(7, -10 + 6 * inme), Renk.A(Metal, 1 - u), 2.5f);
                    for (int i = 0; i < 4; i++)
                        t.Daire(m + M.Aci(-Mathf.PI / 2 + (i - 1.5f) * 0.6f) * (5 + 10 * u), 1.3f, Renk.A(renk, 1 - u));
                }
            }
        }

        Vector2 SarsintiKaymasi()
        {
            if (_sarsinti <= 0) return Vector2.zero;
            float kalan = _sarsinti / SarsintiSuresi;
            return _sarsintiYonu * 3 * Mathf.Sin((1 - kalan) * Mathf.PI * 3) * kalan;
        }

        void HamuruCiz(Tuval t)
        {
            var m = _yerler.Hamur;
            float olcek = 1, gorunur = 1;
            if (_bolum.Bitti && _pisme >= 0)
            {
                float u = Mathf.Clamp01((_pisme - 0.08f) / 0.3f);
                if (u >= 1) return;
                olcek = 1 - 0.45f * u;
                gorunur = 1 - u;
            }
            var boya = Renk.A(_bolum.Bozuk ? Renk.Hex("a8a070") : Color.white, gorunur);
            if (!Cizim(t, "hamur", m, olcek, boya)) Yuvarlak(t, m, 13, _bolum.Bozuk ? BozukHamur : Hamur);
            var sosKatmani = _bolum.Tarif.Contains("mayonez") ? "ustu_sos_zikzak" : "ustu_sos";
            var digerleri = new List<string>();
            foreach (var ad in MalzemeRenkleri.Keys)
            {
                var katman = ad == "sos" ? sosKatmani : "ustu_" + ad;
                if (_bolum.Hamurdakiler.Contains(ad) && !Cizim(t, katman, m, olcek, boya)) digerleri.Add(ad);
            }
            foreach (var ad in _bolum.Hamurdakiler) if (!MalzemeRenkleri.ContainsKey(ad)) digerleri.Add(ad);
            int adet = digerleri.Count;
            for (int i = 0; i < adet; i++)
            {
                var yer = m + (adet > 1 ? M.Aci(M.Tau * i / adet - Mathf.PI / 2) * 6 : Vector2.zero);
                var ad = digerleri[i];
                if (!Cizim(t, ad, yer, 0.45f))
                {
                    var islenmis = Hamlar.TryGetValue(ad, out var h) ? h : ad;
                    t.Daire(yer, 3.5f, MalzemeRenkleri.TryGetValue(islenmis, out var c) ? c : Color.magenta);
                }
            }
            if (_bolum.Bozuk)
            {
                t.Cizgi(m + new Vector2(-7, -7), m + new Vector2(7, 7), Renk.Kontur, 2);
                t.Cizgi(m + new Vector2(7, -7), m + new Vector2(-7, 7), Renk.Kontur, 2);
            }
        }

        void AsciyiCiz(Tuval t)
        {
            var yer = _yerler.Asci + SarsintiKaymasi();
            if (Cizim(t, "asci", yer)) return;
            var m = yer + new Vector2(0, 3);
            Yuvarlak(t, m, 9, Color.white);
            var sapka = new Rect(m + new Vector2(-6, -17), new Vector2(12, 8));
            t.Dikdortgen(sapka, Color.white); t.Dikdortgen(sapka, Renk.Kontur, false, 1.5f);
            t.Daire(m + new Vector2(-3, -1), 1.3f, Renk.Kontur);
            t.Daire(m + new Vector2(3, -1), 1.3f, Renk.Kontur);
        }

        void TarifKartiniCiz(Tuval t)
        {
            const int Satir = 13;
            int satirSayisi = _bolum.Tarif.Count + (_bolum.Bozuk ? 2 : 0);
            var kart = new Rect(4, 4, 72, 20 + Satir * satirSayisi);
            t.Dikdortgen(kart, Renk.UnBeyazi);
            t.Dikdortgen(kart, Renk.Duvar, false, 2);
            t.Yazi(Yazitipi.Baslik, new Vector2(kart.x, 16), Dil.Tr("Tarif"), Hiza.Orta, kart.width, 11, Renk.Kirmizi);
            float y = 20;
            foreach (var ad in _bolum.Tarif)
            {
                var kutu = new Rect(9, y + 3, 8, 8);
                if (_bolum.Hamurdakiler.Contains(ad)) t.Dikdortgen(kutu, Renk.FeslegenYesili);
                t.Dikdortgen(kutu, Renk.Kontur, false, 1);
                var metin = Bolumler.MalzemeAdi(ad);
                int boy = YaziBoy;
                while (boy > 7 && Yazitipleri.Genislik(Yazitipi.Metin, metin, boy) > kart.xMax - 23) boy--;
                t.Yazi(Yazitipi.Metin, new Vector2(21, y + 11), metin, Hiza.Sol, 0, boy, Renk.Kontur);
                y += Satir;
            }
            if (_bolum.Bozuk)
            {
                YaziCiz(t, new Vector2(9, y + 11), Dil.Tr("Bozuldu!"), Renk.Kirmizi);
                YaziCiz(t, new Vector2(9, y + 11 + Satir), Dil.Tr("Z: geri al"), Renk.Kontur);
            }
        }

        string BolumBasligi() => _bolumNo > Bolumler.Sayi ? Bolumler.BolumAdi(_bolumNo) : $"{_bolumNo}. {Bolumler.BolumAdi(_bolumNo)}";

        void GeriSarmayiCiz(Tuval t)
        {
            if (_geriSarma < 0) return;
            float u = _geriSarma / GeriSarmaSuresi;
            var a = KareAlani(new Kare(0, 0));
            var b = KareAlani(new Kare(_bolum.Izgara.Genislik - 1, _bolum.Izgara.Yukseklik - 1));
            var alan = Rect.MinMaxRect(a.xMin, a.yMin, b.xMax, b.yMax);
            var renk = new Color(1, 1, 1, 0.16f * (1 - u));
            for (float y = alan.yMin + 8 - (u * 40) % 8; y < alan.yMax; y += 8)
                t.Cizgi(new Vector2(alan.xMin, y), new Vector2(alan.xMax, y), renk, 1);
            var ok = new Color(1, 1, 1, 0.7f * (1 - u));
            var k = alan.position + new Vector2(6, 6);
            for (int i = 0; i < 2; i++)
            {
                float x = k.x + i * 7;
                t.Cokgen(new[] { new Vector2(x, k.y + 4), new Vector2(x + 7, k.y), new Vector2(x + 7, k.y + 8) }, ok);
            }
        }

        void SagUstuCiz(Tuval t)
        {
            float sag = EkranBoy.x - (Tema.Dokunmatik ? 44 : 32);
            t.Yazi(Yazitipi.Baslik, new Vector2(sag - 160, 16), BolumBasligi(), Hiza.Sag, 160, 11, Renk.UnBeyazi);
            YaziCiz(t, new Vector2(sag - 100, 29), Dil.Bicimle(Dil.Tr("Hamle: %d"), Hamle()), Renk.PeynirSarisi, Hiza.Sag, 100);
            if (_bedelZamani >= 0)
            {
                var renk = Renk.Acik(Renk.Kirmizi, 0.45f);
                renk.a = 1 - _bedelZamani * _bedelZamani;
                YaziCiz(t, new Vector2(sag - 150, 29 - 10 * _bedelZamani), "+" + TasFirin.Cekirdek.Ipucu.Bedel, renk, Hiza.Sag, 40);
            }
            if (_siparis != null)
            {
                int kalan = Mathf.Max(Siparisler.Sinir(_siparis) - Hamle(), 0);
                var renk = kalan <= AzKaldi ? Renk.Acik(Renk.Kirmizi, 0.25f) : Renk.UnBeyazi;
                var serit = new Rect(EkranBoy.x - 30, 30, 26, 60);
                var yuz = _musteriResmi;
                if (kalan <= AzKaldi && !_siparisBitti && _musteriYuzleri.TryGetValue(kalan <= 2 ? "kizgin" : "sikkin", out var y)) yuz = y;
                if (yuz != null) t.Resim(yuz, new Rect(serit.position, new Vector2(26, 26)));
                t.Yazi(Yazitipi.Baslik, new Vector2(serit.x - 4, 72), kalan.ToString(), Hiza.Orta, serit.width + 8, 16, renk);
                t.Yazi(Yazitipi.Metin, new Vector2(serit.x - 4, 82), Dil.Tr("kaldı"), Hiza.Orta, serit.width + 8, 8, renk);
            }
        }
    }
}
