param(
    [Parameter(Mandatory = $true)]
    [string]$TvIp,
    [int]$Port = 5555,
    [string]$Adb = "",
    [switch]$SkipAerial,
    [switch]$SkipSettings,
    [switch]$SkipDebloat,
    [switch]$Unfreeze,
    [switch]$ForceUnsupported
)

# 小米电视 S Pro 2026 (MiTV-MFFU0) setup script.
# Tested on: MiTV-MFFU0 / finch, Android 14, firmware OS4.0.11.0.UFFMATV.
# Reversible: packages are only disabled with `pm disable-user --user 0`; nothing is uninstalled.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -TvIp <TV_IP>
#   powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -TvIp <TV_IP> -SkipAerial
#   powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1 -TvIp <TV_IP> -Unfreeze

$ErrorActionPreference = "Continue"

function Resolve-Adb {
    param([string]$Requested)
    if ($Requested) {
        if (Test-Path -LiteralPath $Requested) { return (Resolve-Path -LiteralPath $Requested).Path }
        Write-Host "ERROR: adb not found at -Adb path: $Requested" -ForegroundColor Red
        exit 1
    }
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $fallback = Join-Path $env:USERPROFILE "platform-tools\adb.exe"
    if (Test-Path -LiteralPath $fallback) { return $fallback }
    Write-Host "ERROR: adb not found. Install Android platform-tools or pass -Adb <path-to-adb.exe>." -ForegroundColor Red
    exit 1
}

$adbPath = Resolve-Adb -Requested $Adb
$device = "$TvIp`:$Port"

$packages = @(
    "com.miui.tv.analytics",
    "com.miui.misightservice",
    "com.xiaomi.tvqs",
    "com.mitv.cloudcontrol",
    "com.xm.webcontent",
    "com.xiaomi.mitv.shop",
    "com.xiaomi.mitv.health",
    "com.xiaomi.gamecenter.sdk.service.mibox",
    "com.xiaomi.mitv.healthdiagnosis",
    "com.xiaomi.mitv.karaoke.service",
    "com.miui.hybrid.tv",
    "com.xiaomi.screenrecorder",
    "com.android.printspooler",
    "com.mitv.shoplugin"
)

function Adb {
    & $adbPath -s $device @args
}

Write-Host "Connecting to $device ..."
& $adbPath connect $device 2>&1 | Out-Host
Start-Sleep -Seconds 1
$state = (& $adbPath -s $device get-state 2>&1 | Out-String).Trim()
if ($state -ne "device") {
    Write-Host "ERROR: TV state is '$state' (need 'device')." -ForegroundColor Red
    Write-Host "On the TV: enable ADB debugging (Settings -> About -> tap Product model ~7 times; then Settings -> Accounts & Security -> ADB debugging), allow this PC on the TV prompt, and make sure the PC and TV are on the same LAN."
    exit 1
}

$model = (& $adbPath -s $device shell getprop ro.product.model 2>&1 | Out-String).Trim()
$build = (& $adbPath -s $device shell getprop ro.build.display.id 2>&1 | Out-String).Trim()
$sdk = (& $adbPath -s $device shell getprop ro.build.version.sdk 2>&1 | Out-String).Trim()
Write-Host "Model: $model | Build: $build | SDK: $sdk"
if ($model -ne "MiTV-MFFU0" -and -not $ForceUnsupported) {
    Write-Host "ERROR: this guide was tested only on MiTV-MFFU0 (Android 14 / OS4.0.11.x). Aborting. Pass -ForceUnsupported to continue anyway (not recommended)." -ForegroundColor Red
    & $adbPath disconnect $device 2>&1 | Out-Null
    exit 1
}

