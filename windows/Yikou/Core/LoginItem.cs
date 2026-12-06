using System;
using System.Security;
using Microsoft.Win32;

namespace Yikou.Core;

/// <summary>登录时启动。写在当前用户的 Run 键下，不需要管理员权限。</summary>
public static class LoginItem
{
    private const string RunKey = @"Software\Microsoft\Windows\CurrentVersion\Run";
    private const string ValueName = "Yikou";

    public static bool Enabled
    {
        get
        {
            using var key = Registry.CurrentUser.OpenSubKey(RunKey);
            return key?.GetValue(ValueName) is string;
        }
    }

    /// <summary>打开或关闭登录启动。失败时返回 false。</summary>
    public static bool Set(bool enabled)
    {
        try
        {
            using var key = Registry.CurrentUser.CreateSubKey(RunKey, true);
            if (enabled)
            {
                var path = Environment.ProcessPath;
                if (string.IsNullOrEmpty(path)) return false;
                key.SetValue(ValueName, $"\"{path}\"");
            }
            else
            {
                key.DeleteValue(ValueName, false);
            }
            return true;
        }
        catch (Exception error) when (error is UnauthorizedAccessException or SecurityException or System.IO.IOException)
        {
            return false;
        }
    }
}
