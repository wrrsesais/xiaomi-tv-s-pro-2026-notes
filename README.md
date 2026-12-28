# 小米电视 S Pro 2026：到手后的设置与个人记录

这是一份个人记录：我在一台 **小米电视 S Pro 2026** 上调整了桌面、预装包和画面模式——用 [Aerial TV](https://github.com/pengchujin/aerial-tv) 接管桌面（原厂桌面仍保留），冻结 14 个遥测/广告/预装包，开启 Filmmaker Mode，并实测了 SDR / HDR10 / Dolby Vision 的表现。可逆脚本和踩过的坑也一并记在这里。

> **说明**：这份记录不是官方教程，与小米、Aerial TV 及各 App 作者无关。所有操作只在我这台实机、这个固件上验证过；不同型号、固件版本或地区可能有差异。照着做风险自负；脚本和命令都是可逆的，但请先读完文档，并确认自己能接受折腾的成本。

## 实测设备

| 项目 | 值 |
|---|---|
| 机型 | 小米电视 S Pro 2026（型号 `MiTV-MFFU0`，代号 `finch`） |
| SoC | MediaTek MT9655（`ro.board.platform=mt5877`） |
| 系统 | Android 14（SDK 34），固件 `OS4.0.11.0.UFFMATV` |
| 内存 / 存储 | 4GB / 52GB（实测可用约 46GB） |
| 显示 | 面板 4K（`vendor.display-size=3840x2160`）；Android UI 实际为 1920×1080@60 / 320dpi |
| 实测日期 | 2026-12-28 |

> 文中的 `<TV_IP>` 是电视的局域网 IP（例如 `adb connect <TV_IP>:5555`）；请换成你自己的电视地址。本仓库不包含任何个人网络或设备标识信息。

## 我做了哪些设置

1. **更换桌面**：安装并配置 **Aerial TV 2.38**，通过无障碍服务 `HomeGuardService` 接管主页键；开启 `KEEP_ADB`，重启后 ADB 仍在。没有停用系统原桌面。
2. **冻结 14 个包**：用 `pm disable-user --user 0` 冻结遥测、统计、云控、推广、商城、游戏 SDK 等非必要包。**只冻结不卸载**，随时可 `pm enable` 恢复。清单见 [docs/debloat.md](docs/debloat.md)。
3. **关闭应用商店自动更新**：把「应用自动更新」和「桌面系统更新」都关闭，避免应用商店在后台更新系统组件时把冻结的包重新启用（实测踩过这个坑）。
4. **图像设置**：SDR 设为 **Filmmaker Mode（电影制作人模式）**；实测播放 HDR10、Dolby Vision（P5 / P8.1）时会自动切到对应的 HDR / Dolby Filmmaker 模式。详细数据和限制见 [docs/device-notes.md](docs/device-notes.md)。
5. **深睡白名单**：把 `app.orchard.tv` 加入 `str_killbackgroud_pkg_white_list`，防止深度休眠清理后台时杀掉 Aerial。`disable_back_home_whitelist` 没有设置（保持可选，见设备笔记）。
6. **安装了一些好用的 App**：网易爆米花 TV、Nova Video Player、电视直播（mytv-android）、SmartTube、Moonlight、Jellyfin、Kodi、SimpleLive TV。**本仓库不托管 APK 文件**，只给出官方下载地址和使用前提，见 [docs/apps.md](docs/apps.md)。
7. **没有做的调整**：动画速度保持系统默认；Aerial 强制 4K UI 试过会明显掉帧，已改回自动 1080p；原厂桌面、小爱、投屏、输入法等关键组件全部保留。

## 仓库结构

```text
.
├─ README.md
├─ LICENSE
├─ .gitignore
├─ docs/
│  ├─ debloat.md        # 14 个冻结包、为什么冻结、应用商店复活问题、解冻
│  ├─ device-notes.md   # 显示/HDR/屏保/待机/已知固件限制与实测数据
│  └─ apps.md           # 推荐 App 的官方地址与前置条件（不含 APK）
└─ scripts/
   ├─ setup.ps1         # 安装 Aerial + 写设置 + 冻结 14 个包（可跳过各项）
   ├─ check-tv.ps1      # 只读体检：状态、包、设置、App 版本
   └─ unfreeze.ps1      # 一键解冻 14 个包
```

## 设置步骤备忘

### 0. 准备

- Windows + PowerShell 5.1 或更新版本；电脑上要有 `adb`（Android platform-tools）。脚本会依次在 `PATH` 和 `%USERPROFILE%\platform-tools\adb.exe` 里找 `adb`，也可以用 `-Adb <路径>` 指定。
- 电视与电脑在同一个局域网。
- 在电视上开启 ADB：**设置 → 关于 → 对「产品型号」连按遥控器确认键约 7 次** → 进入开发者模式；再到 **设置 → 账号与安全**，打开「ADB 调试」和「安装未知来源的应用」。
- 电视第一次收到连接请求时会弹出授权框，用遥控器允许。

### 1. 先检查电视状态

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\check-tv.ps1 -TvIp <TV_IP>
```

它会打印机型、固件、Aerial 版本、HomeGuard 状态、已冻结包列表、关键系统设置、App 版本、存储/内存。只读，不改任何东西。

### 2. 一键应用我的设置（安装 Aerial、写入配置、冻结包）

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -TvIp <TV_IP>
```

`setup.ps1` 会做这些事：

1. 从 Aerial 官方地址下载 `aerial-standard.apk` 到本地 `downloads/`（不提交进 Git，也不在仓库里分发）；
2. 安装 Aerial，授予它需要的权限/AppOps，发 `keep_adb=true`，触发一次编译优化并启动；
3. 写入系统设置：深睡白名单、屏保等待 120 秒、`mitv.short.power.action=0`、图像智能切换关闭，并把 SDR 场景设为 Filmmaker（scene 21）；
4. 冻结 [docs/debloat.md](docs/debloat.md) 中的 14 个包，等待 30 秒让包状态落盘。

可选开关：`-SkipAerial`（只写设置/冻结）、`-SkipSettings`、`-SkipDebloat`、`-Adb <路径>`、`-Port <端口>`。

> 脚本**不会**安装其它第三方 App，也**不会**自动关应用商店开关（那需要电视遥控器操作）。跑完后请按脚本最后打印的提示，在电视上打开应用商店的「自动更新设置」，把 **应用自动更新 → 关闭**、**桌面系统更新 → 关闭**，然后重启电视。

### 3. 重启后复检

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\check-tv.ps1 -TvIp <TV_IP>
```

重点看：

- `Aerial` 版本存在、`HomeGuard running count` 为 1；
- `pm list packages -d` 里是 14 个包；
- `str_killbackgroud_pkg_white_list = app.orchard.tv`；
- `picture_auto_switch = 0`，SDR `picture_mode = 75`、`settings.previous.picmode = 21`；
- 应用商店的「应用自动更新」「桌面系统更新」都为关闭。

如果哪一项不对，先看 [docs/device-notes.md](docs/device-notes.md) 和 [docs/debloat.md](docs/debloat.md) 里的说明。

### 4. 想恢复原状

```powershell
# 只解冻 14 个包
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\unfreeze.ps1 -TvIp <TV_IP>

# 卸载 Aerial（如需）
adb -s <TV_IP>:5555 uninstall app.orchard.tv

# 清掉深睡白名单（可选）
adb -s <TV_IP>:5555 shell settings delete system str_killbackgroud_pkg_white_list
```

其它原厂组件一个都没动；停用/解冻后记得等 30 秒再重启。

## 关键结论（省流版）

- **SDR / HDR10 / Dolby Vision 可以自动进入 Filmmaker 模式**：实测 SDR 为 SDR Filmmaker，HDR10 为 HDR Filmmaker，DV P5/P8.1 为 Dolby Filmmaker。保持「智能切换」关闭。
- **HDR10+ 和 HDR Vivid 不走 Filmmaker**：HDR10+ 只有 HDR10+ 自身模式；HDR Vivid 只有 HDR Vivid / HDR Vivid 自定义。固件里没有给它们 Filmmaker 选项，手动强设也不能持久。详见 [docs/device-notes.md](docs/device-notes.md)。
- **Aerial UI 是 1080p，电影画面是 4K**：电视的 Android UI 层只有 1080p；视频走独立视频层，流媒体/本地播放的 4K 电影不受 UI 分辨率限制。强制 4K UI 实测会掉到约 23–30fps，不建议。
- **不要冻结原厂桌面和小米屏保/AOD 包**：原桌面（`com.mitv.tvhome`）是 Aerial 守护接管的关键；`com.xiaomi.mitv.aod.screensaver` 和 `com.xiaomi.mitv.hyper.screensaver` 关系到这台电视的短按电源键息屏。
- **冻结后至少等 30 秒再重启**：小米的包状态写入是延迟的，重启太快会丢失刚冻结的状态（我自己实测踩过这个坑）。
- **关闭应用商店自动更新**：开了自动更新时，应用商店会更新 `com.miui.tv.analytics`、`com.xiaomi.mitv.shop`、`com.miui.hybrid.tv` 等组件，把它们恢复成启用状态，并自动安装 `com.mitv.shoplugin`。关闭两个更新开关后就不会发生；手动更新 App 或系统 OTA 后请复查冻结清单。
- **ADB 安全**：本机型 `ro.adb.secure=0` 且开启 KEEP_ADB，局域网内任意设备都可以免授权连接调试。只建议在可信的家庭网络使用，不要把 5555 端口暴露到公网。
- **动画保持默认**，没有做加速；Aerial 的强制 4K UI 只是实验，已经回退。

## 相关资源

- Aerial TV：[GitHub](https://github.com/pengchujin/aerial-tv) · 官方安装页/文档：<https://aerial.qust.me/agent.md>
- Aerial 的设备笔记：[MiTV-MFFU0](https://github.com/pengchujin/aerial-tv/blob/main/docs/devices/xiaomi-mitv-mffu0.md)
- 本次未包含的文件（APK、备份、私有日志）不在仓库里；[docs/apps.md](docs/apps.md) 列出了各 App 的官方发布地址。

## 许可

本仓库的文档与脚本采用 [MIT License](LICENSE)。各第三方 App、Aerial TV 及其名称/商标归各自作者所有；本仓库不包含也不重新分发它们的安装包。
