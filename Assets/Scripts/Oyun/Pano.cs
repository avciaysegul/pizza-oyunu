using System.Runtime.InteropServices;
using UnityEngine;

namespace TasFirin
{
    /// <summary>Panoya kopyalama: web'de tarayıcının panosu, başka yerde Unity'ninki.</summary>
    public static class Pano
    {
#if UNITY_WEBGL && !UNITY_EDITOR
        [DllImport("__Internal")] static extern void PanoyaKopyala(string metin);
        public static void Kopyala(string metin) => PanoyaKopyala(metin);
#else
        public static void Kopyala(string metin) => GUIUtility.systemCopyBuffer = metin;
#endif
    }
}
