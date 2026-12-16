using System;
using System.Collections.Generic;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>Bütün ekranların paylaştığı durum (Godot'daki betikler/genel.gd): ilerleme, oynanacak bölüm, ekran geçişi.</summary>
    public static class Genel
    {
        public const string AnaMenu = "menu", BolumSecme = "bolum_secme", Oyun = "oyun", AyarlarEkrani = "ayarlar",
            Siparisler_ = "siparisler", Dukkan_ = "dukkan", Duzenleyici = "duzenleyici";

        public static readonly Dictionary<string, Func<Ekran>> Ekranlar = new Dictionary<string, Func<Ekran>>();

        public static readonly Ilerleme Ilerleme = new Ilerleme();
        public static int SeciliBolum = 1;
        /// <summary>Oynanan siparişin ilerleme.Siparisler'deki sırası; sipariş oynanmıyorsa -1.</summary>
        public static int AktifSiparis = -1;
        public static List<string> SabriBitenler = new List<string>();
        public static string TahtadanDonus = AnaMenu;
        /// <summary>Düzenleyicide çizilen harita (satırlar) ve yapanın onu pişirdiği en az hamle (0: henüz pişmedi).</summary>
        public static List<string> Duzenlenen = new List<string>();
        public static int DuzenlenenRekor;
        public static bool OzelKendi;
        /// <summary>Web'de bağlantıyla gelen mutfak kodu (?harita=PZ1...); ana menü açılınca oynatılır.</summary>
        public static string GelenKod = "";
        /// <summary>Paylaşılan harita koduyla gelindiyse onu açar (düzenleyici kurar); açtıysa true.</summary>
        public static Func<bool> GelenKoduAc;
        public static int SonSeriBahsisi;

        static bool _yuklendi;

        public static void Yukle()
        {
            if (_yuklendi) return;
            _yuklendi = true;
            Ilerleme.Yukle();
            var adres = Application.absoluteURL ?? "";
            int i = adres.IndexOf("harita=", StringComparison.Ordinal);
            if (i >= 0)
            {
                var kod = adres.Substring(i + 7);
                int son = kod.IndexOf('&');
                if (son >= 0) kod = kod.Substring(0, son);
                GelenKod = Uri.UnescapeDataString(kod);
            }
        }

        public static List<string> BasarimlariDenetle()
        {
            var yeniler = Basarimlar.Guncelle(Ilerleme, Gunluk.Bugun());
            if (yeniler.Count > 0) Ilerleme.Kaydet();
            return yeniler;
        }

        /// <summary>Bölüm bitince çağrılır: ilerlemeyi kaydeder. Yeni rekorsa true.</summary>
        public static bool BolumBitti(int no, int hamle)
        {
            if (no == Bolumler.OzelNo)
            {
                int onceki = Bolumler.Ozel.EnIyi;
                if (onceki == 0 || hamle < onceki)
                {
                    Bolumler.Ozel.EnIyi = hamle;
                    if (OzelKendi) DuzenlenenRekor = hamle;
                    return true;
                }
                return false;
            }
            SonSeriBahsisi = 0;
            if (no == Bolumler.GunlukNo)
            {
                var bugun = Gunluk.Bugun();
                bool ilkKez = Ilerleme.GunlukEnIyi(bugun) == -1;
                bool rekor = Ilerleme.GunlukBitti(bugun, hamle);
                if (ilkKez)
                {
                    SonSeriBahsisi = Gunluk.SeriBahsisi(Gunluk.Seri(Ilerleme.Gunluk, bugun));
                    Ilerleme.Bahsis += SonSeriBahsisi;
                }
                Ilerleme.Kaydet();
                return rekor;
            }
            Ilerleme.Say(no, "bitis");
            bool r = Ilerleme.BolumBitti(no, hamle);
            Ilerleme.Kaydet();
            return r;
        }

        public static int EnIyi(int no)
        {
            if (no == Bolumler.OzelNo) return Bolumler.Ozel.EnIyi > 0 ? Bolumler.Ozel.EnIyi : -1;
            return no == Bolumler.GunlukNo ? Ilerleme.GunlukEnIyi(Gunluk.Bugun()) : Ilerleme.EnIyi(no);
        }

        public static void OzelOyna(Bolumler.Bilgi bilgi, bool kendi)
        {
            Bolumler.Ozel = bilgi;
            OzelKendi = kendi;
            AktifSiparis = -1;
            SeciliBolum = Bolumler.OzelNo;
            EkranaGit(Oyun);
        }

        public static void GununPizzasi()
        {
            AktifSiparis = -1;
            SeciliBolum = Bolumler.GunlukNo;
            EkranaGit(Oyun);
        }

        public static void TahtayaGit(string nereden)
        {
            TahtadanDonus = nereden;
            EkranaGit(Siparisler_);
        }

        public static void SiparisAl(int sira)
        {
            AktifSiparis = sira;
            SeciliBolum = Ilerleme.Siparisler[sira].Bolum;
            EkranaGit(Oyun);
        }

        public static void EkranaGit(string ekran) => Kok.EkranaGit(ekran);
    }
}
