using System.ComponentModel;
using System.Windows;
using System.Windows.Controls;
using Yikou.Core;

namespace Yikou.Views;

/// <summary>关于页。顶部是自己按 4/6 呼吸的圆，下面是版本、检查更新和滚动的意义。</summary>
public partial class AboutPage : UserControl
{
    private static readonly string[] ChineseMeaning =
    {
        "《庄子》里写着吐故纳新：把浊气吐出去，把清气纳进来。《素问》说「肺者，气之本」。气匀了，心才静得下来。",
        "这一口呼得比吸得长，是把气慢慢放掉，不是较劲。不计数，也不评分。做完就好。",
        "AI 把事情做快了，核对、选择和切换却堆回来，人越用越停不下来，注意力碎掉，气也乱了。这一口呼吸，是把气慢慢放回去。",
    };

    private static readonly string[] EnglishMeaning =
    {
        "The Zhuangzi writes of breathing out the stale and drawing in the fresh. The Suwen says the lung is the root of qi. When the breath is even, the mind can be still.",
        "This exhale is longer than the inhale. It lets the breath out slowly. There is no count and no score. When it is done, it is done.",
        "AI made the work faster. Checking, choosing, and switching piled back up, and it got harder to stop. Attention came apart, and the breath with it. This breath puts it back.",
    };

    private readonly BreathModel _model = BreathModel.Shared;
    private readonly UpdateCenter _updates = UpdateCenter.Shared;
    private bool _chinese = Lang.Chinese;

    public AboutPage()
    {
        InitializeComponent();
        _model.Changed += Refresh;
        _updates.PropertyChanged += OnUpdateChanged;
        Refresh();
    }

    /// <summary>每次进入关于页，文字从滚动区中间重新开始。</summary>
    public void Enter()
    {
        _chinese = Lang.Chinese;
        Lines.Restart(_chinese ? ChineseMeaning : EnglishMeaning);
        Refresh();
    }

    private void Refresh()
    {
        Mark.Skin = _model.Skin;
        NameText.Text = Lang.S("一口", "Yikou");
        VersionText.Text = Lang.S($"版本 {UpdateCenter.CurrentVersion}", $"Version {UpdateCenter.CurrentVersion}");
        TaglineText.Text = Lang.S("跟着呼吸一分钟。", "Breathe for one minute.");
        if (_chinese != Lang.Chinese) Enter();
        Lines.Relayout();
        var state = _updates.State;
        CheckButton.Content = state == UpdateState.Checking ? Lang.S("正在检查…", "Checking…") : Lang.S("检查更新", "Check for Updates");
        CheckButton.IsEnabled = state != UpdateState.Checking;
        DownloadButton.Visibility = state == UpdateState.Available ? Visibility.Visible : Visibility.Collapsed;
        DownloadButton.Content = Lang.S($"下载 {_updates.LatestVersion}", $"Download {_updates.LatestVersion}");
        string? note = state switch
        {
            UpdateState.Current => Lang.S("已是最新版本。", "This is the latest version."),
            UpdateState.Available => Lang.S($"有新版本 {_updates.LatestVersion}。", $"Version {_updates.LatestVersion} is available."),
            UpdateState.Failed => Lang.S("没能连上。", "Couldn't connect."),
            _ => null,
        };
        UpdateNote.Text = note ?? "";
        UpdateNote.Visibility = note == null ? Visibility.Collapsed : Visibility.Visible;
    }

    private void OnUpdateChanged(object? sender, PropertyChangedEventArgs e) => Dispatcher.Invoke(Refresh);

    private void OnCheck(object sender, RoutedEventArgs e) => _updates.Check(true);

    private void OnDownload(object sender, RoutedEventArgs e) => _updates.OpenDownload();
}