if ($Unfreeze) {
    Write-Host "`n=== Unfreezing packages (pm enable) ===" -ForegroundColor Cyan
    foreach ($p in $packages) {
        $out = (& $adbPath -s $device shell "pm enable $p" 2>&1 | Out-String).Trim()
        Write-Host ("  {0,-45} {1}" -f $p, $out)
    }
    & $adbPath -s $device shell sync 2>&1 | Out-Null
    Write-Host "Waiting 30 seconds before you reboot (package state is written lazily)..."
    Start-Sleep -Seconds 30
    $disabled = @(& $adbPath -s $device shell "pm list packages -d" 2>&1 | Where-Object { $_ -match "^package:" } | ForEach-Object { $_ -replace "^package:", "" })
    Write-Host "Still disabled: $($disabled.Count)"
    $disabled | ForEach-Object { Write-Host "  $_" }
    & $adbPath disconnect $device 2>&1 | Out-Null
    exit 0
}

if (-not $SkipAerial) {
    Write-Host "`n=== Installing Aerial TV (official download) ===" -ForegroundColor Cyan
    $downloads = Join-Path $PSScriptRoot "downloads"
    if (-not (Test-Path -LiteralPath $downloads)) {
        New-Item -ItemType Directory -Force -Path $downloads | Out-Null
    }
    $apk = Join-Path $downloads "aerial-standard.apk"
    $valid = $false
    if (Test-Path -LiteralPath $apk) {
        $bytes = [System.IO.File]::ReadAllBytes($apk)
        $valid = ($bytes.Length -gt 1000000 -and $bytes[0] -eq 0x50 -and $bytes[1] -eq 0x4B)
    }
    if (-not $valid) {
        $ProgressPreference = "SilentlyContinue"
        try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
        $urls = @(
            "https://aerial.qust.me/download/aerial-standard.apk",
            "https://github.com/pengchujin/aerial-tv/releases/latest/download/aerial-standard.apk"
        )
        foreach ($u in $urls) {
            try {
                Write-Host "  downloading $u"
                Invoke-WebRequest -Uri $u -OutFile $apk -UseBasicParsing -TimeoutSec 180
                if (Test-Path -LiteralPath $apk) {
                    $bytes = [System.IO.File]::ReadAllBytes($apk)
                    if ($bytes.Length -gt 1000000 -and $bytes[0] -eq 0x50 -and $bytes[1] -eq 0x4B) { $valid = $true; break }
                }
            } catch {
                Write-Host "  download failed: $($_.Exception.Message)" -ForegroundColor Yellow
            }
        }
    }
    if (-not $valid) {
        Write-Host "ERROR: could not obtain a valid aerial-standard.apk. Download it manually from https://github.com/pengchujin/aerial-tv/releases and place it at: $apk" -ForegroundColor Red
        & $adbPath disconnect $device 2>&1 | Out-Null
        exit 1
    }
    $out = (& $adbPath -s $device install -r $apk 2>&1 | Out-String)
    if ($out -notmatch "Success") {
        Write-Host "ERROR: adb install failed:`n$out" -ForegroundColor Red
        & $adbPath disconnect $device 2>&1 | Out-Null
        exit 1
    }
    Write-Host "  APK installed: Success"

    $aerialCmds = @(
        "pm grant app.orchard.tv android.permission.ACCESS_FINE_LOCATION",
        "pm grant app.orchard.tv android.permission.WRITE_SECURE_SETTINGS",
        "appops set app.orchard.tv SYSTEM_ALERT_WINDOW allow",
        "appops set app.orchard.tv WRITE_SETTINGS allow",
        "appops set app.orchard.tv REQUEST_INSTALL_PACKAGES allow",
        "appops set app.orchard.tv GET_USAGE_STATS allow",
        "appops set app.orchard.tv android:get_usage_stats allow",
        "appops set app.orchard.tv ACCESS_RESTRICTED_SETTINGS allow",
        "cmd notification allow_listener app.orchard.tv/app.orchard.tv.guard.RevivalListener"
    )
    foreach ($c in $aerialCmds) { & $adbPath -s $device shell $c 2>&1 | Out-Null }
    & $adbPath -s $device shell am start -W -n app.orchard.tv/.MainActivity 2>&1 | Out-Null
    Start-Sleep -Seconds 4
    & $adbPath -s $device shell cmd package compile -m speed -f app.orchard.tv 2>&1 | Out-Host
    & $adbPath -s $device shell am broadcast -a app.orchard.tv.CONFIG -n app.orchard.tv/.guard.ConfigReceiver --ez keep_adb true 2>&1 | Select-Object -Last 1 | Out-Host
    Start-Sleep -Seconds 1
    & $adbPath -s $device shell am start -W -n app.orchard.tv/.MainActivity 2>&1 | Select-Object -Last 2 | Out-Host
}

