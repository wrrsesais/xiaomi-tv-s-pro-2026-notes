# 冻结的 14 个包

以下是我在 `MiTV-MFFU0 / OS4.0.11.0.UFFMATV` 上冻结的 14 个包，全部用：

```text
adb shell pm disable-user --user 0 <包名>
```

**只冻结不卸载**：系统分区和 App 数据都还在，随时可以恢复。

> ⚠️ 重要：禁用/启用后请等待 **至少 30 秒** 再重启电视。小米固件写包状态有延迟，重启太快会让刚做的更改丢失（我自己实测：第二批 4 个包第一次重启后恢复启用，等 30 秒重新冻结后才持久化）。

## 14 个包

| # | 分组 | 包名 | 是什么 | 冻结后的影响 |
|---|---|---|---|---|
| 1 | 遥测/云控 | `com.miui.tv.analytics` | 电视使用统计/埋点（约 100MB 常驻） | 不再上报观看行为统计 |
| 2 | 遥测/云控 | `com.miui.misightservice` | MiSight 远程诊断/日志上传 | 不再后台上传诊断日志 |
| 3 | 遥测/云控 | `com.xiaomi.tvqs` | 质量服务，上报卡顿/性能数据（约 86MB 常驻） | 不再上报质量数据 |
| 4 | 遥测/云控 | `com.mitv.cloudcontrol` | 小米云控：远程下发运营配置/活动开关 | 不再接收云端运营配置 |
| 5 | 广告/推广 | `com.xm.webcontent` | Web 推广/活动内容容器 | 推广网页不再加载 |
| 6 | 广告/商城 | `com.xiaomi.mitv.shop` | 小米电视商城 | 电视商城不可用 |
| 7 | 预装应用 | `com.xiaomi.mitv.health` | 小米健康应用 | 健康应用不可用 |
| 8 | 预装/SDK | `com.xiaomi.gamecenter.sdk.service.mibox` | 小米游戏中心 SDK 服务 | 游戏中心相关内容不可用 |
| 9 | 诊断 | `com.xiaomi.mitv.healthdiagnosis` | 健康诊断/设备体检 | 体检/诊断功能不可用 |
| 10 | 预装服务 | `com.xiaomi.mitv.karaoke.service` | K 歌服务 | K 歌功能不可用 |
| 11 | 预装服务 | `com.miui.hybrid.tv` | 快应用/混合运行时容器（活动页） | 快应用、相关活动页无法加载 |
| 12 | 预装应用 | `com.xiaomi.screenrecorder` | 小米录屏 | 录屏不可用 |
| 13 | 系统辅助 | `com.android.printspooler` | Android 打印服务 | 电视基本不用，无影响 |
| 14 | 广告/商城 | `com.mitv.shoplugin` | 应用商店自动安装的购物/商城插件 | 商城插件/入口不可用 |

第 14 个 `com.mitv.shoplugin` 不是出厂预装，而是 `com.xiaomi.mitv.appstore` 在 2026-12-28 13:29 自动安装的（安装来源 `com.xiaomi.mitv.appstore`，版本 6.8.24）。实测发现后一并冻结。它说明：**如果应用自动更新开着，冻结清单可能被应用商店重新改写**。

## 关键保留包（不要冻结）

以下组件关系到 Aerial 守护、输入、网络、投屏、电源键等关键功能，我没有动它们，也不建议你动：

- 桌面/系统：`com.mitv.tvhome`（原桌面）、`com.xiaomi.mitv.settings`、`com.xiaomi.mitv.tvplayer`（信号源/HDMI）、`com.xiaomi.mitv.smartpanel`、`com.xiaomi.mitv.mediaexplorer`
- 语音/遥控：`com.xiaomi.voicecontrol`、`com.xiaomi.wakeupservice`、`com.xiaomi.mitv.tvmanager`、`com.aios.osbot.tv`、`com.mi.bluetooth`
  - `com.xiaomi.voicecontrol` 还持有无障碍服务列表中的一个条目；Aerial 的 HomeGuard 与它共用该列表，保留它很重要
  - `com.xiaomi.mitv.tvmanager` 是小爱“打开应用”依赖的 provider
