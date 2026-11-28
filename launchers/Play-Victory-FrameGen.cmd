@echo off
cd /d "%~dp0"
echo Starting VIctory with DLSS and frame generation. Logs are in victory-rtx-local\nvidia-source\test-logs.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Play-Victory-FrameGen.ps1" > "%~dp0victory-rtx-local\nvidia-source\framegen-console.log" 2>&1
if errorlevel 1 pause
