@echo off
:: CFG, SEHOP and ASLR off, as Fivem OS comes. DEP stays on: FACEIT and Valorant do not open without it
title Fivem OS - Disable anticheat protections
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Disabling CFG, SEHOP and ASLR, as Fivem OS comes...
echo  DEP stays on.
call :write "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" EnableCfg 0
call :write "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" MoveImages 0
call :write "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" KernelSEHOPEnabled 0

echo.
if defined failed (echo  Part of it did not work. Restart the PC and run this file again.) else echo  Done. Restart the PC for it to take effect.
echo.
echo  Press any key to close.
pause >nul
exit /b

:: writes the number %3 to the value %2 of the key %1
:write
reg add %1 /v %2 /t REG_DWORD /d %3 /f >nul 2>&1 && exit /b
echo  Failed: %2
set "failed=1"
exit /b
