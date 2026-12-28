using System;
namespace BepInEx
{
    [AttributeUsage(AttributeTargets.Class)]
    public sealed class BepInPlugin : Attribute { public BepInPlugin(string id,string name,string version) { } }
    public class BaseUnityPlugin
    {
        public Logging.ManualLogSource Logger { get; } = new Logging.ManualLogSource();
    }
}
namespace BepInEx.Logging
{
    public class ManualLogSource { public void LogInfo(object text) { } public void LogWarning(object text) { } }
}
namespace BepInEx.Configuration
{
    public class ConfigEntry<T> { public T Value { get; set; } }
    public class AcceptableValueRange<T> { public AcceptableValueRange(T min,T max) { } }
    public class ConfigDescription { public ConfigDescription(string text,object range) { } }
    public class ConfigFile
    {
        public ConfigEntry<T> Bind<T>(string section,string key,T value,string description) { return new ConfigEntry<T>{Value=value}; }
        public ConfigEntry<T> Bind<T>(string section,string key,T value,ConfigDescription description) { return new ConfigEntry<T>{Value=value}; }
    }
}
namespace BepInEx.Unity.IL2CPP
{
    public abstract class BasePlugin
    {
        public BepInEx.Logging.ManualLogSource Log { get; } = new BepInEx.Logging.ManualLogSource();
        public abstract void Load();
    }
}
namespace MelonLoader
{
    [AttributeUsage(AttributeTargets.Assembly)]
    public sealed class MelonInfo : Attribute { public MelonInfo(Type type,string name,string version,string author) { } }
    [AttributeUsage(AttributeTargets.Assembly)]
    public sealed class MelonGame : Attribute { public MelonGame(string company,string game) { } }
    public class MelonMod { public virtual void OnInitializeMelon() { } public virtual void OnSceneWasLoaded(int index,string name) { } public virtual void OnApplicationQuit() { } }
    public static class MelonLogger { public static void Warning(string text) { } public static void Msg(string text) { } }
    public class MelonPreferences_Entry<T> { public T Value { get; set; } }
    public class PreferencesCategory
    {
        public MelonPreferences_Entry<T> CreateEntry<T>(string key,T value,string description) { return new MelonPreferences_Entry<T>{Value=value}; }
    }
    public static class MelonPreferences
    {
        public static PreferencesCategory CreateCategory(string key,string displayName) { return new PreferencesCategory(); }
    }
}
namespace UnityEngine { public static class Debug { public static void Log(object text) { } public static void LogWarning(object text) { } } }
namespace UnityEngine.SceneManagement
{
    public struct Scene { public string name; }
    public enum LoadSceneMode { Single, Additive }
    public static class SceneManager
    {
        public static event Action<Scene,LoadSceneMode> sceneLoaded;
        public static void Raise() { sceneLoaded?.Invoke(new Scene(),LoadSceneMode.Single); }
    }
}
namespace UnityEngine.UI { public class Text { public string text; } }
namespace TMPro { public class TextMeshProUGUI { public string text; } }
