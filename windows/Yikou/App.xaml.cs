using System.Threading;
using System.Windows;
using Yikou.Core;
using Yikou.Views;

namespace Yikou;

/// <summary>一口的 Windows 版。只在通知区域里，没有主窗口，也不占任务栏。</summary>
public partial class App : Application
{
    private Mutex? _single;
    private Tray? _tray;

    protected override void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);
        _single = new Mutex(true, @"Local\UECStudio.Yikou", out var first);
        if (!first)
        {
            Shutdown();
            return;
        }
        var model = BreathModel.Shared;
        Themes.Apply(model.Theme);
        _tray = new Tray(Quit);
        HotKey.Pressed += model.BeginQuick;
        HotKey.Use(model.HotKeyCode, model.HotKeyModifiers, true);
        UpdateCenter.Shared.Check(false);
    }

    public void Quit()
    {
        BreathPanel.Quitting = true;
        BreathModel.Shared.Halt();
        HotKey.Remove();
        _tray?.Dispose();
        _tray = null;
        Shutdown();
    }

    protected override void OnExit(ExitEventArgs e)
    {
        _tray?.Dispose();
        _single?.Dispose();
        base.OnExit(e);
    }
}
