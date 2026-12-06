using System;
using System.ComponentModel;
using System.Diagnostics;
using System.Linq;
using System.Net.Http;
using System.Reflection;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Threading.Tasks;

namespace Yikou.Core;

public enum UpdateState
{
    Idle,
    Checking,
    Current,
    Available,
    Failed,
}

/// <summary>
/// 检查更新：读本站的 version-windows.json，字段是 version 和 url。
/// 启动时静默查一次，失败不提示。关于页可手动检查。
/// </summary>
public sealed class UpdateCenter : INotifyPropertyChanged
{
    private const string Feed = "https://uecstudio.com/yikou/version-windows.json";
    private static readonly HttpClient Client = CreateClient();

    public static UpdateCenter Shared { get; } = new();

    public event PropertyChangedEventHandler? PropertyChanged;

    public UpdateState State { get; private set; } = UpdateState.Idle;

    public string? LatestVersion { get; private set; }

    public string? DownloadUrl { get; private set; }

    public static string CurrentVersion
    {
        get
        {
            var version = Assembly.GetEntryAssembly()?.GetName().Version;
            return version == null ? "0.1.0" : $"{version.Major}.{version.Minor}.{Math.Max(0, version.Build)}";
        }
    }

    public async void Check(bool reportFailure)
    {
        if (State == UpdateState.Checking) return;
        var previous = State;
        SetState(UpdateState.Checking);
        var next = await Fetch();
        if (next == UpdateState.Failed && !reportFailure)
        {
            SetState(previous);
            return;
        }
        SetState(next);
    }

    public void OpenDownload()
    {
        if (DownloadUrl == null) return;
        Process.Start(new ProcessStartInfo(DownloadUrl) { UseShellExecute = true });
    }

    public static bool IsNewer(string latest, string current)
    {
        var next = Parts(latest);
        var now = Parts(current);
        var count = Math.Max(next.Length, now.Length);
        for (var index = 0; index < count; index++)
        {
            var left = index < next.Length ? next[index] : 0;
            var right = index < now.Length ? now[index] : 0;
            if (left != right) return left > right;
        }
        return false;
    }

    private async Task<UpdateState> Fetch()
    {
        try
        {
            var body = await Client.GetStringAsync(Feed);
            var note = JsonSerializer.Deserialize<ReleaseNote>(body);
            if (note?.Version == null || !Uri.TryCreate(note.Url, UriKind.Absolute, out var url) || url.Scheme != Uri.UriSchemeHttps)
            {
                return UpdateState.Failed;
            }
            if (!IsNewer(note.Version, CurrentVersion)) return UpdateState.Current;
            LatestVersion = note.Version;
            DownloadUrl = url.ToString();
            return UpdateState.Available;
        }
        catch (Exception error) when (error is HttpRequestException or TaskCanceledException or JsonException)
        {
            return UpdateState.Failed;
        }
    }

    private void SetState(UpdateState state)
    {
        State = state;
        PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nameof(State)));
    }

    private static int[] Parts(string version) =>
        version.Split('.').Select(part => int.TryParse(part, out var value) ? value : 0).ToArray();

    private static HttpClient CreateClient()
    {
        var client = new HttpClient { Timeout = TimeSpan.FromSeconds(8) };
        client.DefaultRequestHeaders.UserAgent.ParseAdd("Yikou");
        client.DefaultRequestHeaders.CacheControl = new System.Net.Http.Headers.CacheControlHeaderValue { NoCache = true };
        return client;
    }

    private sealed class ReleaseNote
    {
        [JsonPropertyName("version")]
        public string? Version { get; set; }

        [JsonPropertyName("url")]
        public string? Url { get; set; }
    }
}
