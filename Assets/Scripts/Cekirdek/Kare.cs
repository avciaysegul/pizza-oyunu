using System;

namespace TasFirin.Cekirdek
{
    /// <summary>Izgaradaki bir kare (x sütun, y satır; y aşağı doğru artar). Unity'den bağımsız,
    /// böylece kurallar dotnet ile de test edilebilir.</summary>
    public readonly struct Kare : IEquatable<Kare>, IComparable<Kare>
    {
        public readonly int X;
        public readonly int Y;

        public Kare(int x, int y) { X = x; Y = y; }

        public static readonly Kare Yok = new Kare(-1, -1);
        public static readonly Kare Yukari = new Kare(0, -1);
        public static readonly Kare Asagi = new Kare(0, 1);
        public static readonly Kare Sol = new Kare(-1, 0);
        public static readonly Kare Sag = new Kare(1, 0);
        public static readonly Kare[] Yonler = { Yukari, Asagi, Sol, Sag };

        public static Kare operator +(Kare a, Kare b) => new Kare(a.X + b.X, a.Y + b.Y);
        public static Kare operator -(Kare a, Kare b) => new Kare(a.X - b.X, a.Y - b.Y);
        public static Kare operator -(Kare a) => new Kare(-a.X, -a.Y);
        public static bool operator ==(Kare a, Kare b) => a.X == b.X && a.Y == b.Y;
        public static bool operator !=(Kare a, Kare b) => !(a == b);

        public bool Equals(Kare o) => this == o;
        public override bool Equals(object o) => o is Kare k && this == k;
        public override int GetHashCode() => X * 7919 + Y;
        public int CompareTo(Kare o) => Y != o.Y ? Y.CompareTo(o.Y) : X.CompareTo(o.X);
        public override string ToString() => $"({X}, {Y})";

        /// <summary>Çözümlerdeki ok karakterinin yönü (↑ ↓ ← →).</summary>
        public static Kare Oktan(char ok)
        {
            switch (ok)
            {
                case '↑': return Yukari;
                case '↓': return Asagi;
                case '←': return Sol;
                case '→': return Sag;
                default: throw new ArgumentException("bilinmeyen ok: " + ok);
            }
        }

        public char Ok()
        {
            if (this == Yukari) return '↑';
            if (this == Asagi) return '↓';
            if (this == Sol) return '←';
            return '→';
        }
    }
}
