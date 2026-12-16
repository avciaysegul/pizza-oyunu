// Unity'nin kendi derleyicisinde gelen, burada olmayan öznitelik (yalnızca derleme denetimi için).
namespace Unity.Scripting.LifecycleManagement
{
    [System.AttributeUsage(System.AttributeTargets.All)]
    public class NoAutoStaticsCleanupAttribute : System.Attribute { }
}
