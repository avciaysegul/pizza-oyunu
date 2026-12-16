using System;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;

namespace TasFirin.Arayuz
{
    public enum FareFiltresi { Durdur, Gecir, Yoksay }
    public enum KutuHizasi { Bas, Orta, Son }

    /// <summary>
    /// Godot'daki Control'ün karşılığı: konum ve boyut (ebeveyne göre, piksel), en az boyut, görünürlük,
    /// ölçek (pivot çevresinde), saydamlık. Alt düğümleri vardır; kendini ve onları Tuval'e çizer.
    /// Kapsayıcılar (Kutu, Ortala, Panel, Izgara) alt düğümlerini kendileri yerleştirir.
    /// </summary>
    public class Dugum
    {
        public Vector2 Konum, Boyut, EnAz;
        bool _gorunur = true;
        public bool Gorunur { get => _gorunur; set { if (_gorunur != value) { _gorunur = value; GorunurlukDegisti?.Invoke(); } } }
        public Action GorunurlukDegisti;
        public bool YatayGenisle, DikeyGenisle;
        public bool TamKapla;  // PRESET_FULL_RECT
        public FareFiltresi Fare = FareFiltresi.Gecir;
        public Vector2 Olcek = Vector2.one, OlcekMerkezi;
        public float Saydamlik = 1f;
        public string Ipucu;
        public int Z;
        public Dugum Ebeveyn { get; private set; }
        public readonly List<Dugum> Cocuklar = new List<Dugum>();
        /// <summary>Godot'daki draw sinyali: düğümün kendi çiziminden sonra, alt düğümlerden önce çağrılır.</summary>
        public Action<Tuval, Dugum> Cizim;
        /// <summary>Ağaçtan çıkınca (ya da ekran kapanınca) çağrılır.</summary>
        public Action Cikinca;
        public object EkVeri;

        public T Ekle<T>(T c) where T : Dugum
        {
            c.Ebeveyn?.Cocuklar.Remove(c);
            c.Ebeveyn = this;
            Cocuklar.Add(c);
            return c;
        }

        public void Cikar(Dugum c)
        {
            if (Cocuklar.Remove(c)) { c.Ebeveyn = null; c.CikisBildir(); }
        }

        public void Sil() => Ebeveyn?.Cikar(this);

        public void Temizle()
        {
            foreach (var c in Cocuklar.ToList()) Cikar(c);
        }

        void CikisBildir()
        {
            Cikinca?.Invoke();
            foreach (var c in Cocuklar) c.CikisBildir();
            if (Ekran.Simdiki != null && Ekran.Simdiki.Odak != null && Ekran.Simdiki.Odak.AltindaMi(this)) Ekran.Simdiki.Odak = null;
        }

        public bool AltindaMi(Dugum ust)
        {
            for (var d = this; d != null; d = d.Ebeveyn) if (d == ust) return true;
            return false;
        }

        public bool AgactaMi => Kok is Ekran e && e == Ekran.Simdiki;

        public Dugum Kok { get { var d = this; while (d.Ebeveyn != null) d = d.Ebeveyn; return d; } }

        /// <summary>Kendisi ve bütün üstleri görünür mü (Godot'daki is_visible_in_tree).</summary>
        public bool AgactaGorunur
        {
            get { for (var d = this; d != null; d = d.Ebeveyn) if (!d.Gorunur) return false; return true; }
        }

        public void Goster() => Gorunur = true;
        public void Gizle() => Gorunur = false;

        public Rect Alan => new Rect(Vector2.zero, Boyut);

        // --- Boyut ve yerleşim ---

        /// <summary>İçeriğin gerektirdiği en az boyut (yazı, alt düğümler).</summary>
        public virtual Vector2 IcEnAz() => Vector2.zero;

        public Vector2 EnAzBoyut() => Vector2.Max(EnAz, IcEnAz());

