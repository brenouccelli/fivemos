@echo off
:: For when Valorant does not open or shows a VAN error: DirectX and Visual C++ that the game needs, the Windows protections
:: that Vanguard checks at the default, and Vanguard removed, if it is not working, for the Riot Client to install it again
title Fivem OS - Fix Valorant
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
set "again="
echo.
echo  Fixing Valorant. It takes a few minutes: keep this window open...
echo.
:: the game and the Riot Client get in the way if they are open
for %%x in (VALORANT-Win64-Shipping VALORANT "Riot Client" RiotClientServices) do taskkill /f /im "%%~x.exe" >nul 2>&1

echo  1/4 DirectX and Visual C++, downloaded from Microsoft...
:: DirectX: an old file that Unreal games ask for, and it does not come in Fivem OS
if not exist "%SystemRoot%\System32\XINPUT1_3.dll" call :download "DirectX" https://download.microsoft.com/download/1/7/1/1718ccc4-6315-4d8e-9543-8e28a4e18c4c/dxwebsetup.exe /Q
call :download "Visual C++ x64" https://aka.ms/vc14/vc_redist.x64.exe /install /quiet /norestart
call :download "Visual C++ x86" https://aka.ms/vc14/vc_redist.x86.exe /install /quiet /norestart

echo  2/4 Windows protections that Vanguard requires...
:: CFG, SEHOP and ASLR at the Windows default, as Riot asks for in error VAN 9002. Fivem OS does not use the last two, but
:: they are where the Exploit protection screen of Windows and other optimizers save
set "SM=HKLM\SYSTEM\CurrentControlSet\Control\Session Manager"
for %%v in (EnableCfg MoveImages) do call :delete "%SM%\Memory Management" %%v
for %%v in (KernelSEHOPEnabled MitigationOptions MitigationAuditOptions) do call :delete "%SM%\kernel" %%v
:: DEP: only touched if it is off
bcdedit /enum {current} 2>nul | findstr /i "AlwaysOff" >nul && (bcdedit /set {current} nx OptIn >nul 2>&1 || (echo  Failed: DEP& set "failed=1"))
:: test mode of Windows, which Vanguard refuses: if it is already off, there is nothing to delete
for %%v in (testsigning nointegritychecks) do bcdedit /deletevalue {current} %%v >nul 2>&1

echo  3/4 Vanguard...
set "VG=%ProgramFiles%\Riot Vanguard"
call :vanguard

echo  4/4 TPM 2.0 and Secure Boot...
call :bios

echo.
if defined failed (echo  Part of it did not work. Restart the PC and run this file again.) else echo  Done. Restart the PC and open Valorant.
if defined again echo  The Riot Client will install Vanguard and ask for one more restart.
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

:: deletes the value %2 of the key %1: without it Windows uses the default
:delete
reg query %1 /v %2 >nul 2>&1 || exit /b
reg delete %1 /v %2 /f >nul 2>&1 && exit /b
echo  Failed: %2
set "failed=1"
exit /b

:: Vanguard is a driver (vgk) and a service (vgc). Driver running, or only disabled: both start with Windows, as Riot asks
:: for. Driver that did not start, or leftovers of an installation: removes everything, with Riot's own steps
:vanguard
sc query vgk >nul 2>&1
if errorlevel 1 (
    if exist "%VG%\" goto remove
    echo  Vanguard is not installed yet.
    set "again=1"
    exit /b
)
sc query vgc >nul 2>&1 || goto remove
sc query vgk | findstr "RUNNING" >nul || (sc qc vgk | findstr "SYSTEM_START" >nul && goto remove)
sc config vgk start= system >nul 2>&1 && sc config vgc start= auto >nul 2>&1 && exit /b
echo  Failed: Vanguard services
set "failed=1"
exit /b

:remove
net stop vgc /y >nul 2>&1
for %%x in (vgtray vgc) do taskkill /f /im %%x.exe >nul 2>&1
for %%s in (vgc vgk) do sc delete %%s >nul 2>&1
rd /s /q "%VG%" >nul 2>&1
if exist "%VG%\" (echo  Failed: removing Vanguard& set "failed=1"& exit /b)
echo  Vanguard was not working and was removed.
set "again=1"
exit /b

:: only shows: TPM and Secure Boot are turned on in the BIOS, not here
:bios
set "TPM=not found"
set "SB=off"
powershell -NoProfile -Command "$t=Get-CimInstance -Namespace root/cimv2/Security/MicrosoftTpm -ClassName Win32_Tpm; if ($t.IsEnabled_InitialValue -and $t.SpecVersion -like '2.0*') {exit 20}" >nul 2>&1
if "%errorlevel%"=="20" set "TPM=on"
reg query "HKLM\SYSTEM\CurrentControlSet\Control\SecureBoot\State" /v UEFISecureBootEnabled 2>nul | findstr "0x1" >nul && set "SB=on"
echo  TPM 2.0: %TPM%. Secure Boot: %SB%.
if "%TPM% %SB%"=="on on" exit /b
echo  On Windows 10, Riot requires both from the Ascendant rank up (errors VAN 9001 and VAN 9003). Turn them on in the BIOS.
bcdedit /enum {current} 2>nul | findstr /i "winload.exe" >nul && echo  This Windows is in Legacy mode: follow Riot's guide before turning on Secure Boot, or the PC may not start.
exit /b
