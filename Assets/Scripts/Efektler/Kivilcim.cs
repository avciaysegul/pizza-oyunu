using UnityEngine;
using UnityEngine.UI;

namespace TasFirin
{
    /// <summary>
    /// Fırın kıvılcımları: her kıvılcım rastgele bir yöne yukarı fırlar, yerçekimiyle yavaşlayıp düşer ve
    /// küçülerek söner; süre dolunca nesne kendini yok eder.
    /// </summary>
    public class Kivilcim : MonoBehaviour
    {
        public float Sure = 0.7f;
        public float Yercekimi = 160f;
        public Image[] Tanecikler;

        Vector2[] _hizlar;
        float _zaman;

        void Awake()
        {
            _hizlar = new Vector2[Tanecikler.Length];
            foreach (var t in Tanecikler) t.rectTransform.anchoredPosition = new Vector2(0, 6);  // fırının ağzından çıksın
            for (int i = 0; i < _hizlar.Length; i++)
            {
                float aci = Random.Range(0.15f, 0.85f) * Mathf.PI;  // yukarı doğru, sağa ya da sola
                _hizlar[i] = new Vector2(Mathf.Cos(aci), Mathf.Sin(aci)) * Random.Range(60f, 110f);
            }
        }

        void Update()
        {
            float dt = Time.unscaledDeltaTime;
            _zaman += dt;
            if (_zaman >= Sure)
            {
                Destroy(gameObject);
                return;
            }
            float u = _zaman / Sure;
            for (int i = 0; i < Tanecikler.Length; i++)
            {
                _hizlar[i].y -= Yercekimi * dt;
                var rt = Tanecikler[i].rectTransform;
                rt.anchoredPosition += _hizlar[i] * dt;
                float cap = 6 * (1 - u) + 1;
                rt.sizeDelta = new Vector2(cap, cap);
                var renk = Tanecikler[i].color;
                renk.a = 1 - u * u;
                Tanecikler[i].color = renk;
            }
        }
    }
}
