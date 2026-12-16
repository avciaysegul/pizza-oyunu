using System.Collections.Generic;
using System.IO;
using UnityEditor;
using UnityEngine;
using UnityEngine.UI;

namespace TasFirin.Editor
{
    /// <summary>
    /// Efekt kalıplarını (prefab) Assets/Resources/Efektler'e kurar: UnBulutu, Kivilcim, YuzenYazi.
    /// Oyun bunları Efektler.Yarat ile Instantiate eder; her biri işi bitince kendini Destroy eder.
    /// Kalıplar eksikse proje açılınca ve WebGL derlemesinden önce kendiliğinden kurulur; menüden de yeniden kurulabilir.
    /// </summary>
    [InitializeOnLoad]
    public static class EfektKaliplari
    {
        const string Klasor = "Assets/Resources/Efektler";
        static readonly string[] Adlar = { "UnBulutu", "Kivilcim", "YuzenYazi" };

        static EfektKaliplari()
        {
            if (Application.isBatchMode) return;
            EditorApplication.delayCall += () => { if (Eksik()) Olustur(); };
        }

        public static bool Eksik()
        {
            foreach (var ad in Adlar) if (!File.Exists($"{Klasor}/{ad}.prefab")) return true;
            return false;
        }

        [MenuItem("Taş Fırın/Efekt kalıplarını yeniden kur")]
        public static void Olustur()
        {
            if (!AssetDatabase.IsValidFolder(Klasor)) AssetDatabase.CreateFolder("Assets/Resources", "Efektler");
            var daire = AssetDatabase.GetBuiltinExtraResource<Sprite>("UI/Skin/Knob.psd");

            // Un bulutu: altı beyaz tanecik, koyu kenarlı.
            var bulut = Kok("UnBulutu");
            var bulutTaneleri = new List<Image>();
            for (int i = 0; i < 6; i++)
            {
                var tane = Tanecik(bulut.transform, "Tanecik" + (i + 1), daire, new Color32(0xff, 0xf8, 0xec, 0xff), 11);
                var kenar = tane.gameObject.AddComponent<Outline>();
                kenar.effectColor = new Color(0.17f, 0.11f, 0.09f, 0.6f);
                kenar.effectDistance = new Vector2(1, -1);
                bulutTaneleri.Add(tane);
            }
            bulut.AddComponent<UnBulutu>().Tanecikler = bulutTaneleri.ToArray();
            Kaydet(bulut);

            // Kıvılcım: on dört turuncu ve sarı tanecik.
            var kivilcim = Kok("Kivilcim");
            var kivilcimTaneleri = new List<Image>();
            for (int i = 0; i < 14; i++)
            {
                var renk = i % 2 == 0 ? new Color32(0xff, 0x8c, 0x1a, 0xff) : new Color32(0xff, 0xd2, 0x3f, 0xff);
                var tane = Tanecik(kivilcim.transform, "Tanecik" + (i + 1), daire, renk, 6);
                var kenar = tane.gameObject.AddComponent<Outline>();  // turuncu fırın ışığında kaybolmasın
                kenar.effectColor = new Color(0.17f, 0.11f, 0.09f, 0.8f);
                kenar.effectDistance = new Vector2(0.7f, -0.7f);
                kivilcimTaneleri.Add(tane);
            }
            kivilcim.AddComponent<Kivilcim>().Tanecikler = kivilcimTaneleri.ToArray();
            Kaydet(kivilcim);

            // Yüzen yazı: tek satır, ortalı.
            var yuzen = Kok("YuzenYazi");
            ((RectTransform)yuzen.transform).sizeDelta = new Vector2(120, 24);
            var yazi = yuzen.AddComponent<Text>();
            yazi.font = AssetDatabase.LoadAssetAtPath<Font>("Assets/Resources/Yazitipleri/Baloo2-Baslik.ttf");
            yazi.fontSize = 12;
            yazi.alignment = TextAnchor.MiddleCenter;
            yazi.horizontalOverflow = HorizontalWrapMode.Overflow;
            yazi.verticalOverflow = VerticalWrapMode.Overflow;
            yazi.raycastTarget = false;
            yazi.supportRichText = false;
            yazi.text = "-0";
            yuzen.AddComponent<YuzenYazi>().Yazi = yazi;
            Kaydet(yuzen);

            AssetDatabase.SaveAssets();
            Debug.Log("Efekt kalıpları kuruldu: " + string.Join(", ", Adlar));
        }

        /// <summary>Kalıbın kökü: ekranın sol üst köşesine bağlı, boyutsuz bir nokta.</summary>
        static GameObject Kok(string ad)
        {
            var go = new GameObject(ad, typeof(RectTransform));
            var rt = (RectTransform)go.transform;
            rt.anchorMin = rt.anchorMax = new Vector2(0, 1);
            rt.pivot = new Vector2(0.5f, 0.5f);
            rt.sizeDelta = Vector2.zero;
            return go;
        }

        static Image Tanecik(Transform ebeveyn, string ad, Sprite sekil, Color renk, float cap)
        {
            var go = new GameObject(ad, typeof(RectTransform));
            go.transform.SetParent(ebeveyn, false);
            var resim = go.AddComponent<Image>();
            resim.sprite = sekil;
            resim.color = renk;
            resim.raycastTarget = false;
            resim.rectTransform.sizeDelta = new Vector2(cap, cap);
            return resim;
        }

        static void Kaydet(GameObject go)
        {
            PrefabUtility.SaveAsPrefabAsset(go, $"{Klasor}/{go.name}.prefab");
            Object.DestroyImmediate(go);
        }
    }
}
