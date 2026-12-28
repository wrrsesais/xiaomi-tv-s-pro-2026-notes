# 推荐 App（官方来源，不含 APK 文件）

以下是我在这台电视上安装并使用的 App。本仓库**不托管任何 APK**（体积、许可和供应链安全原因）；请从官方地址自行下载。安装前确认版本支持 Android TV / Android 14，安装后可按 `README.md` 的检查脚本核对版本。

## 已安装的版本（2026-12-28 实测）

| App | 实测版本 | 包名 | 官方来源 / 说明 |
|---|---|---|---|
| **Aerial TV** | 2.38 | `app.orchard.tv` | [GitHub](https://github.com/pengchujin/aerial-tv) · APK：<https://aerial.qust.me/download/aerial-standard.apk>（`setup.ps1` 会自动从该官方地址下载） |
| **网易爆米花 TV** | 2.6.28 | `com.netease.filmlytv` | 官网：<https://bmh.163.com/download/>（Android TV 版；聚合阿里云盘/百度网盘/115/WebDAV/SMB/Emby/Jellyfin 等，需要登录自己的账号） |
| **Nova Video Player** | 6.6.16 | `org.courville.nova` | [GitHub Releases](https://github.com/nova-video-player/aos-AVP/releases)（开源本地/局域网播放器；选 `arm64-v8a` 版本） |
| **电视直播（mytv-android）** | 3.0.0.252 | `com.github.mytv.android` | [GitHub Releases](https://github.com/mytv-android/mytv-android/releases)（开源 IPTV 播放器；**不含直播源**，需要自己配置 M3U/TVBox 订阅源） |
| **SmartTube** | 32.99 | `org.smarttube.stable` | [GitHub](https://github.com/yuliskov/SmartTube) / Releases（开源无广告 YouTube 客户端；**电视需能访问 YouTube**，实测该电视直连不通，需要代理/软路由） |
| **Moonlight** | 12.2 | `com.limelight` | [GitHub Releases](https://github.com/moonlight-stream/moonlight-android/releases)（PC 游戏串流；电脑需安装并配置 Sunshine 等主机端，最好有手柄） |
| **Jellyfin Android TV** | 0.20.3 | `org.jellyfin.androidtv` | [GitHub Releases](https://github.com/jellyfin/jellyfin-androidtv/releases)（需要自己的 Jellyfin 服务器和账号） |
| **Kodi** | 21.3 | `org.xbmc.kodi` | 官网：<https://kodi.tv/download/android/>（站点提供 Android / Android TV 的 ARM 安装包） |
| **SimpleLive TV** | TV 1.8.5（`tv_v1.8.5`） | `com.xycz.simple_live_tv` | 社区维护的 SimpleLive 分支：[June6699/dart_simple_live Releases](https://github.com/June6699/dart_simple_live/releases)（下载带 `SimpleLive-TV-...-arm64-v8a-release.apk` 的 TV 资产）；原项目：[xiaoyaocz/dart_simple_live](https://github.com/xiaoyaocz/dart_simple_live)。支持虎牙、斗鱼、哔哩哔哩、抖音直播 |

## 说明与前提

- 原厂自带的腾讯视频（云视听极光）、爱奇艺（银河奇异果）、优酷（CIBN酷喵）、芒果TV、哔哩哔哩（云视听小电视）都没动；不需要重复安装。
- **SmartTube**：在这台电视上实测 `www.youtube.com` 不可达（未配代理），所以装了也可能打不开；需要给电视配置可访问 YouTube 的网络。不要从第三方 APK 站下载 SmartTube，官方只从 GitHub Releases 发布。
- **电视直播 / SimpleLive TV**：都只是空播放器，直播源/登录账号需要自行准备；源的合规性由使用者负责。
- **Moonlight**：需要电脑端 Sunshine（或兼容的 NVIDIA GameStream），并建议有游戏手柄。
- **Jellyfin**：如果只是网盘/NAS 观影，网易爆米花已经覆盖；如有自建 Jellyfin 服务器再装。
- **Kodi**：首次启动有设置向导；插件和文件源按需添加。4K 播放请保持硬件解码。
- 四个自建/开源播放器（Nova、Kodi、Jellyfin、Moonlight）都会在系统媒体目录里注册为本地视频的打开方式；用哪个按喜好即可。
- App 的登录状态、片源订阅、播放记录、插件配置不随本仓库脚本恢复；重置电视后需要重新登录。
