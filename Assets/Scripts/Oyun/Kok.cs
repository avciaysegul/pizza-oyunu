using System.Collections.Generic;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;
using UnityEngine.UI;

namespace TasFirin
{
    /// <summary>
    /// Oyunun açılışı ve ana döngüsü. Sahnede hiçbir şey olmasa da oyun açılınca kendini kurar:
    /// kamera, 480x270'lik ekran (pencereye sığacak kadar büyütülür, kenarlar koyu), ses ve ilk ekran.
    /// Her karede girdiyi ekrana ve düğmelere dağıtır, ekranı ilerletir ve çizer.
    /// </summary>
    public class Kok : MonoBehaviour
    {
        static Kok _ornek;
        Tuval _tuval;
        RectTransform _ekranAlani;
        Canvas _canvas;
        string _gidilecek;
        float _ipucuSuresi;
        Dugum _ipucuDugumu;

        static readonly KeyCode[] Tuslar =
        {
            KeyCode.UpArrow, KeyCode.DownArrow, KeyCode.LeftArrow, KeyCode.RightArrow,
            KeyCode.W, KeyCode.A, KeyCode.S, KeyCode.D, KeyCode.Z, KeyCode.R, KeyCode.H, KeyCode.Q, KeyCode.E,
            KeyCode.Escape, KeyCode.Return, KeyCode.KeypadEnter, KeyCode.Space, KeyCode.Tab, KeyCode.Backspace,
            KeyCode.Delete, KeyCode.Home, KeyCode.End, KeyCode.PageUp, KeyCode.PageDown, KeyCode.Y,
        };
        readonly Dictionary<KeyCode, float> _basili = new Dictionary<KeyCode, float>();
        const float TekrarGecikmesi = 0.45f, TekrarAraligi = 0.05f;
        Vector2 _sonFare = new Vector2(-1, -1);
        // Telefonda ıskalanan düğmeler (Godot'daki betikler/parmak.gd): parmak bir düğmenin hemen yanındaki boş
        // bir yere (panelin düğme olmayan bir yerine) değerse dokunuş en yakın düğmeye kaydırılır; parmak
        // kalkana kadar aynı kayma sürer ki düğme basılı kalsın.
        const float Yakalama = 24f;  // mantıksal piksel (480x270): bir parmak ucundan biraz fazlası
        Vector2 _kayma;
        bool _kaymaBasili;

        [RuntimeInitializeOnLoadMethod(RuntimeInitializeLoadType.AfterSceneLoad)]
        static void Baslat()
        {
            if (_ornek != null) return;
            var go = new GameObject("TasFirin");
            DontDestroyOnLoad(go);
            _ornek = go.AddComponent<Kok>();
        }

        void Awake()
        {
            _ornek = this;  // AddComponent Awake'i atamadan önce çağırır: açılışta EkranaGit kaybolmasın
            Application.targetFrameRate = 60;
#if UNITY_WEBGL && !UNITY_EDITOR
            FareKuyrugunuKur();
#endif
            Veri.Yukleyici = ad => Resources.Load<TextAsset>("Veri/" + ad)?.text;
            Kayit.Okuyucu = ad => PlayerPrefs.HasKey(ad) ? PlayerPrefs.GetString(ad) : null;
            Kayit.Yazici = (ad, metin) => { PlayerPrefs.SetString(ad, metin); PlayerPrefs.Save(); };
            Ayarlar.SistemDili = () => Application.systemLanguage == SystemLanguage.Turkish ? "tr" : "en";
            Ekranlar.Kaydet();

            var kamera = new GameObject("Kamera").AddComponent<Camera>();
            kamera.transform.SetParent(transform);
            kamera.clearFlags = CameraClearFlags.SolidColor;
            kamera.backgroundColor = Renk.Koyu(Renk.ArkaPlan, 0.4f);
            kamera.orthographic = true;
            kamera.cullingMask = 0;

            var tuvalGo = new GameObject("Tuval", typeof(RectTransform));
            tuvalGo.transform.SetParent(transform);
            _canvas = tuvalGo.AddComponent<Canvas>();
            _canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            _canvas.pixelPerfect = false;
            var olcek = tuvalGo.AddComponent<CanvasScaler>();
            olcek.uiScaleMode = CanvasScaler.ScaleMode.ConstantPixelSize;

            var alan = new GameObject("Ekran", typeof(RectTransform));
            alan.transform.SetParent(tuvalGo.transform, false);
            _ekranAlani = alan.GetComponent<RectTransform>();
            _ekranAlani.anchorMin = _ekranAlani.anchorMax = new Vector2(0.5f, 0.5f);
            _ekranAlani.pivot = new Vector2(0.5f, 0.5f);
            _ekranAlani.sizeDelta = new Vector2(Tuval.Genislik, Tuval.Yukseklik);
            var arka = alan.AddComponent<Image>();
            arka.color = Renk.ArkaPlan;
            arka.raycastTarget = false;

            var cizim = new GameObject("Cizim", typeof(RectTransform));
            cizim.transform.SetParent(alan.transform, false);
            var r = cizim.GetComponent<RectTransform>();
            r.anchorMin = Vector2.zero; r.anchorMax = Vector2.one; r.offsetMin = r.offsetMax = Vector2.zero;
            r.pivot = new Vector2(0, 1);
            _tuval = cizim.AddComponent<Tuval>();

            // Efekt katmanı çizimin üstünde: kalıplardan yaratılan efekt nesneleri buraya konur.
            var efektler = new GameObject("Efektler", typeof(RectTransform));
            efektler.transform.SetParent(alan.transform, false);
            var er = efektler.GetComponent<RectTransform>();
            er.anchorMin = Vector2.zero; er.anchorMax = Vector2.one; er.offsetMin = er.offsetMax = Vector2.zero;
            er.pivot = new Vector2(0, 1);
            Efektler.Katman = er;

            new GameObject("Ses").AddComponent<Ses>().transform.SetParent(transform);
            Genel.Yukle();
            EkranaGecis(Genel.AnaMenu);
        }

