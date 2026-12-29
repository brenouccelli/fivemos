@echo off
:: No administrator prompt: the same as Never notify in the Windows settings
title Fivem OS - Disable UAC
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Disabling UAC, the administrator permission prompt...
echo  Warning: any program will be able to become administrator without asking.
call :write "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" EnableLUA 1
call :write "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" ConsentPromptBehaviorAdmin 0
call :write "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" PromptOnSecureDesktop 0

echo.
if defined failed (echo  Part of it did not work. Restart the PC and run this file again.) else echo  Done. It is already in effect.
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
