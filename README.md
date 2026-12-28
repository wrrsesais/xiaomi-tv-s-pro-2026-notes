# 小米电视 S Pro 2026：到手后的设置与个人记录

电视到手后折腾了一圈，这里随手记下我改了什么、用着怎么样。不是教程，同型号、不同固件的结果也可能不一样。

> **开机广告**：我在「小米商城」App 里联系客服申请关闭小米电视开机广告。客服要求提供以太网、Wi‑Fi、蓝牙 MAC 或 BT MAC 地址用于核对；我提供之后就给处理了。MAC 地址本身就不记在公开笔记里了。

## 现在的状态

- **桌面**：Aerial TV 2.38，用无障碍服务 HomeGuard 接管主页键。原厂桌面和 Aerial 都保留，开机时会先闪一下原厂桌面，然后进 Aerial。`KEEP_ADB` 开着，重启后 ADB 仍在。
- **预装包**：冻结了 14 个遥测、广告、商城和预装类包，用的 `pm disable-user --user 0`，没卸载。清单见 [docs/debloat.md](docs/debloat.md)。
- **自动更新**：应用商店里的「应用自动更新」和「桌面系统更新」都关了。之前开着时，商店更新了几个系统组件，把冻结状态冲掉了，还自动装了 `com.mitv.shoplugin`，这个后来也一起冻了。
- **画面**：SDR 用 Filmmaker Mode；HDR10、Dolby Vision P5/P8.1 会自动切到对应的 Filmmaker。HDR10+ 和 HDR Vivid 没有 Filmmaker，详见 [docs/device-notes.md](docs/device-notes.md)。
- **动画与 UI**：动画保持系统默认。Aerial 强制 4K UI 试过，掉到 23–30fps，已经改回 1080p。Android UI 本身是 1080p，视频仍可 4K。
- **待机**：只把 `app.orchard.tv` 加进了 `str_killbackgroud_pkg_white_list`，`disable_back_home_whitelist` 没设。管电源键息屏的小米屏保组件都留着。
- **电源键**：短按动作从“息屏”改成了“关机”（`mitv.short.power.action=2`）。原来的 `0` 是息屏/小爱音箱模式；想恢复就改回 `0`。
- **屏保**：Aerial 首页闲置约 105 秒后进自家的 Photos 屏保；停在其它 App 里 2 分钟后还是小米自带屏保，我把它从默认画报换成了「晨峰」时钟（`screensaver_id=155`），不再弹画报广告。
- **App**：装了 Aerial TV、网易爆米花 TV、Nova、电视直播、SmartTube、Moonlight、Jellyfin、Kodi、SimpleLive TV。版本和官方下载地址见 [docs/apps.md](docs/apps.md)；仓库不放 APK。
- **其他没动的**：原厂桌面、小爱、投屏、输入法、系统核心组件都保留。

## 设备信息

- 型号 `MiTV-MFFU0`（代号 `finch`），Android 14 / SDK 34，固件 `OS4.0.11.0.UFFMATV`
- MediaTek MT9655（`mt5877`），4GB 内存 / 52GB 存储，实测可用约 46GB
- 面板 4K，Android UI 是 1920×1080@60 / 320dpi
- 记录日期：2026-12-28

## 仓库里有什么

- [docs/debloat.md](docs/debloat.md)：冻结的 14 个包、怎么解冻
- [docs/device-notes.md](docs/device-notes.md)：显示、HDR、屏保和待机的实测
- [docs/apps.md](docs/apps.md)：装的 App 和官方下载来源
- `scripts/setup.ps1`：装 Aerial、写设置、冻结 14 个包
- `scripts/check-tv.ps1`：只读看当前状态
- `scripts/unfreeze.ps1`：解冻 14 个包

## 想照着重设的话

脚本是留着以后重置电视时自己用的，也可以在别的 MFFU0 上试，风险自负。需要 Windows、`adb`，电视和电脑在同一局域网，电视先开 ADB。运行前都加上 `-ExecutionPolicy Bypass`：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\check-tv.ps1 -TvIp <TV_IP>
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -TvIp <TV_IP>
```

`setup.ps1` 会从 Aerial 官网下载并安装 Aerial、写入上面那些系统设置、冻结 14 个包。它不会装其它 App，也不会替你点应用商店的开关；装完记得用遥控器把两个更新都关掉，等 30 秒再重启。

想恢复原状：

```powershell
# 解冻 14 个包
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\unfreeze.ps1 -TvIp <TV_IP>

# 卸载 Aerial
adb -s <TV_IP>:5555 uninstall app.orchard.tv

# 清掉深睡白名单
adb -s <TV_IP>:5555 shell settings delete system str_killbackgroud_pkg_white_list
```

其它原厂组件都没动。

## 几个坑

- **冻结后等 30 秒再重启**：小米写包状态有延迟，重启太快会恢复成启用。我第二批的 4 个包就白冻了一次。
- **商店更新会复活冻结包**：关闭自动更新后没事；手动更新 App 或系统 OTA 之后最好复查一遍。
- **别冻原厂桌面和两个小米屏保包**：`com.mitv.tvhome`、`com.xiaomi.mitv.aod.screensaver`、`com.xiaomi.mitv.hyper.screensaver`。可能导致黑屏或电源键息屏失效。
- **ADB 是裸奔的**：这台机器 `ro.adb.secure=0`，又开着 KEEP_ADB，同局域网任何设备都能直接连。只在可信网络里用，别把 5555 映射到公网。
- **别猛按主页键**：Aerial 把连按两下当“最近任务”，按太快会闪一下原厂桌面。

## 许可

本仓库的文档和脚本采用 [MIT License](LICENSE)。Aerial TV 和各个 App 归各自作者所有，仓库里不包含也不分发它们的安装包。
