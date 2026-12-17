using System;
using UnityEngine;

namespace TasFirin.Arayuz
{
    /// <summary>Godot'daki Button: yazı, stiller (normal, üstünde, basılı, kapalı, odak), tıklanınca.</summary>
    public class Dugme : Dugum
    {
        public string Metin;
        public Action Tiklaninca;
        public bool Kapali;
        public bool OdakAlir = true;
        public int YaziBoyu = 12;
        public Yazitipi Yazi = Yazitipi.Baslik;
        public KutuStili Normal = Tema.DugmeNormal, Ustunde = Tema.DugmeUstunde, Basili = Tema.DugmeBasili,
            KapaliStil = Tema.DugmeKapali, OdakStil = Tema.DugmeOdak;
        public Color YaziRengi = Renk.Kontur, KapaliYaziRengi = Renk.Hex("4a3f36");
        public Color? UstundeYaziRengi;
        public Hiza YaziHizasi = Hiza.Orta;
        /// <summary>Basılı kalan (toggle) düğme mi, basılı mı.</summary>
        public bool Gecisli, BasiliMi;
        public Action<bool> Degisti;

        public bool FareUstunde => Ekran.Simdiki != null && Ekran.Simdiki.Ustteki == this;
        public bool Basiliyor => Ekran.Simdiki != null && Ekran.Simdiki.Basilan == this && FareUstunde;
        public bool Odakta => Ekran.Simdiki != null && Ekran.Simdiki.Odak == this && Ekran.Simdiki.OdakGorunur;

        public Dugme(string metin = "", Action tiklaninca = null)
        {
            Metin = metin;
            Tiklaninca = tiklaninca;
            Fare = FareFiltresi.Durdur;
        }

        public override bool OdakAlabilir => OdakAlir && !Kapali;

        KutuStili SimdikiStil
        {
            get
            {
                if (Kapali) return KapaliStil;
                if (Basiliyor || (Gecisli && BasiliMi)) return Basili;
                if (FareUstunde) return Ustunde;
                return Normal;
            }
        }

        public override Vector2 IcEnAz()
        {
            var s = Normal;
            float g = string.IsNullOrEmpty(Metin) ? 0 : Mathf.Ceil(Yazitipleri.Genislik(Yazi, Metin, YaziBoyu));
            float y = Etiket.SatirYuksekligi(YaziBoyu);
            return new Vector2(g + s.Sol + s.Sag, y + s.Ust + s.Alt);
        }

        public override void KendiniCiz(Tuval t)
        {
            var s = SimdikiStil;
            s?.Ciz(t, Alan);
            if (string.IsNullOrEmpty(Metin)) return;
            var renk = Kapali ? KapaliYaziRengi : (FareUstunde && UstundeYaziRengi.HasValue ? UstundeYaziRengi.Value : YaziRengi);
            float yuk = Etiket.SatirYuksekligi(YaziBoyu);
            float taban = Mathf.Round((Boyut.y - yuk) / 2) + Etiket.Taban(YaziBoyu);
            var n = Normal;
            t.Yazi(Yazi, new Vector2(n.Sol, taban), Metin, YaziHizasi, Boyut.x - n.Sol - n.Sag, YaziBoyu, renk);
        }

        public override void UstunuCiz(Tuval t)
        {
            if (Odakta && OdakStil != null) OdakStil.Ciz(t, Alan);
        }

        public override void FareBirakildi(Vector2 yerel, bool ustunde)
        {
            if (ustunde && !Kapali) Bas();
        }

        /// <summary>Tıklanmış gibi (Enter ya da fare).</summary>
        public void Bas()
        {
            if (Kapali) return;
            Ses.Cal("tik");
            if (Gecisli) { BasiliMi = !BasiliMi; Degisti?.Invoke(BasiliMi); }
            Tiklaninca?.Invoke();
        }

        public void OdakAl() { if (Ekran.Simdiki != null) Ekran.Simdiki.OdakVer(this); }
    }

    /// <summary>Godot'daki HSlider: koyu oluk, sarı dolu kısım, beyaz tutamak.</summary>
    public class Kaydirac : Dugum
    {
        public float En = 0, EnCok = 1, Adim = 0.05f;
        float _deger;
        public Action<float> Degisti;

        public float Deger
        {
            get => _deger;
            set
            {
                float v = Mathf.Clamp(value, En, EnCok);
                if (Adim > 0) v = En + Mathf.Round((v - En) / Adim) * Adim;
                v = Mathf.Clamp(v, En, EnCok);
                if (Mathf.Abs(v - _deger) > 1e-5f) { _deger = v; Degisti?.Invoke(v); }
            }
        }

        public void SessizAta(float v) => _deger = Mathf.Clamp(v, En, EnCok);

        public Kaydirac() { Fare = FareFiltresi.Durdur; EnAz = new Vector2(0, 16); }
        public override bool OdakAlabilir => true;
        public bool Odakta => Ekran.Simdiki != null && Ekran.Simdiki.Odak == this && Ekran.Simdiki.OdakGorunur;