        /// <summary>Alt düğümleri yerleştirir. Kapsayıcı olmayan düğümde alt düğümler kendi konumlarında kalır;
        /// en az boyutlarından küçüklerse büyütülür, TamKapla ise ebeveynin tamamını kaplar.</summary>
        public virtual void Yerlestir()
        {
            foreach (var c in Cocuklar)
            {
                if (!c.Gorunur) continue;
                if (c.TamKapla) { c.Konum = Vector2.zero; c.Boyut = Boyut; }
                else c.Boyut = Vector2.Max(c.Boyut, c.EnAzBoyut());
                c.Yerlestir();
            }
        }

        /// <summary>Boyutu en az boyuta indirir (Godot'daki reset_size).</summary>
        public void BoyutuSifirla() { Boyut = EnAzBoyut(); Yerlestir(); }

        // --- Çizim ---

        public Matrix4x4 YerelMatris =>
            Matrix4x4.Translate(new Vector3(Konum.x + OlcekMerkezi.x, Konum.y + OlcekMerkezi.y, 0))
            * Matrix4x4.Scale(new Vector3(Olcek.x, Olcek.y, 1))
            * Matrix4x4.Translate(new Vector3(-OlcekMerkezi.x, -OlcekMerkezi.y, 0));

        public Matrix4x4 GenelMatris
        {
            get
            {
                var m = YerelMatris;
                for (var d = Ebeveyn; d != null; d = d.Ebeveyn) m = d.YerelMatris * m;
                return m;
            }
        }

        public Vector2 YereleCevir(Vector2 ekran)
        {
            var v = GenelMatris.inverse.MultiplyPoint3x4(new Vector3(ekran.x, ekran.y, 0));
            return new Vector2(v.x, v.y);
        }

        public Rect GenelAlan
        {
            get
            {
                var m = GenelMatris;
                var a = m.MultiplyPoint3x4(Vector3.zero);
                var b = m.MultiplyPoint3x4(new Vector3(Boyut.x, Boyut.y, 0));
                return Rect.MinMaxRect(Mathf.Min(a.x, b.x), Mathf.Min(a.y, b.y), Mathf.Max(a.x, b.x), Mathf.Max(a.y, b.y));
            }
        }

        public virtual void KendiniCiz(Tuval t) { }

        public void HepsiniCiz(Tuval t)
        {
            if (!Gorunur || Saydamlik <= 0f || Olcek.x == 0 || Olcek.y == 0) return;
            t.Itele(YerelMatris);
            t.SaydamlikItele(Saydamlik);
            KendiniCiz(t);
            Cizim?.Invoke(t, this);
            foreach (var c in Cocuklar.OrderBy(c => c.Z)) c.HepsiniCiz(t);
            UstunuCiz(t);
            t.SaydamlikCek();
            t.Cek();
        }

        /// <summary>Alt düğümlerden sonra çizilenler (ör. odak çerçevesi).</summary>
        public virtual void UstunuCiz(Tuval t) { }

        // --- Fare ---

        /// <summary>Ekran koordinatındaki noktanın altındaki en üstteki düğüm (Yoksay olanlar sayılmaz).</summary>
        public Dugum Bul(Vector2 ekran)
        {
            if (!Gorunur || Olcek.x == 0 || Olcek.y == 0) return null;
            foreach (var c in Cocuklar.OrderBy(c => c.Z).Reverse())
            {
                var b = c.Bul(ekran);
                if (b != null) return b;
            }
            if (Fare == FareFiltresi.Durdur && Alan.Contains(YereleCevir(ekran))) return this;
            return null;
        }

        /// <summary>Fare olayı bu düğüme geldi; işlendiyse true.</summary>
        public virtual void FareBasildi(Vector2 yerel) { }
        public virtual void FareBirakildi(Vector2 yerel, bool ustunde) { }
        public virtual void FareSurukle(Vector2 yerel) { }
        public Action<Vector2> TiklandiOlayi;  // Godot'daki gui_input ile tıklama
        public Action FareGirdi;

        public virtual bool OdakAlabilir => false;
    }

