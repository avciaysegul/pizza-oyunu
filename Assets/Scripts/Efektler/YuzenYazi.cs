using UnityEngine;
using UnityEngine.UI;

namespace TasFirin
{
    /// <summary>Yukarı kayarak sönen kısa yazı; süre dolunca nesne kendini yok eder.</summary>
    public class YuzenYazi : MonoBehaviour
    {
        public float Sure = 1f;
        public float Yukselme = 14f;
        public Text Yazi;

        Vector2 _baslangic;
        Color _renk = Color.white;
        float _zaman;

        public void Ayarla(string metin, Color renk)
        {
            Yazi.text = metin;
            _renk = renk;
            Yazi.color = renk;
        }

        void Start() => _baslangic = ((RectTransform)transform).anchoredPosition;

        void Update()
        {
            _zaman += Time.unscaledDeltaTime;
            if (_zaman >= Sure)
            {
                Destroy(gameObject);
                return;
            }
            float u = _zaman / Sure;
            ((RectTransform)transform).anchoredPosition = _baslangic + new Vector2(0, Yukselme * u);
            var renk = _renk;
            renk.a = 1 - u;
            Yazi.color = renk;
        }
    }
}
