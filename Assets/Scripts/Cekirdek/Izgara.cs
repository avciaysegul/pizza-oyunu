using System.Collections.Generic;

namespace TasFirin.Cekirdek
{
    /// <summary>Kare ızgara: boyut ve duvarlar.</summary>
    public class Izgara
    {
        public readonly int Genislik;
        public readonly int Yukseklik;
        readonly HashSet<Kare> _duvarlar = new HashSet<Kare>();

        public Izgara(int genislik, int yukseklik) { Genislik = genislik; Yukseklik = yukseklik; }

        public void DuvarEkle(Kare kare) => _duvarlar.Add(kare);
        public bool DuvarMi(Kare kare) => _duvarlar.Contains(kare);
        public bool IcindeMi(Kare k) => k.X >= 0 && k.Y >= 0 && k.X < Genislik && k.Y < Yukseklik;
        public bool GecilebilirMi(Kare k) => IcindeMi(k) && !DuvarMi(k);
    }
}
