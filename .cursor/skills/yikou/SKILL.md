---
name: yikou
description: >-
  维护一口（Yikou）macOS 菜单栏呼吸应用：4 秒吸 6 秒呼、紫点、关于页的呼吸圆、铺满的应用图标。
  在改 Yikou、一口、呼吸、关于、图标、BreathView 或发版时使用。
---

# 一口

独立应用，不放进屏憩，也不占用屏憩的 ⌘L。设置里可切中文或 English，没选过就跟系统（首选语言以 zh 开头用中文）。署名 © 2026 UEC Studio。

`demo/index.html` 不是产品。

## 行为

- 菜单栏，`LSUIElement`，accessory，没有 Dock。菜单标题是阶段文字：一口 / 吸气 / 呼气。
- 全局快捷键是 Carbon，默认 ⌘Y，可在设置里改。签名 `0x79696B6F`。`RegisterEventHotKey` 挂 `GetEventDispatcherTarget()`。键码和修饰键记在 `yikou.hotKeyCode`、`yikou.hotKeyModifiers`。必须带 ⌘、⌥ 或 ⌃。不要接受单独的 ⌘L，那是屏憩的。
- `didFinish` 里 `use` 之后，下一个 runloop 再 `reinstall()`。启动失败最多重试 8 次，间隔 0.4 秒。正在吸气或呼气时再按，只把窗口带到前面，不重新开始。设置里点「更改」时先 `suspend()` 卸掉注册，否则当前快捷键（默认 ⌘Y）会直接开始，按键也进不了录制。录完或取消再 `resume()`。保存失败后还要再卸一次，因为 `use` 会把原来的键注册回去。键名用物理键码，不要用当前输入法的 Unicode 布局。拼音没有这份数据，字母会显示成只有 ⌘，并且被拒绝。
- 节奏固定：吸 4 秒，呼 6 秒，六次。不要改比例，也不要写成古法。呼得比吸得长，是把气慢慢放掉。不计数，也不评分。
- 六次做完显示「好了」约 1.2 秒，然后关掉。Esc、结束、关窗口走 `stop()`，不出现「好了」。
- 提示音默认关，记在 `UserDefaults` 的 `yikou.soundOn`。菜单中间是居中的大号「开始」，下面是开始快捷键和 ⌘, 设置。底部左侧是「设置」，右侧是「退出」。不要接受单独的 ⌘,，那是设置的。登录项用 `SMAppService`。节奏不进设置。
- 语言记在 `yikou.language`：没这个键是跟随系统，`zh` / `en` 是手动选择。设置页最上面。窗口 identifier 是 `yikou-settings`，中英文标题都要能找到。
- 皮肤记在 `yikou.skin`。没这个键是青。还有紫、暖、苔、墨。粒子、菜单底色和开始按钮跟着变。图标仍是紫。
- 主题记在 `yikou.theme`。没这个键是跟随系统，还可以选亮色或暗色。菜单、设置和呼吸窗口跟着变。
- 设置窗口用标签分开「设置」和「关于」。关于不在呼吸窗口里。关于页顶部仍是 `BreathMark`。意义跟网页，按句断开，文字居中。一句超过画面宽度七成时，在逗号或冒号处再拆开。再匀速慢慢上移。不要停住再跳。进入关于页时，第一行从滚动区中间开始。文字可以用鼠标上下拖，拖动时停住，松开后从停下的地方继续滚。
- `Task.sleep` 用 `do/catch`。`try?` 会吞掉取消，会话停不下来。
- 窗口是浮动 `NSPanel`，可标题、可关闭。不要 `fullSizeContentView`，不要最小化或缩放。Esc 是 keyCode 53，只在面板为 key 时生效。呼吸窗口内容高度 360。

## 画面

