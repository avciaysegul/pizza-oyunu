using System.Collections.Generic;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Oyundaki kısa efektler gerçek Unity nesneleridir: Resources/Efektler'deki kalıplardan (prefab)
    /// Instantiate ile yaratılır, işleri bitince kendilerini Destroy ile yok ederler.
    /// Hepsi ekranın en üstündeki "Efektler" katmanına konur; konumlar oyunun 480x270'lik mantıksal
    /// ekranındadır (sol üst köşe 0,0; y aşağı doğru artar).
    /// </summary>
    public static class Efektler
    {
        /// <summary>Efektlerin yaratıldığı katman (Kok kurar).</summary>
        public static RectTransform Katman;

        static readonly Dictionary<string, GameObject> Kaliplar = new Dictionary<string, GameObject>();

        /// <summary>Adı verilen kalıptan bir efekt yaratır ve mantıksal konuma koyar.</summary>
        public static GameObject Yarat(string ad, Vector2 konum)
        {
            if (Katman == null) return null;
            if (!Kaliplar.TryGetValue(ad, out var kalip))
            {
                kalip = Resources.Load<GameObject>("Efektler/" + ad);
                Kaliplar[ad] = kalip;
            }
            if (kalip == null) return null;
            var go = Object.Instantiate(kalip, Katman, false);
            ((RectTransform)go.transform).anchoredPosition = new Vector2(konum.x, -konum.y);
            return go;
        }

        /// <summary>Hamura malzeme düşünce ya da pizza bozulunca kalkan un bulutu.</summary>
        public static void UnBulutu(Vector2 konum) => Yarat("UnBulutu", konum);

        /// <summary>Pizza fırına girince saçılan kıvılcımlar.</summary>
        public static void Kivilcim(Vector2 konum) => Yarat("Kivilcim", konum);

        /// <summary>Yukarı kayıp sönen kısa yazı (örneğin dükkânda harcanan bahşiş).</summary>
        public static void YuzenYazi(Vector2 konum, string metin, Color renk)
        {
            var go = Yarat("YuzenYazi", konum);
            if (go != null) go.GetComponent<YuzenYazi>().Ayarla(metin, renk);
        }

        /// <summary>Ekran değişince ya da pencere açılınca ekrandaki bütün efektleri yok eder.</summary>
        public static void HepsiniYokEt()
        {
            if (Katman == null) return;
            foreach (Transform cocuk in Katman) Object.Destroy(cocuk.gameObject);
        }
    }
}
