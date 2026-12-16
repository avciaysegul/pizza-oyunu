namespace TasFirin
{
    /// <summary>Ekran adlarını kurucularına bağlar (Godot'daki sahne dosyaları).</summary>
    public static class Ekranlar
    {
        public static void Kaydet()
        {
            Genel.Ekranlar[Genel.Oyun] = () => new OyunEkrani();
            Genel.Ekranlar[Genel.AnaMenu] = () => new AnaMenu();
            Genel.Ekranlar[Genel.BolumSecme] = () => new BolumSecme();
            Genel.Ekranlar[Genel.AyarlarEkrani] = () => new AyarlarEkrani();
            Genel.Ekranlar[Genel.Siparisler_] = () => new SiparisTahtasi();
            Genel.Ekranlar[Genel.Dukkan_] = () => new DukkanEkrani();
            Genel.Ekranlar[Genel.Duzenleyici] = () => new Duzenleyici();
            Genel.GelenKoduAc = Duzenleyici.GelenKoduAc;
        }
    }
}