    /// <summary>Godot'daki VBoxContainer / HBoxContainer.</summary>
    public class Kutu : Dugum
    {
        public bool Dikey;
        public float Aralik = 4f;
        public KutuHizasi Hiza = KutuHizasi.Bas;

        public Kutu(bool dikey, float aralik = 4f) { Dikey = dikey; Aralik = aralik; }

        public override Vector2 IcEnAz()
        {
            float ana = 0, yan = 0; int n = 0;
            foreach (var c in Cocuklar)
            {
                if (!c.Gorunur) continue;
                var m = c.EnAzBoyut();
                ana += Dikey ? m.y : m.x;
                yan = Mathf.Max(yan, Dikey ? m.x : m.y);
                n++;
            }
            if (n > 1) ana += Aralik * (n - 1);
            return Dikey ? new Vector2(yan, ana) : new Vector2(ana, yan);
        }

        public override void Yerlestir()
        {
            var gorunen = Cocuklar.Where(c => c.Gorunur).ToList();
            float enAz = Dikey ? IcEnAz().y : IcEnAz().x;
            float bos = (Dikey ? Boyut.y : Boyut.x) - enAz;
            int genisleyen = gorunen.Count(c => Dikey ? c.DikeyGenisle : c.YatayGenisle);
            float bas = 0;
            if (genisleyen == 0)
                bas = Hiza == KutuHizasi.Orta ? Mathf.Floor(bos / 2) : Hiza == KutuHizasi.Son ? bos : 0;
            float pay = genisleyen > 0 && bos > 0 ? bos / genisleyen : 0;
            float k = bas;
            foreach (var c in gorunen)
            {
                var m = c.EnAzBoyut();
                float boy = (Dikey ? m.y : m.x) + ((Dikey ? c.DikeyGenisle : c.YatayGenisle) ? pay : 0);
                if (Dikey) { c.Konum = new Vector2(0, k); c.Boyut = new Vector2(Boyut.x, boy); }
                else { c.Konum = new Vector2(k, 0); c.Boyut = new Vector2(boy, Boyut.y); }
                k += boy + Aralik;
                c.Yerlestir();
            }
        }
    }

    /// <summary>Godot'daki CenterContainer: alt düğümler en az boyutlarında, ortada.</summary>
    public class Ortala : Dugum
    {
        public override Vector2 IcEnAz()
        {
            var m = Vector2.zero;
            foreach (var c in Cocuklar) if (c.Gorunur) m = Vector2.Max(m, c.EnAzBoyut());
            return m;
        }

        public override void Yerlestir()
        {
            foreach (var c in Cocuklar)
            {
                if (!c.Gorunur) continue;
                c.Boyut = c.EnAzBoyut();
                c.Konum = new Vector2(Mathf.Floor((Boyut.x - c.Boyut.x) / 2), Mathf.Floor((Boyut.y - c.Boyut.y) / 2));
                c.Yerlestir();
            }
        }
    }

    /// <summary>Godot'daki StyleBoxFlat: dolgu, kenar ve iç boşluklar.</summary>
    public class KutuStili
    {
        public Color Ic, Kenar;
        public float KenarKalinligi = 2f;
        public float Sol = 8, Sag = 8, Ust = 4, Alt = 4;
        public bool IcCiz = true;
        public int KoseYaricapi;

        public static KutuStili Yap(Color ic, Color kenar, float bosluk = 4) =>
            new KutuStili { Ic = ic, Kenar = kenar, Sol = bosluk + 4, Sag = bosluk + 4, Ust = bosluk, Alt = bosluk };

        public static KutuStili Bos(float bosluk = 0) =>
            new KutuStili { IcCiz = false, KenarKalinligi = 0, Sol = bosluk, Sag = bosluk, Ust = bosluk, Alt = bosluk };

        public KutuStili Kopya() => (KutuStili)MemberwiseClone();

