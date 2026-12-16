using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text;

namespace TasFirin.Cekirdek
{
    /// <summary>
    /// Küçük bir JSON okuyucu/yazıcı. Unity'nin JsonUtility'si sözlükleri ve karışık dizileri okuyamadığı için.
    /// Nesneler Dictionary&lt;string, object&gt;, diziler List&lt;object&gt;, sayılar long ya da double olur.
    /// </summary>
    public static class Json
    {
        public static object Oku(string metin)
        {
            int i = 0;
            var v = Deger(metin, ref i);
            Bosluk(metin, ref i);
            if (i != metin.Length) throw new FormatException("JSON'un sonunda fazlalık var");
            return v;
        }

        static void Bosluk(string m, ref int i)
        {
            while (i < m.Length && char.IsWhiteSpace(m[i])) i++;
        }

        static object Deger(string m, ref int i)
        {
            Bosluk(m, ref i);
            if (i >= m.Length) throw new FormatException("JSON erken bitti");
            char c = m[i];
            if (c == '{')
            {
                i++;
                var s = new Dictionary<string, object>();
                Bosluk(m, ref i);
                if (m[i] == '}') { i++; return s; }
                while (true)
                {
                    Bosluk(m, ref i);
                    var anahtar = Metin(m, ref i);
                    Bosluk(m, ref i);
                    if (m[i] != ':') throw new FormatException("':' bekleniyordu");
                    i++;
                    s[anahtar] = Deger(m, ref i);
                    Bosluk(m, ref i);
                    if (m[i] == ',') { i++; continue; }
                    if (m[i] == '}') { i++; return s; }
                    throw new FormatException("',' ya da '}' bekleniyordu");
                }
            }
            if (c == '[')
            {
                i++;
                var d = new List<object>();
                Bosluk(m, ref i);
                if (m[i] == ']') { i++; return d; }
                while (true)
                {
                    d.Add(Deger(m, ref i));
                    Bosluk(m, ref i);
                    if (m[i] == ',') { i++; continue; }
                    if (m[i] == ']') { i++; return d; }
                    throw new FormatException("',' ya da ']' bekleniyordu");
                }
            }
            if (c == '"') return Metin(m, ref i);
            if (m.Length - i >= 4 && string.CompareOrdinal(m, i, "true", 0, 4) == 0) { i += 4; return true; }
            if (m.Length - i >= 5 && string.CompareOrdinal(m, i, "false", 0, 5) == 0) { i += 5; return false; }
            if (m.Length - i >= 4 && string.CompareOrdinal(m, i, "null", 0, 4) == 0) { i += 4; return null; }
            int bas = i;
            while (i < m.Length && "+-0123456789.eE".IndexOf(m[i]) >= 0) i++;
            var sayi = m.Substring(bas, i - bas);
            if (sayi.IndexOfAny(new[] { '.', 'e', 'E' }) >= 0) return double.Parse(sayi, CultureInfo.InvariantCulture);
            return long.Parse(sayi, CultureInfo.InvariantCulture);
        }

        static string Metin(string m, ref int i)
        {
            if (m[i] != '"') throw new FormatException("'\"' bekleniyordu");
            i++;
            var sb = new StringBuilder();
            while (m[i] != '"')
            {
                if (m[i] == '\\')
                {
                    char k = m[i + 1];
                    switch (k)
                    {
                        case 'n': sb.Append('\n'); break;
                        case 't': sb.Append('\t'); break;
                        case 'r': sb.Append('\r'); break;
                        case 'b': sb.Append('\b'); break;
                        case 'f': sb.Append('\f'); break;
                        case 'u': sb.Append((char)Convert.ToInt32(m.Substring(i + 2, 4), 16)); i += 4; break;
                        default: sb.Append(k); break;
                    }
                    i += 2;
                }
                else sb.Append(m[i++]);
            }
            i++;
            return sb.ToString();
        }

        public static string Yaz(object v)
        {
            var sb = new StringBuilder();
            Yaz(v, sb);
            return sb.ToString();
        }

        static void Yaz(object v, StringBuilder sb)
        {
            switch (v)
            {
                case null: sb.Append("null"); break;
                case string s: MetinYaz(s, sb); break;
                case bool b: sb.Append(b ? "true" : "false"); break;
                case int n: sb.Append(n.ToString(CultureInfo.InvariantCulture)); break;
                case long n: sb.Append(n.ToString(CultureInfo.InvariantCulture)); break;
                case float f: sb.Append(f.ToString("R", CultureInfo.InvariantCulture)); break;
                case double d: sb.Append(d.ToString("R", CultureInfo.InvariantCulture)); break;
                case System.Collections.IDictionary s:
                    sb.Append('{');
                    bool ilk = true;
                    foreach (System.Collections.DictionaryEntry kv in s)
                    {
                        if (!ilk) sb.Append(',');
                        ilk = false;
                        MetinYaz(kv.Key.ToString(), sb);
                        sb.Append(':');
                        Yaz(kv.Value, sb);
                    }
                    sb.Append('}');
                    break;
                case System.Collections.IEnumerable d:
                    sb.Append('[');
                    bool ilk2 = true;
                    foreach (var o in d)
                    {
                        if (!ilk2) sb.Append(',');
                        ilk2 = false;
                        Yaz(o, sb);
                    }
                    sb.Append(']');
                    break;
                default: MetinYaz(v.ToString(), sb); break;
            }
        }

        static void MetinYaz(string s, StringBuilder sb)
        {
            sb.Append('"');
            foreach (char c in s)
            {
                switch (c)
                {
                    case '"': sb.Append("\\\""); break;
                    case '\\': sb.Append("\\\\"); break;
                    case '\n': sb.Append("\\n"); break;
                    case '\r': sb.Append("\\r"); break;
                    case '\t': sb.Append("\\t"); break;
                    default:
                        if (c < ' ') sb.Append("\\u").Append(((int)c).ToString("x4"));
                        else sb.Append(c);
                        break;
                }
            }
            sb.Append('"');
        }

        // Okunan ağaçtan rahat değer almak için yardımcılar
        public static Dictionary<string, object> Nesne(object o) => (Dictionary<string, object>)o;
        public static List<object> Dizi(object o) => (List<object>)o;
        public static int Tam(object o) => o is long l ? (int)l : o is double d ? (int)d : Convert.ToInt32(o, CultureInfo.InvariantCulture);
        public static float Ondalik(object o) => o is long l ? l : o is double d ? (float)d : Convert.ToSingle(o, CultureInfo.InvariantCulture);
        public static List<string> Metinler(object o) => Dizi(o).ConvertAll(x => (string)x);
    }
}
