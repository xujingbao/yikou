using System;
using System.ComponentModel;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Shapes;
using Yikou.Core;

namespace Yikou.Views;

/// <summary>设置窗口，用标签分开「设置」和「关于」。节奏不进设置。</summary>
public partial class SettingsWindow : Window
{
    private static SettingsWindow? _shared;
    private readonly BreathModel _model = BreathModel.Shared;
    private bool _syncing;
    private bool _recording;

    public SettingsWindow()
    {
        InitializeComponent();
        _model.Changed += Refresh;
        PreviewKeyDown += OnKey;
        Deactivated += (_, _) => StopRecording();
        Refresh();
    }

    /// <summary>打开或带到前面。设置窗口只有一个。</summary>
    public static void Open()
    {
        _shared ??= new SettingsWindow();
        if (!_shared.IsVisible) _shared.Show();
        if (_shared.WindowState == WindowState.Minimized) _shared.WindowState = WindowState.Normal;
        _shared.Activate();
    }

    public void Refresh()
    {
        _syncing = true;
        Title = Lang.S("一口设置", "Yikou Settings");
        GeneralTab.Header = Lang.S("设置", "Settings");
        AboutTab.Header = Lang.S("关于", "About");
        var dark = Themes.IsDark(_model.Theme);
        var card = new SolidColorBrush(dark ? Color.FromArgb(0x10, 0xFF, 0xFF, 0xFF) : Color.FromArgb(0xB3, 0xFF, 0xFF, 0xFF));
        var stroke = new SolidColorBrush(dark ? Color.FromArgb(0x18, 0xFF, 0xFF, 0xFF) : Color.FromArgb(0x14, 0, 0, 0));
        foreach (var border in new[] { LookCard, KeyCard, SoundCard, LoginCard })
        {
            border.Background = card;
            border.BorderBrush = stroke;
        }

        LanguageLabel.Text = Lang.S("语言", "Language");
        Fill(LanguageBox, (int)_model.Language, Lang.S("跟随系统", "System"), "中文", "English");
        ThemeLabel.Text = Lang.S("主题", "Theme");
        Fill(ThemeBox, (int)_model.Theme, Lang.S("跟随系统", "System"), Lang.S("亮色", "Light"), Lang.S("暗色", "Dark"));
        SkinLabel.Text = Lang.S("皮肤", "Skin");
        BuildSkins(dark);

        ShortcutLabel.Text = Lang.S("快捷键", "Shortcut");
        ShortcutText.Text = _recording ? Lang.S("请按键", "Press a key") : _model.HotKeyLabel;
        ShortcutButton.Content = _recording ? Lang.S("取消", "Cancel") : Lang.S("更改", "Change");
        ShortcutNote.Text = _model.HotKeyMessage ?? Lang.S("正在进行时再按，不会重来。", "Pressing again during a breath does not restart it.");

        SoundBox.Content = Lang.S("提示音", "Sound");
        SoundBox.IsChecked = _model.SoundOn;
        SoundNote.Text = Lang.S("吸气和呼气交换时有一声很轻的提示。", "A very quiet tone marks the turn from inhale to exhale.");

        LoginBox.Content = Lang.S("登录时启动", "Open at login");
        LoginBox.IsChecked = LoginItem.Enabled;
        LoginMessage.Text = _model.LaunchAtLoginMessage ?? "";
        LoginMessage.Visibility = _model.LaunchAtLoginMessage == null ? Visibility.Collapsed : Visibility.Visible;
        LoginNote.Text = Lang.S("登录后在任务栏通知区域里等着。", "It waits in the notification area after you sign in.");
        _syncing = false;
    }

    protected override void OnClosing(CancelEventArgs e)
    {
        StopRecording();
        if (BreathPanel.Quitting) return;
        e.Cancel = true;
        Hide();
    }

