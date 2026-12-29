@echo off
title Fix Start search
rem The Start search did not find the apps installed after the first login: the main switch of the background apps was off,
rem and Windows updates the list of apps of the search with background tasks. This turns the switch on, restarts the PC and,
rem at the next login, deletes the old list, so that Windows makes a new one. Double-click it. It can run more than once.
rem It also turns thumbnails on: with them off, the search shows a picture icon in place of the icon of the Store apps.
set "PKG=%LOCALAPPDATA%\Packages\Microsoft.Windows.Search_cw5n1h2txyewy"
set "COPIA=%LOCALAPPDATA%\FivemOS-search.bat"
set "CV=HKCU\Software\Microsoft\Windows\CurrentVersion"
if /i "%~1"=="clean" goto clean

if not exist "%PKG%" (echo The Windows search was not found in this user. Nothing was changed. & pause & exit /b 1)
reg add "%CV%\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 0 /f >nul
if errorlevel 1 (echo Could not write to the registry. Nothing was changed. & pause & exit /b 1)
reg add "%CV%\Search" /v BackgroundAppGlobalToggle /t REG_DWORD /d 1 /f >nul
reg add "%CV%\Explorer\Advanced" /v IconsOnly /t REG_DWORD /d 0 /f >nul
copy /y "%~f0" "%COPIA%" >nul
if not exist "%COPIA%" (echo Could not copy the file to %LOCALAPPDATA%. & pause & exit /b 1)
reg add "%CV%\RunOnce" /v FivemOSSearch /t REG_SZ /d "cmd.exe /c \"\"%COPIA%\" clean\"" /f >nul
echo.
echo   Done. The PC has to restart: save what is open first.
echo   After the login, wait about 2 minutes and search for an app.
echo.
echo   Press a key to restart now, or close this window to restart later.
pause >nul
shutdown /r /t 0
exit /b

:clean
rem The search opens again by itself and locks its files: closes it and tries again, about 20 times
for /l %%i in (1,1,20) do (
    taskkill /f /im SearchApp.exe >nul 2>&1
    for %%p in (ConstraintIndex DeviceSearchCache AppIconCache) do rd /s /q "%PKG%\LocalState\%%p" >nul 2>&1
    del /f /q /a "%PKG%\Settings\settings.dat*" >nul 2>&1
    if not exist "%PKG%\Settings\settings.dat" if not exist "%PKG%\LocalState\DeviceSearchCache" goto fim
    ping -n 2 127.0.0.1 >nul
)
:fim
(goto) 2>nul & del /f /q "%~f0"
