using TasFirin.Arayuz;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Dükkândaki ürünlerin renkli resimleri (Godot'daki betikler/urun_resmi.gd). m: resmin tabanının ortası.
    /// </summary>
    public static partial class UrunResmi
    {
        public static readonly Color K = Renk.Hex("2b1d16"), Kirmizi = Renk.Hex("c8102e"), Krem = Renk.Hex("fff8ec"),
            Altin = Renk.Hex("e8c45a"), KoyuAltin = Renk.Hex("b8902e"), Ahsap = Renk.Hex("8a5a32"), AcikAhsap = Renk.Hex("c99556"),
            Yesil = Renk.Hex("1f8a4c"), Pembe = Renk.Hex("ff8ac0"), Peynir = Renk.Hex("ffd23f"), Hamur = Renk.Hex("e0a04a"),
            Ten = Renk.Hex("f6c7a1");

        /// <summary>Kulplu kupa, tahta kaidesinde; m: kaidenin altının ortası.</summary>
        public static void Kupa(Tuval c, Vector2 m, Color renk)
        {
            var koyu = Renk.Koyu(renk, 0.3f);
            c.Dikdortgen(new Rect(m + new Vector2(-11, -7), new Vector2(22, 7)), Ahsap);
            c.Dikdortgen(new Rect(m + new Vector2(-11, -7), new Vector2(22, 7)), K, false, 1);
            c.Dikdortgen(new Rect(m + new Vector2(-3, -14), new Vector2(6, 7)), koyu);
            var govde = new[] { m + new Vector2(-13, -38), m + new Vector2(13, -38), m + new Vector2(10, -24),
                m + new Vector2(4, -15), m + new Vector2(-4, -15), m + new Vector2(-10, -24) };
            foreach (float yan in new[] { -1f, 1f })
            {
                float a0 = yan > 0 ? -Mathf.PI / 2 : Mathf.PI / 2, a1 = yan > 0 ? Mathf.PI / 2 : Mathf.PI * 1.5f;
                c.Yay(m + new Vector2(13 * yan, -31), 5.5f, a0, a1, 8, K, 3.6f);
                c.Yay(m + new Vector2(13 * yan, -31), 5.5f, a0, a1, 8, renk, 2);
            }
            c.Cokgen(govde, renk);
            c.Cizgi(m + new Vector2(-7, -34), m + new Vector2(-5, -22), Renk.Acik(renk, 0.45f), 2);
            c.CokluCizgi(M.Kapat(govde), K, 1.2f);
            c.Cizgi(m + new Vector2(-13, -38), m + new Vector2(13, -38), koyu, 1.5f);
        }

        /// <summary>Çerçeveli diploma; m: çerçevenin ortası, o: ölçek.</summary>
        public static void Diploma(Tuval c, Vector2 m, float o)
        {
            var cerceve = new Rect(m - new Vector2(18, 14) * o, new Vector2(36, 28) * o);
            c.Dikdortgen(cerceve, AcikAhsap);
            c.Dikdortgen(M.Buyut(cerceve, -3 * o), Krem);
            c.Dikdortgen(cerceve, K, false, 1);
            for (int i = 0; i < 3; i++)
            {
                float y = m.y + (-7 + i * 4) * o;
                c.Cizgi(new Vector2(m.x - (11 - i * 2) * o, y), new Vector2(m.x + (11 - i * 2) * o, y), Renk.Acik(K, 0.5f), 1);
            }
            c.Daire(m + new Vector2(9, 7) * o, 4 * o, Kirmizi);
            c.Cizgi(m + new Vector2(7, 10) * o, m + new Vector2(6, 14) * o, Kirmizi, 1.5f * o);
            c.Cizgi(m + new Vector2(11, 10) * o, m + new Vector2(12, 14) * o, Kirmizi, 1.5f * o);
        }
    }
}
