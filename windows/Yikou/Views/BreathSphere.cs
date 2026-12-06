using System;
using System.Globalization;
using System.Windows;
using System.Windows.Media;
using Yikou.Core;

namespace Yikou.Views;

/// <summary>
/// 呼吸的粒子。无序散开、收回，缓入缓出，粒子之间有延迟。游动跟绝对时间走，换气前轻轻收到端点。
/// 设计尺寸是 228，放到别的尺寸时整体缩放。Autonomous 为真时自己按 4/6 呼吸（关于页的 BreathMark）。
/// </summary>
public sealed class BreathSphere : FrameworkElement
{
    private const double Design = 228;
    private static readonly Particle[] Particles = MakeParticles();
    private static readonly Typeface WordFace = new(new FontFamily("Segoe UI Variable Display, Microsoft YaHei UI, Segoe UI"), FontStyles.Normal, FontWeights.Medium, FontStretches.Normal);

    public BreathSkin Skin { get; set; } = BreathSkin.Teal;

    public double Started { get; set; }

    public double Duration { get; set; } = BreathModel.InhaleSeconds;

    public bool Inhaling { get; set; } = true;

    public string Word { get; set; } = "";

    public bool Autonomous { get; set; }

    public BreathSphere()
    {
        Loaded += (_, _) => CompositionTarget.Rendering += Tick;
        Unloaded += (_, _) => CompositionTarget.Rendering -= Tick;
    }

    private void Tick(object? sender, EventArgs e)
    {
        if (IsVisible) InvalidateVisual();
    }

    protected override void OnRender(DrawingContext graphics)
    {
        var side = Math.Min(ActualWidth, ActualHeight);
        if (side <= 0) return;
        var clock = BreathModel.Now;
        var sample = Autonomous ? SelfSample(clock) : Sample(clock, Started, Duration, Inhaling);
        var scale = side / Design;
        graphics.PushTransform(new TranslateTransform((ActualWidth - side) / 2, (ActualHeight - side) / 2));
        graphics.PushTransform(new ScaleTransform(scale, scale));
        Draw(graphics, sample, clock);
        if (!string.IsNullOrEmpty(Word)) DrawWord(graphics, sample);
        graphics.Pop();
        graphics.Pop();
    }

    private readonly record struct Moment(double Elapsed, double Span, double Fill, bool Inhaling);

    private readonly record struct Particle(double Angle, double Base, double Size, double Lag, double Tone, double Alpha, double Seed);

    /// <summary>慢起、中段展开、到顶停住。吸气和呼气都走这条曲线。</summary>
    private static double Ease(double t) => 0.5 - 0.5 * Math.Cos(Math.Clamp(t, 0, 1) * Math.PI);

    private static Moment Sample(double now, double started, double duration, bool inhaling)
    {
        var elapsed = Math.Max(0, now - started);
        var span = Math.Max(duration, 0.01);
        var shaped = Ease(Math.Min(1, elapsed / span));
        return new Moment(elapsed, span, inhaling ? shaped : 1 - shaped, inhaling);
    }

    private static Moment SelfSample(double now)
    {
        const double cycle = BreathModel.InhaleSeconds + BreathModel.ExhaleSeconds;
        var into = now % cycle;
        var breathingIn = into < BreathModel.InhaleSeconds;
        var local = breathingIn ? into : into - BreathModel.InhaleSeconds;
        return Sample(now, now - local, breathingIn ? BreathModel.InhaleSeconds : BreathModel.ExhaleSeconds, breathingIn);
    }

    private static double Fill(Moment sample, double lag)
    {
        var shaped = Ease(Math.Min(1, Math.Max(0, sample.Elapsed - lag) / sample.Span));
        var value = sample.Inhaling ? shaped : 1 - shaped;
        var remain = sample.Span - sample.Elapsed;
        const double settle = 0.55;
        if (remain >= settle) return value;
        var end = sample.Inhaling ? 1.0 : 0.0;
        return value + (end - value) * Ease((settle - remain) / settle);
    }

