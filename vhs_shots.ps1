# Opens RetroVision's VHS store in the running emulator and saves screenshots to logs\
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$adb = 'C:\Android\sdk\platform-tools\adb.exe'
$log = Join-Path $root 'logs\vhs_log.txt'
"=== $(Get-Date) ===" | Out-File $log -Encoding utf8
function K($c) { & $adb shell input keyevent $c }
function Shot($n) { & $adb shell screencap -p /sdcard/s.png; & $adb pull /sdcard/s.png (Join-Path $root "logs\$n.png") 2>$null | Out-Null; "shot $n" | Out-File $log -Append -Encoding utf8 }
& $adb shell am force-stop dk.sefblood.retrovision
& $adb shell am start -n dk.sefblood.retrovision/.MainActivity | Out-Null
Start-Sleep 6
K 4; K 22; K 22
Start-Sleep 10
K 20; K 20
Start-Sleep 2; Shot 'vhs_1_ugens'
K 20; K 20
Start-Sleep 3; Shot 'vhs_2_hylde'
K 22; K 22; K 22
Start-Sleep 2; Shot 'vhs_3_hylde_flyt'
K 82
Start-Sleep 2; Shot 'vhs_4_detalje'
K 4
& $adb logcat -d -b crash -t 60 | Out-File $log -Append -Encoding utf8
& $adb logcat -d -s AndroidRuntime:E ActivityManager:W | Select-Object -Last 60 | Out-File $log -Append -Encoding utf8
& $adb shell pidof dk.sefblood.retrovision | Out-File $log -Append -Encoding utf8
"=== BITTI ===" | Out-File $log -Append -Encoding utf8
