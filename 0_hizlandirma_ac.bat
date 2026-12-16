@echo off
rem Slaar Windows Hypervisor Platform til (kraever administrator + genstart). Fortryd: Windows-funktioner, fjern fluebenet.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0accel.ps1"