        public void Ciz(Tuval t, Rect r)
        {
            if (IcCiz && Ic.a > 0) t.Dikdortgen(r, Ic);
            if (KenarKalinligi > 0 && Kenar.a > 0)
            {
                float k = KenarKalinligi;
                t.Dikdortgen(new Rect(r.x, r.y, r.width, k), Kenar);
                t.Dikdortgen(new Rect(r.x, r.yMax - k, r.width, k), Kenar);
                t.Dikdortgen(new Rect(r.x, r.y + k, k, r.height - 2 * k), Kenar);
                t.Dikdortgen(new Rect(r.xMax - k, r.y + k, k, r.height - 2 * k), Kenar);
            }
        }
    }

    /// <summary>Godot'daki PanelContainer: stilin iç boşlukları içinde alt düğümleri kaplatır.</summary>
    public class Panel : Dugum
    {
        public KutuStili Stil;
        public Panel(KutuStili stil = null) { Stil = stil ?? Tema.PanelStili; Fare = FareFiltresi.Durdur; }

        public override Vector2 IcEnAz()
        {
            var m = Vector2.zero;
            foreach (var c in Cocuklar) if (c.Gorunur) m = Vector2.Max(m, c.EnAzBoyut());
            return m + new Vector2(Stil.Sol + Stil.Sag, Stil.Ust + Stil.Alt);
        }

        public override void Yerlestir()
        {
            foreach (var c in Cocuklar)
            {
                if (!c.Gorunur) continue;
                c.Konum = new Vector2(Stil.Sol, Stil.Ust);
                c.Boyut = Boyut - new Vector2(Stil.Sol + Stil.Sag, Stil.Ust + Stil.Alt);
                c.Yerlestir();
            }
        }

        public override void KendiniCiz(Tuval t) => Stil.Ciz(t, Alan);
    }

    /// <summary>Godot'daki GridContainer.</summary>
    public class Izgara : Dugum
    {
        public int Sutun = 1;
        public float YatayAralik = 4, DikeyAralik = 4;

        (float[] genislik, float[] yukseklik) Olc()
        {
            var g = Cocuklar.Where(c => c.Gorunur).ToList();
            int satir = (g.Count + Sutun - 1) / Sutun;
            var gen = new float[Sutun]; var yuk = new float[satir];
            for (int i = 0; i < g.Count; i++)
            {
                var m = g[i].EnAzBoyut();
                gen[i % Sutun] = Mathf.Max(gen[i % Sutun], m.x);
                yuk[i / Sutun] = Mathf.Max(yuk[i / Sutun], m.y);
            }
            return (gen, yuk);
        }

        public override Vector2 IcEnAz()
        {
            var (gen, yuk) = Olc();
            return new Vector2(gen.Sum() + YatayAralik * Mathf.Max(0, gen.Length - 1),
                yuk.Sum() + DikeyAralik * Mathf.Max(0, yuk.Length - 1));
        }

        public override void Yerlestir()
        {
            var (gen, yuk) = Olc();
            var g = Cocuklar.Where(c => c.Gorunur).ToList();
            float y = 0;
            for (int s = 0; s < yuk.Length; s++)
            {
                float x = 0;
                for (int k = 0; k < Sutun; k++)
                {
                    int i = s * Sutun + k;
                    if (i >= g.Count) break;
                    g[i].Konum = new Vector2(x, y);
                    g[i].Boyut = new Vector2(gen[k], yuk[s]);
                    g[i].Yerlestir();
                    x += gen[k] + YatayAralik;
                }
                y += yuk[s] + DikeyAralik;
            }
        }
    }

    /// <summary>Godot'daki ColorRect.</summary>
    public class RenkliAlan : Dugum
    {
        public Color Renk;
        public RenkliAlan(Color renk) { Renk = renk; Fare = FareFiltresi.Durdur; }
        public override void KendiniCiz(Tuval t) => t.Dikdortgen(Alan, Renk);
    }

