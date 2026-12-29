@echo off
:: FiveM OS - junk cleanup, runs by itself every time the PC turns on or restarts (before the login, as SYSTEM).
:: It is not for FPS: it keeps the disk from filling up with temporary files and error reports over time.
:: It does NOT delete: logins, cookies, passwords and history of the browsers, NVIDIA's shader cache (deleting it causes
:: stutter), or the cache of FiveM, Steam and Discord.
:: It also turns Windows Update, Google Updater and Google Platform Experience Helper off again.
:: "cleanup.cmd google" (called by chrome.ps1 after it installs Chrome): only the Google part, without deleting
:: anything.
if /i "%~1"=="google" goto google
:: Temporary files of Windows
del /f /s /q "%SYSTEMROOT%\Temp\*" >nul 2>&1
for /d %%d in ("%SYSTEMROOT%\Temp\*") do rd /s /q "%%d" >nul 2>&1
:: Temporary files of each user
for /d %%u in ("%SYSTEMDRIVE%\Users\*") do (
    if exist "%%u\AppData\Local\Temp" (
        del /f /s /q "%%u\AppData\Local\Temp\*" >nul 2>&1
        for /d %%d in ("%%u\AppData\Local\Temp\*") do rd /s /q "%%d" >nul 2>&1
    )
    if exist "%%u\AppData\Local\CrashDumps" del /f /s /q "%%u\AppData\Local\CrashDumps\*" >nul 2>&1
)
:: Error reports and memory dumps from crashes
del /f /s /q "%PROGRAMDATA%\Microsoft\Windows\WER\ReportArchive\*" >nul 2>&1
del /f /s /q "%PROGRAMDATA%\Microsoft\Windows\WER\ReportQueue\*" >nul 2>&1
del /f /s /q "%SYSTEMROOT%\Minidump\*" >nul 2>&1
del /f /q "%SYSTEMROOT%\MEMORY.DMP" >nul 2>&1
del /f /s /q "%SYSTEMROOT%\LiveKernelReports\*.dmp" >nul 2>&1
:: ------------------------------------------------------------------ Windows Update off (by request)
:: It is already turned off on the first login, but on a real PC it was found back on "Manual" some days later: turned
:: off again on every boot.
sc stop wuauserv >nul 2>&1
sc config wuauserv start= disabled >nul 2>&1

:: ------------------------------------------------------------------ Updates of the Store apps off
:: Windows asked for an update of the Calculator, and the service that does it is off in this ISO: the update stayed stuck,
:: with a bar under the Calculator in Start.
sc stop InstallService >nul 2>&1
sc config InstallService start= disabled >nul 2>&1
for %%t in ("InstallService\ScanForUpdates" "InstallService\ScanForUpdatesAsUser" "InstallService\SmartRetry" "InstallService\WakeUpAndContinueUpdates" "InstallService\WakeUpAndScanForUpdates" "WindowsUpdate\Automatic App Update") do schtasks /change /tn "\Microsoft\Windows\%%~t" /disable >nul 2>&1

:google
:: ------------------------------------------------------------------ Google Updater off (by request)
:: Same as unchecking it in Autoruns: the Google Updater services set to "Disabled" and its tasks disabled. Chrome stops
:: updating itself. Checked on every boot because installing or updating Chrome turns everything on again.
for /f "tokens=5 delims=\" %%s in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services" 2^>nul ^| findstr /i /c:"\\Services\\GoogleUpdater" /c:"\\Services\\gupdate"') do (
    sc stop "%%s" >nul 2>&1
    sc config "%%s" start= disabled >nul 2>&1
)
for /f "tokens=1 delims=," %%t in ('schtasks /query /fo csv /nh 2^>nul ^| findstr /i /c:"GoogleUpdate"') do schtasks /change /tn %%t /disable >nul 2>&1

:: ------------------------------------------------------------------ Google Platform Experience Helper (by request)
:: Unchecked the same way Autoruns does it (it is kept in "AutorunsDisabled"). Checked on every boot because updating
:: Chrome can put it back.
for %%r in ("HKLM\SOFTWARE\Microsoft\Active Setup\Installed Components" "HKLM\SOFTWARE\WOW6432Node\Microsoft\Active Setup\Installed Components") do (
    for %%f in ("Platform Experience Helper" "PlatformExperienceHelper") do (
        for /f "delims=" %%k in ('reg query %%r /s /f %%f 2^>nul ^| findstr /b /i /c:"HKEY_" ^| findstr /v /i /c:"AutorunsDisabled"') do (
            reg copy "%%k" "%%~r\AutorunsDisabled\%%~nxk" /s /f >nul 2>&1 && reg delete "%%k" /f >nul 2>&1
        )
    )
)
exit /b 0
