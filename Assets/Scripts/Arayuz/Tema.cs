using System;
using System.Linq;
using UnityEngine;

namespace TasFirin.Arayuz
{
    /// <summary>Godot'daki betikler/tema.gd: ortak stiller, düğme, yazı ve pencere kurucuları.</summary>
    public static class Tema
    {
        public const int YaziBoyu = 10, BaslikBoyu = 20;
        public const float ParmakBoyu = 38f, ParmakEnAz = 26f;

        public static readonly KutuStili DugmeNormal = KutuStili.Yap(Renk.UnBeyazi, Renk.Duvar);
        public static readonly KutuStili DugmeUstunde = KutuStili.Yap(Renk.PeynirSarisi, Renk.Duvar);
        public static readonly KutuStili DugmeBasili = KutuStili.Yap(Renk.Koyu(Renk.PeynirSarisi, 0.2f), Renk.Duvar);
        public static readonly KutuStili DugmeKapali = KutuStili.Yap(Renk.Hex("8a7d70"), Renk.Duvar);
        public static readonly KutuStili DugmeOdak = new KutuStili { IcCiz = false, Kenar = Renk.Kirmizi, KenarKalinligi = 2, Sol = 8, Sag = 8, Ust = 4, Alt = 4 };
        public static readonly KutuStili PanelStili = KutuStili.Yap(Renk.UnBeyazi, Renk.Duvar, 10);
        public static readonly KutuStili KaydiracOlugu = KutuStili.Yap(Renk.Koyu(Renk.Duvar, 0.3f), Renk.Duvar, 0);
        public static readonly KutuStili KaydiracDolu = KutuStili.Yap(Renk.PeynirSarisi, Renk.Duvar, 0);

        public static KutuStili Kutu(Color ic, Color kenar, float bosluk = 4) => KutuStili.Yap(ic, kenar, bosluk);

        /// <summary>Dokunmatik ekranlı cihaz mı (telefon, tablet).</summary>
        public static bool Dokunmatik => Input.touchSupported || Application.isMobilePlatform;

        public static void ParmagaGore(Dugme d, int yaziBoyu = 11, float boy = ParmakBoyu)
        {
            if (!Dokunmatik) return;
            d.EnAz = new Vector2(Mathf.Max(d.EnAz.x, boy * 1.6f), Mathf.Max(d.EnAz.y, boy));
            if (d.YaziBoyu < yaziBoyu) d.YaziBoyu = yaziBoyu;
        }

        public static Dugme Dugme(string metin, Action tiklaninca) => new Dugme(metin, tiklaninca);

        public static void BirincilYap(Dugme d)
        {
            d.Normal = Kutu(Renk.Kirmizi, Renk.Kontur);
            d.Ustunde = Kutu(Renk.Acik(Renk.Kirmizi, 0.12f), Renk.Kontur);
            d.Basili = Kutu(Renk.Koyu(Renk.Kirmizi, 0.2f), Renk.Kontur);
            d.YaziRengi = Renk.UnBeyazi;
            d.UstundeYaziRengi = Renk.UnBeyazi;
        }

        public static Etiket Yazi(string metin, Color? renk = null, int boy = YaziBoyu, bool baslik = false)
        {
            return new Etiket(metin)
            {
                Renk = renk ?? Renk.UnBeyazi, Boy = boy, Yazi = baslik ? Yazitipi.Baslik : Yazitipi.Metin, YatayHiza = Hiza.Orta,
            };
        }

        /// <summary>Godot'daki Tema.pencere: ekranı karartan perde, ortasında krem panel; içerik dikey kutu.</summary>
        public static Pencere Pencere(float karartma = 0.55f) => new Pencere(karartma);

        /// <summary>Penceredeki düğmeleri parmak boyuna büyütür; pencere ekrana sığmazsa eşit kısaltır.</summary>
        public static void PencereyiParmagaGore(Dugum panel, float enFazla = 262f)
        {
            var dugmeler = Hepsi<Dugme>(panel).Where(b => b.EnAz.y <= ParmakBoyu && b.Gorunur).ToList();
            if (dugmeler.Count == 0) return;
            var satirlar = dugmeler.Select(b => b.Ebeveyn is Kutu k && !k.Dikey ? (Dugum)k : b).Distinct().Count();
            foreach (var d in dugmeler)
            {
                if (d.YaziBoyu < 12) d.YaziBoyu = 12;
                d.EnAz = new Vector2(d.EnAz.x, ParmakBoyu);
            }
            float fazla = panel.EnAzBoyut().y - enFazla;
            if (fazla > 0)
            {
                float boy = Mathf.Max(ParmakEnAz, ParmakBoyu - Mathf.Ceil(fazla / satirlar));
                foreach (var d in dugmeler) d.EnAz = new Vector2(d.EnAz.x, boy);
            }
        }

        public static System.Collections.Generic.IEnumerable<T> Hepsi<T>(Dugum d) where T : Dugum
        {
            foreach (var c in d.Cocuklar)
            {
                if (c is T t) yield return t;
                foreach (var a in Hepsi<T>(c)) yield return a;
            }
        }
    }

    /// <summary>Karartılmış perde ve ortasında panel; içerik dikey kutu (Godot'da meta "icerik").</summary>
    public class Pencere : RenkliAlan
    {
        public readonly Panel Panel;
        public readonly Kutu Icerik;

        public Pencere(float karartma) : base(new Color(0, 0, 0, karartma))
        {
            TamKapla = true;
            var orta = Ekle(new Ortala { TamKapla = true });
            Panel = orta.Ekle(new Panel());
            Icerik = Panel.Ekle(new Kutu(true, 6));
            if (Tema.Dokunmatik)
                GorunurlukDegisti += () => { if (Gorunur) Tema.PencereyiParmagaGore(Panel); };
        }

        public void Bosalt() => Icerik.Temizle();

        /// <summary>İçerik değişince telefonda düğmeleri yeniden büyütmek için.</summary>
        public void Hazirla() { if (Tema.Dokunmatik) Tema.PencereyiParmagaGore(Panel); }
    }
}
