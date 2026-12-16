# RetroVision: installs an Android TV emulator in C:\Android\sdk (separate from Unity's SDK). Safe to run again.
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
New-Item -ItemType Directory -Force (Join-Path $root 'logs') | Out-Null
$log = Join-Path $root 'logs\setup_log.txt'
"=== $(Get-Date) ===" | Out-File $log -Encoding utf8
function L($m) { "$((Get-Date).ToString('HH:mm:ss')) $m" | Out-File $log -Append -Encoding utf8 }

$sdk = 'C:\Android\sdk'
$unity = 'C:\Program Files\Unity\Hub\Editor\6000.6.9f1\Editor\Data\PlaybackEngines\AndroidPlayer'
if (Test-Path "$unity\OpenJDK\bin\java.exe") { $env:JAVA_HOME = "$unity\OpenJDK" }
$env:ANDROID_HOME = $sdk; $env:ANDROID_SDK_ROOT = $sdk
L "JAVA_HOME=$env:JAVA_HOME"

$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$cs = Get-CimInstance Win32_ComputerSystem
L "CPU: $($cpu.Name) | VT i BIOS: $($cpu.VirtualizationFirmwareEnabled) | Hypervisor aktiv: $($cs.HypervisorPresent) | RAM: $([math]::Round($cs.TotalPhysicalMemory/1GB,1)) GB"
$free = (Get-PSDrive C).Free / 1GB
L ("C: ledig: {0:N1} GB" -f $free)
if ($free -lt 6) { L "FEJL: under 6 GB ledig på C:"; L "=== BITTI ==="; exit 1 }

New-Item -ItemType Directory -Force $sdk | Out-Null
$sm = "$sdk\cmdline-tools\latest\bin\sdkmanager.bat"
if (-not (Test-Path $sm)) {
    L "Henter cmdline-tools fra Google…"
    $repo = (Invoke-WebRequest -UseBasicParsing 'https://dl.google.com/android/repository/repository2-3.xml').Content
    $nums = [regex]::Matches($repo, 'commandlinetools-win-(\d+)_latest\.zip') | ForEach-Object { [int64]$_.Groups[1].Value } | Sort-Object -Descending
    if (-not $nums) { L "FEJL: fandt ikke cmdline-tools"; L "=== BITTI ==="; exit 1 }
    $url = "https://dl.google.com/android/repository/commandlinetools-win-$($nums[0])_latest.zip"
    $zip = "$env:TEMP\cmdline-tools.zip"
    L "URL: $url"
    curl.exe -L -s -o $zip $url
    $tmp = "$env:TEMP\cmdline-tools-x"
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    Expand-Archive $zip $tmp -Force
    New-Item -ItemType Directory -Force "$sdk\cmdline-tools" | Out-Null
    Remove-Item -Recurse -Force "$sdk\cmdline-tools\latest" -ErrorAction SilentlyContinue
    Move-Item "$tmp\cmdline-tools" "$sdk\cmdline-tools\latest"
    Remove-Item $zip -ErrorAction SilentlyContinue
}
L "sdkmanager: $(Test-Path $sm)"

L "Accepterer licenser…"
(("y`n") * 60) | & $sm --sdk_root=$sdk --licenses *>> $log
L "Henter emulator og platform-tools…"
& $sm --sdk_root=$sdk "emulator" "platform-tools" *>> $log

L "Installerer Android 14 TV-image (samme version som Thomson-TV'et)…"
$img = 'system-images;android-34;android-tv;x86'
$imgDir = "$sdk\system-images\android-34\android-tv\x86"
if (-not (Test-Path "$imgDir\system.img")) { & $sm --sdk_root=$sdk $img *>> $log }
if (-not (Test-Path "$imgDir\system.img")) { & $sm --sdk_root=$sdk 'system-images/android-34/android-tv/x86' *>> $log }
if (-not (Test-Path "$imgDir\system.img")) { L "FEJL: TV-imaget blev ikke installeret"; L "=== BITTI ==="; exit 1 }
L "Image OK: $imgDir"
$avd = "$sdk\cmdline-tools\latest\bin\avdmanager.bat"
L "Opretter AVD RetroVision_TV…"
"no" | & $avd create avd -n RetroVision_TV -k $img -d tv_1080p --force *>> $log
$cfg = "$env:USERPROFILE\.android\avd\RetroVision_TV.avd\config.ini"
if (Test-Path $cfg) {
    $c = Get-Content $cfg | Where-Object { $_ -notmatch '^(hw\.ramSize|hw\.keyboard|hw\.gpu\.enabled|hw\.gpu\.mode|disk\.dataPartition\.size)=' }
    $c += 'hw.ramSize=2048', 'hw.keyboard=yes', 'hw.gpu.enabled=yes', 'hw.gpu.mode=auto', 'disk.dataPartition.size=4G'
    $c | Set-Content $cfg -Encoding ascii
    L "AVD konfigureret (2 GB RAM, PC-tastatur, GPU auto)"
} else { L "FEJL: AVD blev ikke oprettet" }

L "Tjekker hardware-acceleration…"
& "$sdk\emulator\emulator.exe" -accel-check *>> $log

try {
    $sh = (New-Object -ComObject WScript.Shell).CreateShortcut("$([Environment]::GetFolderPath('Desktop'))\RetroVision TV (emulator).lnk")
    $sh.TargetPath = Join-Path $root '2_RetroVision_ac.bat'
    $sh.WorkingDirectory = $root
    $sh.IconLocation = "$sdk\emulator\emulator.exe,0"
    $sh.Save()
    L "Genvej på skrivebordet oprettet"
} catch { L "Genvej kunne ikke oprettes: $_" }
L "SETUP FAERDIG"
L "=== BITTI ==="