    private void Draw(DrawingContext graphics, Moment sample, double clock)
    {
        var center = new Point(Design / 2, Design / 2);
        var glow = Skins.Glow(Skin);
        var deep = Skins.Deep(Skin);
        var light = Skins.Light(Skin);
        var field = Lerp(72, 116, sample.Fill);
        var halo = new RadialGradientBrush
        {
            Center = center,
            GradientOrigin = center,
            RadiusX = field,
            RadiusY = field,
            MappingMode = BrushMappingMode.Absolute,
        };
        halo.GradientStops.Add(new GradientStop(Skins.WithAlpha(glow, 0.16 + 0.34 * sample.Fill), 4 / field));
        halo.GradientStops.Add(new GradientStop(Skins.WithAlpha(glow, 0), 1));
        halo.Freeze();
        graphics.DrawEllipse(halo, null, center, field, field);

        foreach (var particle in Particles)
        {
            var own = Fill(sample, particle.Lag);
            var rate = 0.28 + particle.Seed / 24 * 0.62;
            var breathe = Lerp(0.46, 1, own);
            var radial = 1 + 0.055 * Math.Sin(clock * rate + particle.Seed * 0.37);
            var reach = particle.Base * 104 * breathe * radial;
            var angle = particle.Angle + Math.Sin(clock * rate * 0.55 + particle.Seed) * 0.22;
            var drift = Math.Sin(clock * rate + particle.Seed) * 6.5;
            var driftY = Math.Cos(clock * rate * 0.83 + particle.Seed * 1.15) * 6.5;
            var point = new Point(center.X + Math.Cos(angle) * reach + drift, center.Y + Math.Sin(angle) * reach + driftY);
            var delta = Math.Abs(particle.Base - sample.Fill);
            var near = Math.Exp(-(delta * delta) / 0.10);
            var pocket = Smooth(reach / 36);
            var twinkle = 0.78 + 0.22 * Math.Sin(clock * rate * 1.15 + particle.Seed * 0.8);
            var alpha = particle.Alpha * (0.36 + 0.64 * near) * (0.42 + 0.58 * pocket) * twinkle;
            var pulse = 0.94 + 0.06 * Math.Sin(clock * rate * 1.3 + particle.Seed);
            var radius = particle.Size * Lerp(0.78, 1.28, own) * pulse / 2;
            var brush = new SolidColorBrush(Skins.Mix(deep, light, particle.Tone, alpha));
            brush.Freeze();
            graphics.DrawEllipse(brush, null, point, radius, radius);
        }
    }

    /// <summary>「吸气」「呼气」是白色，不跟着圆缩放，外面一圈随吸满变亮的光。</summary>
    private void DrawWord(DrawingContext graphics, Moment sample)
    {
        var dpi = VisualTreeHelper.GetDpi(this).PixelsPerDip;
        var glow = Skins.Glow(Skin);
        var spread = 1 + 2.5 * sample.Fill;
        var shadow = Skins.WithAlpha(glow, (0.45 + 0.45 * sample.Fill) * 0.35);
        var halo = Text(shadow, dpi);
        var origin = new Point((Design - halo.Width) / 2, (Design - halo.Height) / 2);
        for (var step = 0; step < 8; step++)
        {
            var angle = step * Math.PI / 4;
            graphics.DrawText(halo, new Point(origin.X + Math.Cos(angle) * spread, origin.Y + Math.Sin(angle) * spread));
        }
        graphics.DrawText(Text(Colors.White, dpi), origin);
    }

    private FormattedText Text(Color color, double dpi)
    {
        var brush = new SolidColorBrush(color);
        brush.Freeze();
        return new FormattedText(Word, CultureInfo.CurrentUICulture, FlowDirection.LeftToRight, WordFace, 18, brush, dpi);
    }

    private static Particle[] MakeParticles()
    {
        ulong state = 0xA17E_3C2D_C0FF;
        double Unit()
        {
            state = unchecked(state * 6364136223846793005UL + 1);
            return (double)(state >> 33) / (1UL << 31);
        }
        var items = new Particle[320];
        for (var index = 0; index < items.Length; index++)
        {
            var dust = index >= 220;
            var lobe = (int)(Unit() * 5);
            var angle = dust ? Unit() * 2 * Math.PI : lobe * 1.31 + 0.4 + (Unit() - 0.5) * 1.45;
            var reach = dust ? Math.Sqrt(Unit()) : Math.Min(1, Math.Max(0.05, 0.18 + Unit() * 0.78));
            var size = dust ? 0.7 + Unit() * 1.2 : 1.5 + Unit() * Unit() * 4.6;
            var lag = Unit() * 0.62;
            var tone = 0.28 + Unit() * 0.72;
            var alpha = dust ? 0.4 + Unit() * 0.45 : 0.32 + Unit() * 0.58;
            var seed = Unit() * 24;
            items[index] = new Particle(angle, reach, size, lag, tone, alpha, seed);
        }
        return items;
    }

    private static double Lerp(double from, double to, double t) => from + (to - from) * t;

    private static double Smooth(double t)
    {
        var x = Math.Clamp(t, 0, 1);
        return x * x * (3 - 2 * x);
    }
}
