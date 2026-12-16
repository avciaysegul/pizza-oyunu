using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;

namespace TasFirin.Editor
{
    /// <summary>
    /// Komut satırından WebGL derlemesi:
    ///   Unity.exe -batchmode -quit -projectPath . -executeMethod TasFirin.Editor.Insa.WebGL
    /// Çıktı Derleme/WebGL klasörüne; itch.io'ya bu klasör zip'lenip yüklenir.
    /// </summary>
    public static class Insa
    {
        const string Sahne = "Assets/Sahneler/Ana.unity";

        [MenuItem("Taş Fırın/WebGL derle")]
        public static void WebGL()
        {
            Ayarla();
            if (EfektKaliplari.Eksik()) EfektKaliplari.Olustur();
            var sonuc = BuildPipeline.BuildPlayer(new BuildPlayerOptions
            {
                scenes = new[] { Sahne }, locationPathName = "Derleme/WebGL", target = BuildTarget.WebGL,
            });
            Debug.Log("Derleme sonucu: " + sonuc.summary.result + ", hata: " + sonuc.summary.totalErrors);
            if (Application.isBatchMode) EditorApplication.Exit(sonuc.summary.result == UnityEditor.Build.Reporting.BuildResult.Succeeded ? 0 : 1);
        }

        /// <summary>Boş ana sahne (oyun kendini koddan kurar) ve oyuncu ayarları.</summary>
        public static void Ayarla()
        {
            if (!File.Exists(Sahne))
            {
                Directory.CreateDirectory("Assets/Sahneler");
                var s = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
                EditorSceneManager.SaveScene(s, Sahne);
            }
            EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(Sahne, true) };
            PlayerSettings.companyName = "Aylin Ozturk";
            PlayerSettings.productName = "Taş Fırın Pizzacısı";
            PlayerSettings.colorSpace = ColorSpace.Gamma;
            PlayerSettings.defaultScreenWidth = 960;
            PlayerSettings.defaultScreenHeight = 540;
            PlayerSettings.WebGL.compressionFormat = WebGLCompressionFormat.Disabled;
            PlayerSettings.WebGL.decompressionFallback = false;
            PlayerSettings.WebGL.template = "PROJECT:TasFirin";
            PlayerSettings.runInBackground = true;
            var ayar = AssetDatabase.LoadAllAssetsAtPath("ProjectSettings/ProjectSettings.asset");
            if (ayar.Length > 0)
            {
                var so = new SerializedObject(ayar[0]);
                var girdi = so.FindProperty("activeInputHandler");
                if (girdi != null && girdi.intValue == 1) { girdi.intValue = 2; so.ApplyModifiedProperties(); }
            }
            AssetDatabase.SaveAssets();
        }
    }
}
