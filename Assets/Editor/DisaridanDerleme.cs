using System.IO;
using UnityEditor;

namespace TasFirin.Editor
{
    /// <summary>
    /// Editör açıkken komut satırından derleme yapılamaz (Unity projeyi tek kopyada açar). Bunun yerine
    /// projenin Temp klasörüne "webgl-derle" adında boş bir dosya konunca açık editör dosyaları yeniler,
    /// derlemesi bitince WebGL derlemesini yapar ve dosyayı siler. Sonuç Editor.log'a "Derleme sonucu" diye yazılır.
    ///   PowerShell: New-Item Temp/webgl-derle
    /// </summary>
    [InitializeOnLoad]
    static class DisaridanDerleme
    {
        const string Istek = "Temp/webgl-derle";
        static double _sonBakis;

        static DisaridanDerleme()
        {
            if (UnityEngine.Application.isBatchMode) return;
            EditorApplication.update += Bak;
        }

        static void Bak()
        {
            if (EditorApplication.timeSinceStartup - _sonBakis < 1) return;
            _sonBakis = EditorApplication.timeSinceStartup;
            if (!File.Exists(Istek) || EditorApplication.isPlayingOrWillChangePlaymode) return;
            AssetDatabase.Refresh();
            if (EditorApplication.isCompiling || EditorApplication.isUpdating) return;  // derleme bitince yeniden bakılır
            File.Delete(Istek);
            Insa.WebGL();
        }
    }
}
