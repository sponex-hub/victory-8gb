@echo off
cd /d "%~dp0"
echo Starting VIctory. Render and FPS logs are in victory-rtx-local\nvidia-source\test-logs.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Play-Victory-Logged.ps1" > "%~dp0victory-rtx-local\nvidia-source\launcher-console.log" 2>&1
if errorlevel 1 pause