- **电源键息屏依赖（绝对不要冻结）**：`com.xiaomi.mitv.aod.screensaver`、`com.xiaomi.mitv.hyper.screensaver`
- 投屏：`com.xiaomi.mitv.smartshare`、`com.xiaomi.mi_connect_service`、`com.xiaomi.miplay`、`com.xiaomi.hyper_connect.tv`
- 商店/更新/账号：`com.xiaomi.mitv.appstore`、`com.xiaomi.mitv.upgrade`、`com.xiaomi.account`、`com.xiaomi.account.auth`
- 指示灯：`com.mitv.overseaservice`
- 其他：`com.sohu.inputmethod.sogou.tv`（输入法）、`com.mediatek.*`、`mitv.service`、`com.android.*` 核心组件

> 关于电源键：在 MFFU0 上，短按电源键息屏的链路依赖 PatchWall + AOD 屏保组件（`com.xiaomi.mitv.aod.screensaver` / `com.xiaomi.mitv.hyper.screensaver`）以及 `aod_current_pattern_id` 为 107/108。禁用这两个包可能让电源键失效，所以我保留了它们。

## 应用商店自动更新：最大的坑

实测（2026-12-28）应用商店在 13:29–13:30 自动做了这些事：

- 更新 `com.miui.tv.analytics`（1.34.21 → 2.0.05）
- 更新 `com.xiaomi.mitv.shop`（4177 → 4179）
- 更新 `com.miui.hybrid.tv`（1.10.1.2 → 1.10.1.4）
- 新安装 `com.mitv.shoplugin` 6.8.24

应用更新后，这些包的启用状态被重置回默认（原本被我们冻结的包又启用了）。

**解决办法**：到电视「应用商店 → 自动更新设置」确认：

- 应用自动更新 = **关闭**
- 桌面系统更新 = **关闭**（这样系统 OTA 也不会自动进行；以后要升级时手动打开）

关闭后实测重启仍保持关闭。注意：

- 在应用商店里**手动更新**某个 App 后，可能重新启用该系统组件，请复查；
- 系统 OTA 升级后也可能恢复默认状态，请重新检查/运行 `scripts/setup.ps1`；
- 想确认状态可以直接运行 [scripts/check-tv.ps1](../scripts/check-tv.ps1)。

## 冻结 / 解冻

最快是用脚本：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -TvIp <TV_IP>
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\unfreeze.ps1 -TvIp <TV_IP>
```

手动解冻全部 14 个：

```powershell
adb connect <TV_IP>:5555
adb shell "pm enable com.miui.tv.analytics; pm enable com.miui.misightservice; pm enable com.xiaomi.tvqs; pm enable com.mitv.cloudcontrol; pm enable com.xm.webcontent; pm enable com.xiaomi.mitv.shop; pm enable com.xiaomi.mitv.health; pm enable com.xiaomi.gamecenter.sdk.service.mibox; pm enable com.xiaomi.mitv.healthdiagnosis; pm enable com.xiaomi.mitv.karaoke.service; pm enable com.miui.hybrid.tv; pm enable com.xiaomi.screenrecorder; pm enable com.android.printspooler; pm enable com.mitv.shoplugin"
```

冻结单个（先确认电视上存在该包）：

```powershell
adb shell pm list packages | findstr "<包名>"
adb shell pm disable-user --user 0 <包名>
```

查看当前冻结列表：

```powershell
adb shell pm list packages -d
```

一般等 30 秒后再用遥控器重启电视。

## 可选但我没有冻结的包

这些不是遥测，是否冻结取决于你是否使用对应功能：

- `com.mitv.gallery`（相册）
- `com.xiaomi.mitv.calendar`（日历）
- `com.xiaomi.tweather`（天气）
- `com.xiaomi.smarthome.tv`（米家）
- `com.mitv.toolhouse`（ToolHouse；可能与遥控器快捷键/配对有关，建议先别动）
- 投屏四件套（如果完全不用手机投屏）

另外，不要停用 `com.mitv.tvhome`：小米锁 HOME 时由 Aerial 的无障碍守护接管；停用原桌面可能导致黑屏/FallbackHome。
