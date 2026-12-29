@echo off
:: Windows diagnostic services (Troubleshoot) off, as Fivem OS comes
title Fivem OS - Disable troubleshooting
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Disabling Windows troubleshooting...
for %%s in (DPS WdiServiceHost WdiSystemHost) do call :service %%s disabled
for %%s in (DPS WdiServiceHost WdiSystemHost) do sc stop %%s >nul 2>&1
:: hides the Troubleshoot page in Settings again
set "pages="
for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v SettingsPageVisibility 2^>nul ^| findstr /i "REG_SZ"') do set "pages=%%b"
if defined pages reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v SettingsPageVisibility /t REG_SZ /d "%pages:;troubleshoot=%;troubleshoot" /f >nul 2>&1

echo.
if defined failed (echo  Part of it did not work. Restart the PC and run this file again.) else echo  Done. Restart the PC for it to take effect.
echo.
echo  Press any key to close.
pause >nul
exit /b

:: service or driver (%1) with startup type %2; anything this PC does not have is skipped
:service
sc query %1 >nul 2>&1
if errorlevel 1060 if not errorlevel 1061 exit /b
sc config %1 start= %2 >nul 2>&1 && exit /b
echo  Failed: %1
set "failed=1"
exit /b
