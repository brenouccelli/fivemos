@echo off
:: CFG, SEHOP and ASLR off, and no page file with 32 GB of RAM or more, as Fivem OS comes. The rest of the fix stays
title Fivem OS - Undo Fortnite fix
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Undoing the Fortnite fix: protections and page file as Fivem OS comes...
echo  Visual C++ and the anticheat of the game stay installed.
set "MM=HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
call :write "%MM%" EnableCfg 0
call :write "%MM%" MoveImages 0
call :write "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" KernelSEHOPEnabled 0
:: 31 and not 32: the video built into the processor takes a little of the RAM
powershell -NoProfile -Command "if ([math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB) -ge 31) {exit 32}" >nul 2>&1
if "%errorlevel%"=="32" call :nopagefile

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

:: turns the page file off, only if it is the one managed by Windows
:nopagefile
reg query "%MM%" /v PagingFiles 2>nul | findstr /l "?:" >nul || exit /b
reg add "%MM%" /v PagingFiles /t REG_MULTI_SZ /d "" /f >nul 2>&1 && exit /b
echo  Failed: page file
set "failed=1"
exit /b
