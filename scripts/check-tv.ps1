param(
    [Parameter(Mandatory = $true)]
    [string]$TvIp,
    [int]$Port = 5555,
    [string]$Adb = ""
)

# Read-only health check for a Xiaomi TV S Pro 2026 (MiTV-MFFU0) managed with this guide.
# Does not modify anything on the TV.

$ErrorActionPreference = "Continue"

if ($Adb) {
    if (-not (Test-Path -LiteralPath $Adb)) { Write-Host "ERROR: adb not found at: $Adb" -ForegroundColor Red; exit 1 }
    $adbPath = (Resolve-Path -LiteralPath $Adb).Path
} else {
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { $adbPath = $cmd.Source }
    elseif (Test-Path -LiteralPath (Join-Path $env:USERPROFILE "platform-tools\adb.exe")) { $adbPath = Join-Path $env:USERPROFILE "platform-tools\adb.exe" }
    else { Write-Host "ERROR: adb not found. Install Android platform-tools or pass -Adb <path>." -ForegroundColor Red; exit 1 }
}

$device = "$TvIp`:$Port"
& $adbPath connect $device 2>&1 | Out-Null
Start-Sleep -Seconds 1
$state = (& $adbPath -s $device get-state 2>&1 | Out-String).Trim()
if ($state -ne "device") {
    Write-Host "TV state: $state (need 'device'). Enable ADB on the TV or allow this PC on the TV prompt." -ForegroundColor Red
    exit 1
}

Write-Host "=== Device ==="
& $adbPath -s $device shell "getprop ro.product.model; getprop ro.build.display.id; getprop ro.build.version.release; getprop ro.build.version.sdk" 2>&1 | ForEach-Object { "  $_" }
$focus = (& $adbPath -s $device shell "dumpsys window | grep mCurrentFocus" 2>&1 | Out-String).Trim()
Write-Host "  focus: $focus"

Write-Host "`n=== Aerial ==="
$ver = (& $adbPath -s $device shell "dumpsys package app.orchard.tv | grep versionName=" 2>&1 | Out-String)
$verLine = (($ver -split "`n") | Where-Object { $_ -match "versionName=" } | Select-Object -First 1)
if ($verLine) { Write-Host "  $($verLine.Trim())" } else { Write-Host "  (Aerial not installed)" }
$guard = (& $adbPath -s $device shell "dumpsys accessibility | grep -c -E 'label=(Aerial|app.orchard.tv)'" 2>&1 | Out-String).Trim()
Write-Host "  HomeGuard running count: $guard (expected 1)"
$a11y = (& $adbPath -s $device shell "settings get secure enabled_accessibility_services" 2>&1 | Out-String).Trim()
Write-Host "  accessibility: $a11y"

Write-Host "`n=== Disabled packages ==="
$disabled = @(& $adbPath -s $device shell "pm list packages -d | sort" 2>&1 | Where-Object { $_ -match "^package:" } | ForEach-Object { $_ -replace "^package:", "" })
$disabled | ForEach-Object { Write-Host "  $_" }
Write-Host "  count: $($disabled.Count) (guide's list has 14)"

Write-Host "`n=== Settings ==="
$keys = @(
    "global adb_enabled",
    "system str_killbackgroud_pkg_white_list",
    "global disable_back_home_whitelist",
    "system screen_saver_timeout",
    "global window_animation_scale",
    "global animator_duration_scale",
    "global transition_animation_scale",
    "global picture_auto_switch",
    "global picture_mode",
    "global settings.previous.picmode",
    "global picture_mode_dolby"
)
foreach ($k in $keys) {
    $v = (& $adbPath -s $device shell "settings get $k" 2>&1 | Out-String).Trim()
    Write-Host ("  {0,-45} {1}" -f $k, $v)
}

Write-Host "`n=== Installed apps (versionName) ==="
$apps = @(
    "app.orchard.tv",
    "com.netease.filmlytv",
    "org.courville.nova",
    "com.github.mytv.android",
    "org.smarttube.stable",
    "com.limelight",
    "org.jellyfin.androidtv",
    "org.xbmc.kodi",
    "com.xycz.simple_live_tv"
)
foreach ($p in $apps) {
    $raw = (& $adbPath -s $device shell "dumpsys package $p | grep versionName=" 2>&1 | Out-String)
    $v = (($raw -split "`n") | Where-Object { $_ -match "versionName=" } | Select-Object -First 1)
    if (-not $v) { $v = "(not installed)" }
    Write-Host ("  {0,-32} {1}" -f $p, $v.Trim())
}

Write-Host "`n=== Storage / memory ==="
& $adbPath -s $device shell "df -h /data | tail -1; cat /proc/meminfo | grep -E 'MemAvailable'" 2>&1 | ForEach-Object { "  $($_.Trim())" }
& $adbPath disconnect $device 2>&1 | Out-Null