    private static void Fill(ComboBox box, int selected, params string[] items)
    {
        var same = box.Items.Count == items.Length;
        for (var index = 0; same && index < items.Length; index++)
        {
            same = Equals(box.Items[index], items[index]);
        }
        if (!same)
        {
            box.Items.Clear();
            foreach (var item in items) box.Items.Add(item);
        }
        if (box.SelectedIndex != selected) box.SelectedIndex = selected;
    }

    private void BuildSkins(bool dark)
    {
        SkinRow.Children.Clear();
        var mark = dark ? Brushes.White : Brushes.Black;
        foreach (var skin in Skins.All)
        {
            var dot = new Ellipse { Width = 16, Height = 16, Fill = new SolidColorBrush(Skins.Glow(skin)) };
            var ring = new Border
            {
                Width = 24,
                Height = 24,
                CornerRadius = new CornerRadius(12),
                BorderThickness = new Thickness(1.5),
                BorderBrush = skin == _model.Skin ? mark : Brushes.Transparent,
                Background = Brushes.Transparent,
                Child = dot,
                Margin = new Thickness(4, 0, 0, 0),
                Cursor = Cursors.Hand,
                ToolTip = Skins.Name(skin),
            };
            var chosen = skin;
            ring.MouseLeftButtonUp += (_, _) => _model.SetSkin(chosen);
            SkinRow.Children.Add(ring);
        }
    }

    private void OnTabChanged(object sender, SelectionChangedEventArgs e)
    {
        if (e.Source == Tabs && Tabs.SelectedItem == AboutTab) About.Enter();
    }

    private void OnLanguageChanged(object sender, SelectionChangedEventArgs e)
    {
        if (_syncing || LanguageBox.SelectedIndex < 0) return;
        _model.Language = (LanguageChoice)LanguageBox.SelectedIndex;
        if (Tabs.SelectedItem == AboutTab) About.Enter();
    }

    private void OnThemeChanged(object sender, SelectionChangedEventArgs e)
    {
        if (_syncing || ThemeBox.SelectedIndex < 0) return;
        _model.SetTheme((ThemeChoice)ThemeBox.SelectedIndex);
    }

    private void OnSoundChanged(object sender, RoutedEventArgs e)
    {
        if (_syncing) return;
        _model.SoundOn = SoundBox.IsChecked == true;
    }

    private void OnLoginChanged(object sender, RoutedEventArgs e)
    {
        if (_syncing) return;
        _model.SetLaunchAtLogin(LoginBox.IsChecked == true);
    }

    private void OnRecord(object sender, RoutedEventArgs e)
    {
        if (_recording)
        {
            StopRecording();
            return;
        }
        _recording = true;
        _model.HotKeyRejection = HotKeyRejection.None;
        HotKey.Suspend();
        Refresh();
    }

    private void StopRecording()
    {
        if (!_recording) return;
        _recording = false;
        HotKey.Resume();
        Refresh();
    }

    /// <summary>录制快捷键。Esc 取消。用物理虚拟键码，不受输入法影响。</summary>
    private void OnKey(object sender, KeyEventArgs e)
    {
        if (!_recording) return;
        e.Handled = true;
        var key = e.Key switch
        {
            Key.System => e.SystemKey,
            Key.ImeProcessed => e.ImeProcessedKey,
            _ => e.Key,
        };
        if (key == Key.Escape)
        {
            StopRecording();
            return;
        }
        var code = KeyInterop.VirtualKeyFromKey(key);
        if (e.IsRepeat || HotKey.IsModifierKey(code)) return;
        var modifiers = 0;
        var flags = Keyboard.Modifiers;
        if (flags.HasFlag(ModifierKeys.Control)) modifiers |= HotKey.Control;
        if (flags.HasFlag(ModifierKeys.Alt)) modifiers |= HotKey.Alt;
        if (flags.HasFlag(ModifierKeys.Shift)) modifiers |= HotKey.Shift;
        if (flags.HasFlag(ModifierKeys.Windows)) modifiers |= HotKey.Win;
        if (_model.SetShortcut(code, modifiers))
        {
            _recording = false;
            Refresh();
        }
        else
        {
            HotKey.Suspend();
        }
    }
}
