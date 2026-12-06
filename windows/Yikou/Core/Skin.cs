using System;
using System.Windows.Media;

namespace Yikou.Core;

public enum BreathSkin
{
    Teal,
    Violet,
    Amber,
    Moss,
    Ink,
}

/// <summary>皮肤颜色。粒子、菜单底色和开始按钮跟着变。图标仍是紫。</summary>
public static class Skins
{
    public static readonly BreathSkin[] All =
        { BreathSkin.Teal, BreathSkin.Violet, BreathSkin.Amber, BreathSkin.Moss, BreathSkin.Ink };

    public static BreathSkin Parse(string? raw) =>
        Enum.TryParse(raw, true, out BreathSkin skin) ? skin : BreathSkin.Teal;

    public static string? Store(BreathSkin skin) =>
        skin == BreathSkin.Teal ? null : skin.ToString().ToLowerInvariant();

    public static Color Glow(BreathSkin skin) => skin switch
    {
        BreathSkin.Violet => Rgb(0.55, 0.32, 0.96),
        BreathSkin.Amber => Rgb(0.90, 0.48, 0.18),
        BreathSkin.Moss => Rgb(0.30, 0.62, 0.36),
        BreathSkin.Ink => Rgb(0.28, 0.42, 0.58),
        _ => Rgb(0.16, 0.62, 0.66),
    };

    public static Color Deep(BreathSkin skin) => skin switch
    {
        BreathSkin.Violet => Rgb(0.48, 0.18, 0.86),
        BreathSkin.Amber => Rgb(0.72, 0.30, 0.08),
        BreathSkin.Moss => Rgb(0.10, 0.40, 0.22),
        BreathSkin.Ink => Rgb(0.12, 0.20, 0.32),
        _ => Rgb(0.05, 0.40, 0.46),
    };

    public static Color Light(BreathSkin skin) => skin switch
    {
        BreathSkin.Violet => Rgb(0.89, 0.76, 1.0),
        BreathSkin.Amber => Rgb(1.0, 0.86, 0.64),
        BreathSkin.Moss => Rgb(0.78, 0.96, 0.80),
        BreathSkin.Ink => Rgb(0.78, 0.86, 0.94),
        _ => Rgb(0.74, 0.96, 0.96),
    };

    public static string Name(BreathSkin skin) => skin switch
    {
        BreathSkin.Violet => Lang.S("紫", "Violet"),
        BreathSkin.Amber => Lang.S("暖", "Amber"),
        BreathSkin.Moss => Lang.S("苔", "Moss"),
        BreathSkin.Ink => Lang.S("墨", "Ink"),
        _ => Lang.S("青", "Teal"),
    };

    public static Color Mix(Color from, Color to, double amount, double alpha = 1)
    {
        byte Lerp(byte a, byte b) => (byte)Math.Round(a + (b - a) * amount);
        return Color.FromArgb((byte)Math.Round(Math.Clamp(alpha, 0, 1) * 255), Lerp(from.R, to.R), Lerp(from.G, to.G), Lerp(from.B, to.B));
    }

    public static Color WithAlpha(Color color, double alpha) =>
        Color.FromArgb((byte)Math.Round(Math.Clamp(alpha, 0, 1) * 255), color.R, color.G, color.B);

    private static Color Rgb(double r, double g, double b) =>
        Color.FromRgb((byte)Math.Round(r * 255), (byte)Math.Round(g * 255), (byte)Math.Round(b * 255));
}