if (-not $SkipSettings) {
    Write-Host "`n=== Writing system settings ===" -ForegroundColor Cyan
    $settings = @(
        @("system", "str_killbackgroud_pkg_white_list", "app.orchard.tv"),
        @("system", "screen_saver_timeout", "120000"),
        # Power key: 0 = screen off (XiaoAI mode), 1 = standby, 2 = shutdown.
        @("system", "mitv.short.power.action", "2"),
        @("system", "short_power_action_view_id", "2"),
        @("global", "picture_auto_switch", "0")
    )
    foreach ($s in $settings) {
        & $adbPath -s $device shell "settings put $($s[0]) $($s[1]) $($s[2])" 2>&1 | Out-Null
        Write-Host "  set $($s[0]) $($s[1]) = $($s[2])"
    }
    # SDR Filmmaker Mode = Xiaomi scene 21 on this firmware.
    & $adbPath -s $device shell "am broadcast -a com.xiaomi.mitv.settings.setSceneMode --ei scenemode 21" 2>&1 | Select-Object -Last 1 | Out-Host
    Start-Sleep -Seconds 1
    Write-Host "  (Animations are left at stock. global disable_back_home_whitelist is NOT touched.)"
}

if (-not $SkipDebloat) {
    Write-Host "`n=== Freezing packages (pm disable-user --user 0) ===" -ForegroundColor Cyan
    foreach ($p in $packages) {
        $out = (& $adbPath -s $device shell "pm disable-user --user 0 $p" 2>&1 | Out-String).Trim()
        Write-Host ("  {0,-45} {1}" -f $p, $out)
    }
    & $adbPath -s $device shell sync 2>&1 | Out-Null
    Write-Host "`nWaiting 30 seconds so package state is written to disk (DO NOT reboot earlier)..." -ForegroundColor Yellow
    Start-Sleep -Seconds 30
    $disabled = @(& $adbPath -s $device shell "pm list packages -d" 2>&1 | Where-Object { $_ -match "^package:" } | ForEach-Object { $_ -replace "^package:", "" })
    Write-Host "Disabled packages now ($($disabled.Count)):"
    $disabled | ForEach-Object { Write-Host "  $_" }
}

Write-Host "`n=== Final manual step (TV remote) ===" -ForegroundColor Yellow
Write-Host "The app store's two auto-update switches must be OFF, otherwise it can update system components and re-enable frozen packages."
Write-Host "Open the page with:"
Write-Host "  `"$adbPath`" -s $device shell am start -n com.xiaomi.mitv.appstore/.appmanager.upmanager.AutoUpdateSettingsActivity"
Write-Host "Then on the TV remote: 应用自动更新 -> 关闭 ; 桌面系统更新 -> 关闭"
Write-Host "`nThen wait at least 30s and reboot the TV; after boot run:"
Write-Host "  powershell -ExecutionPolicy Bypass -File `"$PSScriptRoot\check-tv.ps1`" -TvIp $TvIp"
Write-Host "`nHDR10+ and HDR Vivid do not have Filmmaker Mode on this firmware (see docs/device-notes.md)."
& $adbPath disconnect $device 2>&1 | Out-Null
