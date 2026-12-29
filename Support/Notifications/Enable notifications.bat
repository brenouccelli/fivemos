@echo off
:: Pop-ups in the corner of the screen and Action Center at the Windows default
title Fivem OS - Enable notifications
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Enabling notifications and the Action Center...
for %%r in (HKLM HKCU) do (
    call :delete "%%r\Software\Policies\Microsoft\Windows\Explorer" DisableNotificationCenter
    call :delete "%%r\Software\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" NoToastApplicationNotification
    call :delete "%%r\Software\Policies\Microsoft\Windows\CurrentVersion\PushNotifications" NoToastApplicationNotificationOnLockScreen
)
for %%v in (NOC_GLOBAL_SETTING_TOASTS_ENABLED NOC_GLOBAL_SETTING_ALLOW_TOASTS_ABOVE_LOCK NOC_GLOBAL_SETTING_ALLOW_CRITICAL_TOASTS_ABOVE_LOCK NOC_GLOBAL_SETTING_ALLOW_NOTIFICATION_SOUND) do call :delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings" %%v
call :write "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" ToastEnabled 1
call :delete "HKCU\Software\Microsoft\Windows\CurrentVersion\PushNotifications" LockScreenToastEnabled
call :service WpnService auto
sc start WpnService >nul 2>&1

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

:: deletes the value %2 of the key %1: without it Windows uses the default
:delete
reg query %1 /v %2 >nul 2>&1 || exit /b
reg delete %1 /v %2 /f >nul 2>&1 && exit /b
echo  Failed: %2
set "failed=1"
exit /b
