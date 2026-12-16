using UnityEngine;
using UnityEngine.UI;

namespace TasFirin
{
    /// <summary>
    /// Un bulutu: altı un taneciği ortadan dışarı açılır, küçülür ve söner; süre dolunca nesne kendini yok eder.
    /// </summary>
    public class UnBulutu : MonoBehaviour
    {
        public float Sure = 0.4f;
        public Image[] Tanecikler;

        float _zaman;

        void Start() => Guncelle(0);

        void Update()
        {
            _zaman += Time.unscaledDeltaTime;
            if (_zaman >= Sure)
            {
                Destroy(gameObject);
                return;
            }
            Guncelle(_zaman / Sure);
        }

        void Guncelle(float u)
        {
            for (int i = 0; i < Tanecikler.Length; i++)
            {
                float aci = Mathf.PI * 2 * i / Tanecikler.Length + 0.4f;
                float uzaklik = 8 + 10 * u;
                var rt = Tanecikler[i].rectTransform;
                rt.anchoredPosition = new Vector2(Mathf.Cos(aci), -Mathf.Sin(aci)) * uzaklik;
                float cap = 2 * (4 * (1 - u) + 1.5f);
                rt.sizeDelta = new Vector2(cap, cap);
                var renk = Tanecikler[i].color;
                renk.a = 1 - u;
                Tanecikler[i].color = renk;
            }
        }
    }
}
