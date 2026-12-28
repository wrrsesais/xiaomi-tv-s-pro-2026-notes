# 设备笔记：显示、HDR、屏保和待机

以下是我在这台 `MiTV-MFFU0`（小米电视 S Pro 2026 / `finch`，Android 14 / SDK 34，固件 `OS4.0.11.0.UFFMATV`）上的实测。其它固件可能不一样。

## 显示：UI 是 1080p，视频是 4K

实测：

```text
wm size: 1920x1080；wm density: 320
dumpsys display: DisplayDeviceInfo 1920 x 1080，唯一模式 1920x1080@60
getprop vendor.display-size: 3840x2160
```

面板是 4K，但 Android 的 UI 层只给 1920×1080 画布；系统/应用 UI 被电视硬件放大到 4K，所以 Aerial 的界面和部分 App 的菜单看起来会稍微发软。这是系统的 UI 分辨率限制，不是 Aerial 安装问题。

**看电影不受这个 UI 限制**：4K 片源的视频由硬件解码走独立视频层输出；只有 App 的界面元素（海报墙、菜单、进度条、部分字幕/弹幕）是 1080p。普通全屏播放（如网易爆米花、云视听小电视）时，4K 电影本身仍是 4K；前提是片源/清晰度设置选的是 4K，App 正常使用硬件解码。少数 App、画中画、投屏或自定义绘制的画面可能会走 1080p 合成。

### Aerial 强制 4K UI 实验（不推荐常开）

Aerial 有隐藏的 `uhd_canvas` 开关。在本机强制开启后确实变成 `uhd 2.0 (forced: 3840 for a 1920 UI)`，surface 为 3840×2160；但实测帧耗时约 33.7–43.7ms（约 23–30fps，p90 可到 60–76ms）。自动 1080p 下约 18.7–18.9ms（约 53fps，p90≈19–20ms）。因此默认保持自动 1080p。想尝试/还原：

```powershell
# 强制 4K UI（掉帧，通常不建议）
adb -s <TV_IP>:5555 shell am broadcast -a app.orchard.tv.CONFIG -n app.orchard.tv/.guard.ConfigReceiver --ez uhd_canvas true
adb -s <TV_IP>:5555 shell am force-stop app.orchard.tv
adb -s <TV_IP>:5555 shell am start -n app.orchard.tv/.MainActivity

# 自动 1080p（默认）
adb -s <TV_IP>:5555 shell am broadcast -a app.orchard.tv.CONFIG -n app.orchard.tv/.guard.ConfigReceiver --es uhd_canvas auto
adb -s <TV_IP>:5555 shell am force-stop app.orchard.tv
adb -s <TV_IP>:5555 shell am start -n app.orchard.tv/.MainActivity
```

## 图像模式：Filmmaker Mode 实测

设置路径：**设置 → 图像设置 → 图像模式 → FILMMAKER MODE**；同时保持 **智能切换 = 关闭**（`settings get global picture_auto_switch` 应为 `0`）。

各片源格式播放时的实测结果（Jellyfin 测试片、Nova 播放）：

| 片源 | 自动进入的模式 | 证据 |
|---|---|---|
| SDR | SDR Filmmaker Mode | `picture_mode=75`、`settings.previous.picmode=21`；设置页显示 FILMMAKER MODE |
| HDR10 | HDR Filmmaker Mode | 播放日志 `getSceneMode mtkMode = 76 miMode = 23`，`picture_mode=76` |
| Dolby Vision P8.1 | Dolby Vision Filmmaker Mode | `getSceneMode mtkMode = 4 miMode = 24`，Dolby Vision 解码器 `c2.mtk.dvhe.st.decoder` |
| Dolby Vision P5 | Dolby Vision Filmmaker Mode | `mtkMode = 4 miMode = 24`，`DvMode=1`，解码器 `c2.mtk.dvhe.stn.decoder` |
| HDR10+ | **不会走 Filmmaker**；仅 HDR10+ 模式（scene 10） | 固件逻辑：支持 HDR10+ 时可用模式列表为 `{10}`；没有找到 HDR10+ 样片做进一步实测 |
| HDR Vivid | **不会走 Filmmaker**；默认 HDR Vivid 自定义（scene 57 / MTK 39） | 4K HDR Vivid 测试片实测：模式列表只有 HDR Vivid（44）/ HDR Vivid 自定义（57）；手动设 scene 23 只当次播放临时有效，重播仍回到 39 |

说明：

- 模式编号是固件内部值；不同固件可能变化。上表只对 `OS4.0.11.0.UFFMATV` 实测有效。
- 停止播放后回到 SDR 时，`picture_mode` 会回到 75（SDR Filmmaker）。
- 如果你在 SDR 下手动用 `setSceneMode`（scene 21）设置，可能需要在电视「图像设置」界面确认“图像模式”已显示 FILMMAKER MODE。脚本 `setup.ps1` 会发送：
  ```powershell
  adb shell am broadcast -a com.xiaomi.mitv.settings.setSceneMode --ei scenemode 21
  ```
