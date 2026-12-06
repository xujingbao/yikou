using System;
using System.Drawing;
using System.Windows;
using Forms = System.Windows.Forms;
using Yikou.Core;
using Yikou.Views;

namespace Yikou;

/// <summary>任务栏通知区域的图标。左键弹出菜单，右键是简短的开始、设置、退出。提示文字是阶段：一口 / 吸气 / 呼气。</summary>
public sealed class Tray : IDisposable
{
    private readonly BreathModel _model = BreathModel.Shared;
    private readonly Forms.NotifyIcon _icon;
    private readonly Forms.ToolStripMenuItem _start;
    private readonly Forms.ToolStripMenuItem _settings;
    private readonly Forms.ToolStripMenuItem _quit;
    private readonly MenuWindow _menu = new();

    public Tray(Action quit)
    {
        _start = new Forms.ToolStripMenuItem("", null, (_, _) => _model.Toggle());
        _settings = new Forms.ToolStripMenuItem("", null, (_, _) => SettingsWindow.Open());
        _quit = new Forms.ToolStripMenuItem("", null, (_, _) => quit());
        var strip = new Forms.ContextMenuStrip();
        strip.Items.AddRange(new Forms.ToolStripItem[] { _start, _settings, new Forms.ToolStripSeparator(), _quit });
        _icon = new Forms.NotifyIcon
        {
            Icon = LoadIcon(),
            ContextMenuStrip = strip,
            Visible = true,
        };
        _icon.MouseClick += (_, e) =>
        {
            if (e.Button == Forms.MouseButtons.Left) _menu.Toggle();
        };
        _model.Changed += Refresh;
        Refresh();
    }

    public void Dispose()
    {
        _model.Changed -= Refresh;
        _icon.Visible = false;
        _icon.Dispose();
    }

    private void Refresh()
    {
        _icon.Text = _model.Step switch
        {
            BreathStep.Inhale => Lang.S("吸气", "Inhale"),
            BreathStep.Exhale => Lang.S("呼气", "Exhale"),
            _ => Lang.S("一口", "Yikou"),
        };
        _start.Text = _model.Running ? Lang.S("结束", "End") : Lang.S("开始", "Start");
        _start.ShortcutKeyDisplayString = _model.HotKeyLabel;
        _settings.Text = Lang.S("设置", "Settings");
        _quit.Text = Lang.S("退出", "Quit");
    }

    private static Icon LoadIcon()
    {
        var resource = Application.GetResourceStream(new Uri("pack://application:,,,/Assets/Yikou.ico"));
        if (resource == null) return SystemIcons.Application;
        using var stream = resource.Stream;
        return new Icon(stream, Forms.SystemInformation.SmallIconSize);
    }
}
