@echo off
:: Blocks every background app of Windows, also the ones installed later. Only the Start search stays free, because it
:: updates its list of apps in the background. To undo it: delete the two values of the key AppPrivacy and restart the PC
title Fivem OS - Turn off background apps
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "AP=HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy"
set "CV=HKCU\Software\Microsoft\Windows\CurrentVersion"
echo.
echo  Turning off all the background apps...
:: the search goes on the list of exceptions first, so that it is never blocked
reg add "%AP%" /v LetAppsRunInBackground_ForceAllowTheseApps /t REG_MULTI_SZ /d "Microsoft.Windows.Search_cw5n1h2txyewy" /f >nul 2>&1 || goto failed
reg add "%AP%" /v LetAppsRunInBackground /t REG_DWORD /d 2 /f >nul 2>&1 || goto failed
:: Windows default: without these two the search does not use its background tasks
reg add "%CV%\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 0 /f >nul 2>&1 || goto failed
reg add "%CV%\Search" /v BackgroundAppGlobalToggle /t REG_DWORD /d 1 /f >nul 2>&1 || goto failed
echo.
echo  Done. It takes effect when the PC restarts: save what is open first.
echo.
set "R="
echo  Restart now? Type Y and press Enter, or just press Enter to restart later.
set /p "R=> "
if /i "%R%"=="Y" shutdown /r /t 0
exit /b

:failed
echo.
echo  It did not work: Windows refused the change. Restart the PC and run this file again.
echo.
echo  Press any key to close.
pause >nul
exit /b 1
