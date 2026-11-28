@echo off
rem Builds the one-folder package: package\dist\ with victory.exe, Play.exe, Play.ps1 and the DLSS downloader.
rem Needs Rust (https://rustup.rs). Copy everything in dist\ next to game_scarlett_master.exe, run
rem Get-NVIDIA-DLSS.cmd once, then double-click Play.exe.
setlocal
cd /d "%~dp0"
where cargo >nul 2>nul || (echo Install Rust first: https://rustup.rs & exit /b 1)
pushd ..
cargo build --release --locked -p victory || (popd & exit /b 1)
popd
if exist dist rmdir /s /q dist
mkdir dist\scripts
copy /y ..\target\release\victory.exe dist\ >nul
copy /y Play.ps1 dist\ >nul
copy /y Get-NVIDIA-DLSS.cmd dist\ >nul
copy /y scripts\get-nvidia-sdks.ps1 dist\scripts\ >nul
copy /y ..\LICENSE dist\ >nul
"%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" -nologo -out:dist\Play.exe -target:exe Play.cs || exit /b 1
echo.
echo Done: %~dp0dist
