@echo off
:: Bluetooth drivers and services off
title Fivem OS - Disable Bluetooth
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Disable Bluetooth?
echo  Bluetooth headphones, controllers, keyboards and mice stop working.
echo  Press any key to continue, or close this window to give up.
pause >nul
echo.
echo  Disabling Bluetooth...
for %%s in (BTHUSB BTHPORT BthMini BthEnum BthLEEnum BthPan BTHMODEM BthA2dp BthHFEnum HidBth RFCOMM Microsoft_Bluetooth_AvrcpTransport bthserv BTAGService BthAvctpSvc) do call :service %%s disabled
call :template BluetoothUserService 4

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

:: per-user service (%1): sc does not change these, so it goes through the registry
:template
reg query "HKLM\SYSTEM\CurrentControlSet\Services\%1" >nul 2>&1 || exit /b
reg add "HKLM\SYSTEM\CurrentControlSet\Services\%1" /v Start /t REG_DWORD /d %2 /f >nul 2>&1 && exit /b
echo  Failed: %1
set "failed=1"
exit /b
