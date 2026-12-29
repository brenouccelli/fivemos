@echo off
:: FiveM OS - junk cleanup, runs by itself every time the PC turns on or restarts (before the login, as SYSTEM).
:: It is not for FPS: it keeps the disk from filling up with temporary files and error reports over time.
:: It does NOT delete: logins, cookies, passwords and history of the browsers, NVIDIA's shader cache (deleting it causes
:: stutter), or the cache of FiveM, Steam and Discord.
:: It also turns Windows Update, Google Updater and Google Platform Experience Helper off again.
:: "cleanup.cmd google" (called by chrome.ps1 after it installs Chrome): only the Google part, without deleting
:: anything.
:: "cleanup.cmd temp" ("Limpar arquivos temporarios" of the right-click menu): the same deleting and the part at the end
:: of this file, which goes deeper. What is in use by an open program stays.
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
if /i "%~1"=="temp" goto temp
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

:: ------------------------------------------------------------------ Only from the menu (by request): logs of Windows,
:: leftovers of updates and the cache of the browsers. Left out on purpose: Prefetch (a "telagem" looks at it, and
:: programs open more slowly without it), the event log (same reason), the Recycle Bin, and the caches of NVIDIA, FiveM,
:: Steam and Discord (they would be downloaded or built again, with stutter).
:temp
for %%p in ("%SYSTEMROOT%\Logs" "%SYSTEMROOT%\Panther" "%SYSTEMROOT%\inf" "%SYSTEMROOT%\Microsoft.NET" "%SYSTEMROOT%\SoftwareDistribution") do if exist "%%~p" del /f /s /q "%%~p\*.log" >nul 2>&1
del /f /q "%SYSTEMROOT%\Logs\CBS\*.cab" >nul 2>&1
call :pasta "%SYSTEMROOT%\SoftwareDistribution\Download"
for /d %%u in ("%SYSTEMDRIVE%\Users\*") do (
    call :pasta "%%u\AppData\Local\Microsoft\Windows\INetCache"
    call :pasta "%%u\AppData\Local\Microsoft\Windows\Explorer\ThumbCacheToDelete"
    call :pasta "%%u\AppData\Local\Microsoft\Windows\WER"
    call :navegador chrome.exe "%%u\AppData\Local\Google\Chrome\User Data"
    call :navegador msedge.exe "%%u\AppData\Local\Microsoft\Edge\User Data"
    call :navegador brave.exe "%%u\AppData\Local\BraveSoftware\Brave-Browser\User Data"
    call :navegador vivaldi.exe "%%u\AppData\Local\Vivaldi\User Data"
    call :aberto firefox.exe || for /d %%f in ("%%u\AppData\Local\Mozilla\Firefox\Profiles\*") do call :pasta "%%f\cache2"
)
>"%SYSTEMROOT%\FiveMApps\temp-log.txt" echo %DATE% %TIME%  Arquivos temporarios limpos
exit /b 0

:: empties a folder, without deleting the folder itself
:pasta
if not exist "%~1\" exit /b 0
del /f /s /q "%~1\*" >nul 2>&1
for /d %%d in ("%~1\*") do rd /s /q "%%d" >nul 2>&1
exit /b 0

:: 0 = the program is open
:aberto
tasklist /fi "imagename eq %~1" /nh 2>nul | find /i "%~1" >nul
exit /b %ERRORLEVEL%

:: only the page cache of each profile, and only with the browser closed: logins, cookies, passwords and history stay
:navegador
if not exist "%~2\" exit /b 0
call :aberto %1 && exit /b 0
for /d %%p in ("%~2\*") do (
    call :pasta "%%p\Cache"
    call :pasta "%%p\Code Cache"
)
exit /b 0
