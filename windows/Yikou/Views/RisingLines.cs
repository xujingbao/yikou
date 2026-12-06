using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Windows;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using Yikou.Core;

namespace Yikou.Views;

/// <summary>
/// 关于页的意义。一句一行，太长就在逗号或冒号处断开，再匀速慢慢上移。
/// 第一行从滚动区中间开始。可以用鼠标上下拖，拖动时停住，松开后从停下的地方继续滚。
/// </summary>
public sealed class RisingLines : FrameworkElement
{
    private const double Spacing = 16;
    private const double Speed = 10;
    private const double Viewport = 156;
    private const double FontSize = 13;
    private static readonly Typeface Face = new(new FontFamily("Segoe UI Variable Text, Microsoft YaHei UI, Segoe UI"), FontStyles.Normal, FontWeights.Normal, FontStretches.Normal);

    private IReadOnlyList<string> _paragraphs = Array.Empty<string>();
    private List<FormattedText> _rows = new();
    private double _layoutWidth = -1;
    private double _blockHeight;
    private double _started = BreathModel.Now;
    private double? _pausedAt;
    private double _dragStart;
    private double _drag;

    public RisingLines()
    {
        Height = Viewport;
        ClipToBounds = true;
        Cursor = Cursors.Hand;
        Loaded += (_, _) => CompositionTarget.Rendering += Tick;
        Unloaded += (_, _) => CompositionTarget.Rendering -= Tick;
    }

    /// <summary>换文字并从头开始。</summary>
    public void Restart(IReadOnlyList<string> paragraphs)
    {
        _paragraphs = paragraphs;
        _layoutWidth = -1;
        _started = BreathModel.Now;
        _pausedAt = null;
        _drag = 0;
        InvalidateVisual();
    }

    /// <summary>颜色变了时重排，不打断滚动。</summary>
    public void Relayout() => _layoutWidth = -1;

    private void Tick(object? sender, EventArgs e)
    {
        if (IsVisible) InvalidateVisual();
    }

    protected override void OnRender(DrawingContext graphics)
    {
        var width = ActualWidth;
        if (width <= 0) return;
        if (Math.Abs(width - _layoutWidth) > 0.5) Layout(width);
        var period = _blockHeight + Spacing;
        var y = Shown(BreathModel.Now, period);
        graphics.DrawRectangle(Brushes.Transparent, null, new Rect(0, 0, width, ActualHeight));
        graphics.PushOpacityMask(Fade());
        DrawColumn(graphics, y);
        DrawColumn(graphics, y + period);
        graphics.Pop();
    }

    protected override void OnMouseLeftButtonDown(MouseButtonEventArgs e)
    {
        CaptureMouse();
        _pausedAt ??= BreathModel.Now;
        _dragStart = e.GetPosition(this).Y;
        e.Handled = true;
    }

    protected override void OnMouseMove(MouseEventArgs e)
    {
        if (!IsMouseCaptured) return;
        _drag = e.GetPosition(this).Y - _dragStart;
    }

    protected override void OnMouseLeftButtonUp(MouseButtonEventArgs e)
    {
        if (!IsMouseCaptured) return;
        ReleaseMouseCapture();
        var period = _blockHeight + Spacing;
        var visual = Shown(BreathModel.Now, period);
        if (period > 1)
        {
            var traveled = -visual % period;
            if (traveled < 0) traveled += period;
            _started = BreathModel.Now - traveled / Speed;
        }
        _pausedAt = null;
        _drag = 0;
    }

    private void DrawColumn(DrawingContext graphics, double top)
    {
        var y = top + Math.Max(0, Viewport / 2 - Spacing) + Spacing;
        foreach (var row in _rows)
        {
            if (y > ActualHeight) break;
            if (y + row.Height >= 0) graphics.DrawText(row, new Point(0, y));
            y += row.Height + Spacing;
        }
    }

    private double Shown(double now, double period) => Wrap(Offset(_pausedAt ?? now, period) + _drag, period);

    private double Offset(double now, double period)
    {
        if (period <= 1) return 0;
        var traveled = Math.Max(0, now - _started) * Speed;
        return -(traveled % period);
    }

    private static double Wrap(double value, double period)
    {
        if (period <= 1) return 0;
        var wrapped = value % period;
        if (wrapped > 0) wrapped -= period;
        return wrapped;
    }

    private static LinearGradientBrush Fade()
    {
        var brush = new LinearGradientBrush { StartPoint = new Point(0, 0), EndPoint = new Point(0, 1) };
        brush.GradientStops.Add(new GradientStop(Colors.Black, 0));
        brush.GradientStops.Add(new GradientStop(Colors.Black, 0.84));
        brush.GradientStops.Add(new GradientStop(Colors.Transparent, 1));
        brush.Freeze();
        return brush;
    }

    private void Layout(double width)
    {
        _layoutWidth = width;
        var limit = Math.Max(120, width * 0.7);
        var lines = _paragraphs.SelectMany(paragraph => Sentences(paragraph).SelectMany(sentence => Split(sentence, limit)));
        _rows = lines.Select(line => Format(line, width)).ToList();
        var rows = _rows.Sum(row => row.Height) + Spacing * Math.Max(0, _rows.Count - 1);
        _blockHeight = Math.Max(0, Viewport / 2 - Spacing) + Spacing + rows;
    }

    private FormattedText Format(string text, double maxWidth)
    {
        var foreground = TextElement.GetForeground(this) ?? Brushes.Gray;
        var formatted = new FormattedText(text, CultureInfo.CurrentUICulture, FlowDirection.LeftToRight, Face, FontSize, foreground, VisualTreeHelper.GetDpi(this).PixelsPerDip)
        {
            MaxTextWidth = maxWidth,
            TextAlignment = TextAlignment.Center,
            LineHeight = FontSize * 1.35 + 4,
        };
        return formatted;
    }

    private double TextWidth(string text) =>
        new FormattedText(text, CultureInfo.CurrentUICulture, FlowDirection.LeftToRight, Face, FontSize, Brushes.Black, VisualTreeHelper.GetDpi(this).PixelsPerDip).Width;

    private static IEnumerable<string> Sentences(string paragraph)
    {
        var current = "";
        foreach (var character in paragraph)
        {
            current += character;
            if ("。！？".Contains(character))
            {
                var sentence = current.Trim();
                if (sentence.Length > 0) yield return sentence;
                current = "";
            }
        }
        var tail = current.Trim();
        if (tail.Length > 0) yield return tail;
    }

    private IEnumerable<string> Split(string sentence, double limit)
    {
        if (TextWidth(sentence) <= limit) return new[] { sentence };
        var parts = Clauses(sentence);
        if (parts.Count <= 1) return new[] { sentence };
        var lines = new List<string>();
        var line = "";
        foreach (var part in parts)
        {
            var next = line + part;
            if (line.Length == 0 || TextWidth(next) <= limit)
            {
                line = next;
            }
            else
            {
                lines.Add(line);
                line = part;
            }
        }
        if (line.Length > 0) lines.Add(line);
        return lines;
    }

    private static List<string> Clauses(string sentence)
    {
        var parts = new List<string>();
        var current = "";
        var depth = 0;
        foreach (var character in sentence)
        {
            if ("「『（《".Contains(character)) depth += 1;
            current += character;
            if ("」』）》".Contains(character)) depth = Math.Max(0, depth - 1);
            if (depth == 0 && "，：".Contains(character))
            {
                parts.Add(current);
                current = "";
            }
        }
        if (current.Length > 0) parts.Add(current);
        return parts;
    }
}