- 粒子无序散开、收回，缓入缓出，粒子之间有延迟。默认是青，颜色跟皮肤走。游动跟绝对时间走，换气前轻轻收到端点，不要跳。亮暗是缓坡，不要一条硬边。不要 HUD 刻度、括号、玻璃球，也不要用深色描边。
- 「吸气」「呼气」是白色，不跟着圆缩放。
- 关于页顶部是 `BreathMark`：圆形，没有字，用同一片粒子按 4/6 自己呼吸。不要换成静态 icns，也不要圆角矩形。

## 文案

《庄子·刻意》写的是吐故纳新，不要说庄子把它当成最高理想。《素问·六节藏象论》的原句是「肺者，气之本」。4 秒 / 6 秒只是这个应用的节奏。

## 图标

整张图都被吸气展开的粒子铺满。不要字，不要边，不要留白。系统会套圆角，图内不要先裁圆或内缩。

重画时用和 `BreathView` 相同的粒子公式，吸满（fill = 1）。径向渐变 `startRadius` 为 0，并带 `drawsAfterEndLocation`，否则中心是黑洞。用 `CGContext` 画正好 1024。`NSImage.lockFocus` 在 Retina 上会画出 2048。

`project.yml` 里 `ASSETCATALOG_COMPILER_APPICON_NAME` 是 `AppIcon`。加了资源文件后执行 `xcodegen generate`。

## 发版

本机不构建，也不打 zip。构建只在远端 GitHub Actions，runner 与屏憩相同，是 `xcode-27`。推送 tag `v*` 后触发。不要在这台 Mac 上执行 `xcodebuild` 来发版。

- 当前版本 0.1.4。下载只在 `https://uecstudio.com/yikou/Yikou-0.1.4-macOS.zip`。网页和 `version.json` 都只用这个地址。不要把下载链到 GitHub Releases，也不要把 Release 附件当作安装包。
- 远端打好包后，把 zip 放到服务器 `/opt/1panel/www/sites/uecstudio/index/yikou/`。直接 scp 进站点目录会被拒绝：先传到 `601127-work:/tmp/`，再 `sudo -n cp` 进去并 `chmod 644`。旧 zip 留在服务器上。
- 检查更新读 `https://uecstudio.com/yikou/version.json`，字段是 `version` 和 `url`。`url` 必须是上面的本站 zip。关于页可手动检查。启动时静默查一次，失败不提示。有新版本时菜单给出下载。
- 已推送的 `v0.1.0` 不要改。`v0.1.1` 也不要重打。要发新包就升版本，用新 tag。用户没说发布时，不要推 tag。用户只说发布时，不要为发版单独提交。
- 工作流里的 Release 用 ad-hoc 签名 `codesign --force --sign -`。没有沙盒。zip 前删掉 `._*`，`dot_clean -m`，再用 `COPYFILE_DISABLE=1 ditto -c -k --norsrc --keepParent`。
- zsh 里不要用名为 `status` 的变量。

## Windows 版

源码在 `windows/Yikou`，.NET 10 WPF，Fluent `ThemeMode`。托盘用 WinForms `NotifyIcon`，左键弹菜单窗口，右键是开始、设置、退出。全局快捷键是 `RegisterHotKey`，默认 Ctrl+Alt+Y，必须带 Ctrl、Alt 或 Win，Ctrl+, 留给设置。设置存在 `%APPDATA%\Yikou\settings.json`，登录启动写 `HKCU\...\Run`。节奏、粒子公式和文案与 macOS 版一致，改一边要同步另一边。

- `.github/workflows/release-windows.yml`：tag `v*` 触发，在 `xcode-27` 上交叉发布 win-x64 自包含单文件 `Yikou.exe`，打成 `Yikou-<版本>-Windows.zip`，传到站点 yikou 目录，同时写 `version-windows.json`。Windows 版检查更新读这份文件。版本取自 tag。不要用 `windows-latest`：仓库是私有的，托管 runner 跑不起来。
- 仓库私有，未登录查不到 Actions。工作流最后把结果和日志尾部传到 `601127-work:/tmp/yikou-ci-windows-<版本>.txt`，看这份文件判断成败。
- 本机只用 `~/.dotnet/dotnet build` 做编译检查，不 publish、不打 zip。
