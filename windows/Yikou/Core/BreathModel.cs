using System;
using System.Diagnostics;
using System.Threading;
using System.Threading.Tasks;
using Yikou.Views;

namespace Yikou.Core;

public enum BreathStep
{
    Idle,
    Inhale,
    Exhale,
    Done,
}

/// <summary>
/// 一口的状态。节奏固定：吸 4 秒，呼 6 秒，六次。不计数，也不评分。
/// 六次做完显示「好了」约 1.2 秒再关掉。Esc、结束、关窗口走 Stop，不出现「好了」。
/// </summary>
public sealed class BreathModel
{
    public const double InhaleSeconds = 4;
    public const double ExhaleSeconds = 6;
    public const int Cycles = 6;

    private static readonly Stopwatch Clock = Stopwatch.StartNew();
    private readonly Prefs _prefs = Prefs.Load();
    private CancellationTokenSource? _run;

    public static BreathModel Shared { get; } = new();

    /// <summary>任何状态或设置变化后触发，界面据此刷新。</summary>
    public event Action? Changed;

    public BreathStep Step { get; private set; } = BreathStep.Idle;

    public double PhaseDuration { get; private set; } = InhaleSeconds;

    public double PhaseBegan { get; private set; }

    public ThemeChoice Theme { get; private set; }

    public BreathSkin Skin { get; private set; }

    public int HotKeyCode { get; private set; } = HotKey.DefaultKeyCode;

    public int HotKeyModifiers { get; private set; } = HotKey.DefaultModifiers;

    public HotKeyRejection HotKeyRejection { get; set; }

    public string? LaunchAtLoginMessage { get; private set; }

    public bool Running => Step is BreathStep.Inhale or BreathStep.Exhale;

    public bool SoundOn
    {
        get => _prefs.SoundOn;
        set
        {
            if (_prefs.SoundOn == value) return;
            _prefs.SoundOn = value;
            _prefs.Save();
            Notify();
        }
    }

    public LanguageChoice Language
    {
        get => Lang.Choice;
        set
        {
            if (Lang.Choice == value) return;
            Lang.Choice = value;
            _prefs.Language = Lang.Store(value);
            _prefs.Save();
            Notify();
        }
    }

    public string HotKeyLabel => HotKey.Label(HotKeyCode, HotKeyModifiers);

    public string? HotKeyMessage => HotKeyRejection switch
    {
        HotKeyRejection.Settings => Lang.S("Ctrl+, 是设置的。", "Ctrl+, opens Settings."),
        HotKeyRejection.Modifier => Lang.S("需要带上 Ctrl、Alt 或 Win。", "Include Ctrl, Alt, or Win."),
        HotKeyRejection.Unusable => Lang.S("这个键不能用作快捷键。", "This key can’t be a shortcut."),
        HotKeyRejection.Taken => Lang.S("这个快捷键被占用了。", "That shortcut is already used."),
        _ => null,
    };

    /// <summary>单调时钟，秒。粒子游动跟着它走。</summary>
    public static double Now => Clock.Elapsed.TotalSeconds;

    private BreathModel()
    {
        Lang.Choice = Lang.Parse(_prefs.Language);
        Theme = Themes.Parse(_prefs.Theme);
        Skin = Skins.Parse(_prefs.Skin);
        if (_prefs.HotKeyCode is int code && _prefs.HotKeyModifiers is int modifiers
            && HotKey.Rejection(code, modifiers) == HotKeyRejection.None)
        {
            HotKeyCode = code;
            HotKeyModifiers = modifiers;
        }
    }

    public void SetTheme(ThemeChoice theme)
    {
        if (Theme == theme) return;
        Theme = theme;
        _prefs.Theme = Themes.Store(theme);
        _prefs.Save();
        Themes.Apply(theme);
        Notify();
    }

    public void SetSkin(BreathSkin skin)
    {
        if (Skin == skin) return;
        Skin = skin;
        _prefs.Skin = Skins.Store(skin);
        _prefs.Save();
        Notify();
    }

    public bool SetShortcut(int keyCode, int modifiers)
    {
        var rejection = HotKey.Rejection(keyCode, modifiers);
        if (rejection != HotKeyRejection.None)
        {
            HotKeyRejection = rejection;
            Notify();
            return false;
        }
        if (!HotKey.Use(keyCode, modifiers, false))
        {
            HotKeyRejection = HotKeyRejection.Taken;
            Notify();
            return false;
        }
        HotKeyCode = keyCode;
        HotKeyModifiers = modifiers;
        _prefs.HotKeyCode = keyCode;
        _prefs.HotKeyModifiers = modifiers;
        _prefs.Save();
        HotKeyRejection = HotKeyRejection.None;
        Notify();
        return true;
    }

    public void SetLaunchAtLogin(bool enabled)
    {
        LaunchAtLoginMessage = LoginItem.Set(enabled)
            ? null
            : Lang.S("没能更新登录启动。", "The startup setting could not be changed.");
        Notify();
    }

    public void Toggle()
    {
        if (Running) Stop();
        else Start();
    }

    /// <summary>立刻开始。正在吸气或呼气时只把窗口带到前面，不重来。</summary>
    public void BeginQuick()
    {
        if (Running)
        {
            BreathPanel.Show();
            return;
        }
        Start();
    }

    public void Start()
    {
        _run?.Cancel();
        _run = new CancellationTokenSource();
        _ = Run(_run.Token);
    }

    public void Stop()
    {
        Halt();
        BreathPanel.Hide();
    }

    public void Halt()
    {
        _run?.Cancel();
        _run = null;
        Step = BreathStep.Idle;
        Notify();
    }

    private async Task Run(CancellationToken token)
    {
        BreathPanel.Show();
        for (var cycle = 0; cycle < Cycles; cycle++)
        {
            Begin(BreathStep.Inhale, InhaleSeconds, true);
            if (!await Sleep(InhaleSeconds, token)) return;
            Begin(BreathStep.Exhale, ExhaleSeconds, false);
            if (!await Sleep(ExhaleSeconds, token)) return;
        }
        Step = BreathStep.Done;
        Notify();
        if (!await Sleep(1.2, token)) return;
        Step = BreathStep.Idle;
        Notify();
        BreathPanel.Hide();
    }

    private void Begin(BreathStep step, double seconds, bool high)
    {
        PhaseBegan = Now;
        PhaseDuration = seconds;
        Step = step;
        if (SoundOn) Chime.Play(high);
        Notify();
    }

    private static async Task<bool> Sleep(double seconds, CancellationToken token)
    {
        try
        {
            await Task.Delay(TimeSpan.FromSeconds(seconds), token);
            return !token.IsCancellationRequested;
        }
        catch (TaskCanceledException)
        {
            return false;
        }
    }

    private void Notify() => Changed?.Invoke();
}
