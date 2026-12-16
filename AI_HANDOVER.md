# AI_HANDOVER — Android TV emulator tools (Windows)

> Project: **Android TV emulator tools (Windows)** · Repository: https://github.com/FenerHotspur/androidtv-emulator-araclari · Default branch: `main` · Docs written 2026-12-17 during the GitHub migration.

This file is written for any AI assistant (ChatGPT, Gemini, Claude, …) or human developer taking over. It is self-contained: you do not need previous chat history.

## 1. What the project does
Batch/PowerShell scripts that install an Android TV emulator under C:\Android\sdk, start it, install the newest RetroVision APK and take VHS-store screenshots.

## 2. Technology and architecture (short; details in ARCHITECTURE.md)
Windows batch + PowerShell; Android SDK command-line tools, emulator, Android TV system image.

Repository layout:
- 0_hizlandirma_ac.bat / accel.ps1 — enable hardware acceleration
- 1_kur.bat / setup.ps1 — install SDK, emulator and TV image
- 2_RetroVision_ac.bat / run.ps1 — start emulator, install and open RetroVision
- 3_vhs_skaermbilleder.bat / vhs_shots.ps1 — screenshots
- README.txt (Danish)

## 3. Current status
**Works (as recorded by the project files; re-verify before relying on it):**
- Used for RetroVision Danmark testing (Dec 2026)

**Does not work / known problems:**
- Paths are hard-coded for the owner's laptop

## 4. Install, build, run
1. Run 1_kur.bat once, then 2_RetroVision_ac.bat.

## 5. Test
- Manual. CI: PowerShell syntax parse.

CI: `.github/workflows/ci.yml` (powershell).

## 6. Next tasks (in order)
1. Parameterise paths (SDK dir, APK path)

## 7. Important decisions already taken
- Separate SDK from Unity's SDK

## 8. Do not change without understanding the dependencies
- setup.ps1 downloads large SDK images

## 9. What is NOT in this repository (and why)
- logs/

## 10. History
One snapshot commit.

## 11. Rules for whoever continues
- The owner (GitHub: FenerHotspur) makes product decisions; ask before purchases, publishing, deleting, or changing visibility.
- Work on a branch, open a pull request, describe what you tested. Never force-push the default branch.
- Never commit secrets: keystores, passwords, API keys, Plex tokens, `.env` files, `local.properties`.
- Keep this file, PROJECT_STATUS.md and CHANGELOG.md updated in the same pull request as the change.
- A successful command is not proof: re-read/re-run to verify, and write down what was not tested.
