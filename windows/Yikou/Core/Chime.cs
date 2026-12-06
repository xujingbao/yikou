using System;
using System.IO;
using System.Media;

namespace Yikou.Core;

/// <summary>吸气和呼气交换时的一声轻响。用短促的正弦波，音量约三成。</summary>
public static class Chime
{
    private const int SampleRate = 44100;
    private static readonly byte[] High = Tone(880, 0.16);
    private static readonly byte[] Low = Tone(660, 0.2);

    public static void Play(bool high)
    {
        var player = new SoundPlayer(new MemoryStream(high ? High : Low));
        player.Play();
    }

    private static byte[] Tone(double frequency, double seconds)
    {
        var count = (int)(SampleRate * seconds);
        using var stream = new MemoryStream();
        using var writer = new BinaryWriter(stream);
        writer.Write("RIFF"u8);
        writer.Write(36 + count * 2);
        writer.Write("WAVEfmt "u8);
        writer.Write(16);
        writer.Write((short)1);
        writer.Write((short)1);
        writer.Write(SampleRate);
        writer.Write(SampleRate * 2);
        writer.Write((short)2);
        writer.Write((short)16);
        writer.Write("data"u8);
        writer.Write(count * 2);
        for (var index = 0; index < count; index++)
        {
            var t = (double)index / SampleRate;
            var attack = Math.Min(1, t / 0.008);
            var decay = Math.Exp(-t * 18);
            var value = Math.Sin(2 * Math.PI * frequency * t) * attack * decay * 0.3;
            writer.Write((short)(value * short.MaxValue));
        }
        writer.Flush();
        return stream.ToArray();
    }
}
