param(
    [Parameter(Mandatory = $true)]
    [string]$TvIp,
    [int]$Port = 5555,
    [string]$Adb = ""
)

# Re-enable the 14 packages disabled by this guide (pm enable). Nothing is uninstalled by the guide,
# so this restores the original enabled state of those packages.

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

Write-Host "Connecting to $device ..."
& $adbPath connect $device 2>&1 | Out-Host
Start-Sleep -Seconds 1
$state = (& $adbPath -s $device get-state 2>&1 | Out-String).Trim()
if ($state -ne "device") {
    Write-Host "ERROR: TV state is '$state' (need 'device'). Enable ADB on the TV and allow this PC." -ForegroundColor Red
    exit 1
}

Write-Host "`n=== Unfreezing packages (pm enable) ===" -ForegroundColor Cyan
foreach ($p in $packages) {
    $out = (& $adbPath -s $device shell "pm enable $p" 2>&1 | Out-String).Trim()
    Write-Host ("  {0,-45} {1}" -f $p, $out)
}
& $adbPath -s $device shell sync 2>&1 | Out-Null
Write-Host "`nWaiting 30 seconds before you reboot (package state is written lazily)..." -ForegroundColor Yellow
Start-Sleep -Seconds 30
$disabled = @(& $adbPath -s $device shell "pm list packages -d" 2>&1 | Where-Object { $_ -match "^package:" } | ForEach-Object { $_ -replace "^package:", "" })
Write-Host "Still disabled: $($disabled.Count)"
$disabled | ForEach-Object { Write-Host "  $_" }
Write-Host "`nNote: the Aerial app is still installed. Remove it with: adb -s $device uninstall app.orchard.tv"
& $adbPath disconnect $device 2>&1 | Out-Null
