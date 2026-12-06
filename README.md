# 一口

菜单栏里跟着呼吸一分钟。吸气四秒，呼气六秒，六次就好。

需要 macOS 14 或更高版本。没有 Dock 图标。

## 使用

- 在菜单栏点「一口」，再点「开始」。
- 吸气 4 秒，呼气 6 秒，六次大约一分钟。做完出现「好了」，窗口自己关上。
- 按 Esc、点「结束」或关掉窗口会中途停下，不出现「好了」。
- 提示音默认关。

介绍在 [uecstudio.com/yikou](https://uecstudio.com/yikou/)。

## 构建

```bash
xcodebuild -project Yikou.xcodeproj -scheme Yikou -configuration Debug build
```

工程由 `project.yml` 生成。改过文件列表后，用 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 执行 `xcodegen generate`。

Windows 版在 `windows/Yikou`（.NET 10 WPF，需要 Windows 10 或更高版本），推送 tag 后由 GitHub Actions 构建。

© 2026 UEC Studio
