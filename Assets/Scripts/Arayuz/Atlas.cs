using System.Collections.Generic;
using UnityEngine;

namespace TasFirin.Arayuz
{
    /// <summary>
    /// Resources/Cizimler'deki bütün çizimleri açılışta tek bir dokuya toplar (Tuval tek ağla çizsin).
    /// Dokunun bir köşesi beyazdır: renkli şekiller oradan boyanır.
    /// </summary>
    public static class Atlas
    {
        static Texture2D _doku;
        static readonly Dictionary<string, Rect> _uvler = new Dictionary<string, Rect>();
        static readonly Dictionary<string, Vector2> _boylar = new Dictionary<string, Vector2>();
        public static Vector2 BeyazUV { get; private set; }

        public static Texture2D Doku { get { if (_doku == null) Kur(); return _doku; } }

        public static bool VarMi(string ad) { if (_doku == null) Kur(); return _uvler.ContainsKey(ad); }

        public static Vector2 Boy(string ad) { if (_doku == null) Kur(); return _boylar.TryGetValue(ad, out var b) ? b : Vector2.zero; }

        public static bool UVAl(string ad, out Rect uv, out Vector2 boy)
        {
            if (_doku == null) Kur();
            boy = Vector2.zero;
            if (ad == null || !_uvler.TryGetValue(ad, out uv)) { uv = default; return false; }
            boy = _boylar[ad];
            return true;
        }

        static void Kur()
        {
            var cizimler = Resources.LoadAll<Texture2D>("Cizimler");
            var dokular = new List<Texture2D>();
            var beyaz = new Texture2D(8, 8, TextureFormat.RGBA32, false);
            var pikseller = new Color32[64];
            for (int i = 0; i < 64; i++) pikseller[i] = new Color32(255, 255, 255, 255);
            beyaz.SetPixels32(pikseller);
            beyaz.Apply();
            dokular.Add(beyaz);
            foreach (var c in cizimler)
            {
                // Sıkıştırılmış ya da okunamayan doku PackTextures'ta sorun çıkarmasın: RGBA32 kopyası alınır.
                dokular.Add(Kopya(c));
            }
            _doku = new Texture2D(2, 2, TextureFormat.RGBA32, false);
            var yerler = _doku.PackTextures(dokular.ToArray(), 2, 4096, false);
            _doku.filterMode = FilterMode.Bilinear;
            _doku.wrapMode = TextureWrapMode.Clamp;
            var b = yerler[0];
            BeyazUV = b.center;
            for (int i = 0; i < cizimler.Length; i++)
            {
                _uvler[cizimler[i].name] = yerler[i + 1];
                _boylar[cizimler[i].name] = new Vector2(cizimler[i].width, cizimler[i].height);
            }
            foreach (var d in dokular) if (d != null) Object.Destroy(d);
        }

        static Texture2D Kopya(Texture2D kaynak)
        {
            if (kaynak.isReadable)
            {
                var k = new Texture2D(kaynak.width, kaynak.height, TextureFormat.RGBA32, false);
                k.SetPixels32(kaynak.GetPixels32());
                k.Apply();
                return k;
            }
            var rt = RenderTexture.GetTemporary(kaynak.width, kaynak.height, 0, RenderTextureFormat.ARGB32, RenderTextureReadWrite.sRGB);
            var eski = RenderTexture.active;
            Graphics.Blit(kaynak, rt);
            RenderTexture.active = rt;
            var t = new Texture2D(kaynak.width, kaynak.height, TextureFormat.RGBA32, false);
            t.ReadPixels(new Rect(0, 0, kaynak.width, kaynak.height), 0, 0);
            t.Apply();
            RenderTexture.active = eski;
            RenderTexture.ReleaseTemporary(rt);
            return t;
        }
    }

    public enum Yazitipi { Metin, Baslik, Logo }

    /// <summary>Oyunun yazı tipleri: Baloo 2 (metin 600, başlık 800 kalınlığında) ve logo için Lilita One.</summary>
    public static class Yazitipleri
    {
        static readonly Dictionary<Yazitipi, Font> _fontlar = new Dictionary<Yazitipi, Font>();
        static readonly Dictionary<(Yazitipi, int), float> _yukseltiler = new Dictionary<(Yazitipi, int), float>();
        static TextGenerator _olcucu;

        public static Font Al(Yazitipi y)
        {
            if (!_fontlar.TryGetValue(y, out var f) || f == null)
            {
                var ad = y == Yazitipi.Baslik ? "Baloo2-Baslik" : y == Yazitipi.Logo ? "LilitaOne-Regular" : "Baloo2-Metin";
                f = Resources.Load<Font>("Yazitipleri/" + ad);
                _fontlar[y] = f;
            }
            return f;
        }

        static TextGenerationSettings Ayar(Yazitipi y, int boy, float genislik = 0)
        {
            return new TextGenerationSettings
            {
                font = Al(y), fontSize = boy, fontStyle = FontStyle.Normal, lineSpacing = 1f, richText = false,
                scaleFactor = 1f, color = Color.white, textAnchor = TextAnchor.UpperLeft, pivot = new Vector2(0, 1),
                horizontalOverflow = genislik > 0 ? HorizontalWrapMode.Wrap : HorizontalWrapMode.Overflow,
                verticalOverflow = VerticalWrapMode.Overflow, generationExtents = new Vector2(genislik > 0 ? genislik : 4000, 1000),
                updateBounds = true, resizeTextForBestFit = false, alignByGeometry = false,
            };
        }

        public static float Genislik(Yazitipi y, string metin, int boy)
        {
            if (string.IsNullOrEmpty(metin)) return 0;
            _olcucu = _olcucu ?? new TextGenerator();
            return _olcucu.GetPreferredWidth(metin, Ayar(y, boy));
        }

        /// <summary>Sarılmış yazının yüksekliği (genislik'te satırlara bölünür).</summary>
        public static float Yukseklik(Yazitipi y, string metin, int boy, float genislik, float satirAraligi = 1f)
        {
            _olcucu = _olcucu ?? new TextGenerator();
            var a = Ayar(y, boy, genislik);
            a.lineSpacing = satirAraligi;
            return _olcucu.GetPreferredHeight(metin, a);
        }

        public static int SatirSayisi(Yazitipi y, string metin, int boy, float genislik)
        {
            _olcucu = _olcucu ?? new TextGenerator();
            _olcucu.Populate(metin, Ayar(y, boy, genislik));
            return _olcucu.lineCount;
        }

        /// <summary>Yazının kutusunun üstünden taban çizgisine uzaklık.</summary>
        public static float Yukselti(Yazitipi y, int boy)
        {
            if (_yukseltiler.TryGetValue((y, boy), out var v)) return v;
            var f = Al(y);
            _olcucu = _olcucu ?? new TextGenerator();
            f.RequestCharactersInTexture("H", boy);
            float sonuc = boy * 0.9f;
            if (f.GetCharacterInfo('H', out var ci, boy) && _olcucu.Populate("H", Ayar(y, boy)) && _olcucu.vertexCount >= 4)
            {
                float ust = float.MinValue;
                var v4 = _olcucu.verts;
                for (int i = 0; i < 4; i++) ust = Mathf.Max(ust, v4[i].position.y);
                sonuc = -ust + ci.maxY;
            }
            _yukseltiler[(y, boy)] = sonuc;
            return sonuc;
        }
    }
}
