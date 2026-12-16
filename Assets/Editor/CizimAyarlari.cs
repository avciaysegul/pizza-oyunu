using UnityEditor;

namespace TasFirin.Editor
{
    /// <summary>Resources/Cizimler'deki resimler okunabilir, sıkıştırmasız ve küçültmesiz alınır (Atlas onları tek dokuda toplar).</summary>
    public class CizimAyarlari : AssetPostprocessor
    {
        void OnPreprocessTexture()
        {
            if (!assetPath.Replace('\\', '/').Contains("/Resources/Cizimler/")) return;
            var i = (TextureImporter)assetImporter;
            i.textureType = TextureImporterType.Default;
            i.isReadable = true;
            i.mipmapEnabled = false;
            i.npotScale = TextureImporterNPOTScale.None;
            i.textureCompression = TextureImporterCompression.Uncompressed;
            i.alphaIsTransparency = true;
            i.sRGBTexture = true;
            i.wrapMode = UnityEngine.TextureWrapMode.Clamp;
        }
    }
}