        public override void KendiniCiz(Tuval t)
        {
            float orta = Boyut.y / 2;
            var oluk = new Rect(0, orta - 4, Boyut.x, 8);
            Tema.KaydiracOlugu.Ciz(t, oluk);
            float oran = EnCok > En ? (_deger - En) / (EnCok - En) : 0;
            var dolu = new Rect(0, orta - 4, Mathf.Max(oluk.width * oran, 4), 8);
            Tema.KaydiracDolu.Ciz(t, dolu);
            var tutamak = new Vector2(Mathf.Clamp(oluk.width * oran, 6, Boyut.x - 6), orta);
            t.Daire(tutamak, 6.5f, Renk.Kontur);
            t.Daire(tutamak, 5f, Ekran.Simdiki != null && Ekran.Simdiki.Ustteki == this ? Renk.PeynirSarisi : Renk.UnBeyazi);
            if (Odakta) Tema.DugmeOdak.Ciz(t, new Rect(-3, 0, Boyut.x + 6, Boyut.y));
        }

        public override void FareBasildi(Vector2 yerel) => FareSurukle(yerel);
        public override void FareSurukle(Vector2 yerel) => Deger = En + (EnCok - En) * Mathf.Clamp01(yerel.x / Mathf.Max(Boyut.x, 1));
    }

    /// <summary>Godot'daki CheckButton: solda yazı, sağda açılıp kapanan anahtar.</summary>
    public class OnayDugmesi : Dugme
    {
        public OnayDugmesi(string metin, bool acik, Action<bool> degisti) : base(metin)
        {
            Gecisli = true;
            BasiliMi = acik;
            Degisti = degisti;
            Yazi = Yazitipi.Metin;
            YaziBoyu = Tema.YaziBoyu;
            YaziRengi = Renk.UnBeyazi;
            UstundeYaziRengi = Renk.PeynirSarisi;
            YaziHizasi = Hiza.Sol;
            // Godot'daki CheckButton: düğme kutusu (temanın düğme stilleri), sağında yuvarlak aç/kapa anahtarı.
            Normal = Genislet(Tema.DugmeNormal); Ustunde = Genislet(Tema.DugmeUstunde); Basili = Genislet(Tema.DugmeBasili);
            KapaliStil = Normal;
        }

        static KutuStili Genislet(KutuStili s)
        {
            var k = s.Kopya();
            k.Sag += 36;
            return k;
        }

        public static readonly Color KapaliRengi = Renk.Hex("9c8468");  // kapalı anahtarın koyu ahşap kahvesi
        const float KaymaSuresi = 0.12f;  // topuzun kayması, saniye
        float _konum = -1;  // 0 kapalı, 1 açık; arada topuz kayıyor

        public override void KendiniCiz(Tuval t)
        {
            base.KendiniCiz(t);
            // Kalın koyu konturlu bir hap. Kapalıyken koyu ahşap kahvesi, topuz solda ve boş; açıkken domates
            // kırmızısı (seçili dil ve kaydırıcının dolu kısmıyla aynı renk), topuz sağda ve içinde bir ✓: durum
            // yalnızca renkle anlatılmaz. Topuz kısa bir kaymayla gider (Az hareket açıksa anında). Fareyle
            // üstüne gelince içi biraz açılır (telefonda değil); kontur hep koyu. Godot sürümündeki gibi.
            float hedef = BasiliMi ? 1 : 0;
            if (_konum < 0 || Ses.Ayarlar.AzHareket) _konum = hedef;
            else _konum = Mathf.MoveTowards(_konum, hedef, Time.unscaledDeltaTime / KaymaSuresi);
            float k = 1 - (1 - _konum) * (1 - _konum);  // sona doğru yavaşlar
            if (hedef == 0) k = _konum * _konum;
            var a = new Rect(Boyut.x - 32, Boyut.y / 2 - 8, 32, 16);
            float r = a.height / 2;
            var ic = Color.Lerp(KapaliRengi, Renk.Kirmizi, k);
            if (FareUstunde && !Tema.Dokunmatik) ic = Renk.Acik(ic, 0.15f);
            Hap(t, a, Renk.Kontur);
            Hap(t, new Rect(a.x + 2, a.y + 2, a.width - 4, a.height - 4), ic);
            var topuz = new Vector2(Mathf.Lerp(a.x + r, a.xMax - r, k), a.center.y);
            t.Daire(topuz, r - 1, Renk.Kontur);
            t.Daire(topuz, r - 3, Renk.UnBeyazi);
            if (k > 0.5f)
            {
                t.Cizgi(topuz + new Vector2(-2.5f, 0), topuz + new Vector2(-0.7f, 2), Renk.Kirmizi, 1.6f);
                t.Cizgi(topuz + new Vector2(-0.7f, 2), topuz + new Vector2(2.6f, -2.2f), Renk.Kirmizi, 1.6f);
            }
        }

        /// <summary>Yuvarlak uçlu dikdörtgen (hap).</summary>
        public static void Hap(Tuval t, Rect a, Color renk)
        {
            float y = a.height / 2;
            t.Dikdortgen(new Rect(a.x + y, a.y, a.width - 2 * y, a.height), renk);
            t.Daire(new Vector2(a.x + y, a.center.y), y, renk);
            t.Daire(new Vector2(a.xMax - y, a.center.y), y, renk);
        }
    }
}
