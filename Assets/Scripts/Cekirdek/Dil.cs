using System.Collections.Generic;

namespace TasFirin.Cekirdek
{
    /// <summary>Türkçe ve İngilizce. Metinler Türkçe yazılır; İngilizce seçiliyse ceviri.json'dan karşılığı gelir.</summary>
    public static class Dil
    {
        public static string Secili = "tr";

        static Dictionary<string, object> _ingilizce;

        static Dictionary<string, object> Ingilizce =>
            _ingilizce ?? (_ingilizce = Json.Nesne(Veri.Al("ceviri", "INGILIZCE")));

        /// <summary>Metnin seçili dildeki karşılığı (Godot'daki tr()).</summary>
        public static string Tr(string metin)
        {
            if (Secili == "en" && metin != null && Ingilizce.TryGetValue(metin, out var en)) return (string)en;
            return metin;
        }

        public static bool CevirisiVarMi(string metin) => Ingilizce.ContainsKey(metin);

        /// <summary>"%s" ve "%d" yer tutucularını sırayla doldurur (Godot'daki "..." % [a, b]).</summary>
        public static string Bicimle(string kalip, params object[] degerler)
        {
            var sb = new System.Text.StringBuilder();
            int j = 0;
            for (int i = 0; i < kalip.Length; i++)
            {
                if (kalip[i] == '%' && i + 1 < kalip.Length)
                {
                    char t = kalip[i + 1];
                    if (t == '%') { sb.Append('%'); i++; continue; }
                    if ((t == 's' || t == 'd') && j < degerler.Length) { sb.Append(degerler[j++]); i++; continue; }
                }
                sb.Append(kalip[i]);
            }
            return sb.ToString();
        }
    }
}
