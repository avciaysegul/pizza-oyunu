using System.Collections.Generic;
using System.Linq;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>Godot'daki küçük matematik yardımcıları.</summary>
    public static class M
    {
        public const float Pi = Mathf.PI, Tau = Mathf.PI * 2;
        public static Vector2 Aci(float a) => new Vector2(Mathf.Cos(a), Mathf.Sin(a));
        public static Vector2 V(Kare k) => new Vector2(k.X, k.Y);
        public static float PozMod(float a, float b) { float r = a % b; return r < 0 ? r + b : r; }
        public static Vector2 Dondur(Vector2 v, float a) { float c = Mathf.Cos(a), s = Mathf.Sin(a); return new Vector2(v.x * c - v.y * s, v.x * s + v.y * c); }
        public static Vector2 Dik(Vector2 v) => new Vector2(v.y, -v.x);  // Godot'daki orthogonal
        public static Rect Buyut(Rect r, float m) => Rect.MinMaxRect(r.xMin - m, r.yMin - m, r.xMax + m, r.yMax + m);
        public static Vector2[] Elips(Vector2 m, Vector2 r, float a0, float a1, int n = 12)
        {
            var p = new Vector2[n + 1];
            for (int i = 0; i <= n; i++) { float a = Mathf.Lerp(a0, a1, (float)i / n); p[i] = m + new Vector2(Mathf.Cos(a) * r.x, Mathf.Sin(a) * r.y); }
            return p;
        }
        public static Vector2[] Kapat(IList<Vector2> p) => p.Concat(new[] { p[0] }).ToArray();
    }

    /// <summary>Canlı fırın ateşi: kıpırdayan alev dilleri ve yukarı uçuşan kıvılcımlar (Godot'daki alev.gd).</summary>
    public static class Alev
    {
        static readonly (Color renk, float gen, float boy, int dil)[] Katmanlar =
        {
            (Renk.Hex("d8401a"), 1f, 1f, 4), (Renk.Hex("ff8a1c"), 0.78f, 0.82f, 3),
            (Renk.Hex("ffd23f"), 0.5f, 0.58f, 2), (Renk.Hex("fff0b3"), 0.22f, 0.3f, 1),
        };
        const int KivilcimSayisi = 7;
        static readonly Color KivilcimRengi = Renk.Hex("ffc23a");

        public static void Ciz(Tuval t, Vector2 taban, float genislik, float yukseklik, float zaman, float tohum = 0)
        {
            float nabiz = 0.5f + 0.5f * Mathf.Sin(zaman * 2.3f + tohum);
            for (int i = 0; i < 3; i++)
            {
                float r = genislik * (0.5f - i * 0.12f);
                t.Daire(taban + new Vector2(0, -r * 0.85f), r, Renk.Hex("ff6a1a", 0.06f + 0.05f * nabiz + i * 0.04f));
            }
            for (int i = 0; i < Katmanlar.Length; i++)
            {
                var k = Katmanlar[i];
                t.Cokgen(DilSekli(taban, genislik * k.gen, yukseklik * k.boy, k.dil, zaman, tohum + i * 1.37f), k.renk);
            }
            for (int i = 0; i < KivilcimSayisi; i++)
            {
                float hiz = 0.55f + 0.11f * (i % 3);
                float evre = M.PozMod(zaman * hiz + i * 0.618f + tohum, 1f);
                float x = (M.PozMod(i * 0.377f + tohum * 0.13f, 1f) - 0.5f) * genislik * 0.7f;
                x += Mathf.Sin(zaman * 3f + i * 2.4f) * genislik * 0.08f * evre;
                float y = -yukseklik * (0.35f + 0.6f * evre);
                var renk = KivilcimRengi;
                renk.a = (1 - evre) * Mathf.Min(evre * 6, 1);
                t.Daire(taban + new Vector2(x, y), Mathf.Max(genislik * 0.035f * (1 - evre * 0.5f), 0.4f), renk);
            }
        }

        static List<Vector2> DilSekli(Vector2 taban, float genislik, float yukseklik, int dil, float zaman, float tohum)
        {
            float yari = genislik / 2;
            var p = new List<Vector2>();
            for (int i = 0; i < 7; i++)
            {
                float a = Mathf.PI * i / 6f;
                p.Add(taban + new Vector2(Mathf.Cos(a) * yari, Mathf.Sin(a) * yukseklik * 0.1f));
            }
            for (int j = 0; j < dil; j++)
            {
                float orta = (j + 0.5f) / dil;
                float merkezlik = 1 - Mathf.Abs(orta - 0.5f) * 2;
                float titreme = 0.8f + 0.13f * Mathf.Sin(zaman * 7.3f + j * 2.1f + tohum) + 0.07f * Mathf.Sin(zaman * 13.7f + j * 5.3f + tohum * 1.9f);
                float boy = yukseklik * (0.62f + 0.38f * merkezlik) * titreme;
                float savrulma = genislik * 0.09f * Mathf.Sin(zaman * 4.1f + j * 1.7f + tohum * 0.7f);
                float sol = -yari + genislik * j / dil, sag = -yari + genislik * (j + 1) / dil;
                float x = Mathf.Lerp(sol, sag, 0.5f);
                if (j == 0) p.Add(taban + new Vector2(sol, -yukseklik * 0.12f));
                p.Add(taban + new Vector2(Mathf.Lerp(sol, x, 0.55f) + savrulma * 0.3f, -boy * 0.45f));
                p.Add(taban + new Vector2(x + savrulma, -boy));
                p.Add(taban + new Vector2(Mathf.Lerp(x, sag, 0.45f) + savrulma * 0.3f, -boy * 0.45f));
                if (j < dil - 1) p.Add(taban + new Vector2(sag, -yukseklik * (0.28f + 0.06f * Mathf.Sin(zaman * 5f + j + tohum))));
                else p.Add(taban + new Vector2(sag, -yukseklik * 0.12f));
            }
            return p;
        }
    }

    /// <summary>Kediyi sevmek: kedi keyifle yaylanır, başından pembe kalpler yükselip söner (sevme.gd).</summary>
    public class Sevme
    {
        public const float Sure = 1.4f, YaylanmaSuresi = 0.55f;
        public static readonly Color Kalp = Renk.Hex("ff5d8f"), KalpKonturu = Renk.Hex("2b1d16");
        float _zaman = -1;

        public void Sev() => _zaman = 0;
        public bool Suruyor => _zaman >= 0;
        public void Ilerlet(float dt) { if (_zaman >= 0) { _zaman += dt; if (_zaman > Sure) _zaman = -1; } }

        public Vector2 Olcek(bool azHareket = false)
        {
            if (_zaman < 0 || _zaman > YaylanmaSuresi || azHareket) return Vector2.one;
            float t = _zaman / YaylanmaSuresi;
            float s = Mathf.Sin(t * M.Tau * 2) * (1 - t) * 0.14f;
            return new Vector2(1 + s, 1 - s);
        }

        public Rect Alan(Rect r, bool azHareket = false)
        {
            var boy = Vector2.Scale(r.size, Olcek(azHareket));
            return new Rect(new Vector2(r.center.x - boy.x / 2, r.yMax - boy.y), boy);
        }

        public void KalpleriCiz(Tuval t, Vector2 bas, float boy, bool azHareket = false)
        {
            if (_zaman < 0) return;
            for (int i = 0; i < 3; i++)
            {
                float u = (_zaman - i * 0.18f) / (Sure - 0.36f);
                if (u < 0 || u > 1) continue;
                var kay = new Vector2((i - 1) * boy * 0.9f, -boy * 0.6f);
                if (!azHareket) kay = new Vector2((i - 1) * boy * 0.9f + Mathf.Sin(u * 9 + i) * boy * 0.25f, -boy * 0.3f - u * boy * 2.6f);
                var renk = Kalp; renk.a = 1 - u * u;
                var kontur = KalpKonturu; kontur.a = renk.a * 0.8f;
                KalpCiz(t, bas + kay, boy * (0.6f + 0.4f * Mathf.Min(u * 5, 1)), renk, kontur);
            }
        }

        public static void KalpCiz(Tuval t, Vector2 m, float boy, Color renk, Color? kontur = null)
        {
            float r = boy * 0.27f;
            var sol = m + new Vector2(-r, -r * 0.4f);
            var sag = m + new Vector2(r, -r * 0.4f);
            var uc = m + new Vector2(0, boy * 0.55f);
            if (kontur.HasValue && kontur.Value.a > 0)
            {
                t.Daire(sol, r + 0.8f, kontur.Value);
                t.Daire(sag, r + 0.8f, kontur.Value);
                t.Cokgen(new[] { m + new Vector2(-2 * r - 0.8f, -r * 0.2f), m + new Vector2(2 * r + 0.8f, -r * 0.2f), uc + new Vector2(0, 1.2f) }, kontur.Value);
            }
            t.Daire(sol, r, renk);
            t.Daire(sag, r, renk);
            t.Cokgen(new[] { m + new Vector2(-2 * r, -r * 0.2f), m + new Vector2(2 * r, -r * 0.2f), uc }, renk);
        }
    }

    /// <summary>Dokunmatik ekran (ve fare) ile yürüme yönü (dokunma.gd).</summary>
    public static class Dokunma
    {
        public const float KaydirmaEsigi = 12f, AsciYaricapi = 10f, SuruklemeAdimi = 22f;

        public static Kare Surukleme(Vector2 bas, Vector2 simdi)
        {
            var k = simdi - bas;
            return k.magnitude < SuruklemeAdimi ? default(Kare) : BaskinYon(k);
        }

        public static Kare Yon(Vector2 bas, Vector2 son, Vector2 asci)
        {
            var k = son - bas;
            if (k.magnitude >= KaydirmaEsigi) return BaskinYon(k);
            var f = son - asci;
            return f.magnitude < AsciYaricapi ? default(Kare) : BaskinYon(f);
        }

        static Kare BaskinYon(Vector2 v) =>
            Mathf.Abs(v.x) >= Mathf.Abs(v.y) ? new Kare((int)Mathf.Sign(v.x), 0) : new Kare(0, (int)Mathf.Sign(v.y));
    }

    /// <summary>Parmakla yatay kaydırma: kitapta sayfa, dükkânda sekme değiştirmek için (kaydirma.gd).</summary>
    public class Kaydirma
    {
        public const float Esik = 36f, Yataylik = 1.4f;
        Vector2? _bas;

        /// <summary>Sola kaydırılıp kalktıysa 1 (sonraki), sağa -1, değilse 0. Kaydırma başladığı düğmeye tıklama sayılmaz.</summary>
        public int Olay(Olay o)
        {
            if (o.Tur == OlayTuru.FareBas) { _bas = o.Konum; return 0; }
            if (o.Tur != OlayTuru.FareBirak || !_bas.HasValue) return 0;
            int yon = YonBul(_bas.Value, o.Konum);
            _bas = null;
            if (yon != 0 && Ekran.Simdiki != null) Ekran.Simdiki.Basilan = null;
            return yon;
        }

        public static int YonBul(Vector2 bas, Vector2 son)
        {
            var k = son - bas;
            if (Mathf.Abs(k.x) < Esik || Mathf.Abs(k.x) < Mathf.Abs(k.y) * Yataylik) return 0;
            return k.x > 0 ? -1 : 1;
        }
    }

    /// <summary>Üç yıldızlık sıra; TekTekGoster yıldızları birer birer "pıt" diye getirir (yildizlar.gd).</summary>
    public class Yildizlar : Dugum
    {
        const int Toplam = 3;
        static readonly Color BosRenk = new Color(0.17f, 0.11f, 0.09f, 0.35f);
        public int Sayi;
        float _yaricap = 5f;
        float _gelen = Toplam;

        public float Yaricap { get => _yaricap; set { _yaricap = value; EnAz = new Vector2(Toplam * value * 2.4f, value * 2.2f); } }

        public Yildizlar(int dolu = 0, float boy = 5f) { Sayi = dolu; Yaricap = boy; Fare = FareFiltresi.Yoksay; }

        public void TekTekGoster(float sure = 0.3f)
        {
            _gelen = 0;
            Gecis.Yeni(this).Bekle(0.15f).Degistir(sure * Toplam, t => _gelen = t * Toplam);
        }

        public override void KendiniCiz(Tuval t)
        {
            float aralik = _yaricap * 2.4f;
            var bas = new Vector2((Boyut.x - aralik * Toplam) / 2 + aralik / 2, Boyut.y / 2);
            for (int i = 0; i < Toplam; i++)
            {
                float ilerleme = Mathf.Clamp01(_gelen - i);
                if (ilerleme < 0.1f) continue;
                float olcek = ilerleme * (1 + 0.4f * Mathf.Sin(ilerleme * Mathf.PI));
                YildizCiz(t, bas + new Vector2(aralik * i, 0), _yaricap * olcek, i < Sayi ? Renk.PeynirSarisi : BosRenk);
            }
        }

        public static void YildizCiz(Tuval t, Vector2 m, float r, Color renk)
        {
            var p = new Vector2[10];
            for (int k = 0; k < 10; k++)
            {
                float a = -Mathf.PI / 2 + k * Mathf.PI / 5;
                p[k] = m + M.Aci(a) * (k % 2 == 0 ? r : r * 0.45f);
            }
            t.Cokgen(p, renk);
            t.CokluCizgi(M.Kapat(p), Renk.Kontur, 1f);
        }
    }

    /// <summary>
    /// Oyun alanındaki her şeyin ekranda göründüğü yer: aşçı, hamur, kediler ve malzemeler kurallardaki
    /// yerlerine anında atlamaz, sabit hızla kayarak gider (yumusak_hareket.gd).
    /// </summary>
    public class YumusakHareket
    {
        const float KareBoy = 32f, AsciHizi = KareBoy / 0.075f, NesneHizi = KareBoy / 0.06f, EnUzunGecikme = 0.12f;
        public Vector2 Asci, Hamur;
        public List<Vector2> Kediler = new List<Vector2>();
        public Dictionary<Kare, Vector2> Malzemeler = new Dictionary<Kare, Vector2>();
        public class Kaybolan { public string Ad; public Vector2 Yer, Hedef; }
        public List<Kaybolan> Kaybolanlar = new List<Kaybolan>();
        readonly System.Func<Kare, Vector2> _merkez;

        public YumusakHareket(System.Func<Kare, Vector2> merkez) { _merkez = merkez; }

        public void Esitle(Bolum b)
        {
            Asci = _merkez(b.Asci);
            Hamur = _merkez(b.Hamur);
            Kediler.Clear();
            for (int i = 0; i < b.Kediler.Count; i++) Kediler.Add(_merkez(b.KediKonumu(i)));
            Malzemeler.Clear();
            foreach (var k in b.Malzemeler.Keys) Malzemeler[k] = _merkez(k);
            Kaybolanlar.Clear();
        }

        public void HamledenSonra(Bolum b, Dictionary<Kare, string> onceki, Kare yon)
        {
            var giden = onceki.Keys.Where(k => !b.Malzemeler.ContainsKey(k)).ToList();
            var gelen = b.Malzemeler.Keys.Where(k => !onceki.ContainsKey(k)).ToList();
            if (giden.Count == 1 && gelen.Count == 1)
                Malzemeler[gelen[0]] = Malzemeler.TryGetValue(giden[0], out var y) ? y : _merkez(giden[0]);
            if (gelen.Count == 0)
                foreach (var k in giden)
                    Kaybolanlar.Add(new Kaybolan { Ad = onceki[k], Hedef = _merkez(Varis(b, k, yon)), Yer = Malzemeler.TryGetValue(k, out var y) ? y : _merkez(k) });
            foreach (var k in giden) if (!gelen.Contains(k)) Malzemeler.Remove(k);
            foreach (var k in b.Malzemeler.Keys) if (!Malzemeler.ContainsKey(k)) Malzemeler[k] = _merkez(k);
            while (Kediler.Count < b.Kediler.Count) Kediler.Add(_merkez(b.KediKonumu(Kediler.Count)));
        }

        static Kare Varis(Bolum b, Kare kare, Kare yon)
        {
            var k = kare;
            for (int i = 0; i < 32; i++)
            {
                k = k + yon;
                if (k == b.Hamur || b.Istasyon(k) == Bolum.Cop || !b.Izgara.GecilebilirMi(k)) return k;
            }
            return kare + yon;
        }

        public bool Ilerlet(Bolum b, float dt)
        {
            bool hareket = false;
            var hedef = _merkez(b.Asci);
            float hiz = Mathf.Max(AsciHizi, Vector2.Distance(Asci, hedef) / EnUzunGecikme);
            Asci = Vector2.MoveTowards(Asci, hedef, hiz * dt);
            hareket |= Asci != hedef;
            hedef = _merkez(b.Hamur);
            Hamur = Vector2.MoveTowards(Hamur, hedef, NesneHizi * dt);
            hareket |= Hamur != hedef;
            for (int i = 0; i < Kediler.Count; i++)
            {
                hedef = _merkez(b.KediKonumu(i));
                Kediler[i] = Vector2.MoveTowards(Kediler[i], hedef, AsciHizi * dt);
                hareket |= Kediler[i] != hedef;
            }
            foreach (var k in Malzemeler.Keys.ToList())
            {
                hedef = _merkez(k);
                Malzemeler[k] = Vector2.MoveTowards(Malzemeler[k], hedef, NesneHizi * dt);
                hareket |= Malzemeler[k] != hedef;
            }
            foreach (var g in Kaybolanlar) g.Yer = Vector2.MoveTowards(g.Yer, g.Hedef, NesneHizi * dt);
            Kaybolanlar.RemoveAll(g => g.Yer == g.Hedef);
            return hareket || Kaybolanlar.Count > 0;
        }
    }
}
