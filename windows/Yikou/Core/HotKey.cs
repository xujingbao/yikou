using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Windows.Interop;
using System.Windows.Threading;

namespace Yikou.Core;

public enum HotKeyRejection
{
    None,
    Settings,
    Modifier,
    Unusable,
    Taken,
}

/// <summary>
/// 全局快捷键：立刻开始这一口。用 RegisterHotKey 挂在一个只收消息的窗口上，不需要额外权限。
/// 录制新快捷键时先 Suspend，否则当前快捷键会直接开始，按键也进不了录制。
/// </summary>
public static class HotKey
{
    public const int Alt = 0x0001;
    public const int Control = 0x0002;
    public const int Shift = 0x0004;
    public const int Win = 0x0008;
    private const int NoRepeat = 0x4000;
    private const int WmHotKey = 0x0312;
    private const int Id = 0x796B;
    private const int CommaKey = 0xBC;

    public const int DefaultKeyCode = 0x59;
    public const int DefaultModifiers = Control | Alt;

    private static HwndSource? _source;
    private static bool _registered;
    private static int _keyCode = DefaultKeyCode;
    private static int _modifiers = DefaultModifiers;
    private static int _attempts;

    public static event Action? Pressed;

    /// <summary>换成新的快捷键。注册失败时恢复原来的键，并返回 false。</summary>
    public static bool Use(int keyCode, int modifiers, bool retry)
    {
        var previousCode = _keyCode;
        var previousModifiers = _modifiers;
        _keyCode = keyCode;
        _modifiers = modifiers;
        _attempts = 0;
        Suspend();
        if (Register(retry)) return true;
        if (retry) return false;
        _keyCode = previousCode;
        _modifiers = previousModifiers;
        Register(false);
        return false;
    }

    public static void Suspend()
    {
        if (!_registered || _source == null) return;
        UnregisterHotKey(_source.Handle, Id);
        _registered = false;
    }

    public static void Resume() => Register(false);

    public static void Remove()
    {
        Suspend();
        _source?.Dispose();
        _source = null;
    }

    public static HotKeyRejection Rejection(int keyCode, int modifiers)
    {
        if (keyCode == CommaKey && modifiers == Control) return HotKeyRejection.Settings;
        if ((modifiers & (Control | Alt | Win)) == 0) return HotKeyRejection.Modifier;
        if (Glyph(keyCode) == null) return HotKeyRejection.Unusable;
        return HotKeyRejection.None;
    }

    public static string Label(int keyCode, int modifiers)
    {
        var parts = new List<string>();
        if ((modifiers & Control) != 0) parts.Add("Ctrl");
        if ((modifiers & Alt) != 0) parts.Add("Alt");
        if ((modifiers & Shift) != 0) parts.Add("Shift");
        if ((modifiers & Win) != 0) parts.Add("Win");
        parts.Add(Glyph(keyCode) ?? "");
        return string.Join("+", parts);
    }

    /// <summary>修饰键本身不能当主键。</summary>
    public static bool IsModifierKey(int keyCode) =>
        keyCode is 0x10 or 0x11 or 0x12 or 0x5B or 0x5C or 0xA0 or 0xA1 or 0xA2 or 0xA3 or 0xA4 or 0xA5 or 0x14;

    private static bool Register(bool retry)
    {
        if (_registered) return true;
        var source = EnsureSource();
        if (RegisterHotKey(source.Handle, Id, _modifiers | NoRepeat, _keyCode))
        {
            _registered = true;
            return true;
        }
        if (!retry) return false;
        _attempts += 1;
        if (_attempts >= 8) return false;
        var timer = new DispatcherTimer { Interval = TimeSpan.FromSeconds(0.4) };
        timer.Tick += (_, _) =>
        {
            timer.Stop();
            Register(true);
        };
        timer.Start();
        return false;
    }

    private static HwndSource EnsureSource()
    {
        if (_source != null) return _source;
        var parameters = new HwndSourceParameters("YikouHotKey") { ParentWindow = new IntPtr(-3), WindowStyle = 0 };
        _source = new HwndSource(parameters);
        _source.AddHook(Hook);
        return _source;
    }

    private static IntPtr Hook(IntPtr hwnd, int message, IntPtr wParam, IntPtr lParam, ref bool handled)
    {
        if (message == WmHotKey && wParam.ToInt32() == Id)
        {
            handled = true;
            Pressed?.Invoke();
        }
        return IntPtr.Zero;
    }

    private static string? Glyph(int keyCode)
    {
        if (keyCode is >= 0x41 and <= 0x5A or >= 0x30 and <= 0x39) return ((char)keyCode).ToString();
        if (keyCode is >= 0x70 and <= 0x7B) return $"F{keyCode - 0x6F}";
        return keyCode switch
        {
            0x20 => Lang.S("空格", "Space"),
            0x0D => "Enter",
            0x09 => "Tab",
            0x08 => "Backspace",
            0x2E => "Delete",
            0x25 => "←",
            0x26 => "↑",
            0x27 => "→",
            0x28 => "↓",
            0xBA => ";",
            0xBB => "=",
            0xBC => ",",
            0xBD => "-",
            0xBE => ".",
            0xBF => "/",
            0xC0 => "`",
            0xDB => "[",
            0xDC => "\\",
            0xDD => "]",
            0xDE => "'",
            _ => null,
        };
    }

    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool RegisterHotKey(IntPtr hWnd, int id, int fsModifiers, int vk);

    [DllImport("user32.dll", SetLastError = true)]
    private static extern bool UnregisterHotKey(IntPtr hWnd, int id);
}
