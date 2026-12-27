@echo off
:: The same services and the Prefetch off, as Fivem OS comes
title Fivem OS - Disable competitive mode
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Disabling the services that FiveM servers check...
:: the event log (EventLog) stays on: Fivem OS never turns it off
call :service PcaSvc disabled
call :service DPS disabled
call :service SysMain disabled
call :service DusmSvc disabled
call :service DiagTrack disabled
call :service WdiServiceHost disabled
call :service WdiSystemHost disabled
call :service bam disabled
call :write "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" EnablePrefetcher 0
call :write "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" EnableSuperfetch 0
call :write "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" EnableBootTrace 0
call :write "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" SfTracingState 0
reg query "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot" >nul 2>&1 && reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot" /v Start /t REG_DWORD /d 0 /f >nul 2>&1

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

:: writes the number %3 to the value %2 of the key %1
:write
reg add %1 /v %2 /t REG_DWORD /d %3 /f >nul 2>&1 && exit /b
echo  Failed: %2
set "failed=1"
exit /b
