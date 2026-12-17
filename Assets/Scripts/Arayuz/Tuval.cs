using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace TasFirin.Arayuz
{
    public enum Hiza { Sol, Orta, Sag }

    /// <summary>
    /// Godot'nun _draw() komutlarının karşılığı: 480x270'lik mantıksal ekranda (y aşağı doğru) dikdörtgen,
    /// çizgi, daire, çokgen, yay, resim ve yazı çizer. Her karede baştan çizilir (Basla ... Bitir).
    /// Şekiller tek bir atlas dokusunu kullanan ağ parçalarına, yazılar Text bileşenlerine gider;
    /// çizim sırası korunur (bir yazıdan sonra çizilen şekil yazının üstünde kalır).
    /// </summary>
    public class Tuval : MonoBehaviour
    {
        public const float Genislik = 480f, Yukseklik = 270f;

        class Parca : MaskableGraphic
        {
            public readonly List<UIVertex> Koseler = new List<UIVertex>();
            public readonly List<int> Ucgenler = new List<int>();
            public Texture Doku;
            public override Texture mainTexture => Doku != null ? Doku : s_WhiteTexture;
            protected override void OnPopulateMesh(VertexHelper vh)
            {
                vh.Clear();
                if (Koseler.Count > 0) vh.AddUIVertexStream(Koseler, Ucgenler);
            }
            public void Temizle() { Koseler.Clear(); Ucgenler.Clear(); }
        }

        readonly List<Parca> _parcalar = new List<Parca>();
        readonly List<Text> _yazilar = new List<Text>();
        int _parcaSira, _yaziSira, _sibling;
        Parca _simdiki;
        RectTransform _rt;

        Matrix4x4 _donusum = Matrix4x4.identity;
        readonly Stack<Matrix4x4> _yigin = new Stack<Matrix4x4>();
        float _saydamlik = 1f;
        readonly Stack<float> _saydamYigini = new Stack<float>();
        Rect? _kirpma;
        readonly Stack<Rect?> _kirpmaYigini = new Stack<Rect?>();

        void Awake()
        {
            _rt = GetComponent<RectTransform>();
            if (_rt == null) _rt = gameObject.AddComponent<RectTransform>();
        }

        // --- Kare başı ve sonu ---

        public void Basla()
        {
            _parcaSira = 0; _yaziSira = 0; _sibling = 0; _simdiki = null;
            _donusum = Matrix4x4.identity; _yigin.Clear();
            _saydamlik = 1f; _saydamYigini.Clear();
            _kirpma = null; _kirpmaYigini.Clear();
        }

        public void Bitir()
        {
            for (int i = _parcaSira; i < _parcalar.Count; i++)
                if (_parcalar[i].Koseler.Count > 0) { _parcalar[i].Temizle(); _parcalar[i].SetVerticesDirty(); }
            for (int i = _yaziSira; i < _yazilar.Count; i++)
                if (_yazilar[i].enabled) _yazilar[i].enabled = false;
            if (_simdiki != null) _simdiki.SetVerticesDirty();
            _simdiki = null;
        }

        Parca Ag()
        {
            if (_simdiki != null) return _simdiki;
            if (_parcaSira >= _parcalar.Count)
            {
                var go = new GameObject("Parca", typeof(RectTransform));
                go.transform.SetParent(transform, false);
                var p = go.AddComponent<Parca>();
                Tam(p.rectTransform);
                p.raycastTarget = false;
                p.Doku = Atlas.Doku;
                _parcalar.Add(p);
            }
            _simdiki = _parcalar[_parcaSira++];
            _simdiki.Temizle();
            _simdiki.transform.SetSiblingIndex(_sibling++);
            return _simdiki;
        }

        static void Tam(RectTransform r)
        {
            r.anchorMin = Vector2.zero; r.anchorMax = Vector2.one;
            r.offsetMin = Vector2.zero; r.offsetMax = Vector2.zero;
            r.pivot = new Vector2(0, 1);
        }

        // --- Dönüşüm, saydamlık, kırpma ---

        /// <summary>Godot'daki draw_set_transform(konum, aci, olcek). Sıfırlamak için DonusumSifirla.</summary>
        public void Donusum(Vector2 konum, float aci = 0f, Vector2? olcek = null)
        {
            var o = olcek ?? Vector2.one;
            var taban = _yigin.Count > 0 ? _yigin.Peek() : Matrix4x4.identity;
            _donusum = taban * Matrix4x4.TRS(new Vector3(konum.x, konum.y, 0), Quaternion.Euler(0, 0, aci * Mathf.Rad2Deg), new Vector3(o.x, o.y, 1));
        }

        public void DonusumSifirla() => _donusum = _yigin.Count > 0 ? _yigin.Peek() : Matrix4x4.identity;

        /// <summary>Alt düğümler için: şimdiki dönüşüme ekler ve saklar (Godot'daki ebeveyn dönüşümü).</summary>
        public void Itele(Vector2 konum, float aci = 0f, Vector2? olcek = null)
        {
            var o = olcek ?? Vector2.one;
            _yigin.Push(_donusum);
            _donusum = _donusum * Matrix4x4.TRS(new Vector3(konum.x, konum.y, 0), Quaternion.Euler(0, 0, aci * Mathf.Rad2Deg), new Vector3(o.x, o.y, 1));
            _yigin.Push(_donusum);
        }

        public void Itele(Matrix4x4 m)
        {
            _yigin.Push(_donusum);
            _donusum = _donusum * m;
            _yigin.Push(_donusum);
        }

        public void Cek()
        {
            _yigin.Pop();
            _donusum = _yigin.Pop();
        }

        public void SaydamlikItele(float a) { _saydamYigini.Push(_saydamlik); _saydamlik *= a; }
        public void SaydamlikCek() => _saydamlik = _saydamYigini.Pop();

        /// <summary>Bundan sonraki çizimler bu dikdörtgenin (ekran koordinatı) dışına taşmaz.</summary>
        public void KirpmaItele(Rect r)
        {
            _kirpmaYigini.Push(_kirpma);
            var d = Donustur(r.min); var s = Donustur(r.max);
            var yeni = Rect.MinMaxRect(Mathf.Min(d.x, s.x), Mathf.Min(d.y, s.y), Mathf.Max(d.x, s.x), Mathf.Max(d.y, s.y));
            if (_kirpma.HasValue)
            {
                var k = _kirpma.Value;
                yeni = Rect.MinMaxRect(Mathf.Max(k.xMin, yeni.xMin), Mathf.Max(k.yMin, yeni.yMin),
                    Mathf.Min(k.xMax, yeni.xMax), Mathf.Min(k.yMax, yeni.yMax));
            }
            _kirpma = yeni;
        }

        public void KirpmaCek() => _kirpma = _kirpmaYigini.Pop();

        public Vector2 Donustur(Vector2 p)
        {
            var v = _donusum.MultiplyPoint3x4(new Vector3(p.x, p.y, 0));
            return new Vector2(v.x, v.y);
        }

        float Olcek => new Vector2(_donusum.m00, _donusum.m10).magnitude;

        // --- Temel üçgenler ---

        void Kose(Parca p, Vector2 ekran, Color c, Vector2 uv)
        {
            c.a *= _saydamlik;
            p.Koseler.Add(new UIVertex { position = new Vector3(ekran.x, -ekran.y, 0), color = c, uv0 = uv });
        }

        void Ucgen(Vector2 a, Vector2 b, Vector2 c, Color renk)
        {
            if (renk.a * _saydamlik <= 0.001f) return;
            var p = Ag();
            int n = p.Koseler.Count;
            var uv = Atlas.BeyazUV;
            Kose(p, Donustur(a), renk, uv); Kose(p, Donustur(b), renk, uv); Kose(p, Donustur(c), renk, uv);
            p.Ucgenler.Add(n); p.Ucgenler.Add(n + 1); p.Ucgenler.Add(n + 2);
        }

        void Dortgen(Vector2 a, Vector2 b, Vector2 c, Vector2 d, Color renk)
        {
            Ucgen(a, b, c, renk);
            Ucgen(a, c, d, renk);
        }

        // --- Godot çizim komutları ---

        /// <summary>draw_rect: dolu ya da kenar çizgisi (kalınlık, kenarın ortasında).</summary>
        public void Dikdortgen(Rect r, Color c, bool dolu = true, float kalinlik = 1f)
        {
            if (dolu)
            {
                if (_kirpma.HasValue && _donusum.m01 == 0 && _donusum.m10 == 0)
                {
                    // Eksene dik dikdörtgen: kırpma alanına göre kes.
                    var d = Donustur(r.min); var s = Donustur(r.max);
                    var e = Rect.MinMaxRect(Mathf.Min(d.x, s.x), Mathf.Min(d.y, s.y), Mathf.Max(d.x, s.x), Mathf.Max(d.y, s.y));
                    var k = _kirpma.Value;
                    e = Rect.MinMaxRect(Mathf.Max(k.xMin, e.xMin), Mathf.Max(k.yMin, e.yMin), Mathf.Min(k.xMax, e.xMax), Mathf.Min(k.yMax, e.yMax));
                    if (e.width <= 0 || e.height <= 0) return;
                    var eski = _donusum; _donusum = Matrix4x4.identity;
                    Dortgen(new Vector2(e.xMin, e.yMin), new Vector2(e.xMax, e.yMin), new Vector2(e.xMax, e.yMax), new Vector2(e.xMin, e.yMax), c);
                    _donusum = eski;
                    return;
                }
                if (_kirpma.HasValue && !Gorunur(r)) return;
                Dortgen(new Vector2(r.xMin, r.yMin), new Vector2(r.xMax, r.yMin), new Vector2(r.xMax, r.yMax), new Vector2(r.xMin, r.yMax), c);
                return;
            }
            float h = kalinlik / 2f;
            Dikdortgen(Rect.MinMaxRect(r.xMin - h, r.yMin - h, r.xMax + h, r.yMin + h), c);
            Dikdortgen(Rect.MinMaxRect(r.xMin - h, r.yMax - h, r.xMax + h, r.yMax + h), c);
            Dikdortgen(Rect.MinMaxRect(r.xMin - h, r.yMin + h, r.xMin + h, r.yMax - h), c);
            Dikdortgen(Rect.MinMaxRect(r.xMax - h, r.yMin + h, r.xMax + h, r.yMax - h), c);
        }

        bool Gorunur(Rect r)
        {
            if (!_kirpma.HasValue) return true;
            var d = Donustur(r.min); var s = Donustur(r.max);
            var e = Rect.MinMaxRect(Mathf.Min(d.x, s.x), Mathf.Min(d.y, s.y), Mathf.Max(d.x, s.x), Mathf.Max(d.y, s.y));
            return e.Overlaps(_kirpma.Value);
        }

        public void Cizgi(Vector2 a, Vector2 b, Color c, float kalinlik = 1f)
        {
            if (kalinlik <= 0) kalinlik = 1f / Mathf.Max(Olcek, 0.01f);
            var y = b - a;
            if (y.sqrMagnitude < 1e-8f) return;
            var n = new Vector2(-y.y, y.x).normalized * (kalinlik / 2f);
            Dortgen(a + n, b + n, b - n, a - n, c);
        }

        public void KesikCizgi(Vector2 a, Vector2 b, Color c, float kalinlik = 1f, float kesik = 2f)
        {
            float boy = (b - a).magnitude;
            if (boy <= 0) return;
            var yon = (b - a) / boy;
            for (float t = 0; t < boy; t += kesik * 2)
                Cizgi(a + yon * t, a + yon * Mathf.Min(t + kesik, boy), c, kalinlik);
        }

        public void CokluCizgi(IList<Vector2> p, Color c, float kalinlik = 1f)
        {
            for (int i = 1; i < p.Count; i++) Cizgi(p[i - 1], p[i], c, kalinlik);
            if (kalinlik > 1.2f)
                for (int i = 1; i < p.Count - 1; i++) Daire(p[i], kalinlik / 2f, c, 6);
        }

        public void Daire(Vector2 m, float r, Color c, int parca = 0)
        {
            if (r <= 0) return;
            if (parca <= 0) parca = Mathf.Clamp(Mathf.CeilToInt(r * Olcek * 1.2f), 10, 48);
            Vector2 onceki = m + new Vector2(r, 0);
            for (int i = 1; i <= parca; i++)
            {
                float a = Mathf.PI * 2 * i / parca;
                var p = m + new Vector2(Mathf.Cos(a) * r, Mathf.Sin(a) * r);
                Ucgen(m, onceki, p, c);
                onceki = p;
            }
        }

        // --- Kenarı yumuşatılmış şekiller ---
        // Oyun 480×270'te çizilip büyütüldüğü için düz üçgen kenarları basamak basamak görünür. Bunlar kenara
        // tam bir ekran pikseli genişliğinde, dışa doğru saydamlaşan bir şerit ekler (Godot'daki
        // StyleBoxFlat.anti_aliasing gibi): yuvarlak kenarlar büyütmede de pürüzsüz ve net kalır.

        /// <summary>Bir ekran pikselinin yerel çizim birimindeki boyu.</summary>
        float Piksel => 1f / Mathf.Max(Olcek * Mathf.Min(Screen.width / Genislik, Screen.height / Yukseklik), 0.01f);

        void RenkliUcgen(Vector2 a, Vector2 b, Vector2 c, Color ra, Color rb, Color rc)
        {
            var p = Ag();
            int n = p.Koseler.Count;
            var uv = Atlas.BeyazUV;
            Kose(p, Donustur(a), ra, uv); Kose(p, Donustur(b), rb, uv); Kose(p, Donustur(c), rc, uv);
            p.Ucgenler.Add(n); p.Ucgenler.Add(n + 1); p.Ucgenler.Add(n + 2);
        }

        /// <summary>Dışbükey çokgen, kenarı bir ekran pikseli genişliğinde yumuşatılmış.</summary>
        public void YumusakCokgen(IList<Vector2> p, Color c)
        {
            int n = p.Count;
            if (n < 3 || c.a * _saydamlik <= 0.001f) return;
            float w = Piksel / 2;
            var merkez = Vector2.zero;
            foreach (var q in p) merkez += q;
            merkez /= n;
            var ic = new Vector2[n]; var dis = new Vector2[n];
            for (int i = 0; i < n; i++)
            {
                var t = (p[(i + 1) % n] - p[(i - 1 + n) % n]).normalized;
                var nor = new Vector2(t.y, -t.x);
                if (Vector2.Dot(nor, p[i] - merkez) < 0) nor = -nor;
                ic[i] = p[i] - nor * w; dis[i] = p[i] + nor * w;
            }
            var saydam = c; saydam.a = 0;
            for (int i = 1; i < n - 1; i++) RenkliUcgen(ic[0], ic[i], ic[i + 1], c, c, c);
            for (int i = 0; i < n; i++)
            {
                int j = (i + 1) % n;
                RenkliUcgen(ic[i], ic[j], dis[j], c, c, saydam);
                RenkliUcgen(ic[i], dis[j], dis[i], c, saydam, saydam);
            }
        }

        int YayParcasi(float r) => Mathf.Clamp(Mathf.CeilToInt(r / Piksel * 1.6f), 12, 96);

        /// <summary>Kenarı yumuşatılmış daire.</summary>
        public void YumusakDaire(Vector2 m, float r, Color c)
        {
            if (r <= 0) return;
            int parca = YayParcasi(r);
            var p = new List<Vector2>(parca);
            for (int i = 0; i < parca; i++)
            {
                float a = Mathf.PI * 2 * i / parca;
                p.Add(m + new Vector2(Mathf.Cos(a), Mathf.Sin(a)) * r);
            }
            YumusakCokgen(p, c);
        }

        /// <summary>Kenarı yumuşatılmış hap: yüksekliğinin yarısı yarıçaplı yuvarlak uçlar (istenirse yalnızca birinde).</summary>
        public void YumusakHap(Rect a, Color c, bool sol = true, bool sag = true)
        {
            float y = a.height / 2;
            int parca = YayParcasi(y) / 2;
            var p = new List<Vector2>();
            if (sag)
                for (int i = 0; i <= parca; i++)
                {
                    float t = -Mathf.PI / 2 + Mathf.PI * i / parca;
                    p.Add(new Vector2(a.xMax - y, a.center.y) + new Vector2(Mathf.Cos(t), Mathf.Sin(t)) * y);
                }
            else { p.Add(new Vector2(a.xMax, a.yMin)); p.Add(new Vector2(a.xMax, a.yMax)); }
            if (sol)
                for (int i = 0; i <= parca; i++)
                {
                    float t = Mathf.PI / 2 + Mathf.PI * i / parca;
                    p.Add(new Vector2(a.xMin + y, a.center.y) + new Vector2(Mathf.Cos(t), Mathf.Sin(t)) * y);
                }
            else { p.Add(new Vector2(a.xMin, a.yMax)); p.Add(new Vector2(a.xMin, a.yMin)); }
            YumusakCokgen(p, c);
        }

        /// <summary>Kenarı yumuşatılmış kalın çizgi parçası; uçları yuvarlak.</summary>
        public void YumusakCizgi(Vector2 a, Vector2 b, Color c, float kalinlik)
        {
            var y = b - a;
            if (y.sqrMagnitude < 1e-8f) return;
            var n = new Vector2(-y.y, y.x).normalized * (kalinlik / 2f);
            YumusakCokgen(new[] { a + n, b + n, b - n, a - n }, c);
            YumusakDaire(a, kalinlik / 2f, c);
            YumusakDaire(b, kalinlik / 2f, c);
        }

        /// <summary>draw_arc: a0'dan a1'e (radyan) yay.</summary>
        public void Yay(Vector2 m, float r, float a0, float a1, int parca, Color c, float kalinlik = 1f)
        {
            var noktalar = new List<Vector2>(parca + 1);
            for (int i = 0; i <= parca; i++)
            {
                float a = Mathf.Lerp(a0, a1, (float)i / parca);
                noktalar.Add(m + new Vector2(Mathf.Cos(a), Mathf.Sin(a)) * r);
            }
            CokluCizgi(noktalar, c, kalinlik);
        }

        /// <summary>draw_colored_polygon: içbükey çokgenler de (kulak kesme yöntemiyle).</summary>
        public void Cokgen(IList<Vector2> p, Color c)
        {
            int n = p.Count;
            if (n < 3) return;
            var sira = new List<int>(n);
            float alan = 0;
            for (int i = 0; i < n; i++)
            {
                sira.Add(i);
                var a = p[i]; var b = p[(i + 1) % n];
                alan += a.x * b.y - b.x * a.y;
            }
            if (alan < 0) sira.Reverse();
            int koruma = n * n;
            while (sira.Count > 3 && koruma-- > 0)
            {
                bool kesildi = false;
                for (int i = 0; i < sira.Count; i++)
                {
                    int ia = sira[(i + sira.Count - 1) % sira.Count], ib = sira[i], ic = sira[(i + 1) % sira.Count];
                    var a = p[ia]; var b = p[ib]; var cc = p[ic];
                    float capraz = (b.x - a.x) * (cc.y - a.y) - (b.y - a.y) * (cc.x - a.x);
                    if (capraz <= 1e-6f) continue;
                    bool icinde = false;
                    foreach (int j in sira)
                    {
                        if (j == ia || j == ib || j == ic) continue;
                        if (UcgendeMi(p[j], a, b, cc)) { icinde = true; break; }
                    }
                    if (icinde) continue;
                    Ucgen(a, b, cc, c);
                    sira.RemoveAt(i);
                    kesildi = true;
                    break;
                }
                if (!kesildi) break;
            }
            if (sira.Count == 3) Ucgen(p[sira[0]], p[sira[1]], p[sira[2]], c);
            else if (sira.Count > 3)
                for (int i = 1; i < sira.Count - 1; i++) Ucgen(p[sira[0]], p[sira[i]], p[sira[i + 1]], c);
        }

        static bool UcgendeMi(Vector2 p, Vector2 a, Vector2 b, Vector2 c)
        {
            float d1 = (p.x - b.x) * (a.y - b.y) - (a.x - b.x) * (p.y - b.y);
            float d2 = (p.x - c.x) * (b.y - c.y) - (b.x - c.x) * (p.y - c.y);
            float d3 = (p.x - a.x) * (c.y - a.y) - (c.x - a.x) * (p.y - a.y);
            bool eksi = d1 < 0 || d2 < 0 || d3 < 0, arti = d1 > 0 || d2 > 0 || d3 > 0;
            return !(eksi && arti);
        }

        /// <summary>draw_texture_rect: Resources/Cizimler'deki çizimi dikdörtgene gerer. Çizim yoksa false.</summary>
        public bool Resim(string ad, Rect r, Color? renk = null) => ResimBolgesi(ad, r, null, renk);

        /// <summary>draw_texture_rect_region: kaynak, çizimin piksel cinsinden bir bölgesi (y aşağı).</summary>
        public bool ResimBolgesi(string ad, Rect r, Rect? kaynak, Color? renk = null)
        {
            if (!Atlas.UVAl(ad, out var uv, out var boy)) return false;
            var c = renk ?? Color.white;
            if (c.a * _saydamlik <= 0.001f) return true;
            if (kaynak.HasValue)
            {
                var k = kaynak.Value;
                float u0 = uv.xMin + uv.width * (k.xMin / boy.x), u1 = uv.xMin + uv.width * (k.xMax / boy.x);
                float v1 = uv.yMax - uv.height * (k.yMin / boy.y), v0 = uv.yMax - uv.height * (k.yMax / boy.y);
                uv = Rect.MinMaxRect(u0, v0, u1, v1);
            }
            if (_kirpma.HasValue && _donusum.m01 == 0 && _donusum.m10 == 0)
            {
                // Eksene dik resim: kırpılan kısmın dokusu da kesilir.
                var d = Donustur(r.min); var s = Donustur(r.max);
                var e = Rect.MinMaxRect(Mathf.Min(d.x, s.x), Mathf.Min(d.y, s.y), Mathf.Max(d.x, s.x), Mathf.Max(d.y, s.y));
                var kk = _kirpma.Value;
                var yeni = Rect.MinMaxRect(Mathf.Max(kk.xMin, e.xMin), Mathf.Max(kk.yMin, e.yMin), Mathf.Min(kk.xMax, e.xMax), Mathf.Min(kk.yMax, e.yMax));
                if (yeni.width <= 0 || yeni.height <= 0) return true;
                float fx0 = (yeni.xMin - e.xMin) / e.width, fx1 = (yeni.xMax - e.xMin) / e.width;
                float fy0 = (yeni.yMin - e.yMin) / e.height, fy1 = (yeni.yMax - e.yMin) / e.height;
                uv = Rect.MinMaxRect(uv.xMin + uv.width * fx0, uv.yMax - uv.height * fy1, uv.xMin + uv.width * fx1, uv.yMax - uv.height * fy0);
                var eski = _donusum; _donusum = Matrix4x4.identity;
                DokuluDortgen(yeni, uv, c);
                _donusum = eski;
                return true;
            }
            DokuluDortgen(r, uv, c);
            return true;
        }

        void DokuluDortgen(Rect r, Rect uv, Color c)
        {
            var p = Ag();
            int n = p.Koseler.Count;
            Kose(p, Donustur(new Vector2(r.xMin, r.yMin)), c, new Vector2(uv.xMin, uv.yMax));
            Kose(p, Donustur(new Vector2(r.xMax, r.yMin)), c, new Vector2(uv.xMax, uv.yMax));
            Kose(p, Donustur(new Vector2(r.xMax, r.yMax)), c, new Vector2(uv.xMax, uv.yMin));
            Kose(p, Donustur(new Vector2(r.xMin, r.yMax)), c, new Vector2(uv.xMin, uv.yMin));
            p.Ucgenler.AddRange(new[] { n, n + 1, n + 2, n, n + 2, n + 3 });
        }

        // --- Yazı ---

        /// <summary>
        /// draw_string: konum yazının taban çizgisinin solu; genislik verilirse hiza o genişlikte.
        /// sarma > 0 ise o genişlikte satırlara bölünür (konum ilk satırın taban çizgisi).
        /// </summary>
        public void Yazi(Yazitipi y, Vector2 konum, string metin, Hiza hiza, float genislik, int boy, Color renk,
            float sarma = 0f, float satirAraligi = 1f, Hiza? dikeyHizaUst = null)
        {
            if (string.IsNullOrEmpty(metin) || renk.a * _saydamlik <= 0.001f) return;
            if (_kirpma.HasValue)
            {
                var ust = Donustur(konum + new Vector2(0, -boy));
                if (ust.y > _kirpma.Value.yMax || Donustur(konum).y + boy * 0.3f < _kirpma.Value.yMin) return;
            }
            // Bu yazıdan önceki şekil parçası bitti: ağını yenile (yoksa ilk karedeki hâlinde kalır).
            if (_simdiki != null) { _simdiki.SetVerticesDirty(); _simdiki = null; }
            if (_yaziSira >= _yazilar.Count)
            {
                var go = new GameObject("Yazi", typeof(RectTransform));
                go.transform.SetParent(transform, false);
                var t = go.AddComponent<Text>();
                t.raycastTarget = false;
                t.supportRichText = false;
                t.verticalOverflow = VerticalWrapMode.Overflow;
                var r = t.rectTransform;
                r.anchorMin = r.anchorMax = new Vector2(0, 1);
                r.pivot = new Vector2(0, 1);
                _yazilar.Add(t);
            }
            var yazi = _yazilar[_yaziSira++];
            yazi.enabled = true;
            yazi.transform.SetSiblingIndex(_sibling++);
            yazi.font = Yazitipleri.Al(y);
            yazi.fontSize = boy;
            yazi.lineSpacing = satirAraligi;
            var c = renk; c.a *= _saydamlik;
            yazi.color = c;
            yazi.text = metin;
            bool sar = sarma > 0f;
            yazi.horizontalOverflow = sar ? HorizontalWrapMode.Wrap : HorizontalWrapMode.Overflow;
            float gen = sar ? sarma : (genislik > 0 ? genislik : 1000f);
            yazi.alignment = hiza == Hiza.Orta ? TextAnchor.UpperCenter : hiza == Hiza.Sag ? TextAnchor.UpperRight : TextAnchor.UpperLeft;
            float ustBosluk = Yazitipleri.Yukselti(y, boy);
            float x = konum.x;
            if (!sar && genislik <= 0)
            {
                if (hiza == Hiza.Orta) x -= gen / 2;
                else if (hiza == Hiza.Sag) x -= gen;
            }
            var rt = yazi.rectTransform;
            rt.sizeDelta = new Vector2(gen, boy * 4f);
            var sol = new Vector2(x, konum.y - ustBosluk);
            // Döndürülmemiş dönüşümlerde konum ve ölçek uygulanır.
            var ekran = Donustur(sol);
            float o = Olcek;
            rt.localScale = new Vector3(o, o, 1);
            rt.localRotation = Quaternion.Euler(0, 0, Mathf.Atan2(_donusum.m10, _donusum.m00) * -Mathf.Rad2Deg);
            rt.anchoredPosition = new Vector2(ekran.x, -ekran.y);
        }

        public float YaziGenisligi(Yazitipi y, string metin, int boy) => Yazitipleri.Genislik(y, metin, boy);
    }
}
