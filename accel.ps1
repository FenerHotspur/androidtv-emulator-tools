# Turns on Windows Hypervisor Platform (needed by the Android emulator on AMD CPUs). Needs admin; takes effect after a restart.
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$log = Join-Path $root 'logs\accel_log.txt'
"=== $(Get-Date) ===" | Out-File $log -Encoding utf8
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    "Beder om administrator-adgang (UAC)…" | Out-File $log -Append -Encoding utf8
    Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$($MyInvocation.MyCommand.Path)`""
    exit
}
$f = Get-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform
"Foer: $($f.State)" | Out-File $log -Append -Encoding utf8
if ($f.State -ne 'Enabled') {
    $r = Enable-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform -All -NoRestart
    "Efter: $((Get-WindowsOptionalFeature -Online -FeatureName HypervisorPlatform).State) | Genstart kraeves: $($r.RestartNeeded)" | Out-File $log -Append -Encoding utf8
}
"=== BITTI ===" | Out-File $log -Append -Encoding utf8
