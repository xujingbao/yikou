---
name: yikou
description: >-
  维护一口（Yikou）macOS 菜单栏呼吸应用：4 秒吸 6 秒呼、紫点、关于页的呼吸圆、铺满的应用图标。
  在改 Yikou、一口、呼吸、关于、图标、BreathView 或发版时使用。
---

# 一口

独立应用，不放进屏憩，也不占用屏憩的 ⌘L。中文界面。署名 © 2026 UEC Studio。

`demo/index.html` 不是产品。

## 行为

- 菜单栏，`LSUIElement`，accessory，没有 Dock。菜单标题是阶段文字：一口 / 吸气 / 呼气。
- 节奏固定：吸 4 秒，呼 6 秒，六次。不要改比例，也不要写成古法。呼得比吸得长，是把气慢慢放掉。不计数，也不评分。
- 六次做完显示「好了」约 1.2 秒，然后关掉。Esc、结束、关窗口走 `stop()`，不出现「好了」。
- 提示音默认关。
- `Task.sleep` 用 `do/catch`。`try?` 会吞掉取消，会话停不下来。
- 窗口是浮动 `NSPanel`，可标题、可关闭。不要 `fullSizeContentView`，不要最小化或缩放。Esc 是 keyCode 53，只在面板为 key 时生效。
- 关于页高度和 `openAbout()` 的 `present(height:)` 一起改。现在都是 560。平时内容高度 360。

## 画面

- 紫点无序散开、收回，缓入缓出，粒子之间有延迟。不要 HUD 刻度、括号、玻璃球，也不要用深色描边。
- 「吸气」「呼气」是白色，不跟着圆缩放。
- 关于页顶部是 `BreathMark`：圆形，没有字，用同一片粒子按 4/6 自己呼吸。不要换成静态 icns，也不要圆角矩形。

## 文案

《庄子·刻意》写的是吐故纳新，不要说庄子把它当成最高理想。《素问·六节藏象论》的原句是「肺者，气之本」。4 秒 / 6 秒只是这个应用的节奏。

## 图标

整张图都被吸气展开的粒子铺满。不要字，不要边，不要留白。系统会套圆角，图内不要先裁圆或内缩。

重画时用和 `BreathView` 相同的粒子公式，吸满（fill = 1）。径向渐变 `startRadius` 为 0，并带 `drawsAfterEndLocation`，否则中心是黑洞。用 `CGContext` 画正好 1024。`NSImage.lockFocus` 在 Retina 上会画出 2048。

`project.yml` 里 `ASSETCATALOG_COMPILER_APPICON_NAME` 是 `AppIcon`。加了资源文件后执行 `xcodegen generate`。

## 发版

- 当前版本 0.1.0。下载在 `https://uecstudio.com/yikou/Yikou-0.1.0-macOS.zip`，不放 GitHub Releases。
- 已推送的 `v0.1.0` 不要改。要发新包就升版本、打新 tag。
- 用户没说构建或发布时，不要打包。
- Release：`xcodebuild`，`codesign --force --sign -`。zip 前删掉 `._*`，`dot_clean -m`，再用 `COPYFILE_DISABLE=1 ditto -c -k --norsrc --keepParent`。没有沙盒。
- zsh 里不要用名为 `status` 的变量。
