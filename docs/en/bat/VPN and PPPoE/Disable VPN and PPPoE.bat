@echo off
:: VPN and PPPoE services of Windows itself off. VPN programs with their own driver do not change
title Fivem OS - Disable VPN and PPPoE
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Disable the Windows VPN and PPPoE?
echo  If this PC connects to the internet with a username and password, without a router, it loses its internet.
echo  Press any key to continue, or close this window to give up.
pause >nul
echo.
echo  Disabling the Windows VPN and PPPoE...
call :service RasMan disabled
call :service SstpSvc disabled
sc stop RasMan >nul 2>&1
sc stop SstpSvc >nul 2>&1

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
