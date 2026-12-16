using UnityEditor;
using UnityEditor.SceneManagement;

namespace TasFirin.Editor
{
    /// <summary>
    /// Proje Unity'de açılınca boş (Untitled) sahne yerine oyunun sahnesi Assets/Sahneler/Ana.unity açılır:
    /// Play'e basınca oyun ana menüden başlar.
    /// </summary>
    [InitializeOnLoad]
    static class AcilisSahnesi
    {
        const string Sahne = "Assets/Sahneler/Ana.unity";

        static AcilisSahnesi()
        {
            if (UnityEngine.Application.isBatchMode) return;
            EditorApplication.delayCall += () =>
            {
                if (EditorApplication.isPlayingOrWillChangePlaymode) return;
                var simdiki = EditorSceneManager.GetActiveScene();
                if (string.IsNullOrEmpty(simdiki.path) && !simdiki.isDirty && System.IO.File.Exists(Sahne))
                    EditorSceneManager.OpenScene(Sahne);
            };
        }
    }
}
