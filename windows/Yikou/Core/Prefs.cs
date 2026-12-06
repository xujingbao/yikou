using System;
using System.IO;
using System.Text.Json;

namespace Yikou.Core;

/// <summary>偏好设置，存在 %APPDATA%\Yikou\settings.json。键与 macOS 版的 UserDefaults 对应。</summary>
public sealed class Prefs
{
    private static readonly string Folder = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "Yikou");
    private static readonly string FilePath = Path.Combine(Folder, "settings.json");
    private static readonly JsonSerializerOptions Options = new() { WriteIndented = true };

    /// <summary>空是跟随系统，"zh" / "en" 是手动选择。</summary>
    public string? Language { get; set; }

    /// <summary>空是跟随系统，"light" / "dark" 是手动选择。</summary>
    public string? Theme { get; set; }

    /// <summary>空是青。</summary>
    public string? Skin { get; set; }

    public bool SoundOn { get; set; }

    public int? HotKeyCode { get; set; }

    public int? HotKeyModifiers { get; set; }

    /// <summary>读取设置。文件不存在或损坏时返回默认值。</summary>
    public static Prefs Load()
    {
        try
        {
            if (!File.Exists(FilePath)) return new Prefs();
            return JsonSerializer.Deserialize<Prefs>(File.ReadAllText(FilePath)) ?? new Prefs();
        }
        catch (Exception error) when (error is IOException or JsonException or UnauthorizedAccessException)
        {
            return new Prefs();
        }
    }

    /// <summary>写回设置。写不进去时保留内存里的值。</summary>
    public void Save()
    {
        try
        {
            Directory.CreateDirectory(Folder);
            File.WriteAllText(FilePath, JsonSerializer.Serialize(this, Options));
        }
        catch (Exception error) when (error is IOException or UnauthorizedAccessException)
        {
        }
    }
}
