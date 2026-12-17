using System.Collections.Generic;
using TasFirin.Arayuz;
using TasFirin.Cekirdek;
using UnityEngine;

namespace TasFirin
{
    /// <summary>
    /// Sesler ve müzik (Godot'daki betikler/ses.gd). Sesler Resources/Sesler/&lt;ad&gt; dosyalarından gelir;
    /// dosyası olmayan ses çalmaz, hata da vermez. Ayarları (ses düzeyleri, dil, tam ekran) da bu uygular.
    /// </summary>
    public class Ses : MonoBehaviour
    {
        public static Ses Ornek;
        public static readonly Ayarlar Ayarlar = new Ayarlar();
        const int AyniAnda = 6;
        const float OrtamDuzeyi = 0.2f;  // -14 dB
        static readonly string[] Efektler = { "adim", "bicak", "bitti", "bozuldu", "carpma", "cop", "firin", "firin_citirti",
            "geri", "hamur", "itme", "kayma", "miyav", "rende", "soyacak", "tava", "tik", "yumurta" };
        // Telefonda dokunuşu parmakta da hissettiren titreşimler (milisaniye), Godot'daki gibi.
        static readonly Dictionary<string, int> Titresimler = new Dictionary<string, int> { { "tik", 8 }, { "carpma", 35 } };
        static readonly HashSet<string> PerdesiDegisen = new HashSet<string> { "adim", "itme", "kayma", "tik" };

        readonly Dictionary<string, AudioClip> _sesler = new Dictionary<string, AudioClip>();
        readonly List<AudioSource> _calarlar = new List<AudioSource>();
        int _sira;
        AudioSource _muzik, _ortam;

        void Awake()
        {
            Ornek = this;
            // Unity sesleri ancak sahnede bir dinleyici (AudioListener) varsa duyurur; sahnede yok: yoksa
            // eklenir, yoksa bütün sesler (kedinin miyavı da) çalar ama hiç duyulmaz.
            if (FindAnyObjectByType<AudioListener>() == null) gameObject.AddComponent<AudioListener>();
            for (int i = 0; i < AyniAnda; i++) _calarlar.Add(gameObject.AddComponent<AudioSource>());
            _muzik = gameObject.AddComponent<AudioSource>();
            _muzik.loop = true;
            _ortam = gameObject.AddComponent<AudioSource>();
            _ortam.loop = true;
            foreach (var k in _calarlar) k.playOnAwake = false;
            _muzik.playOnAwake = false;
            _ortam.playOnAwake = false;
            Ayarlar.Yukle();
            Uygula();
            // Efektler oyun açılırken yüklenir: tarayıcıda ilk kez çalınan ses (kedinin miyavı gibi seyrek
            // çalınanlar) yüklenirken susmasın. Müzik burada değil: web'de sayfanın ses oynatıcısıyla çalar.
            foreach (var ad in Efektler)
            {
                var c = Akis(ad);
                if (c != null && c.loadState == AudioDataLoadState.Unloaded) c.LoadAudioData();
            }
            MuzigiBaslat();
        }

        AudioClip Akis(string ad)
        {
            if (!_sesler.TryGetValue(ad, out var c))
            {
                c = Resources.Load<AudioClip>("Sesler/" + ad);
                _sesler[ad] = c;
            }
            return c;
        }

        /// <summary>perde 0 değilse sesin perdesi odur (1 asıl perde); değilse bazı sesler rastgele oynar.</summary>
        public static void Cal(string ad, float perde = 0f)
        {
            if (Ornek == null) return;
            if (Tema.Dokunmatik && Titresimler.TryGetValue(ad, out var ms)) Titret(ms);
            var c = Ornek.Akis(ad);
            if (c == null) return;
            var calar = Ornek._calarlar[Ornek._sira];
            Ornek._sira = (Ornek._sira + 1) % AyniAnda;
            calar.pitch = perde > 0 ? perde : PerdesiDegisen.Contains(ad) ? Random.Range(0.92f, 1.08f) : 1f;
            calar.clip = c;
            calar.volume = Ayarlar.Efekt;
            calar.Play();
        }

        /// <summary>Mutfağın arka plan sesini (fırın çıtırtısı) başlatır ya da durdurur.</summary>
        public static void Ortam(bool acik)
        {
            if (Ornek == null) return;
            if (!acik) { Ornek._ortam.Stop(); return; }
            var c = Ornek.Akis("firin_citirti");
            if (c == null || Ornek._ortam.isPlaying) return;
            Ornek._ortam.clip = c;
            Ornek._ortam.volume = Ayarlar.Efekt * OrtamDuzeyi;
            Ornek._ortam.Play();
        }

#if UNITY_WEBGL && !UNITY_EDITOR
        [System.Runtime.InteropServices.DllImport("__Internal")] static extern void Titret(int ms);
#elif UNITY_ANDROID && !UNITY_EDITOR
        static AndroidJavaObject _titresim;
        static void Titret(int ms)
        {
            try
            {
                if (_titresim == null)
                    using (var oyuncu = new AndroidJavaClass("com.unity3d.player.UnityPlayer"))
                    using (var etkinlik = oyuncu.GetStatic<AndroidJavaObject>("currentActivity"))
                        _titresim = etkinlik.Call<AndroidJavaObject>("getSystemService", "vibrator");
                _titresim?.Call("vibrate", (long)ms);
            }
            catch (System.Exception) { }
        }
#else
        static void Titret(int ms) { }
#endif

#if UNITY_WEBGL && !UNITY_EDITOR
        // Tarayıcıda müzik sayfanın kendi ses oynatıcısıyla çalar (Plugins/WebGL/Muzik.jslib): Unity'nin web ses
        // katmanı uzun müzik dosyasını çözmüyor. Dosya StreamingAssets/muzik.ogg.
        [System.Runtime.InteropServices.DllImport("__Internal")] static extern void MuzikCal(string adres, float ses);
        [System.Runtime.InteropServices.DllImport("__Internal")] static extern void MuzikSesi(float ses);

        public static void MuzigiBaslat() => MuzikCal(Application.streamingAssetsPath + "/muzik.ogg", Ayarlar.Muzik);
#else
        public static void MuzigiBaslat()
        {
            if (Ornek == null || Ornek._muzik.isPlaying) return;
            var c = Ornek.Akis("muzik");
            if (c == null) return;
            Ornek._muzik.clip = c;
            Ornek._muzik.Play();
        }
#endif

        /// <summary>Ayarlardaki ses düzeylerini, dili ve tam ekranı uygular.</summary>
        public static void Uygula()
        {
            Dil.Secili = Ayarlar.Dil;
            if (Ornek != null)
            {
                Ornek._muzik.volume = Ayarlar.Muzik;
                Ornek._muzik.mute = Ayarlar.Muzik <= 0;
#if UNITY_WEBGL && !UNITY_EDITOR
                MuzikSesi(Ayarlar.Muzik);
#endif
                Ornek._ortam.volume = Ayarlar.Efekt * OrtamDuzeyi;
            }
            if (Application.platform != RuntimePlatform.WebGLPlayer && !Application.isMobilePlatform && Screen.fullScreen != Ayarlar.TamEkran)
                Screen.fullScreen = Ayarlar.TamEkran;
        }
    }
}