- **HDR10+ / HDR Vivid 的 Filmmaker 限制是固件本身的**：设置里找不到关闭 HDR10+/HDR Vivid 的开关。如果你一定要让所有片源都走 Filmmaker，只能在播放器/片源侧避开这两种格式（强制回退 HDR10 或 SDR）；通常不建议为此折腾，因为 HDR10+ 的动态元数据本身也是画质增强。

## 屏保与待机

### 屏保

- 系统 `settings get system screen_saver_timeout` 为 `120000`（2 分钟）。Aerial 会读取它并在约 **105 秒** 后启动自家 Photos 屏保（前提：Aerial 在前台且保持空闲；实测日志 `screensaver starts (Photos)`）。
- 如果停在**其它 App**（例如网易爆米花）闲置，2 分钟后仍是 **小米自带屏保**。我把它从默认画报（`screensaver_id=0`，带广告）换成了「时光 → 晨峰」纯时钟（`screensaver_id=155`），实际在爆米花首页闲置 130 秒后显示的是时钟，没有广告。
- 换样式的入口（实测）：`adb shell am broadcast -a com.xiaomi.mitv.hyper.screensaver.action.START_SAVER_EDIT -n com.xiaomi.mitv.hyper.screensaver/.receiver.MainReceiver`，电视进入编辑页后按「上 → 右×4 选时光 → 下 → 右×3 到晨峰 → 确认」。
- Aerial 的屏保只对 Aerial 前台负责。退出播放后按主页键回 Aerial 再离开，闲置时就会是 Aerial Photos；如果停在爆米花的退出确认页或主界面，Aerial 在后台，2 分钟后归小米屏保管。
- Aerial 的屏保计时可能被弹窗/切换 App 的暂停/恢复重置；如果被重置得比系统 2 分钟计时晚，系统的小米屏保可能先出现。回到 Aerial 首页不动即可再次由 Aerial 接管。
- **电源键**：我把小米系统里的短按电源键动作设成了**关机**：`mitv.short.power.action=2`、`short_power_action_view_id=2`。`0` 是息屏（小爱音箱模式，能继续语音/投屏），`1` 是待机，`2` 是关机（关闭运行程序）。改回 `0` 就恢复短按息屏；系统没有单独的“长按关机”配置。
- **不要冻结 / 卸载小米 AOD / Hyper 屏保组件**：`com.xiaomi.mitv.aod.screensaver`、`com.xiaomi.mitv.hyper.screensaver`。它们关系到息屏模式（动作 `0`）的链路（另有 `aod_current_pattern_id` 需为 107/108 等条件）；禁用可能让息屏失效。

### 待机 / 深睡

- 深睡 STR 清理后台时，系统按包名强杀第三方 App，但会跳过 `Settings.System` 的 `str_killbackgroud_pkg_white_list`（逗号分隔，仅在开机时读取）。我的设置：
  ```powershell
  adb shell settings put system str_killbackgroud_pkg_white_list app.orchard.tv
  ```
  设置后需要重启一次才加载。
- 非 STR 待机路径（`disable_back_home_whitelist`）我**没有设置**。如果你遇到待机唤醒先闪小米桌面、或第三方 App 待机被杀，可以选设：
  ```powershell
  adb shell settings put global disable_back_home_whitelist disable
  # 还原
  adb shell settings delete global disable_back_home_whitelist
  ```
  注意：命名空间必须是 `global`（写 `system` 不生效）；只认字面量 `disable`；代价是**所有第三方 App 待机保活**（后台占用更多内存）。

## 已知的固件限制 / 现象

- **开机先显示 PatchWall 几秒**：小米固件会先启动原桌面，延迟数秒才允许第三方进程启动，Aerial 守护随后接管。这是固件行为，无法靠停用原桌面来消除（停用原桌面容易黑屏，不建议）。官方 Aerial 设备笔记也这样记录。
- **快速连按主页键**：Aerial 把“连按两下主页键”当作“打开最近任务”；连续快速按会触发这个逻辑，可能短暂露出 PatchWall 或小米屏保，甚至把 Aerial 切到后台。正常速度单按没问题。这是 Aerial 在小米固件上的已知限制，官方文档也提过“疯狂连按主页键会闪一下 PatchWall”。
- **Aerial 不解析为系统 HOME**：`cmd package resolve-activity ... HOME` 仍返回 `com.mitv.tvhome/.MainActivityUserMode` 是正常现象，由无障碍守护接管；不要因此去停用 `com.mitv.tvhome`。
- **Aerial 官方对 MFFU0 的待机唤醒没有单独验证**；我也没有做深睡唤醒的完整测试，只验证了开机、重启、屏保与基本播放。
- **动画速度**：我没有改系统动画（保持 `window_animation_scale=1.0`、`animator_duration_scale=1.0`、`transition_animation_scale=0.0`；过渡动画 0.0 是实测机器原有值）。强制 4K UI 与动画加速都不建议。
- **ADB 安全**：实机 `ro.adb.secure=0`，ADB 开着时同局域网任何设备都可连接执行 shell，且 `KEEP_ADB` 会保持 ADB 常开。请只在可信家庭网络使用，不要把 5555 端口映射到公网。
