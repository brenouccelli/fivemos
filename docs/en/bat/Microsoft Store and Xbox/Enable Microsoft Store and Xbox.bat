@echo off
:: Microsoft Store and the services of the Xbox app. Automatic Windows updates stay off (NoAutoUpdate is not touched)
title Fivem OS - Enable Microsoft Store and Xbox
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Enabling the Microsoft Store and the Xbox services...
call :delete "HKLM\SOFTWARE\Policies\Microsoft\WindowsStore" RemoveWindowsStore
call :delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" DoNotConnectToWindowsUpdateInternetLocations
call :service wuauserv demand
call :service UsoSvc demand
call :service DoSvc demand
call :service InstallService demand
call :service XblAuthManager demand
call :service XblGameSave demand
call :service XboxNetApiSvc demand
:: only the ones that are disabled: the Store and the Microsoft account need them
for %%s in (ClipSVC LicenseManager wlidsvc TokenBroker BITS) do call :isoff %%s && call :service %%s demand
:: The cleanup of Fivem OS disables wuauserv and InstallService again at every boot: these lines of it become comments
set "CLEANUP=%SystemRoot%\FiveMApps\cleanup.cmd"
if exist "%CLEANUP%" powershell -NoProfile -Command "$e=[Text.Encoding]::GetEncoding(28591); $t=[IO.File]::ReadAllText($env:CLEANUP,$e); [IO.File]::WriteAllText($env:CLEANUP,[regex]::Replace($t,'(?m)^(?=sc (stop|config) (wuauserv|InstallService) )',':: Store: '),$e)" >nul 2>&1 || (echo  Failed: cleanup.cmd& set "failed=1")
sc start wuauserv >nul 2>&1
sc start InstallService >nul 2>&1
echo.
echo  Installing the Microsoft Store. It can take up to 10 minutes: keep this window open...
powershell -NoProfile -Command "$n='Microsoft.WindowsStore'; if (Get-AppxPackage $n) {exit 0}; $w=$env:SystemRoot+'\System32\wsreset.exe'; if (-not (Test-Path $w)) {exit 2}; Start-Process $w '-i'; for ($i=0; $i -lt 60; $i++) {Start-Sleep 10; if (Get-AppxPackage $n) {exit 0}}; exit 1"
if errorlevel 2 (echo  This Windows does not have wsreset.exe, which installs the Microsoft Store.& set "failed=1") else if errorlevel 1 (echo  The Microsoft Store has not shown up yet. Check the internet, restart the PC and run this file again.& set "failed=1") else echo  The Microsoft Store is installed.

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

:: service %1 with startup type %2; anything this PC does not have is skipped. Some services only obey SYSTEM: when
:: sc does not work here, a task does the same as SYSTEM
:service
reg query "HKLM\SYSTEM\CurrentControlSet\Services\%1" >nul 2>&1 || exit /b
sc config %1 start= %2 >nul 2>&1
call :isoff %1
if %2==disabled (if not errorlevel 1 exit /b) else (if errorlevel 1 exit /b)
schtasks /create /tn "Fivem OS Store" /sc once /st 00:00 /ru SYSTEM /rl highest /tr "sc.exe config %1 start= %2" /f >nul 2>&1
schtasks /run /tn "Fivem OS Store" >nul 2>&1
ping -n 4 127.0.0.1 >nul
schtasks /delete /tn "Fivem OS Store" /f >nul 2>&1
call :isoff %1
if %2==disabled (if not errorlevel 1 exit /b) else (if errorlevel 1 exit /b)
echo  Failed: %1
set "failed=1"
exit /b

:: errorlevel 0 = the service %1 is disabled
:isoff
reg query "HKLM\SYSTEM\CurrentControlSet\Services\%1" /v Start 2>nul | findstr /e /c:"0x4" >nul
exit /b %errorlevel%
