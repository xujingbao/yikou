using System;
using System.ComponentModel;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;
using Yikou.Core;

namespace Yikou.Views;

/// <summary>点托盘图标弹出的菜单。中间是大号「开始」，下面是开始快捷键和设置，底部左侧设置、右侧退出。</summary>
public partial class MenuWindow : Window
{
    private readonly BreathModel _model = BreathModel.Shared;
    private readonly UpdateCenter _updates = UpdateCenter.Shared;
    private DateTime _hiddenAt = DateTime.MinValue;

    public MenuWindow()
    {
        InitializeComponent();
        _model.Changed += Refresh;
        _updates.PropertyChanged += OnUpdateChanged;
        Deactivated += (_, _) => Dismiss();
        PreviewKeyDown += OnKey;
        Refresh();
    }

    /// <summary>在托盘附近弹出。刚因失焦关掉时再点一次图标，就是关掉，不再弹出。</summary>
    public void Toggle()
    {
        if (IsVisible || (DateTime.Now - _hiddenAt).TotalMilliseconds < 300)
        {
            Dismiss();
            return;
        }
        Refresh();
        Opacity = 0;
        Show();
        UpdateLayout();
        Place();
        Opacity = 1;
        Activate();
    }

    public void Refresh()
    {
        var dark = Themes.IsDark(_model.Theme);
        var glow = Skins.Glow(_model.Skin);
        Frame.Background = new SolidColorBrush(dark ? Color.FromRgb(0x2B, 0x2B, 0x2E) : Color.FromRgb(0xF7, 0xF7, 0xF8));
        Frame.BorderBrush = new SolidColorBrush(dark ? Color.FromArgb(0x40, 0xFF, 0xFF, 0xFF) : Color.FromArgb(0x26, 0, 0, 0));
        Foreground = new SolidColorBrush(dark ? Colors.White : Color.FromRgb(0x1C, 0x1C, 0x1E));
        StatusCard.Background = new SolidColorBrush(Skins.WithAlpha(glow, 0.09));
        TitleText.Text = Lang.S("一口", "Yikou");
        SubtitleText.Text = _model.Step switch
        {
            BreathStep.Inhale => Lang.S("吸气", "Inhale"),
            BreathStep.Exhale => Lang.S("呼气", "Exhale"),
            BreathStep.Done => Lang.S("好了", "Done"),
            _ => Lang.S("跟着呼吸一分钟", "Breathe for one minute"),
        };
        ToggleButton.Content = _model.Running ? Lang.S("结束", "End") : Lang.S("开始", "Start");
        ToggleButton.Background = new SolidColorBrush(glow);
        StartHint.Text = Lang.S($"{_model.HotKeyLabel} 开始", $"{_model.HotKeyLabel} start");
        SettingsHint.Text = Lang.S("Ctrl+, 设置", "Ctrl+, Settings");
        SettingsButton.Content = Lang.S("设置", "Settings");
        QuitButton.Content = Lang.S("退出", "Quit");
        QuitButton.Foreground = Foreground;
        var available = _updates.State == UpdateState.Available;
        UpdateButton.Visibility = available ? Visibility.Visible : Visibility.Collapsed;
        UpdateButton.Content = Lang.S($"有新版本 {_updates.LatestVersion}", $"Version {_updates.LatestVersion} is available");
    }

    protected override void OnClosing(CancelEventArgs e)
    {
        if (BreathPanel.Quitting) return;
        e.Cancel = true;
        Dismiss();
    }

    private void Dismiss()
    {
        if (!IsVisible) return;
        Hide();
        _hiddenAt = DateTime.Now;
    }

    private void Place()
    {
        var area = SystemParameters.WorkArea;
        var dpi = VisualTreeHelper.GetDpi(this);
        var cursor = System.Windows.Forms.Cursor.Position;
        var x = cursor.X / dpi.DpiScaleX;
        var y = cursor.Y / dpi.DpiScaleY;
        Left = Math.Clamp(x - ActualWidth / 2, area.Left + 8, Math.Max(area.Left + 8, area.Right - ActualWidth - 8));
        Top = y > area.Top + area.Height / 2 ? area.Bottom - ActualHeight - 8 : area.Top + 8;
    }

    private void OnUpdateChanged(object? sender, PropertyChangedEventArgs e) => Dispatcher.Invoke(Refresh);

    private void OnKey(object sender, KeyEventArgs e)
    {
        if (e.Key == Key.Escape)
        {
            Dismiss();
            e.Handled = true;
        }
        else if (e.Key == Key.OemComma && Keyboard.Modifiers == ModifierKeys.Control)
        {
            OnSettings(this, e);
            e.Handled = true;
        }
    }

    private void OnToggle(object sender, RoutedEventArgs e)
    {
        Dismiss();
        _model.Toggle();
    }

    private void OnUpdate(object sender, RoutedEventArgs e) => _updates.OpenDownload();

    private void OnSettings(object sender, RoutedEventArgs e)
    {
        Dismiss();
        SettingsWindow.Open();
    }

    private void OnQuit(object sender, RoutedEventArgs e) => ((App)Application.Current).Quit();
}
