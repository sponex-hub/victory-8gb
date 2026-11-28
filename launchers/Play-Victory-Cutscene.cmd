@echo off
cd /d "%~dp0"
echo Starting VIctory for the opening cutscene (no DLSS or frame generation; textures may go over the card's memory budget).
echo Logs are in victory-rtx-local\nvidia-source\test-logs.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Play-Victory-FrameGen.ps1" -Cutscene > "%~dp0victory-rtx-local\nvidia-source\cutscene-console.log" 2>&1
if errorlevel 1 pause
