using System.Windows;
using Microsoft.Win32;

namespace Yikou.Core;

public enum ThemeChoice
{
    System,
    Light,
    Dark,
}

/// <summary>主题：跟随系统、亮色或暗色。菜单、设置和呼吸窗口跟着变。</summary>
public static class Themes
{
    public static ThemeChoice Parse(string? raw) => raw switch
    {
        "light" => ThemeChoice.Light,
        "dark" => ThemeChoice.Dark,
        _ => ThemeChoice.System,
    };

    public static string? Store(ThemeChoice choice) => choice switch
    {
        ThemeChoice.Light => "light",
        ThemeChoice.Dark => "dark",
        _ => null,
    };

    /// <summary>当前实际是不是暗色。跟随系统时读 Windows 的应用主题。</summary>
    public static bool IsDark(ThemeChoice choice)
    {
        if (choice != ThemeChoice.System) return choice == ThemeChoice.Dark;
        using var key = Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize");
        return key?.GetValue("AppsUseLightTheme") is int light && light == 0;
    }

    public static void Apply(ThemeChoice choice)
    {
        Application.Current.ThemeMode = choice switch
        {
            ThemeChoice.Light => ThemeMode.Light,
            ThemeChoice.Dark => ThemeMode.Dark,
            _ => ThemeMode.System,
        };
    }
}
