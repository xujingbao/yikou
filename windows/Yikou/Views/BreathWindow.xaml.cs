using System;
using System.ComponentModel;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;
using Yikou.Core;

namespace Yikou.Views;

/// <summary>呼吸窗口。置顶、可关闭，不能最小化或缩放。Esc 只在窗口激活时结束。</summary>
public partial class BreathWindow : Window
{
    private readonly BreathModel _model = BreathModel.Shared;
    private bool _syncing;

    public BreathWindow()
    {
        InitializeComponent();
        _model.Changed += Refresh;
        PreviewKeyDown += OnKey;
        Refresh();
    }

    public void Refresh()
    {
        _syncing = true;
        Title = Lang.S("一口", "Yikou");
        var running = _model.Running;
        Sphere.Visibility = running ? Visibility.Visible : Visibility.Collapsed;
        IdlePanel.Visibility = running ? Visibility.Collapsed : Visibility.Visible;
        Sphere.Skin = _model.Skin;
        Sphere.Started = _model.PhaseBegan;
        Sphere.Duration = _model.PhaseDuration;
        Sphere.Inhaling = _model.Step == BreathStep.Inhale;
        Sphere.Word = _model.Step == BreathStep.Inhale ? Lang.S("吸气", "Inhale") : Lang.S("呼气", "Exhale");
        var done = _model.Step == BreathStep.Done;
        IdleTitle.Text = done ? Lang.S("好了", "Done") : Lang.S("一口", "Yikou");
        IdleSubtitle.Text = done ? Lang.S("这一分钟到了。", "That minute is done.") : Lang.S("跟着呼吸一分钟。", "Breathe for one minute.");
        ToggleButton.Content = running ? Lang.S("结束", "End") : Lang.S("开始", "Start");
        ToggleButton.Background = new SolidColorBrush(Skins.Glow(_model.Skin));
        EscHint.Text = running ? Lang.S("Esc 结束", "Esc to end") : "";
        SoundBox.Content = Lang.S("提示音", "Sound");
        SoundBox.IsChecked = _model.SoundOn;
        _syncing = false;
    }

    protected override void OnClosing(CancelEventArgs e)
    {
        if (BreathPanel.Quitting) return;
        e.Cancel = true;
        _model.Halt();
        Hide();
    }

    protected override void OnClosed(EventArgs e)
    {
        _model.Changed -= Refresh;
        base.OnClosed(e);
    }

    private void OnKey(object sender, KeyEventArgs e)
    {
        if (e.Key != Key.Escape) return;
        e.Handled = true;
        _model.Stop();
    }

    private void OnToggle(object sender, RoutedEventArgs e) => _model.Toggle();

    private void OnSoundChanged(object sender, RoutedEventArgs e)
    {
        if (_syncing) return;
        _model.SoundOn = SoundBox.IsChecked == true;
    }
}

/// <summary>呼吸窗口只有一个，按需创建，关掉时只是藏起来。</summary>
public static class BreathPanel
{
    private static BreathWindow? _window;

    public static bool Quitting { get; set; }

    public static void Show()
    {
        _window ??= new BreathWindow();
        if (!_window.IsVisible) _window.Show();
        if (_window.WindowState == WindowState.Minimized) _window.WindowState = WindowState.Normal;
        _window.Activate();
    }

    public static void Hide() => _window?.Hide();
}