    /// <summary>Godot'daki Label.</summary>
    public class Etiket : Dugum
    {
        public string Metin;
        public Color Renk = Renk_.UnBeyazi;
        public int Boy = Tema.YaziBoyu;
        public Yazitipi Yazi = Yazitipi.Metin;
        public Hiza YatayHiza = Hiza.Sol;
        public KutuHizasi DikeyHiza = KutuHizasi.Bas;
        public bool Sar;  // autowrap

        public Etiket(string metin = "") { Metin = metin; Fare = FareFiltresi.Yoksay; }

        /// <summary>Godot'daki gibi: yazı tipinin yükseltisi + alçaltısı (Baloo 2'de 1,078 + 0,524 em).</summary>
        public static float SatirYuksekligi(int boy) => Mathf.Round(boy * 1.078f) + Mathf.Round(boy * 0.524f);
        public static float Taban(int boy) => Mathf.Round(boy * 1.078f);

        public override Vector2 IcEnAz()
        {
            if (string.IsNullOrEmpty(Metin)) return new Vector2(0, SatirYuksekligi(Boy));
            if (Sar)
            {
                float gen = Mathf.Max(EnAz.x, Boyut.x);
                if (gen <= 0) gen = EnAz.x > 0 ? EnAz.x : 200;
                int satir = Yazitipleri.SatirSayisi(Yazi, Metin, Boy, gen);
                return new Vector2(EnAz.x, SatirYuksekligi(Boy) * Mathf.Max(1, satir));
            }
            int n = Metin.Split('\n').Length;
            float g = Metin.Split('\n').Max(s => Yazitipleri.Genislik(Yazi, s, Boy));
            return new Vector2(Mathf.Ceil(g), SatirYuksekligi(Boy) * n);
        }

        public override void KendiniCiz(Tuval t)
        {
            if (string.IsNullOrEmpty(Metin)) return;
            var satirlar = Sar ? null : Metin.Split('\n');
            float yuk = Sar ? IcEnAz().y : SatirYuksekligi(Boy) * satirlar.Length;
            float y0 = DikeyHiza == KutuHizasi.Orta ? (Boyut.y - yuk) / 2 : DikeyHiza == KutuHizasi.Son ? Boyut.y - yuk : 0;
            float taban = y0 + Taban(Boy);
            if (Sar)
            {
                t.Yazi(Yazi, new Vector2(0, taban), Metin, YatayHiza, Boyut.x, Boy, Renk, Boyut.x);
                return;
            }
            foreach (var s in satirlar)
            {
                t.Yazi(Yazi, new Vector2(0, taban), s, YatayHiza, Boyut.x, Boy, Renk);
                taban += SatirYuksekligi(Boy);
            }
        }
    }

    /// <summary>Renk sınıfıyla ad çakışmasın diye kısa yol.</summary>
    static class Renk_
    {
        public static Color UnBeyazi => Renk.UnBeyazi;
    }

    /// <summary>Godot'daki TextureRect (STRETCH_KEEP_ASPECT_CENTERED).</summary>
    public class ResimKutusu : Dugum
    {
        public string Ad;
        public Color Boya = Color.white;
        public ResimKutusu(string ad, Vector2 boy) { Ad = ad; EnAz = boy; Fare = FareFiltresi.Yoksay; }

        public override void KendiniCiz(Tuval t)
        {
            if (string.IsNullOrEmpty(Ad) || !Atlas.VarMi(Ad)) return;
            var b = Atlas.Boy(Ad);
            float o = Mathf.Min(Boyut.x / b.x, Boyut.y / b.y);
            var boy = b * o;
            t.Resim(Ad, new Rect((Boyut - boy) / 2, boy), Boya);
        }
    }

    /// <summary>Godot'daki HSeparator.</summary>
    public class Ayirici : Dugum
    {
        public Ayirici() { EnAz = new Vector2(0, 4); Fare = FareFiltresi.Yoksay; }
        public override void KendiniCiz(Tuval t) => t.Dikdortgen(new Rect(0, Boyut.y / 2 - 1, Boyut.x, 1), Renk.A(Renk.Kontur, 0.6f));
    }
}