        float Olcek => Mathf.Min(Screen.width / Tuval.Genislik, Screen.height / Tuval.Yukseklik);

#if UNITY_WEBGL && !UNITY_EDITOR
        [System.Runtime.InteropServices.DllImport("__Internal")] static extern void FareKuyrugunuKur();
        [System.Runtime.InteropServices.DllImport("__Internal")] static extern string FareKuyrugunuAl();
#endif

        Vector2 FareKonumu() => Mantiksal(Input.mousePosition);

        /// <summary>Unity piksel koordinatını (sol alt 0,0) 480x270'lik mantıksal ekrana çevirir.</summary>
        Vector2 Mantiksal(Vector2 m)
        {
            float s = Olcek;
            float x = (m.x - (Screen.width - Tuval.Genislik * s) / 2) / s;
            float y = (Screen.height - m.y - (Screen.height - Tuval.Yukseklik * s) / 2) / s;
            return new Vector2(x, y);
        }

        public static void EkranaGit(string ad) { if (_ornek != null) _ornek._gidilecek = ad; }

        void EkranaGecis(string ad)
        {
            if (Ekran.Simdiki != null)
            {
                Ekran.Simdiki.Kapaninca();
                Ekran.Simdiki.Temizle();
            }
            Gecis.HepsiniDurdur();
            Efektler.HepsiniYokEt();
            if (!Genel.Ekranlar.TryGetValue(ad, out var kur)) kur = Genel.Ekranlar[Genel.AnaMenu];
            var e = kur();
            Ekran.Simdiki = e;
            e.Hazirla();
        }

