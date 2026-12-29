@echo off
:: Microsoft Store and the services of the Xbox app off, as Fivem OS comes
title Fivem OS - Disable Microsoft Store and Xbox
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Disabling the Microsoft Store and the Xbox services...
powershell -NoProfile -Command "Get-AppxPackage Microsoft.WindowsStore | Remove-AppxPackage" >nul 2>&1
call :write "HKLM\SOFTWARE\Policies\Microsoft\WindowsStore" RemoveWindowsStore 1
call :write "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" DoNotConnectToWindowsUpdateInternetLocations 1
sc stop InstallService >nul 2>&1
sc stop wuauserv >nul 2>&1
call :service wuauserv disabled
call :service UsoSvc disabled
call :service DoSvc disabled
call :service InstallService disabled
call :service XblAuthManager disabled
call :service XblGameSave disabled
call :service XboxNetApiSvc disabled
:: The cleanup of Fivem OS goes back to disabling wuauserv and InstallService at every boot
set "CLEANUP=%SystemRoot%\FiveMApps\cleanup.cmd"
if exist "%CLEANUP%" powershell -NoProfile -Command "$e=[Text.Encoding]::GetEncoding(28591); $t=[IO.File]::ReadAllText($env:CLEANUP,$e); [IO.File]::WriteAllText($env:CLEANUP,[regex]::Replace($t,'(?m)^:: Store: ',''),$e)" >nul 2>&1 || (echo  Failed: cleanup.cmd& set "failed=1")
echo.
echo  Installed games and apps stay on the PC. To remove them, use Configuracoes (Settings), Aplicativos (Apps).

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
