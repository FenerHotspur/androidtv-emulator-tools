# Starts the Android TV emulator (if needed), installs the newest RetroVision APK and opens it.
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
New-Item -ItemType Directory -Force (Join-Path $root 'logs') | Out-Null
$log = Join-Path $root 'logs\run_log.txt'
"=== $(Get-Date) ===" | Out-File $log -Encoding utf8
function L($m) { "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }
$sdk = 'C:\Android\sdk'
$adb = "$sdk\platform-tools\adb.exe"; $emu = "$sdk\emulator\emulator.exe"
$env:ANDROID_HOME = $sdk; $env:ANDROID_SDK_ROOT = $sdk
if (-not (Test-Path $emu)) { L "FEJL: emulatoren er ikke installeret (kør 1_kur.bat)"; L "=== BITTI ==="; exit 1 }
$devs = (& $adb devices) -join "`n"
if ($devs -notmatch 'emulator-\d+\s+device') {
    L "Starter emulator…"
    Start-Process $emu -ArgumentList '-avd', 'RetroVision_TV', '-no-snapshot-save'
}
& $adb wait-for-device
$t = 0
while ($t -lt 240) {
    $b = (& $adb shell getprop sys.boot_completed 2>$null | Out-String).Trim()
    if ($b -eq '1') { break }
    Start-Sleep 3; $t += 3
}
L "Boot: $t s (boot_completed=$b)"
$apk = Get-ChildItem (Join-Path $root '..\RetroVisionDanmark\release\*.apk') | Sort-Object LastWriteTime -Descending | Select-Object -First 1
L "APK: $($apk.Name)"
& $adb install -r $apk.FullName *>> $log
& $adb shell am start -n dk.sefblood.retrovision/.MainActivity *>> $log
Start-Sleep 10
& $adb shell screencap -p /sdcard/rv.png
& $adb pull /sdcard/rv.png (Join-Path $root 'logs\skaerm.png') *>> $log
& $adb shell getprop ro.build.version.release *>> $log
& $adb shell getprop ro.product.model *>> $log
L "=== BITTI ==="