        void Update()
        {
            if (_gidilecek != null) { var g = _gidilecek; _gidilecek = null; EkranaGecis(g); }
            _canvas.GetComponent<CanvasScaler>().scaleFactor = Olcek;
            var ekran = Ekran.Simdiki;
            if (ekran == null) return;
            float dt = Mathf.Min(Time.unscaledDeltaTime, 0.1f);

            // Yerleşim girdiden önce de güncel olsun (fare hangi düğmenin üstünde?).
            ekran.Boyut = new Vector2(Tuval.Genislik, Tuval.Yukseklik);
            ekran.Yerlestir();

            var fare = FareKonumu();
            ekran.FareKonumu = fare;
            var olaylar = new List<Olay>();
            if (fare != _sonFare)
            {
                olaylar.Add(new Olay { Tur = OlayTuru.FareHareket, Konum = fare, SolBasili = Input.GetMouseButton(0) });
                _sonFare = fare;
            }
#if UNITY_WEBGL && !UNITY_EDITOR
            // Web'de basma/bırakma tarayıcının olay kuyruğundan: aynı karedeki hızlı tıklama da kaçmaz.
            var kuyruk = FareKuyrugunuAl();
            if (!string.IsNullOrEmpty(kuyruk))
                foreach (var parca in kuyruk.Split(';'))
                {
                    var p = parca.Split(',');
                    if (p.Length != 3) continue;
                    var konum = Mantiksal(new Vector2(float.Parse(p[1], System.Globalization.CultureInfo.InvariantCulture),
                        float.Parse(p[2], System.Globalization.CultureInfo.InvariantCulture)));
                    if (konum != _sonFare) { olaylar.Add(new Olay { Tur = OlayTuru.FareHareket, Konum = konum, SolBasili = p[0] == "0" }); _sonFare = konum; }
                    olaylar.Add(p[0] == "1" ? new Olay { Tur = OlayTuru.FareBas, Konum = konum, SolBasili = true } : new Olay { Tur = OlayTuru.FareBirak, Konum = konum });
                    ekran.FareKonumu = konum;
                }
#else
            if (Input.GetMouseButtonDown(0)) olaylar.Add(new Olay { Tur = OlayTuru.FareBas, Konum = fare, SolBasili = true });
            if (Input.GetMouseButtonUp(0)) olaylar.Add(new Olay { Tur = OlayTuru.FareBirak, Konum = fare });
#endif
            foreach (var tus in Tuslar)
            {
                if (Input.GetKeyDown(tus)) { olaylar.Add(new Olay { Tur = OlayTuru.Tus, Tus = tus }); _basili[tus] = -TekrarGecikmesi; }
                else if (Input.GetKey(tus) && _basili.ContainsKey(tus))
                {
                    _basili[tus] += dt;
                    while (_basili[tus] >= TekrarAraligi)
                    {
                        _basili[tus] -= TekrarAraligi;
                        olaylar.Add(new Olay { Tur = OlayTuru.Tus, Tus = tus, Tekrar = true });
                    }
                }
                else _basili.Remove(tus);
            }
            foreach (var o in olaylar)
            {
                if (Ekran.Simdiki != ekran || _gidilecek != null) break;
                if (Tema.Dokunmatik) ParmagiKaydir(ekran, o);
                Dagit(ekran, o);
            }

            if (Ekran.Simdiki == ekran)
            {
                ekran.Guncelle(dt);
                Gecis.HepsiniIlerlet(dt);
            }
            ekran = Ekran.Simdiki;
            ekran.Boyut = new Vector2(Tuval.Genislik, Tuval.Yukseklik);
            ekran.Yerlestir();
            if (ekran.Odak != null && !(ekran.Odak.AgactaGorunur && ekran.Odak.AltindaMi(ekran))) ekran.Odak = null;

            _tuval.Basla();
            ekran.HepsiniCiz(_tuval);
            IpucunuCiz(ekran, dt);
            _tuval.Bitir();
        }

        void ParmagiKaydir(Ekran ekran, Olay o)
        {
            if (o.Tur == OlayTuru.FareBas)
            {
                _kayma = Yakala(ekran, o.Konum) - o.Konum;
                _kaymaBasili = true;
            }
            if (!_kaymaBasili || o.Tur == OlayTuru.Tus) return;
            o.Konum += _kayma;
            if (o.Tur == OlayTuru.FareBirak) { _kaymaBasili = false; _kayma = Vector2.zero; }
        }

        /// <summary>Dokunuşun gideceği yer: bir panelin boş yerine düştüyse ve yakında bir düğme varsa o düğmenin
        /// en yakın noktası, değilse dokunulan yerin kendisi. Düğmeye, kaydırıcıya, oyun alanına ya da kendi
        /// dokunma işi olan bir yere düşen dokunuş olduğu gibi kalır.</summary>
        static Vector2 Yakala(Ekran ekran, Vector2 p)
        {
            var alt = ekran.Bul(p);
            if (!(alt is Panel || alt is RenkliAlan) || alt.TiklandiOlayi != null || alt.FareGirdi != null) return p;
            Vector2 hedef = p;
            float enYakin = Yakalama;
            foreach (var d in Tema.Hepsi<Dugum>(ekran))
            {
                if (!(d is Dugme || d is Kaydirac) || !d.AgactaGorunur) continue;
                if (d is Dugme b && b.Kapali) continue;
                var a = d.GenelAlan;
                if (a.width < 2 || a.height < 2) continue;
                var n = new Vector2(Mathf.Clamp(p.x, a.xMin + 1, a.xMax - 1), Mathf.Clamp(p.y, a.yMin + 1, a.yMax - 1));
                float u = Vector2.Distance(p, n);
                if (u >= enYakin || ekran.Bul(n) != d) continue;  // başka bir şeyin (pencerenin) altında kalan sayılmaz
                enYakin = u;
                hedef = n;
            }
            return hedef;
        }

