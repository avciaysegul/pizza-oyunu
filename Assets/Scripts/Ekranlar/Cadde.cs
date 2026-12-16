using System;
using TasFirin.Arayuz;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Sipariş tahtasının arkasında, dükkânın büyük penceresinden görünen cadde (Godot'daki betikler/cadde.gd).
    /// Gök, güneş ya da ay, binaların pencereleri ve sokak lambaları oyuncunun saatine göre değişir;
    /// karşı kaldırımdan saate uygun biri geçer.
    /// </summary>
    public class Cadde : Dugum
    {
        static readonly Rect Pencere = new Rect(10, 36, 460, 168);
        static readonly (float saat, Color ust, Color ufuk, float karanlik)[] Anlar =
        {
            (0, Renk.Hex("0e1630"), Renk.Hex("1d2a4f"), 1), (5, Renk.Hex("172040"), Renk.Hex("343a66"), 0.9f),
            (6.5f, Renk.Hex("6f86c9"), Renk.Hex("f6b98a"), 0.35f), (8, Renk.Hex("8fc0ec"), Renk.Hex("ffdcb0"), 0),
            (10.5f, Renk.Hex("6fb3e8"), Renk.Hex("cfe8f5"), 0), (16, Renk.Hex("6fb3e8"), Renk.Hex("cfe8f5"), 0),
            (17.5f, Renk.Hex("7aa6dc"), Renk.Hex("ffd59a"), 0.05f), (19, Renk.Hex("3d5a9e"), Renk.Hex("f08a5d"), 0.35f),
            (20.5f, Renk.Hex("1f2650"), Renk.Hex("4b3f6e"), 0.8f), (24, Renk.Hex("0e1630"), Renk.Hex("1d2a4f"), 1),
        };
        static readonly (float x, float en, float ust, Color renk)[] Binalar =
        {
            (0, 70, 92, Renk.Hex("d98c6a")), (70, 58, 78, Renk.Hex("e8c98f")), (128, 84, 100, Renk.Hex("9fb7a3")),
            (212, 62, 84, Renk.Hex("c97b84")), (274, 76, 96, Renk.Hex("e0b47a")), (350, 56, 74, Renk.Hex("a3a8c9")),
            (406, 64, 90, Renk.Hex("d6a07a")),
        };
        const float KaldirimY = 166;
        static readonly float[] Lambalar = { 122, 282, 448 };
        static readonly Color Gece = Renk.Hex("20264a");

        /// <summary>Test için saati sabitler (0-24); eksiyse bilgisayarın saati.</summary>
        public static float SabitSaat = -1;

        float _zaman;
        Tuval _t;

        public Cadde() { TamKapla = true; Fare = FareFiltresi.Yoksay; }

        public static float Saat()
        {
            if (SabitSaat >= 0) return SabitSaat;
            var t = DateTime.Now;
            return t.Hour + t.Minute / 60f;
        }

        public static (Color ust, Color ufuk, float karanlik) Isik(float s)
        {
            s = M.PozMod(s, 24);
            for (int i = 0; i < Anlar.Length - 1; i++)
            {
                var a = Anlar[i]; var b = Anlar[i + 1];
                if (s >= a.saat && s <= b.saat)
                {
                    float t = (s - a.saat) / (b.saat - a.saat);
                    return (Color.Lerp(a.ust, b.ust, t), Color.Lerp(a.ufuk, b.ufuk, t), Mathf.Lerp(a.karanlik, b.karanlik, t));
                }
            }
            return (Anlar[0].ust, Anlar[0].ufuk, 1);
        }

        public static Color TonRengi(float s)
        {
            s = M.PozMod(s, 24);
            if (s >= 6 && s <= 9.5f) return new Color(1, 0.72f, 0.5f, 0.2f * Mathf.Sin(Mathf.PI * (s - 6) / 3.5f));
            if (s >= 16.5f && s <= 19.5f) return new Color(1, 0.55f, 0.25f, 0.22f * Mathf.Sin(Mathf.PI * (s - 16.5f) / 3));
            return new Color(1, 1, 1, 0);
        }

        public static bool LambalarYanik(float s) => Isik(s).karanlik >= 0.3f;

        public void Ilerlet(float dt) => _zaman += dt;

        static Color Karart(Color c, float k) => Color.Lerp(c, Gece, k);

        public override void KendiniCiz(Tuval t)
        {
            _t = t;
            _zaman += Time.unscaledDeltaTime;
            float s = Saat();
            var hal = Isik(s);
            float karanlik = hal.karanlik;
            var p = Pencere;
            for (float y = p.y; y < KaldirimY; y += 6)
                t.Dikdortgen(new Rect(p.x, y, p.width, 6), Color.Lerp(hal.ust, hal.ufuk, (y - p.y) / (KaldirimY - p.y)));
            Yildizlar(karanlik);
            GunesVeAy(s, hal.ust);
            Bulutlar(karanlik);
            BinalariCiz(karanlik);
            var gece = Renk.Hex("1a1f3a");
            t.Dikdortgen(new Rect(p.x, KaldirimY, p.width, 5), Color.Lerp(Renk.Hex("b9b2a6"), gece, karanlik * 0.7f));
            t.Dikdortgen(new Rect(p.x, KaldirimY + 5, p.width, 14), Color.Lerp(Renk.Hex("6c6f75"), gece, karanlik * 0.7f));
            for (int x = (int)p.x + 8; x < (int)p.xMax; x += 30)
                t.Dikdortgen(new Rect(x, KaldirimY + 11.5f, 14, 1.5f), Color.Lerp(Renk.Hex("f2efe4"), gece, karanlik * 0.6f));
            Yayalar(s, karanlik);
            t.Dikdortgen(new Rect(p.x, KaldirimY + 19, p.width, p.yMax - KaldirimY - 19), Color.Lerp(Renk.Hex("c9c1b3"), gece, karanlik * 0.7f));
            SokakLambalari(s);
            var ton = TonRengi(s);
            if (ton.a > 0) t.Dikdortgen(p, ton);
            var yansima = new Color(1, 1, 1, 0.12f * (1 - karanlik * 0.6f));
            t.Cizgi(p.position + new Vector2(36, 8), p.position + new Vector2(8, 52), yansima, 7);
            t.Cizgi(p.position + new Vector2(196, 6), p.position + new Vector2(168, 50), yansima, 5);
            t.Cizgi(p.position + new Vector2(360, 10), p.position + new Vector2(336, 46), yansima, 4);
            var ahsap = Renk.Hex("7a4a2a");
            foreach (var x in new[] { 160f, 320f }) t.Dikdortgen(new Rect(x - 2.5f, p.y, 5, p.height), ahsap);
            t.Dikdortgen(M.Buyut(p, 3), ahsap, false, 6);
            t.Dikdortgen(M.Buyut(p, 6), Renk.Kontur, false, 1);
        }

        void Yildizlar(float karanlik)
        {
            if (karanlik < 0.4f) return;
            var r = new System.Random(11);
            float Ar(float a, float b) => a + (float)r.NextDouble() * (b - a);
            for (int i = 0; i < 40; i++)
            {
                var m = new Vector2(Ar(Pencere.x, Pencere.xMax), Ar(Pencere.y, 120));
                float parilti = 0.6f + 0.4f * Mathf.Sin(_zaman * Ar(1, 3) + i);
                _t.Daire(m, Ar(0.5f, 1), new Color(1, 1, 0.9f, (karanlik - 0.4f) * 1.6f * parilti));
            }
        }

        void GunesVeAy(float s, Color ust)
        {
            var p = Pencere;
            if (s >= 5.5f && s <= 20)
            {
                float t = (s - 5.5f) / 14.5f;
                var m = new Vector2(p.x + 20 + (p.width - 40) * t, KaldirimY - 30 - Mathf.Sin(Mathf.PI * t) * 110);
                var renk = Color.Lerp(Renk.Hex("ffe9a3"), Renk.Hex("ff9a4d"), Mathf.Clamp01(1 - Mathf.Sin(Mathf.PI * t) * 1.6f));
                _t.Daire(m, 14, Renk.A(renk, 0.25f));
                _t.Daire(m, 9, renk);
            }
            else
            {
                float gece = M.PozMod(s - 20, 24) / 9.5f;
                var m = new Vector2(p.x + 30 + (p.width - 60) * gece, KaldirimY - 40 - Mathf.Sin(Mathf.PI * gece) * 95);
                _t.Daire(m, 12, new Color(1, 1, 0.85f, 0.12f));
                _t.Daire(m, 7.5f, Renk.Hex("f3efd6"));
                _t.Daire(m + new Vector2(3.5f, -2), 6.5f, ust);
            }
        }

        void Bulutlar(float karanlik)
        {
            var renk = Color.Lerp(new Color(1, 1, 1, 0.85f), new Color(0.6f, 0.62f, 0.75f, 0.35f), karanlik);
            foreach (var (bx, by, hiz) in new[] { (40f, 46f, 1f), (220f, 60f, 0.8f), (380f, 40f, 1.2f) })
            {
                float x = Pencere.x + M.PozMod(bx + _zaman * 3 * hiz, Pencere.width + 60) - 30;
                var m = new Vector2(x, by);
                foreach (var (kay, r) in new[] { (new Vector2(-10, 2), 7f), (new Vector2(0, -2), 9f), (new Vector2(11, 2), 7f) })
                {
                    var u = m + kay;
                    if (u.x > Pencere.x + 6 && u.x < Pencere.xMax - 6) _t.Daire(u, r, renk);
                }
            }
        }

        void BinalariCiz(float karanlik)
        {
            var r = new System.Random(5);
            foreach (var b in Binalar)
            {
                float x = Pencere.x + b.x;
                float en = Mathf.Min(b.en, Pencere.xMax - x);
                var renk = Karart(b.renk, karanlik * 0.75f);
                _t.Dikdortgen(new Rect(x, b.ust, en, KaldirimY - b.ust), renk);
                _t.Dikdortgen(new Rect(x - 1, b.ust - 3, en + 2, 3), Renk.Koyu(renk, 0.25f));
                for (float py = b.ust + 8; py < KaldirimY - 24; py += 18)
                    for (float px = x + 7; px + 8 < x + en - 4; px += 16)
                    {
                        bool yanik = r.NextDouble() < 0.65;
                        var cam = Color.Lerp(Renk.Hex("bcd7e6"), Renk.Hex("2b3150"), karanlik);
                        if (yanik && karanlik > 0.3f) cam = Color.Lerp(Renk.Hex("ffd77a"), cam, 0.3f);
                        _t.Dikdortgen(new Rect(px, py, 8, 10), cam);
                        _t.Dikdortgen(new Rect(px, py, 8, 10), Renk.Koyu(renk, 0.3f), false, 1);
                    }
                var tente = Karart(new[] { Renk.Hex("c8102e"), Renk.Hex("2e8b3a"), Renk.Hex("2c5e9e") }[r.Next(3)], karanlik * 0.6f);
                _t.Dikdortgen(new Rect(x + 3, KaldirimY - 21, en - 6, 6), tente);
                var vitrin = Color.Lerp(Renk.Hex("9fc4d6"), Renk.Hex("ffcf73"), Mathf.Clamp01(karanlik * 1.4f));
                _t.Dikdortgen(new Rect(x + 6, KaldirimY - 14, en - 12, 14), Karart(vitrin, karanlik * 0.2f));
            }
        }

        public static string[] Gecenler(float s)
        {
            s = M.PozMod(s, 24);
            if (s >= 6 && s < 10) return new[] { "simitci", "ogrenci" };
            if (s >= 10 && s < 17) return new[] { "teyze", "bisikletli" };
            if (s >= 17 && s < 21.5f) return new[] { "kopekli", "teyze" };
            return new[] { "kedi" };
        }

        void Yayalar(float s, float karanlik)
        {
            const float Tur = 9, Sure = 7;
            int sira = (int)(_zaman / Tur);
            float t = M.PozMod(_zaman, Tur) / Sure;
            if (t > 1) return;
            var liste = Gecenler(s);
            var kim = liste[sira % liste.Length];
            float yon = sira % 2 == 0 ? 1 : -1;
            if (kim == "bisikletli") { t = Mathf.Min(t * 1.8f, 1.01f); if (t > 1) return; }
            float x = yon > 0 ? Pencere.x - 20 + t * (Pencere.width + 40) : Pencere.xMax + 20 - t * (Pencere.width + 40);
            float ayak = KaldirimY + 4;
            Color K(Color c) => Karart(c, karanlik * 0.55f);
            float adim = Mathf.Sin(_zaman * 9);
            var ten = K(Renk.Hex("e8b48a"));
            switch (kim)
            {
                case "kedi":
                {
                    var m = new Vector2(x, ayak - 4);
                    var gri = K(Renk.Hex("6b6b70"));
                    _t.Dikdortgen(new Rect(m.x - 6, m.y - 3, 12, 5), gri);
                    _t.Daire(m + new Vector2(7 * yon, -3), 3, gri);
                    _t.Cizgi(m + new Vector2(-6 * yon, -1), m + new Vector2(-10 * yon, -7), gri, 1.5f);
                    foreach (var dx in new[] { -4f, 4f }) _t.Cizgi(m + new Vector2(dx, 2), m + new Vector2(dx + adim, 5), K(Renk.Hex("55555a")), 1.2f);
                    if (karanlik > 0.3f) _t.Daire(m + new Vector2(8 * yon, -3.5f), 0.7f, Renk.Hex("e8f27a"));
                    break;
                }
                case "bisikletli":
                {
                    float y = KaldirimY + 12;
                    foreach (var dx in new[] { -6f, 6f }) _t.Yay(new Vector2(x + dx, y), 4, 0, M.Tau, 12, K(Renk.Hex("2a2a2a")), 1.4f);
                    _t.Cizgi(new Vector2(x - 6, y), new Vector2(x + 6, y), K(Renk.Hex("2e8b3a")), 1.5f);
                    _t.Cizgi(new Vector2(x, y), new Vector2(x - 1, y - 9), K(Renk.Hex("2e8b3a")), 1.5f);
                    Kisi(new Vector2(x - 1, y - 4), K(Renk.Hex("2e8b3a")), ten, 0, 0.8f);
                    break;
                }
                default:
                {
                    var giysi = kim == "simitci" ? "f2ede4" : kim == "ogrenci" ? "3d7fd1" : kim == "teyze" ? "8a4f9e" : "7a5a3c";
                    _t.Dikdortgen(new Rect(x - 4, ayak - 1, 8, 2), new Color(0, 0, 0, 0.18f));
                    Kisi(new Vector2(x, ayak), K(Renk.Hex(giysi)), ten, adim, 1);
                    var bas = new Vector2(x, ayak - 21);
                    if (kim == "simitci")
                    {
                        _t.Dikdortgen(new Rect(bas.x - 8, bas.y - 6, 16, 2), K(Renk.Hex("8a5a32")));
                        foreach (var dx in new[] { -5f, 0f, 5f }) _t.Yay(new Vector2(bas.x + dx, bas.y - 7.5f), 2.2f, 0, M.Tau, 8, K(Renk.Hex("c98a3a")), 1.4f);
                    }
                    else if (kim == "ogrenci") _t.Dikdortgen(new Rect(x - 4 * yon - (yon > 0 ? 3 : 0), ayak - 16, 3, 7), K(Renk.Hex("d7192f")));
                    else if (kim == "teyze") _t.Dikdortgen(new Rect(x + 4 * yon - 2, ayak - 9, 4, 5), K(Renk.Hex("2e8b3a")));
                    else if (kim == "kopekli")
                    {
                        var kopek = new Vector2(x + 13 * yon, ayak - 4);
                        _t.Cizgi(new Vector2(x + 3 * yon, ayak - 11), kopek + new Vector2(3 * yon, -3), K(Renk.Hex("d7192f")), 0.8f);
                        _t.Dikdortgen(new Rect(kopek.x - 5, kopek.y - 2, 10, 4), K(Renk.Hex("c98a4a")));
                        _t.Daire(kopek + new Vector2(6 * yon, -3), 2.6f, K(Renk.Hex("c98a4a")));
                        foreach (var dx in new[] { -4f, 3f }) _t.Cizgi(kopek + new Vector2(dx, 2), kopek + new Vector2(dx - adim, 4), K(Renk.Hex("a06a30")), 1.2f);
                    }
                    break;
                }
            }
        }

        void Kisi(Vector2 ayak, Color govde, Color ten, float adim, float b)
        {
            var kalca = ayak + new Vector2(0, -8 * b);
            var bacak = Renk.Hex("3a3f4a");
            _t.Cizgi(kalca, ayak + new Vector2(3 * adim * b, 0), bacak, 1.8f * b);
            _t.Cizgi(kalca, ayak + new Vector2(-3 * adim * b, 0), bacak, 1.8f * b);
            _t.Dikdortgen(new Rect(kalca.x - 3.5f * b, kalca.y - 9 * b, 7 * b, 10 * b), govde);
            _t.Cizgi(kalca + new Vector2(0, -8 * b), kalca + new Vector2(-2.5f * adim * b, -2 * b), Renk.Koyu(govde, 0.2f), 1.6f * b);
            _t.Daire(kalca + new Vector2(0, -12.5f * b), 3.2f * b, ten);
        }

        void SokakLambalari(float s)
        {
            bool yanik = LambalarYanik(s);
            var direk = Renk.Hex("3a3f4a");
            foreach (var lx in Lambalar)
            {
                var tepe = new Vector2(Pencere.x + lx, KaldirimY - 30);
                if (yanik)
                {
                    _t.Daire(tepe + new Vector2(0, 2), 16, new Color(1, 0.85f, 0.45f, 0.18f));
                    _t.Cokgen(new[] { tepe + new Vector2(-3, 3), tepe + new Vector2(3, 3), tepe + new Vector2(14, 44), tepe + new Vector2(-14, 44) }, new Color(1, 0.88f, 0.5f, 0.12f));
                }
                _t.Dikdortgen(new Rect(tepe.x - 1, tepe.y, 2, Pencere.yMax - tepe.y), direk);
                _t.Dikdortgen(new Rect(tepe.x - 4, tepe.y - 4, 8, 6), direk);
                _t.Dikdortgen(new Rect(tepe.x - 3, tepe.y + 1, 6, 3), yanik ? Renk.Hex("fff0b0") : Renk.Hex("c9ccd2"));
            }
        }
    }
}
