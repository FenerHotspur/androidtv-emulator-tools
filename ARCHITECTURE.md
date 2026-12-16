# Architecture — Android TV emulator tools (Windows)
> Project: **Android TV emulator tools (Windows)** · Repository: https://github.com/FenerHotspur/androidtv-emulator-araclari · Default branch: `main` · Docs written 2026-12-17 during the GitHub migration.

## Stack
Windows batch + PowerShell; Android SDK command-line tools, emulator, Android TV system image.

## Components / folders
- 0_hizlandirma_ac.bat / accel.ps1 — enable hardware acceleration
- 1_kur.bat / setup.ps1 — install SDK, emulator and TV image
- 2_RetroVision_ac.bat / run.ps1 — start emulator, install and open RetroVision
- 3_vhs_skaermbilleder.bat / vhs_shots.ps1 — screenshots
- README.txt (Danish)

## Key decisions
- Separate SDK from Unity's SDK

## Sensitive areas
- setup.ps1 downloads large SDK images
