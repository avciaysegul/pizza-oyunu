using System;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;

namespace TasFirin.Arayuz
{
    public enum OlayTuru { FareBas, FareBirak, FareHareket, Tus }

    /// <summary>Fare, dokunma ya da tuş olayı (Godot'daki InputEvent). Konum 480x270 ekranda.</summary>
    public class Olay
    {
        public OlayTuru Tur;
        public Vector2 Konum;
        public KeyCode Tus;
        public bool Tekrar;
        public bool SolBasili;
        public bool Basildi => Tur == OlayTuru.FareBas || (Tur == OlayTuru.Tus);
        public bool Iptal => Tur == OlayTuru.Tus && Tus == KeyCode.Escape;
    }

    /// <summary>
    /// Godot'daki bir sahnenin kök düğümü. Kok her karede: önce Girdi (Godot'daki _input), sonra arayüz
    /// (düğmeler, odak), işlenmeyenler IslenmemisGirdi (_unhandled_input); sonra Guncelle (_process),
    /// yerleşim ve çizim. Ekran değişince Kapaninca (_exit_tree) çağrılır.
    /// </summary>
    public abstract class Ekran : Dugum
    {
        public static Ekran Simdiki;
        public Dugum Odak;
        public bool OdakGorunur = true;
        public Dugum Ustteki, Basilan;
        public Vector2 FareKonumu;

        protected Ekran()
        {
            Boyut = new Vector2(Tuval.Genislik, Tuval.Yukseklik);
            Fare = FareFiltresi.Gecir;
        }

        /// <summary>Godot'daki _ready: düğümler kurulur.</summary>
        public virtual void Hazirla() { }
        public virtual void Guncelle(float dt) { }
        /// <summary>Arayüzden önce gelen girdi; işlendiyse true.</summary>
        public virtual bool Girdi(Olay o) => false;
        /// <summary>Hiçbir düğmenin almadığı girdi.</summary>
        public virtual void IslenmemisGirdi(Olay o) { }
        public virtual void Kapaninca() { }
        /// <summary>Ekranın arka planı ve kendi çizimi (Godot'daki _draw); düğümlerden önce.</summary>
        public override void KendiniCiz(Tuval t) { }

        public void OdakVer(Dugum d) { Odak = d; }
        public void OdagiBirak() { Odak = null; }

        /// <summary>Odağın gezinebileceği alan: en üstteki açık pencere, yoksa bütün ekran.</summary>
        Dugum OdakAlani()
        {
            Dugum alan = this;
            void Ara(Dugum d)
            {
                foreach (var c in d.Cocuklar.OrderBy(c => c.Z))
                {
                    if (!c.Gorunur) continue;
                    if (c is Pencere) alan = c;
                    Ara(c);
                }
            }
            Ara(this);
            return alan;
        }

        public List<Dugum> Odaklanabilenler()
        {
            var liste = new List<Dugum>();
            void Topla(Dugum d)
            {
                if (!d.Gorunur) return;
                if (d.OdakAlabilir) liste.Add(d);
                foreach (var c in d.Cocuklar) Topla(c);
            }
            Topla(OdakAlani());
            return liste;
        }

        /// <summary>Ok tuşuyla odağı o yöndeki en yakın düğmeye taşır (Godot'daki odak komşuları).</summary>
        public bool OdagiTasi(Vector2 yon)
        {
            var adaylar = Odaklanabilenler();
            if (adaylar.Count == 0) return false;
            if (Odak == null || !adaylar.Contains(Odak)) { Odak = adaylar[0]; return true; }
            var bas = Odak.GenelAlan.center;
            Dugum enIyi = null;
            float enIyiPuan = float.MaxValue;
            foreach (var a in adaylar)
            {
                if (a == Odak) continue;
                var fark = a.GenelAlan.center - bas;
                float ileri = Vector2.Dot(fark, yon);
                if (ileri <= 1f) continue;
                float yan = Mathf.Abs(Vector2.Dot(fark, new Vector2(-yon.y, yon.x)));
                float puan = ileri + yan * 2.5f;
                if (puan < enIyiPuan) { enIyiPuan = puan; enIyi = a; }
            }
            if (enIyi != null) Odak = enIyi;
            return true;
        }

        public void OdagiSiradakine(bool geri)
        {
            var adaylar = Odaklanabilenler();
            if (adaylar.Count == 0) return;
            int i = Odak == null ? -1 : adaylar.IndexOf(Odak);
            i = geri ? (i <= 0 ? adaylar.Count - 1 : i - 1) : (i + 1) % adaylar.Count;
            Odak = adaylar[i];
        }
    }

    /// <summary>Godot'daki Tween: bekleme, çağrı ve zamanla değişen değerlerden oluşan sıra.</summary>
    public class Gecis
    {
        static readonly List<Gecis> _hepsi = new List<Gecis>();
        readonly List<(float sure, Action<float> uygula, bool geri, Action cagri)> _adimlar = new List<(float, Action<float>, bool, Action)>();
        readonly Dugum _sahip;
        int _sira;
        float _zaman;
        public bool Bitti { get; private set; }
        public bool Paralel;

        Gecis(Dugum sahip) { _sahip = sahip; }

        /// <summary>sahip ağaçtan çıkınca geçiş durur (Godot'daki node.create_tween).</summary>
        public static Gecis Yeni(Dugum sahip = null)
        {
            var g = new Gecis(sahip);
            _hepsi.Add(g);
            return g;
        }

        public Gecis Bekle(float sure) { _adimlar.Add((sure, null, false, null)); return this; }
        public Gecis Cagir(Action a) { _adimlar.Add((0, null, false, a)); return this; }

        /// <summary>sure boyunca uygula(t) çağrılır, t 0'dan 1'e; geri: TRANS_BACK + EASE_OUT (yerine biraz taşarak oturur).</summary>
        public Gecis Degistir(float sure, Action<float> uygula, bool geri = false, float gecikme = 0)
        {
            if (gecikme > 0) Bekle(gecikme);
            _adimlar.Add((sure, uygula, geri, null));
            return this;
        }

        public static float GeriTasma(float t)
        {
            const float c1 = 1.70158f, c3 = c1 + 1;
            float u = t - 1;
            return 1 + c3 * u * u * u + c1 * u * u;
        }

        public void Durdur() => Bitti = true;

        public static void HepsiniIlerlet(float dt)
        {
            foreach (var g in _hepsi.ToList()) g.Ilerlet(dt);
            _hepsi.RemoveAll(g => g.Bitti);
        }

        public static void HepsiniDurdur()
        {
            foreach (var g in _hepsi) g.Bitti = true;
            _hepsi.Clear();
        }

        void Ilerlet(float dt)
        {
            if (Bitti) return;
            if (_sahip != null && !_sahip.AgactaMi) { Bitti = true; return; }
            _zaman += dt;
            while (_sira < _adimlar.Count)
            {
                var a = _adimlar[_sira];
                if (a.cagri != null) { a.cagri(); _sira++; continue; }
                if (a.uygula != null)
                {
                    float t = a.sure > 0 ? Mathf.Clamp01(_zaman / a.sure) : 1;
                    a.uygula(a.geri ? GeriTasma(t) : t);
                }
                if (_zaman < a.sure) return;
                _zaman -= a.sure;
                _sira++;
            }
            Bitti = true;
        }
    }

    /// <summary>Godot'daki get_tree().create_timer: süre dolunca bir kez çağırır.</summary>
    public static class Zamanlayici
    {
        public static Gecis Sonra(float sure, Action a, Dugum sahip = null) => Gecis.Yeni(sahip).Bekle(sure).Cagir(a);
    }
}