        void Dagit(Ekran ekran, Olay o)
        {
            ekran.Ustteki = ekran.Bul(o.Konum);
            if (o.Tur == OlayTuru.Tus || o.Tur == OlayTuru.FareBas) _ipucuDugumu = null;
            if (ekran.Girdi(o)) return;
            switch (o.Tur)
            {
                case OlayTuru.FareHareket:
                    if (ekran.Basilan != null) { ekran.Basilan.FareSurukle(ekran.Basilan.YereleCevir(o.Konum)); return; }
                    if (ekran.Ustteki != null) { if (ekran.Ustteki != _ipucuDugumu) { _ipucuDugumu = ekran.Ustteki; _ipucuSuresi = 0; ekran.Ustteki.FareGirdi?.Invoke(); } return; }
                    _ipucuDugumu = null;
                    break;
                case OlayTuru.FareBas:
                    if (ekran.Ustteki != null)
                    {
                        var d = ekran.Ustteki;
                        ekran.Basilan = d;
                        if (d.OdakAlabilir) ekran.Odak = d;
                        d.FareBasildi(d.YereleCevir(o.Konum));
                        d.TiklandiOlayi?.Invoke(d.YereleCevir(o.Konum));
                        return;
                    }
                    break;
                case OlayTuru.FareBirak:
                    if (ekran.Basilan != null)
                    {
                        var d = ekran.Basilan;
                        ekran.Basilan = null;
                        d.FareBirakildi(d.YereleCevir(o.Konum), ekran.Ustteki == d);
                        return;
                    }
                    if (ekran.Ustteki != null) return;
                    break;
                case OlayTuru.Tus:
                    if (TusuArayuzeVer(ekran, o)) return;
                    break;
            }
            ekran.IslenmemisGirdi(o);
        }

        static bool TusuArayuzeVer(Ekran ekran, Olay o)
        {
            var odak = ekran.Odak;
            if (o.Tus == KeyCode.Tab)
            {
                if (ekran.Odaklanabilenler().Count == 0) return false;
                ekran.OdagiSiradakine(Input.GetKey(KeyCode.LeftShift) || Input.GetKey(KeyCode.RightShift));
                return true;
            }
            if (odak == null) return false;
            if (odak is Kaydirac k && (o.Tus == KeyCode.LeftArrow || o.Tus == KeyCode.RightArrow))
            {
                k.Deger += (o.Tus == KeyCode.RightArrow ? 1 : -1) * k.Adim;
                return true;
            }
            switch (o.Tus)
            {
                case KeyCode.UpArrow: return ekran.OdagiTasi(Vector2.down);
                case KeyCode.DownArrow: return ekran.OdagiTasi(Vector2.up);
                case KeyCode.LeftArrow: return ekran.OdagiTasi(Vector2.left);
                case KeyCode.RightArrow: return ekran.OdagiTasi(Vector2.right);
                case KeyCode.Return:
                case KeyCode.KeypadEnter:
                case KeyCode.Space:
                    if (o.Tekrar) return true;
                    if (odak is Dugme d) { d.Bas(); return true; }
                    return false;
            }
            return false;
        }

        /// <summary>Fare bir süre üstünde durunca düğmenin açıklaması (Godot'daki tooltip).</summary>
        void IpucunuCiz(Ekran ekran, float dt)
        {
            if (Tema.Dokunmatik || _ipucuDugumu == null || string.IsNullOrEmpty(_ipucuDugumu.Ipucu) || !_ipucuDugumu.AgactaGorunur) return;
            _ipucuSuresi += dt;
            if (_ipucuSuresi < 0.6f) return;
            var metin = _ipucuDugumu.Ipucu;
            const int boy = 9;
            float gen = Mathf.Min(Yazitipleri.Genislik(Yazitipi.Metin, metin, boy) + 2, 220);
            float yuk = Yazitipleri.SatirSayisi(Yazitipi.Metin, metin, boy, gen) * Etiket.SatirYuksekligi(boy);
            var k = ekran.FareKonumu + new Vector2(8, 14);
            var alan = new Rect(k.x, k.y, gen + 10, yuk + 6);
            if (alan.xMax > Tuval.Genislik - 2) alan.x = Tuval.Genislik - 2 - alan.width;
            if (alan.yMax > Tuval.Yukseklik - 2) alan.y = ekran.FareKonumu.y - alan.height - 4;
            _tuval.Dikdortgen(alan, Renk.Kontur);
            _tuval.Dikdortgen(alan, Renk.Duvar, false, 1);
            _tuval.Yazi(Yazitipi.Metin, new Vector2(alan.x + 5, alan.y + 3 + Etiket.Taban(boy)), metin, Hiza.Sol, 0, boy, Renk.UnBeyazi, gen);
        }

        void OnApplicationQuit()
        {
            Ekran.Simdiki?.Kapaninca();
            Genel.Ilerleme.Kaydet();
        }
    }
}
