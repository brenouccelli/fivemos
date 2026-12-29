@echo off
:: CFG, SEHOP, ASLR and DEP at the Windows default, for the anticheats that ask for them (Valorant, FACEIT)
title Fivem OS - Enable anticheat protections
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Enabling the protections some anticheats ask for: CFG, SEHOP, ASLR and DEP...
call :delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" EnableCfg
call :delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" MoveImages
call :delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" KernelSEHOPEnabled
:: DEP (NX): only touched if someone turned it off
bcdedit /enum {current} 2>nul | findstr /i "AlwaysOff" >nul && (bcdedit /set {current} nx OptIn >nul 2>&1 || (echo  Failed: DEP& set "failed=1"))

echo.
if defined failed (echo  Part of it did not work. Restart the PC and run this file again.) else echo  Done. Restart the PC for it to take effect.
echo.
echo  Press any key to close.
pause >nul
exit /b

:: deletes the value %2 of the key %1: without it Windows uses the default
:delete
reg query %1 /v %2 >nul 2>&1 || exit /b
reg delete %1 /v %2 /f >nul 2>&1 && exit /b
echo  Failed: %2
set "failed=1"
exit /b
