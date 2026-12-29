@echo off
:: For when Fortnite opens and closes: DirectX and Visual C++ that the game needs, its anticheat installed again, and CFG,
:: SEHOP, ASLR, DEP and the page file at the Windows default
title Fivem OS - Fix Fortnite
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Fixing Fortnite. It takes a few minutes: keep this window open...
echo.
:: the folder of the game, as the Epic Games Launcher saved it
set "GAME=%ProgramFiles%\Epic Games\Fortnite"
for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "Get-ChildItem ($env:ProgramData+'\Epic\EpicGamesLauncher\Data\Manifests\*.item') -ErrorAction SilentlyContinue | ForEach-Object {try {[IO.File]::ReadAllText($_.FullName) | ConvertFrom-Json} catch {}} | Where-Object {$_.AppName -eq 'Fortnite' -and (Test-Path -LiteralPath $_.InstallLocation)} | Select-Object -First 1 -ExpandProperty InstallLocation"`) do set "GAME=%%p"
set "EAC=%GAME%\FortniteGame\Binaries\Win64\EasyAntiCheat"
:: a game or an anticheat stuck in the background gets in the way
for %%x in (FortniteLauncher FortniteClient-Win64-Shipping_EAC_EOS FortniteClient-Win64-Shipping) do taskkill /f /im %%x.exe >nul 2>&1

echo  1/4 Requirements of the game...
for %%f in ("%GAME%\Engine\Extras\Redist\en-us\UE*PrereqSetup_x64.exe") do call :install "requirements of the game" "%%~f" /quiet /norestart
:: an old DirectX file that Unreal games ask for: it does not come in Fivem OS, and the installer above brings it
if not exist "%SystemRoot%\System32\XINPUT1_3.dll" call :download "DirectX" https://download.microsoft.com/download/1/7/1/1718ccc4-6315-4d8e-9543-8e28a4e18c4c/dxwebsetup.exe /Q

echo  2/4 Visual C++, downloaded from Microsoft...
call :download "Visual C++ x64" https://aka.ms/vc14/vc_redist.x64.exe /install /quiet /norestart
call :download "Visual C++ x86" https://aka.ms/vc14/vc_redist.x86.exe /install /quiet /norestart

echo  3/4 Anticheat...
if exist "%EAC%\EasyAntiCheat_EOS_Setup.exe" (call :anticheat) else (
    echo  Fortnite was not found. Install it, or verify its files in the Epic Games Launcher, and run this file again.
    set "failed=1"
)

echo  4/4 Windows protections and page file...
set "MM=HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
call :delete "%MM%" EnableCfg
call :delete "%MM%" MoveImages
call :delete "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" KernelSEHOPEnabled
:: DEP and the page file: only touched if they are off
bcdedit /enum {current} 2>nul | findstr /i "AlwaysOff" >nul && (bcdedit /set {current} nx OptIn >nul 2>&1 || (echo  Failed: DEP& set "failed=1"))
call :pagefile

echo.
if defined failed (echo  Part of it did not work. Restart the PC and run this file again.) else echo  Done. Restart the PC and open Fortnite.
echo.
echo  Press any key to close.
pause >nul
exit /b

:: runs the installer %2 with the rest of the line. Also fine: 1638 = there already is a newer version, 3010 = needs a
:: restart, -1442840576 = DirectX was already installed
:install
start "" /wait %2 %3 %4 %5
set "code=%errorlevel%"
for %%c in (0 1638 3010 -1442840576) do if "%code%"=="%%c" exit /b
echo  Failed: %~1 (code %code%)
set "failed=1"
exit /b

:: downloads %2 and installs it with the rest of the line, only if the file is signed by Microsoft
:download
set "FILE=%TEMP%\%~nx2"
del "%FILE%" >nul 2>&1
curl -fsSL --retry 3 -o "%FILE%" %2 >nul 2>&1
powershell -NoProfile -Command "$s=Get-AuthenticodeSignature -LiteralPath $env:FILE; if ($s.Status -ne 'Valid' -or $s.SignerCertificate.Subject -notlike '*O=Microsoft Corporation,*') {exit 1}" >nul 2>&1
if errorlevel 1 (echo  Failed: %~1 was not downloaded. Check the internet.& set "failed=1") else call :install %1 "%FILE%" %3 %4 %5
del "%FILE%" >nul 2>&1
exit /b

:: removes the anticheat and installs it again with its own installer, which asks for the id of the game (Settings.json).
:: The folder in AppData only has its logs and downloads: it comes back when the game opens
:anticheat
set "ID=prod-fn"
for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "try {([IO.File]::ReadAllText($env:EAC+'\Settings.json') | ConvertFrom-Json).productid} catch {}"`) do set "ID=%%i"
start "" /wait "%EAC%\EasyAntiCheat_EOS_Setup.exe" uninstall "%ID%"
rd /s /q "%APPDATA%\EasyAntiCheat" >nul 2>&1
start "" /wait "%EAC%\EasyAntiCheat_EOS_Setup.exe" install "%ID%"
if "%errorlevel%"=="0" exit /b
:: it did not accept: clears everything of the anticheat before trying again
start "" /wait "%EAC%\EasyAntiCheat_EOS_Setup.exe" qa-factory-reset
call :install "anticheat" "%EAC%\EasyAntiCheat_EOS_Setup.exe" install "%ID%"
exit /b

:: turns the page file on, managed by Windows
:pagefile
reg query "%MM%" /v PagingFiles 2>nul | findstr /i "pagefile" >nul && exit /b
reg add "%MM%" /v PagingFiles /t REG_MULTI_SZ /d "?:\pagefile.sys" /f >nul 2>&1 && exit /b
echo  Failed: page file
set "failed=1"
exit /b

:: deletes the value %2 of the key %1: without it Windows uses the default
:delete
reg query %1 /v %2 >nul 2>&1 || exit /b
reg delete %1 /v %2 /f >nul 2>&1 && exit /b
echo  Failed: %2
set "failed=1"
exit /b
