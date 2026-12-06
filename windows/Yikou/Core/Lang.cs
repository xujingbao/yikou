using System.Globalization;

namespace Yikou.Core;

public enum LanguageChoice
{
    System,
    Zh,
    En,
}

/// <summary>中英文切换。没选过就跟系统：界面语言以 zh 开头用中文。</summary>
public static class Lang
{
    public static LanguageChoice Choice { get; set; } = LanguageChoice.System;

    public static bool Chinese => Choice switch
    {
        LanguageChoice.Zh => true,
        LanguageChoice.En => false,
        _ => CultureInfo.CurrentUICulture.Name.StartsWith("zh"),
    };

    public static string S(string zh, string en) => Chinese ? zh : en;

    public static LanguageChoice Parse(string? raw) => raw switch
    {
        "zh" => LanguageChoice.Zh,
        "en" => LanguageChoice.En,
        _ => LanguageChoice.System,
    };

    public static string? Store(LanguageChoice choice) => choice switch
    {
        LanguageChoice.Zh => "zh",
        LanguageChoice.En => "en",
        _ => null,
    };
}
