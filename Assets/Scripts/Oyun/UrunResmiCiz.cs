using System;
using System.Collections.Generic;
using System.Linq;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    public static partial class UrunResmi
    {
        static Vector2 V(float x, float y) => new Vector2(x, y);
        static Vector2[] Kapali(IList<Vector2> p) => M.Kapat(p);
        static Color A(Color c, float a) => new Color(c.r, c.g, c.b, a);

        /// <summary>Bir ürünün resmi; m: tabanının ortası, t: geçen zaman (kıpırtılar için).</summary>
        public static void Ciz(Tuval c, string id, Vector2 m, float t = 0)
        {
            switch (id)
            {
                // --- Dükkân için ---
                case "tabure":
                    foreach (var dx in new[] { -11f, 11f }) Tabure(c, m + V(dx, 0), Renk.Hex("b5523c"));
                    break;
                case "usta":
                {
                    var f = m + V(0, -2);
                    Kubbe(c, f, 20, Renk.Hex("9b5a3c"));
                    for (int i = 0; i < 5; i++)
                    {
                        float a = Mathf.PI + Mathf.PI * (i + 0.5f) / 5;
                        c.Yay(f, 16, a - 0.25f, a + 0.25f, 4, Renk.Hex("7a4430"), 2);
                    }
                    Kubbe(c, f, 10, Renk.Hex("2b120a"));
                    float alev = 0.8f + 0.2f * Mathf.Sin(t * 9);
                    c.Cokgen(new[] { f + V(-7, 0), f + V(-3, -9 * alev), f + V(0, -4), f + V(3, -10 * alev), f + V(7, 0) }, Renk.Hex("ff8c1a"));
                    c.Cokgen(new[] { f + V(-4, 0), f + V(0, -6 * alev), f + V(4, 0) }, Peynir);
                    c.Dikdortgen(new Rect(m + V(-22, -3), V(44, 3)), Renk.Hex("7a4430"));
                    c.Dikdortgen(new Rect(m + V(-22, -3), V(44, 3)), K, false, 1);
                    break;
                }
                case "dorduncu":
                    Tabure(c, m + V(-6, 0), Renk.Hex("2e6fb5"));
                    RozetYazi(c, m + V(12, -30), "+1", Yesil);
                    break;
                case "tabela":
                {
                    var r = new Rect(m + V(-21, -30), V(42, 20));
                    c.Cizgi(m + V(-14, 0), r.position + V(7, 20), K, 1.5f);
                    c.Cizgi(m + V(14, 0), r.position + V(35, 20), K, 1.5f);
                    c.Dikdortgen(M.Buyut(r, 2), Altin);
                    c.Dikdortgen(r, Renk.Hex("1f5a33"));
                    c.Dikdortgen(M.Buyut(r, 2), K, false, 1);
                    for (int i = 0; i < 7; i++)
                    {
                        bool yanik = (i + (int)(t * 4)) % 2 == 0;
                        foreach (var y in new[] { r.y - 1, r.yMax + 1 })
                            c.Daire(V(r.x + 3 + i * 6, y), 1.4f, yanik ? Renk.Hex("fff3b0") : Renk.Hex("8a7a4a"));
                    }
                    c.Yazi(Yazitipi.Logo, V(r.x, r.y + 14), "PIZZA", Hiza.Orta, r.width, 11, Renk.Hex("f4d46a"));
                    break;
                }
                case "kavanoz":
                {
                    var r = new Rect(m + V(-13, -32), V(26, 32));
                    foreach (var p in new[] { V(-6, -5), V(3, -4), V(8, -9), V(-3, -11), V(-8, -14), V(4, -15), V(0, -19), V(-6, -22) })
                    {
                        c.Daire(m + p, 4, KoyuAltin);
                        c.Daire(m + p, 3, Altin);
                    }
                    c.Dikdortgen(r, new Color(0.78f, 0.9f, 0.95f, 0.3f));
                    c.Dikdortgen(new Rect(r.position + V(-2, -5), V(30, 6)), Renk.Hex("8a5a32"));
                    c.Dikdortgen(new Rect(r.position + V(-2, -5), V(30, 6)), K, false, 1);
                    c.CokluCizgi(new[] { r.position, V(r.x, r.yMax - 3), r.position + V(3, r.height), r.max - V(3, 0), V(r.xMax, r.yMax - 3), V(r.xMax, r.y) }, K, 1.5f);
                    c.Cizgi(r.position + V(4, 4), r.position + V(4, 22), new Color(1, 1, 1, 0.7f), 2);
                    var etiket = new Rect(r.position + V(2, 10), V(22, 9));
                    c.Dikdortgen(etiket, Krem);
                    c.Dikdortgen(etiket, K, false, 0.8f);
                    c.Yazi(Yazitipi.Baslik, etiket.position + V(0, 7.5f), Dil.Tr("BAHŞİŞ"), Hiza.Orta, etiket.width, 6, Kirmizi);
                    break;
                }
                case "cay":
                {
                    var o = new Rect(m + V(-16, -6), V(24, 6));
                    c.Dikdortgen(o, Renk.Hex("5a5f66"));
                    c.Dikdortgen(o, K, false, 1);
                    Demlik(c, m + V(-4, -6), 9, Renk.Hex("d9d4cc"));
                    Demlik(c, m + V(-4, -20), 6, Renk.Hex("d9d4cc"));
                    for (int i = 0; i < 2; i++)
                    {
                        float y = M.PozMod(t * 10 + i * 6, 12);
                        c.Yay(m + V(-4 + i * 3, -32 - y), 2, Mathf.PI, M.Tau, 5, new Color(1, 1, 1, 0.7f * (1 - y / 12)), 1);
                    }
                    Bardak(c, m + V(14, 0));
                    break;
                }
                case "defter":
                {
                    var r = new Rect(m + V(-15, -32), V(28, 32));
                    c.Dikdortgen(new Rect(r.position + V(3, 2), r.size), Renk.Hex("e6dccb"));
                    c.Dikdortgen(r, Renk.Hex("7a1f2b"));
                    c.Dikdortgen(r, K, false, 1.2f);
                    c.Dikdortgen(new Rect(r.position + V(5, 8), V(18, 8)), Krem);
                    c.Dikdortgen(new Rect(r.position + V(5, 8), V(18, 8)), K, false, 0.8f);
                    for (int i = 0; i < 2; i++) c.Cizgi(r.position + V(8, 11 + i * 3), r.position + V(20, 11 + i * 3), Renk.Hex("a8916c"), 0.8f);
                    c.Cokgen(new[] { r.position + V(20, 32), r.position + V(25, 32), r.position + V(25, 40), r.position + V(22.5f, 37), r.position + V(20, 40) }, Peynir);
                    break;
                }
                case "kurek": Kurek(c, m, Altin, KoyuAltin); break;
                // --- Vitrin süsleri ---
                case "paspas":
                {
                    var r = new Rect(m + V(-20, -7), V(40, 7));
                    c.Dikdortgen(r, Renk.Koyu(Kirmizi, 0.1f));
                    c.Dikdortgen(M.Buyut(r, -1.5f), Renk.Acik(Kirmizi, 0.15f), false, 1);
                    c.Dikdortgen(r, K, false, 1);
                    for (int x = -17; x < 18; x += 4) c.Cizgi(m + V(x, 0), m + V(x, 2), Renk.Koyu(Kirmizi, 0.3f), 1);
                    break;
                }
                case "saksi": Saksi(c, m); break;
                case "tente":
                    for (int i = 0; i < 5; i++)
                    {
                        float x = m.x - 20 + i * 8;
                        var renk = new[] { Yesil, Krem, Kirmizi }[i % 3];
                        c.Dikdortgen(new Rect(x, m.y - 30, 8, 16), renk);
                        c.Daire(V(x + 4, m.y - 14), 4, renk);
                    }
                    c.Dikdortgen(new Rect(m.x - 22, m.y - 33, 44, 4), Renk.Koyu(Yesil, 0.35f));
                    c.Cizgi(m + V(-20, -29), m + V(-20, 0), K, 1.5f);
                    c.Cizgi(m + V(20, -29), m + V(20, 0), K, 1.5f);
                    break;
                case "fener":
                {
                    var renkler = new[] { Renk.Hex("ff6b6b"), Peynir, Renk.Hex("6bd4ff"), Renk.Hex("8be07a") };
                    var onceki = Vector2.zero;
                    for (int i = 0; i < 6; i++)
                    {
                        float x = m.x - 20 + i * 8, y = m.y - 30 + Mathf.Sin(i / 5f * Mathf.PI) * 8;
                        if (i > 0) c.Cizgi(onceki, V(x, y), K, 1);
                        onceki = V(x, y);
                        float parla = 0.6f + 0.4f * Mathf.Sin(t * 3 + i);
                        c.Daire(V(x, y + 4), 4.5f, A(renkler[i % 4], 0.25f * parla));
                        c.Daire(V(x, y + 3.5f), 2.4f, renkler[i % 4]);
                    }
                    c.Cizgi(m + V(-22, -30), m + V(-22, 0), Ahsap, 2);
                    c.Cizgi(m + V(22, -30), m + V(22, 0), Ahsap, 2);
                    break;
                }
                case "pano":
                {
                    Vector2 sol = m + V(-13, 0), sag = m + V(13, 0), tepe = m + V(0, -36);
                    c.Cokgen(new[] { tepe + V(-5, 0), tepe + V(5, 0), sag, sol }, Renk.Hex("3b2a20"));
                    c.Cokgen(new[] { tepe + V(-3, 4), tepe + V(3, 4), sag + V(-3, -5), sol + V(3, -5) }, Renk.Hex("2f3b33"));
                    c.Yazi(Yazitipi.Baslik, m + V(-12, -14), "PIZZA", Hiza.Orta, 24, 6, Krem);
                    c.Cizgi(m + V(-6, -10), m + V(6, -10), Peynir, 1);
                    break;
                }
                case "bisiklet": Bisiklet(c, m); break;
                case "sarimsak":
                    c.Cizgi(m + V(0, -38), m + V(0, -4), Renk.Hex("c9a86a"), 2);
                    for (int i = 0; i < 6; i++)
                    {
                        var p = m + V(i % 2 == 0 ? -3.5f : 3.5f, -32 + i * 5.2f);
                        c.Daire(p, 4.4f, Renk.Hex("f5efe0"));
                        c.Yay(p, 4.4f, 0, M.Tau, 12, K, 0.9f);
                        c.Cizgi(p + V(0, -3.5f), p + V(0, 3.5f), Renk.Hex("d9c9a8"), 0.8f);
                    }
                    break;
                case "can":
                {
                    var tepe = m + V(0, -34);
                    float sallan = Mathf.Sin(t * 2) * 0.12f;
                    c.Cizgi(tepe + V(0, -4), tepe, K, 1.5f);
                    c.Itele(tepe, sallan, new Vector2(1.6f, 1.6f));
                    var can = new[] { V(-2.5f, 0), V(2.5f, 0), V(4, 6), V(6.5f, 10), V(-6.5f, 10), V(-4, 6) };
                    c.Cokgen(can, Altin);
                    c.CokluCizgi(Kapali(can), K, 0.8f);
                    c.Cizgi(V(-1.5f, 2), V(-2.8f, 8), new Color(1, 1, 1, 0.6f), 1);
                    c.Daire(V(0, 11.5f), 1.6f, K);
                    c.Cek();
                    break;
                }
                // --- Kaldırım ---
                case "cicek":
                {
                    var r = new Rect(m + V(-20, -9), V(40, 9));
                    var renkler = new[] { Renk.Hex("e2384d"), Peynir, Pembe, Krem };
                    for (int i = 0; i < 8; i++)
                    {
                        float x = r.x + 3 + i * 4.8f;
                        c.Daire(V(x, r.y - 2), 3.6f, Renk.Hex("2e6b34"));
                        c.Daire(V(x + 1, r.y - 6 - (i % 3) * 1.5f), 2.6f, renkler[i % 4]);
                    }
                    c.Dikdortgen(r, Ahsap);
                    c.Dikdortgen(r, K, false, 1);
                    break;
                }
                case "neon":
                {
                    bool yanik = M.PozMod(t, 3) > 0.25f;
                    var r = new Rect(m + V(-18, -36), V(36, 32));
                    c.Dikdortgen(r, Renk.Hex("2b1d16"));
                    var dilim = new[] { r.position + V(5, 6), r.position + V(31, 6), r.position + V(18, 28) };
                    if (yanik) c.Cokgen(dilim, new Color(1, 0.37f, 0.64f, 0.2f));
                    c.CokluCizgi(Kapali(dilim), yanik ? Renk.Hex("ff5fa2") : Renk.Hex("7a3a55"), 2);
                    c.Cizgi(r.position + V(5, 9), r.position + V(31, 9), yanik ? Peynir : Renk.Hex("7a6a3a"), 2);
                    c.Cizgi(m + V(-6, -4), m + V(-6, 0), K, 1.5f);
                    c.Cizgi(m + V(6, -4), m + V(6, 0), K, 1.5f);
                    break;
                }
                case "masa":
                {
                    var koyu = Renk.Koyu(Ahsap, 0.4f);
                    foreach (var yon in new[] { -1f, 1f })
                    {
                        var s = m + V(15 * yon, 0);
                        c.Cizgi(s + V(-3, 0), s + V(-3, -8), koyu, 1.5f);
                        c.Cizgi(s + V(3, 0), s + V(3, -8), koyu, 1.5f);
                        c.Dikdortgen(new Rect(s + V(-4, -9), V(8, 2)), koyu);
                        c.Cizgi(s + V(4 * yon, -9), s + V(4 * yon, -16), koyu, 1.5f);
                    }
                    c.Cizgi(m, m + V(0, -40), Renk.Hex("cfcfcf"), 1.5f);
                    c.Dikdortgen(new Rect(m + V(-9, -13), V(18, 2.5f)), Krem);
                    c.Dikdortgen(new Rect(m + V(-9, -13), V(18, 2.5f)), K, false, 0.8f);
                    c.Cizgi(m + V(0, -11), m, K, 1.5f);
                    var sem = new[] { m + V(-22, -32), m + V(0, -42), m + V(22, -32) };
                    for (int i = 0; i < 4; i++)
                        c.Cokgen(new[] { sem[1], Vector2.Lerp(sem[0], sem[2], i / 4f), Vector2.Lerp(sem[0], sem[2], (i + 1) / 4f) }, i % 2 == 0 ? Kirmizi : Krem);
                    c.CokluCizgi(Kapali(sem), K, 1);
                    break;
                }
                case "vespa": Vespa(c, m); break;
                case "lamba":
                {
                    var tepe = m + V(0, -40);
                    c.Daire(tepe + V(6, 6), 10, new Color(1, 0.85f, 0.45f, 0.25f + 0.05f * Mathf.Sin(t * 7)));
                    c.Dikdortgen(new Rect(m.x - 1.5f, tepe.y, 3, 40), K);
                    c.Dikdortgen(new Rect(m.x - 4, m.y - 4, 8, 4), K);
                    c.Yay(tepe + V(3, 0), 3, Mathf.PI, M.Tau, 6, K, 1.5f);
                    var f = new[] { tepe + V(2, 2), tepe + V(10, 2), tepe + V(9, 10), tepe + V(3, 10) };
                    c.Cokgen(f, Renk.Hex("ffe08a"));
                    c.CokluCizgi(Kapali(f), K, 1.2f);
                    c.Dikdortgen(new Rect(tepe + V(1, 0), V(10, 2.5f)), K);
                    break;
                }
                case "saat":
                {
                    var o = m + V(0, -18);
                    c.Daire(o, 15, K);
                    c.Daire(o, 13, Krem);
                    for (int i = 0; i < 12; i++)
                    {
                        float a = M.Tau * i / 12;
                        c.Cizgi(o + M.Aci(a) * 10.5f, o + M.Aci(a) * 12, K, 1);
                    }
                    var simdi = DateTime.Now;
                    float dk = simdi.Minute, sa = simdi.Hour % 12 + dk / 60;
                    c.Cizgi(o, o + M.Aci(M.Tau * sa / 12 - Mathf.PI / 2) * 6.5f, K, 2);
                    c.Cizgi(o, o + M.Aci(M.Tau * dk / 60 - Mathf.PI / 2) * 10, K, 1.3f);
                    c.Daire(o, 1.5f, Kirmizi);
                    break;
                }
                case "bayrak":
                {
                    c.Cizgi(m + V(-14, 0), m + V(-14, -42), K, 2);
                    c.Daire(m + V(-14, -43), 2, Altin);
                    var renkler = new[] { Yesil, Krem, Kirmizi };
                    for (int i = 0; i < 3; i++)
                    {
                        float x = m.x - 13 + i * 10, d = Mathf.Sin(t * 3 + i) * 1.5f;
                        c.Cokgen(new[] { V(x, m.y - 40 + d * 0.3f * i), V(x + 10, m.y - 40 + d * 0.3f * (i + 1)), V(x + 10, m.y - 22 + d * 0.3f * (i + 1)), V(x, m.y - 22 + d * 0.3f * i) }, renkler[i]);
                    }
                    c.Dikdortgen(new Rect(m.x - 13, m.y - 40, 30, 18), K, false, 1);
                    break;
                }
                case "guvercin":
                {
                    bool basIn = M.PozMod(t * 1.3f, 3) < 0.35f;
                    var g = new[] { m + V(-16, -10), m + V(-4, -20), m + V(10, -16), m + V(9, -5), m + V(-6, -3) };
                    c.Cokgen(g, Renk.Hex("8d95a8"));
                    c.CokluCizgi(Kapali(g), K, 1.2f);
                    c.Cizgi(m + V(-4, -12), m + V(5, -10), Renk.Hex("6b7284"), 2.5f);
                    var bas = m + V(11, -20 + (basIn ? 6 : 0));
                    c.Daire(bas, 5, Renk.Hex("7d8598"));
                    c.Yay(bas, 5, 0, M.Tau, 12, K, 1);
                    c.Daire(bas + V(1.5f, -1), 1, K);
                    c.Cizgi(bas + V(4.5f, 0.5f), bas + V(8, 1.5f), Renk.Hex("e0a04a"), 2);
                    c.Cizgi(bas + V(-3, 3), bas + V(3, 3), Renk.Hex("6fbf8a"), 1.5f);
                    c.Cizgi(m + V(-2, -3), m + V(-2, 0), Renk.Hex("e07a5f"), 1.5f);
                    c.Cizgi(m + V(3, -4), m + V(3, 0), Renk.Hex("e07a5f"), 1.5f);
                    break;
                }
                // --- Aşçı ---
                case "fular":
                {
                    var f = new[] { m + V(-16, -28), m + V(16, -28), m + V(0, -4) };
                    c.Cokgen(f, Yesil);
                    c.CokluCizgi(Kapali(f), K, 1.2f);
                    c.Daire(m + V(0, -27), 5, Renk.Koyu(Yesil, 0.15f));
                    c.Yay(m + V(0, -27), 5, 0, M.Tau, 12, K, 1.2f);
                    foreach (var p in new[] { V(-6, -22), V(5, -20), V(0, -14) }) c.Daire(m + p, 1.4f, Krem);
                    break;
                }
                case "biyik":
                {
                    var b = Renk.Hex("5a3320");
                    c.Cokgen(new[] { m + V(0, -16), m + V(-8, -20), m + V(-15, -18), m + V(-17, -13), m + V(-9, -12), m + V(0, -14), m + V(9, -12), m + V(17, -13), m + V(15, -18), m + V(8, -20) }, b);
                    foreach (var yon in new[] { -1f, 1f })
                        c.Yay(m + V(20 * yon, -18), 4, yon > 0 ? Mathf.PI * 0.5f : 0, yon > 0 ? Mathf.PI * 2 : Mathf.PI * 1.5f, 10, b, 3);
                    break;
                }
                case "onluk":
                {
                    var o = new[] { m + V(-8, -38), m + V(8, -38), m + V(8, -30), m + V(14, -26), m + V(12, 0), m + V(-12, 0), m + V(-14, -26), m + V(-8, -30) };
                    c.Cokgen(o, Kirmizi);
                    c.CokluCizgi(Kapali(o), K, 1.2f);
                    c.Yay(m + V(0, -40), 7, Mathf.PI, M.Tau, 8, K, 1.2f);
                    c.Daire(m + V(0, -15), 7, Hamur);
                    c.Daire(m + V(0, -15), 5.5f, Peynir);
                    foreach (var p in new[] { V(-2, -17), V(2.5f, -14), V(-1.5f, -12) }) c.Daire(m + p, 1.4f, Kirmizi);
                    break;
                }
                case "sapka": AsciSapkasi(c, m, Renk.Hex("f2d36a"), KoyuAltin); break;
                case "gozluk":
                    foreach (var x in new[] { -9f, 9f })
                    {
                        c.Daire(m + V(x, -16), 7, new Color(0.8f, 0.92f, 1, 0.5f));
                        c.Yay(m + V(x, -16), 7, 0, M.Tau, 18, K, 2.2f);
                        c.Cizgi(m + V(x - 3, -19), m + V(x - 1, -21), new Color(1, 1, 1, 0.8f), 1.2f);
                    }
                    c.Yay(m + V(0, -15), 3, Mathf.PI * 1.15f, Mathf.PI * 1.85f, 6, K, 2);
                    c.Cizgi(m + V(-16, -17), m + V(-21, -20), K, 1.8f);
                    c.Cizgi(m + V(16, -17), m + V(21, -20), K, 1.8f);
                    break;
                case "rozet":
                {
                    c.Cokgen(new[] { m + V(-8, -10), m + V(-3, -10), m + V(-6, 0), m + V(-9, -3) }, Kirmizi);
                    c.Cokgen(new[] { m + V(3, -10), m + V(8, -10), m + V(9, -3), m + V(6, 0) }, Kirmizi);
                    var y = Enumerable.Range(0, 10).Select(i => m + V(0, -22) + M.Aci(-Mathf.PI / 2 + Mathf.PI * i / 5f) * (i % 2 == 0 ? 14 : 6)).ToArray();
                    c.Cokgen(y, Altin);
                    c.CokluCizgi(Kapali(y), K, 1.2f);
                    c.Daire(m + V(0, -22), 3, Renk.Hex("fff3b0"));
                    break;
                }
                case "elde_kurek": Kurek(c, m, AcikAhsap, Ahsap); break;
                case "dilim":
                    c.Cokgen(new[] { m + V(-15, -34), m + V(15, -34), m + V(0, -2) }, Peynir);
                    c.Dikdortgen(new Rect(m + V(-16, -38), V(32, 6)), Hamur);
                    foreach (var p in new[] { V(-6, -27), V(5, -26), V(-1, -17) }) c.Daire(m + p, 3.2f, Kirmizi);
                    c.Daire(m + V(4, -19), 1.6f, Renk.Hex("2e8b3a"));
                    c.CokluCizgi(new[] { m + V(-16, -38), m + V(16, -38), m + V(16, -33), m + V(0, -2), m + V(-16, -33), m + V(-16, -38) }, K, 1.3f);
                    c.Cizgi(m + V(-2, -6), m + V(-2, 0), Peynir, 2);
                    break;
                // --- Ödüller ---
                case "kupa_bronz": Kupa(c, m, Renk.Hex("c27a3a")); break;
                case "kupa_gumus": Kupa(c, m, Renk.Hex("c9d1d8")); break;
                case "kupa_altin": Kupa(c, m, Altin); break;
                case "diploma": Diploma(c, m + V(0, -20), 1); break;
                // --- Kedi ---
                case "tasma":
                    c.Yay(m + V(0, -20), 13, 0, M.Tau, 24, K, 6);
                    c.Yay(m + V(0, -20), 13, 0, M.Tau, 24, Kirmizi, 4);
                    c.Daire(m + V(0, -6), 4.5f, K);
                    c.Daire(m + V(0, -6), 3.6f, Altin);
                    c.Cizgi(m + V(-3, -5.5f), m + V(3, -5.5f), K, 1);
                    break;
                case "yumak":
                    c.CokluCizgi(new[] { m + V(-6, -3), m + V(-12, -1), m + V(-16, -5), m + V(-21, -1) }, Renk.Koyu(Pembe, 0.15f), 1.2f);
                    c.Daire(m + V(4, -12), 12, Pembe);
                    foreach (var a in new[] { V(-3, -12), V(8, -14), V(3, -6) }) c.Yay(m + a, 7, 0, 2.2f, 8, Renk.Koyu(Pembe, 0.25f), 1.2f);
                    c.Yay(m + V(4, -12), 12, 0, M.Tau, 24, K, 1.3f);
                    break;
                case "mama":
                {
                    var kap = new[] { m + V(-16, -12), m + V(16, -12), m + V(12, 0), m + V(-12, 0) };
                    foreach (var p in new[] { V(-9, -14), V(-4, -16), V(2, -15), V(8, -14), V(-1, -13), V(5, -17) }) c.Daire(m + p, 2.8f, Renk.Hex("b5713a"));
                    c.Cokgen(kap, Renk.Hex("4a8fd6"));
                    c.CokluCizgi(Kapali(kap), K, 1.2f);
                    c.Cizgi(m + V(-14, -9), m + V(14, -9), Renk.Hex("8fc8ff"), 1.5f);
                    BalikSekli(c, m + V(0, -5), 0.6f, Krem);
                    break;
                }
                case "yatak":
                {
                    c.Cokgen(Elips(m + V(0, -10), V(20, 7), 0, M.Tau), Renk.Hex("a8743f"));
                    c.Cokgen(Elips(m + V(0, -10), V(17, 5), 0, M.Tau), Kirmizi);
                    var on = Elips(m + V(0, -10), V(20, 7), 0, Mathf.PI);
                    var govde = new List<Vector2> { m + V(20, -10) };
                    govde.AddRange(on.Select(p => p + V(0, 8)));
                    govde.Add(m + V(-20, -10));
                    c.Cokgen(govde, AcikAhsap);
                    for (int x = -16; x < 18; x += 5) c.Cizgi(m + V(x, -9), m + V(x - 1, -1 - Mathf.Abs(x) * 0.15f), Ahsap, 1);
                    c.CokluCizgi(govde, K, 1.2f);
                    c.CokluCizgi(on, Renk.Hex("e2b77a"), 1.5f);
                    break;
                }
                case "fiyonk":
                {
                    var p = Renk.Hex("ff6fae");
                    foreach (var yon in new[] { -1f, 1f })
                    {
                        var kanat = new[] { m + V(0, -16), m + V(16 * yon, -26), m + V(16 * yon, -6) };
                        c.Cokgen(kanat, p);
                        c.CokluCizgi(Kapali(kanat), K, 1.3f);
                        c.Cizgi(m + V(2 * yon, -14), m + V(8 * yon, -2), Renk.Koyu(p, 0.1f), 3);
                    }
                    c.Daire(m + V(0, -16), 4.5f, Renk.Koyu(p, 0.15f));
                    c.Yay(m + V(0, -16), 4.5f, 0, M.Tau, 12, K, 1.3f);
                    break;
                }
                case "balik": BalikSekli(c, m + V(0, -10), 1.6f, Renk.Hex("6bd4ff")); break;
                case "kelebek":
                {
                    var o = m + V(Mathf.Sin(t * 1.3f) * 4, -20 + Mathf.Sin(t * 2.6f) * 3);
                    float cirp = 0.4f + 0.6f * Mathf.Abs(Mathf.Sin(t * 10));
                    foreach (var yon in new[] { -1f, 1f })
                    {
                        c.Itele(o, 0, V(cirp * yon * 2, 2));
                        c.Cokgen(new[] { Vector2.zero, V(5, -6), V(7, -1), V(0, 1) }, Renk.Hex("ffb347"));
                        c.Cokgen(new[] { Vector2.zero, V(5, 1), V(3, 5) }, Renk.Hex("ff7f50"));
                        c.Cek();
                    }
                    c.Cizgi(o + V(0, -5), o + V(0, 5), K, 1.5f);
                    c.Cizgi(o + V(0, -5), o + V(-2, -9), K, 0.8f);
                    c.Cizgi(o + V(0, -5), o + V(2, -9), K, 0.8f);
                    break;
                }
            }
        }

        public static Vector2[] Elips(Vector2 m, Vector2 r, float a0, float a1) =>
            Enumerable.Range(0, 17).Select(i => m + Vector2.Scale(M.Aci(Mathf.Lerp(a0, a1, i / 16f)), r)).ToArray();

        static void Kubbe(Tuval c, Vector2 taban, float r, Color renk)
        {
            var p = new List<Vector2> { taban + V(-r, 0) };
            for (int i = 0; i < 13; i++) p.Add(taban + M.Aci(Mathf.PI + Mathf.PI * i / 12f) * r);
            c.Cokgen(p, renk);
            c.CokluCizgi(Kapali(p), K, 1.2f);
        }

        static void Tabure(Tuval c, Vector2 taban, Color minder)
        {
            foreach (var dx in new[] { -6f, 6f }) c.Cizgi(taban + V(dx, 0), taban + V(dx * 0.6f, -22), Ahsap, 2.5f);
            c.Cizgi(taban + V(-5, -8), taban + V(5, -8), Ahsap, 1.5f);
            var e = Elips(taban + V(0, -24), V(9, 3.5f), 0, M.Tau);
            c.Cokgen(e, minder);
            c.CokluCizgi(e, K, 1);
            c.Dikdortgen(new Rect(taban + V(-9, -24), V(18, 3)), Renk.Koyu(minder, 0.2f));
        }

        static void RozetYazi(Tuval c, Vector2 m, string yazi, Color renk)
        {
            c.Daire(m, 8, renk);
            c.Yay(m, 8, 0, M.Tau, 16, K, 1);
            c.Yazi(Yazitipi.Baslik, m + V(-8, 3.5f), yazi, Hiza.Orta, 16, 9, Krem);
        }

        static void Demlik(Tuval c, Vector2 taban, float r, Color renk)
        {
            var kubbe = Elips(taban + V(0, -r * 0.6f), V(r, r * 0.65f), Mathf.PI, M.Tau);
            c.Cokgen(kubbe, renk);
            c.Dikdortgen(new Rect(taban + V(-r, -r * 0.6f), V(r * 2, r * 0.6f)), renk);
            var kontur = new List<Vector2> { taban + V(-r, 0), taban + V(-r, -r * 0.6f) };
            kontur.AddRange(kubbe);
            kontur.Add(taban + V(r, 0));
            kontur.Add(taban + V(-r, 0));
            c.CokluCizgi(kontur, K, 1);
            c.Cizgi(taban + V(r, -r * 0.4f), taban + V(r + 4, -r * 0.9f), K, 1.5f);
            c.Daire(taban + V(0, -r * 1.3f), 1.5f, K);
        }

        static void Bardak(Tuval c, Vector2 taban)
        {
            var b = new[] { taban + V(-4, -14), taban + V(4, -14), taban + V(2, -7), taban + V(3.5f, 0), taban + V(-3.5f, 0), taban + V(-2, -7) };
            c.Cokgen(b, Renk.Hex("b3261e"));
            c.Cokgen(new[] { taban + V(-4, -14), taban + V(4, -14), taban + V(3.6f, -12), taban + V(-3.6f, -12) }, new Color(1, 1, 1, 0.5f));
            c.CokluCizgi(Kapali(b), K, 1);
            c.Cokgen(Elips(taban + V(0, 0.5f), V(7, 2), 0, M.Tau), Renk.Hex("e8c45a"));
        }

        static void Kurek(Tuval c, Vector2 m, Color renk, Color koyu)
        {
            c.Cizgi(m + V(-14, -2), m + V(2, -18), koyu, 4);
            c.Cizgi(m + V(-14, -2), m + V(2, -18), renk, 2.4f);
            var ag = new[] { m + V(0, -20), m + V(10, -38), m + V(20, -34), m + V(16, -16) };
            c.Cokgen(ag, renk);
            c.CokluCizgi(Kapali(ag), K, 1.3f);
            c.Cizgi(m + V(8, -32), m + V(14, -22), new Color(1, 1, 1, 0.5f), 1.5f);
        }

        static void Saksi(Tuval c, Vector2 taban)
        {
            var s = new[] { taban + V(-11, -16), taban + V(11, -16), taban + V(8, 0), taban + V(-8, 0) };
            foreach (var p in new[] { V(-8, -22), V(8, -22), V(0, -28), V(-4, -20), V(5, -19) }) c.Daire(taban + p, 5, Renk.Hex("2e6b34"));
            foreach (var p in new[] { V(-6, -27), V(4, -31), V(9, -25), V(-1, -23) })
            {
                c.Daire(taban + p, 3, Renk.Hex("e2384d"));
                c.Daire(taban + p, 1, Peynir);
            }
            c.Cokgen(s, Renk.Hex("c0623e"));
            c.Dikdortgen(new Rect(taban + V(-12, -18), V(24, 4)), Renk.Hex("a9502f"));
            c.CokluCizgi(Kapali(s), K, 1);
        }

        static void Bisiklet(Tuval c, Vector2 taban)
        {
            Vector2 arka = taban + V(-13, -8), on = taban + V(13, -8);
            foreach (var teker in new[] { arka, on })
            {
                c.Yay(teker, 8, 0, M.Tau, 20, K, 2);
                c.Daire(teker, 1.4f, K);
            }
            Vector2 sele = taban + V(-6, -22), gidon = taban + V(9, -24), pedal = taban + V(-1, -8);
            c.CokluCizgi(new[] { arka, sele, pedal, arka }, Kirmizi, 2);
            c.CokluCizgi(new[] { sele + V(2, 4), gidon + V(-1, 5), on }, Kirmizi, 2);
            c.Cizgi(pedal, gidon + V(-1, 5), Kirmizi, 2);
            c.Cizgi(gidon, gidon + V(5, -1), K, 2);
            c.Dikdortgen(new Rect(sele + V(-4, -2), V(8, 2.5f)), K);
            var sepet = new Rect(on + V(-3, -24), V(12, 8));
            c.Dikdortgen(new Rect(sepet.position + V(1, -4), V(10, 4)), Krem);
            c.Dikdortgen(new Rect(sepet.position + V(1, -4), V(10, 4)), K, false, 0.8f);
            c.Dikdortgen(sepet, AcikAhsap);
            c.Dikdortgen(sepet, K, false, 1);
        }

        static void Vespa(Tuval c, Vector2 taban)
        {
            foreach (var teker in new[] { taban + V(-14, -6), taban + V(15, -6) })
            {
                c.Daire(teker, 6, K);
                c.Daire(teker, 2.8f, Renk.Hex("9a9a9a"));
            }
            var govde = new[] { taban + V(-21, -9), taban + V(-19, -19), taban + V(-4, -20), taban + V(-2, -11), taban + V(8, -11), taban + V(13, -31), taban + V(18, -31), taban + V(19, -10) };
            c.Cokgen(govde, Kirmizi);
            c.CokluCizgi(Kapali(govde), K, 1.2f);
            c.Dikdortgen(new Rect(taban + V(-18, -24), V(13, 4)), Renk.Hex("5a3320"));
            c.Cizgi(taban + V(10, -33), taban + V(22, -33), K, 2);
            c.Daire(taban + V(19, -26), 2.4f, Renk.Hex("fff3b0"));
            c.Cizgi(taban + V(-18, -16), taban + V(-8, -16), new Color(1, 1, 1, 0.45f), 1.5f);
        }

        static void AsciSapkasi(Tuval c, Vector2 taban, Color renk, Color koyu)
        {
            foreach (var p in new[] { V(-9, -28), V(0, -32), V(9, -28) })
            {
                c.Daire(taban + p, 9, renk);
                c.Yay(taban + p, 9, Mathf.PI * 0.9f, Mathf.PI * 2.1f, 12, K, 1.3f);
            }
            c.Dikdortgen(new Rect(taban + V(-13, -24), V(26, 12)), renk);
            c.Dikdortgen(new Rect(taban + V(-14, -12), V(28, 9)), koyu);
            c.Dikdortgen(new Rect(taban + V(-14, -12), V(28, 9)), K, false, 1.2f);
            c.Cizgi(taban + V(-13, -24), taban + V(-13, -12), K, 1.3f);
            c.Cizgi(taban + V(13, -24), taban + V(13, -12), K, 1.3f);
            c.Cizgi(taban + V(-6, -27), taban + V(-4, -17), new Color(1, 1, 1, 0.6f), 1.5f);
        }

        static void BalikSekli(Tuval c, Vector2 m, float o, Color renk)
        {
            var g = new[] { m + V(-8, 0) * o, m + V(-1, -5) * o, m + V(6, -1.5f) * o, m + V(10, -5) * o, m + V(10, 5) * o, m + V(6, 1.5f) * o, m + V(-1, 5) * o };
            c.Cokgen(g, renk);
            c.CokluCizgi(Kapali(g), K, 1);
            c.Daire(m + V(-4.5f, -0.8f) * o, 0.9f * o, K);
        }
    }
}
