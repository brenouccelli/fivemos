@echo off
:: =====================================================================================
::  FIVEM OS - EXTRAS (runs once, on the first login after the installation)
::  Brings together Renan Filg v10.5.6 + GGOS 0.9.4 + Memory.7z, without what conflicts with the ISO.
::  Each tweak that was removed or changed is explained in README.txt (in the Build-ISO folder).
::  Called by setup.ps1 (the window with the 0 to 100% bar), hidden, after the tweaks of the ISO.
::  The progress goes to the PROG file, which the bar shows (34 to 96%).
:: =====================================================================================
title FiveM OS - finalizando a instalacao
color 3
set "X=%~dp0"
set "LOG=%SYSTEMROOT%\FiveMExtras-log.txt"
set "PROG=%SYSTEMROOT%\FiveMOS-progresso.txt"
echo FiveM OS extras - %date% %time% > "%LOG%"

echo ==========================================================================
echo.
echo    Finalizando a instalacao do FiveM OS (o andamento aparece na barra do setup).
echo.
echo ==========================================================================
echo.

:: ------------------------------------------------------------------ 1. Power
:: The plan that stays active is the ISO's promax (the task WindowsUltraLite-PlanoEnergia activates it on every boot and
:: login). The RenanFilg plan is gone: it used to be imported here, but promax came back on the next boot and it never
:: stayed active.
echo - Energia...
>"%PROG%" echo 34 Energia...
powercfg -delete 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1
powercfg -delete a1841308-3541-4fab-bc81-f71556f20b4a >nul 2>&1
powercfg -h off >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Power" /v HiberbootEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v HibernateEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power" /v HibernateEnabledDefault /t REG_DWORD /d 0 /f >nul 2>&1
:: GGOS: shows useful power options that Windows hides
powercfg -attributes 2a737441-1930-4402-8d77-b2bebba308a3 d4e98f31-5ffe-4ce1-be31-1b38b384c009 -ATTRIB_HIDE >nul 2>&1
powercfg -attributes 54533251-82be-4824-96c1-47b60b740d00 3b04d4fd-1cc7-4f23-ab1c-d1337819c4bb -ATTRIB_HIDE >nul 2>&1
powercfg -attributes 54533251-82be-4824-96c1-47b60b740d00 5d76a2ca-e8c0-402f-a133-2158492d58ad -ATTRIB_HIDE >nul 2>&1

:: ------------------------------------------------------------------ 2. Programs
:: Visual C++ 2015-2022: installed by the ISO's SetupComplete. The Ninite step of setup.ps1 was turned off: 7-Zip,
:: Chrome and Steam are installed here. Discord and Rockstar Games Launcher are back (by request), through apps.ps1.
:: Spotify Lite and FiveM: setup.ps1. Here: 7-Zip, K-Lite (MPC player), Chrome, Steam, Discord and Rockstar. K-Lite came
:: back after v2 (by request, same as Renan's Windows).
echo - Instalando 7-Zip...
>"%PROG%" echo 36 Instalando o 7-Zip...
:: the Spotify Lite step (setup.ps1) has normally installed this same 7-Zip already: then it is not installed again
:: (faster)
if exist "%ProgramFiles%\7-Zip\7z.exe" (
    echo 7-Zip: ja estava instalado>> "%LOG%"
) else (
    start /wait "" msiexec /i "%X%7z2301-x64.msi" /quiet /norestart
)
:: K-Lite Codec Pack (back by request, same as Renan's Windows): the same installer as in that pack (18.5.5 Standard),
:: without a desktop icon. Installs the codecs and Media Player Classic, which opens video and music.
echo - Instalando K-Lite Codec Pack (Media Player Classic)...
>"%PROG%" echo 37 Instalando o K-Lite (Media Player Classic)...
start /wait "" "%X%K-Lite_Codec_Pack_1855_Standard.exe" /VERYSILENT /NORESTART /MERGETASKS=!desktopicon,!desktopicon\user
if exist "%ProgramFiles(x86)%\K-Lite Codec Pack\MPC-HC64\mpc-hc64.exe" (echo K-Lite: instalado>> "%LOG%") else (echo AVISO: o K-Lite nao instalou>> "%LOG%")
echo - Baixando e instalando Google Chrome, Steam, Discord e Rockstar Games Launcher...
:: apps.ps1 writes its own progress (38 to 84%)
powershell -NoProfile -ExecutionPolicy Bypass -File "%X%apps.ps1" >>"%LOG%" 2>&1

:: ------------------------------------------------------------------ 3. Startup and keyboard
echo - Inicializacao e atalhos...
>"%PROG%" echo 85 Inicializacao e teclado...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /f >nul 2>&1
reg delete "HKLM\Software\Microsoft\Windows\CurrentVersion\Run" /f >nul 2>&1
reg add "HKCU\Keyboard Layout\Toggle" /v HotKey /t REG_SZ /d 3 /f >nul 2>&1

:: ------------------------------------------------------------------ 4. BCDEdit (Renan v10 + GGOS)
:: useplatformtick (GGOS) is out (by request): it makes Windows keep time with another, slower clock, and Microsoft
:: documents it only for debugging. Without the line, Windows uses its own default.
:: disabledynamictick is set by tweaks.ps1, which leaves notebooks out (battery and heat).
echo - BCDEdit...
>"%PROG%" echo 86 BCDEdit...
bcdedit /set bootmenupolicy Legacy >nul 2>&1
bcdedit /set lastknowngood yes >nul 2>&1
bcdedit /timeout 7 >nul 2>&1
net accounts /maxpwage:unlimited >nul 2>&1

:: ------------------------------------------------------------------ 5. Registry
echo - Aplicando registro...
>"%PROG%" echo 87 Aplicando o registro...
regedit.exe /s "%X%regs\R-fivem.reg"
regedit.exe /s "%X%regs\memory.reg"
regedit.exe /s "%X%regs\ggos-visual.reg"
regedit.exe /s "%X%regs\ggos-autologger.reg"
regedit.exe /s "%X%regs\7-ZipDefault.reg"
regedit.exe /s "%X%regs\7-ZipConfigs.reg"
:: Media Player Classic: Renan's file types and settings
regedit.exe /s "%X%regs\MPC-HCDefault.reg"
regedit.exe /s "%X%regs\MPC-HCConfigs.reg"
:: Lighter Steam (Renan)
for %%v in (SmoothScrollWebViews DWriteEnable StartupMode H264HWAccel DPIScaling GPUAccelWebViews) do reg add "HKCU\SOFTWARE\Valve\Steam" /v %%v /t REG_DWORD /d 0 /f >nul 2>&1
:: no "play/add to playlist" from Media Player Classic in the right-click menu of folders (Renan)
reg delete "HKCR\Directory\shell\mplayerc64.enqueue" /f >nul 2>&1
reg delete "HKCR\Directory\shell\mplayerc64.play" /f >nul 2>&1
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked" /v "{e2bf9676-5f8f-435c-97eb-11607a5bedf7}" /t REG_SZ /d "" /f >nul 2>&1
reg add "HKLM\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Shell Extensions\Blocked" /v "{e2bf9676-5f8f-435c-97eb-11607a5bedf7}" /t REG_SZ /d "" /f >nul 2>&1
:: Games at high priority (by request): Windows itself opens them at High, the same as choosing it in Task Manager,
:: except that it happens every time and from any folder. No program stays open for this.
:: - GTA 5: GTA5.exe (Legacy) and GTA5_Enhanced.exe;
:: - FiveM: the program that runs the game has the number of the GTA version in its name (FiveM_b3258_GTAProcess.exe);
::   ajustes-fps.ps1 does the same for a version that comes out later. FiveM_ChromeBrowser (no .exe) draws the HUD, the
::   phone and the loading screen: without it, the HUD could fall behind the game with the processor at 100%;
:: - the other games of a friend's "complete optimization" .bat, which did this with a hidden script always open.
set "IFEO=HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options"
for %%g in (GTA5.exe GTA5_Enhanced.exe FiveM_ChromeBrowser) do reg add "%IFEO%\%%g\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
for %%v in (3258 3323 3407 3570 3751 3788 3889) do reg add "%IFEO%\FiveM_b%%v_GTAProcess.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
for %%g in (RDR2.exe VALORANT-Win64-Shipping.exe cs2.exe csgo.exe RobloxPlayerBeta.exe FortniteClient-Win64-Shipping.exe) do reg add "%IFEO%\%%g\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
for %%g in (r5apex.exe r5apex_dx12.exe eldenring.exe RainbowSix.exe Overwatch.exe "League of Legends.exe" destiny2.exe) do reg add "%IFEO%\%%~g\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
for %%g in (ModernWarfare.exe cod.exe RocketLeague.exe TslGame.exe Cyberpunk2077.exe witcher3.exe HorizonZeroDawn.exe) do reg add "%IFEO%\%%g\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
for %%g in (HogwartsLegacy.exe Starfield.exe bg3.exe bg3_dx11.exe Warframe.x64.exe dota2.exe Palworld-Win64-Shipping.exe) do reg add "%IFEO%\%%g\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
for %%g in (RustClient.exe EscapeFromTarkov.exe ForzaHorizon4.exe ForzaHorizon5.exe FIFA23.exe FC24.exe FC25.exe FC26.exe) do reg add "%IFEO%\%%g\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
for %%g in (NBA2K24.exe NBA2K25.exe NBA2K26.exe "Diablo IV.exe" PathOfExile.exe PathOfExileSteam.exe "Last Epoch.exe") do reg add "%IFEO%\%%~g\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
for %%g in (LOSTARK.exe Wow.exe ffxiv_dx11.exe Terraria.exe "Stardew Valley.exe" GenshinImpact.exe StarRail.exe ZenlessZoneZero.exe) do reg add "%IFEO%\%%~g\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
reg query "%IFEO%\GTA5.exe\PerfOptions" /v CpuPriorityClass >nul 2>&1 && (echo GTA 5: prioridade alta>> "%LOG%") || (echo AVISO: a prioridade alta do GTA 5 nao foi gravada>> "%LOG%")
reg query "%IFEO%\FiveM_b3889_GTAProcess.exe\PerfOptions" /v CpuPriorityClass >nul 2>&1 && (echo FiveM: prioridade alta>> "%LOG%") || (echo AVISO: a prioridade alta do FiveM nao foi gravada>> "%LOG%")
reg query "%IFEO%\ZenlessZoneZero.exe\PerfOptions" /v CpuPriorityClass >nul 2>&1 && (echo Outros jogos: prioridade alta>> "%LOG%") || (echo AVISO: a prioridade alta dos outros jogos nao foi gravada>> "%LOG%")
:: FTH (Fault Tolerant Heap) off (by request; GGOS and LEET do the same). When a program closes with an error several
:: times, Windows starts running it with a slower memory protection, and this stays on from then on. With it off, a
:: FiveM or GTA that crashed a few times does not get heavier afterwards. It is the way Microsoft documents it
:: (Enabled=0); takes effect after the restart at the end of the installation.
reg add "HKLM\SOFTWARE\Microsoft\FTH" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
reg query "HKLM\SOFTWARE\Microsoft\FTH" /v Enabled 2>nul | findstr /e /c:"0x0" >nul && (echo FTH: desligado>> "%LOG%") || (echo AVISO: o FTH nao foi desligado>> "%LOG%")
:: Launcher helpers at low priority (by request; GGOS's list): the "web page" part of Steam, Rockstar, Epic, EA/Origin,
:: Ubisoft and Riot always opens at "Below normal", with the disk at low priority too. With the game open, they stay
:: behind the game when both want the processor; the launchers keep working normally. Discord, Spotify and Chrome are
:: NOT included (voice, music and video). Neither are Steam Overlay and QtWebEngine from GGOS's list.
for %%h in (steamwebhelper.exe SocialClubHelper.exe EpicWebHelper.exe OriginWebHelperService.exe UplayWebCore.exe RiotClientUx.exe RiotClientUxRender.exe) do (
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\%%h\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 5 /f >nul 2>&1
    reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\%%h\PerfOptions" /v IoPriority /t REG_DWORD /d 1 /f >nul 2>&1
)
reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\SocialClubHelper.exe\PerfOptions" /v IoPriority >nul 2>&1 && (echo Launchers: prioridade baixa>> "%LOG%") || (echo AVISO: a prioridade baixa dos launchers nao foi gravada>> "%LOG%")
:: csrss.exe at high priority (by request; same as GGOS): processor and disk at "High". csrss is the Windows process
:: that handles the reading of the mouse and keyboard and the console windows. It already runs at "High" on the
:: processor (priority 13, checked on a real PC) and the reading of the mouse has a fixed priority of its own; what
:: changes is the disk, which leaves "Normal". No measured gain, but it does not get in the way of anything either. The
:: memory protections of csrss, which GGOS also turns off, are NOT touched. Takes effect after the restart.
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" /v CpuPriorityClass /t REG_DWORD /d 3 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" /v IoPriority /t REG_DWORD /d 3 /f >nul 2>&1
reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\csrss.exe\PerfOptions" /v IoPriority 2>nul | findstr /e /c:"0x3" >nul && (echo csrss: prioridade alta>> "%LOG%") || (echo AVISO: a prioridade alta do csrss nao foi gravada>> "%LOG%")
:: GGOS: telemetry and internet (network icon)
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\DataCollection" /v AllowTelemetry /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKLM\SYSTEM\CurrentControlSet\Services\NlaSvc\Parameters\Internet" /v EnableActiveProbing /t REG_DWORD /d 1 /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\NetworkConnectivityStatusIndicator" /v NoActiveProbe /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\NetworkConnectivityStatusIndicator" /v DisablePassivePolling /f >nul 2>&1
sc config BITS start= demand >nul 2>&1
sc config cdfs start= demand >nul 2>&1
sc config mssmbios start= demand >nul 2>&1
sc config vdrvroot start= demand >nul 2>&1
lodctr /r >nul 2>&1

:: ------------------------------------------------------------------ 6. Devices and memory
echo - Dispositivos...
>"%PROG%" echo 89 Dispositivos e memoria...
:: Renan v10 + GGOS. Left ON on purpose: Intel Management Engine, Virtual Drive Enumerator (opening ISO files), NDIS
:: Virtual Network (VPN), Composite Bus and UMBus (controllers and some USB devices). See README.txt.
:: The system clock ("System CMOS/real time clock") is included now (by request; LEET does the same): Windows reads and
:: sets the time directly on the motherboard clock, without going through this device, so the time stays right.
for %%d in ("High precision event timer" "System Timer" "Programmable Interrupt Controller" "System CMOS/real time clock" "PCI Encryption/Decryption Controller" "AMD PSP" "AMD SMBus" "Intel SMBus" "SM Bus Controller" "PCI standard RAM Controller" "PCI Memory Controller" "PCI Simple Communications Controller" "PCI Data Acquisition and Signal Processing Controller" "Communications Port (COM1)" "Fax" "Base System Device" "Legacy device" "Microsoft GS Wavetable Synth" "Microsoft Kernel Debug Network Adapter" "Numeric data processor" "System Speaker") do (
    "%X%DevManView.exe" /disable %%d >nul 2>&1
)
:: In a Windows in Portuguese, the same devices have other names (devices-pt.ps1)
reg query "HKLM\SYSTEM\CurrentControlSet\Control\Nls\Language" /v InstallLanguage 2>nul | findstr /e /c:"0416" >nul && powershell -NoProfile -ExecutionPolicy Bypass -File "%X%devices-pt.ps1" >>"%LOG%" 2>&1
:: More services turned off (as little RAM as possible, by request). DPS, WdiServiceHost, WdiSystemHost, TrkWks and
:: wuauserv were already in Build-ISO's list, but they did not stay off: the registry key of the first 4 does not let
:: the Administrator write to it, and Windows turns wuauserv back on during the installation (on a real PC: DPS and
:: TrkWks running). Through the service manager (sc) it works. StorSvc goes to manual: Windows only starts it when it
:: needs it (same as GGOS).
for %%s in (DPS WdiServiceHost WdiSystemHost TrkWks wuauserv) do (
    sc config %%s start= disabled >nul 2>&1 && (echo Servico %%s: desativado>> "%LOG%") || (echo AVISO: o servico %%s nao foi desativado>> "%LOG%")
)
sc config StorSvc start= demand >nul 2>&1 && (echo Servico StorSvc: manual>> "%LOG%") || (echo AVISO: o servico StorSvc nao ficou em manual>> "%LOG%")
:: Page Combining and memory compression off (the "Memory Compression" process goes away) and the page file by the
:: amount of RAM (by request): on, managed by Windows, on PCs with less than 32 GB; off from 32 GB up. In a single
:: PowerShell (each one takes about 3 seconds to open in the VM).
powershell -NoProfile -ExecutionPolicy Bypass -File "%X%memory.ps1" >>"%LOG%" 2>&1
:: SysMain and Prefetch on, whatever is chosen in the window of the first login (by request: in the VM, Windows uses
:: less RAM with SysMain on). Prefetch is in memory.reg; ReadyBoot is the part of it that reads ahead during the boot. After
:: memory.ps1 on purpose: SysMain only starts on the restart at the end, and it starts with memory compression off.
sc config SysMain start= auto >nul 2>&1 && (echo Servico SysMain: ligado>> "%LOG%") || (echo AVISO: o servico SysMain nao foi ligado>> "%LOG%")
reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot" /v Start /t REG_DWORD /d 1 /f >nul 2>&1
:: Disk write cache on. CacheIsPowerProtected is left out: it stops Windows from flushing the cache to the disk, and a
:: power failure can corrupt Windows (it changes neither FPS nor input).
for /f "tokens=*" %%i in ('reg query "HKLM\SYSTEM\CurrentControlSet\Enum\SCSI" 2^>nul ^| findstr "HKEY"') do (
    for /f "tokens=*" %%a in ('reg query "%%i" 2^>nul ^| findstr "HKEY"') do (
        reg add "%%a\Device Parameters\Disk" /v UserWriteCacheSetting /t REG_DWORD /d 1 /f >nul 2>&1
    )
)
:: PC or notebook (Renan v10). Power Throttling stays OFF on both (item 11 of the README); Renan's pack turned it back
:: on for notebooks.
set "TIPO=PC"
for /f "delims=:{}" %%a in ('powershell -NoProfile -Command "(Get-CimInstance Win32_SystemEnclosure).ChassisTypes"') do (
    for %%n in (8 9 10 11 12 13 14 18 21 30 31 32) do if "%%a"=="%%n" set "TIPO=NOTEBOOK"
)
echo Tipo: %TIPO% >> "%LOG%"
if "%TIPO%"=="NOTEBOOK" (
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\serenum" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\sermouse" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\serial" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
) else (
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\DisplayEnhancementService" /v Start /t REG_DWORD /d 4 /f >nul 2>&1
    reg add "HKLM\SYSTEM\CurrentControlSet\Services\bam" /v Start /t REG_DWORD /d 4 /f >nul 2>&1
    reg add "HKLM\SYSTEM\CurrentControlSet\Control\Power\PowerThrottling" /v PowerThrottlingOff /t REG_DWORD /d 1 /f >nul 2>&1
)

:: ------------------------------------------------------------------ 7. Network (Renan v10)
echo - Rede...
>"%PROG%" echo 91 Rede...
for /f "delims=" %%u in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\NetBT\Parameters\Interfaces" /s /f "NetbiosOptions" 2^>nul ^| findstr "HKEY"') do (
    reg add "%%u" /v NetbiosOptions /t REG_DWORD /d 2 /f >nul 2>&1
)
reg add "HKLM\SYSTEM\CurrentControlSet\Services\NetBT\Parameters" /v EnableLMHOSTS /t REG_DWORD /d 0 /f >nul 2>&1
powershell -NoProfile -Command "Disable-NetAdapterBinding -Name '*' -ComponentID ms_tcpip6, ms_lldp" >nul 2>&1

:: Google Updater off (by request; same as unchecking it in Autoruns): its services set to "Disabled" and its tasks
:: disabled. Chrome stops updating itself. The task "FiveM OS Limpeza" checks again on every boot, because installing or
:: updating Chrome turns everything on again (with another name in each version).
for /f "tokens=5 delims=\" %%s in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services" 2^>nul ^| findstr /i /c:"\\Services\\GoogleUpdater" /c:"\\Services\\gupdate"') do (
    sc stop "%%s" >nul 2>&1
    sc config "%%s" start= disabled >nul 2>&1
    echo Google Updater: servico %%s desativado>> "%LOG%"
)
for /f "tokens=1 delims=," %%t in ('schtasks /query /fo csv /nh 2^>nul ^| findstr /i /c:"GoogleUpdate"') do (
    schtasks /change /tn %%t /disable >nul 2>&1
    echo Google Updater: tarefa %%~t desabilitada>> "%LOG%"
)

:: Google Platform Experience Helper unchecked (by request; same as unchecking it in Autoruns): the Chrome helper that
:: sends Windows notifications so that you use Chrome more. Chrome works normally without it. It is kept in
:: "AutorunsDisabled", the way Autoruns does it (checking it again in Autoruns brings it back). The task "FiveM OS
:: Limpeza" checks again on every boot, because updating Chrome can put it back.
for %%r in ("HKLM\SOFTWARE\Microsoft\Active Setup\Installed Components" "HKLM\SOFTWARE\WOW6432Node\Microsoft\Active Setup\Installed Components") do (
    for %%f in ("Platform Experience Helper" "PlatformExperienceHelper") do (
        for /f "delims=" %%k in ('reg query %%r /s /f %%f 2^>nul ^| findstr /b /i /c:"HKEY_" ^| findstr /v /i /c:"AutorunsDisabled"') do (
            reg copy "%%k" "%%~r\AutorunsDisabled\%%~nxk" /s /f >nul 2>&1 && reg delete "%%k" /f >nul 2>&1 && echo Google Platform Experience Helper: desmarcado ^(%%~nxk^)>> "%LOG%"
        )
    )
)

:: QoS "Limit reservable bandwidth" enabled at 0 (by request, as in a gpedit screenshot): written to the registry and to
:: the local Group Policy, so that gpedit shows "Enabled" with 0.
powershell -NoProfile -ExecutionPolicy Bypass -File "%X%qos.ps1" >>"%LOG%" 2>&1

:: ------------------------------------------------------------------ 8. Default programs and taskbar
echo - Programas padrao...
>"%PROG%" echo 92 Programas padrao e barra de tarefas...
for %%e in (http https .htm .html .pdf) do "%X%SetUserFTA.exe" %%e ChromeHTML >nul 2>&1
:: Video and music: Media Player Classic from K-Lite (back by request; same list as Renan). Only the types that Media
:: Player Classic registered (this ISO does not have Windows Media Player).
for %%e in (mp4 mp3 mkv wmv wav avi wma m4a mov webm opus) do reg query "HKCR\mplayerc64.%%e" >nul 2>&1 && "%X%SetUserFTA.exe" .%%e mplayerc64.%%e >nul 2>&1
for %%e in (7z gz iso rar tar taz tgz wim esd zip) do "%X%SetUserFTA.exe" .%%e 7-Zip.%%e >nul 2>&1
for %%e in (jpg jpeg png bmp gif tif tiff ico) do "%X%SetUserFTA.exe" .%%e PhotoViewer.FileAssoc.Tiff >nul 2>&1
:: Taskbar: only Explorer, Chrome is not pinned (Renan's FixarTaskbar, without RenanFilgCleaner, which is not in the
:: pack)
if not exist "%PROGRAMDATA%\provisioning" mkdir "%PROGRAMDATA%\provisioning"
> "%PROGRAMDATA%\provisioning\taskbar_layout.xml" (
echo ^<?xml version="1.0" encoding="utf-8"?^>
echo ^<LayoutModificationTemplate xmlns="http://schemas.microsoft.com/Start/2014/LayoutModification" xmlns:defaultlayout="http://schemas.microsoft.com/Start/2014/FullDefaultLayout" xmlns:start="http://schemas.microsoft.com/Start/2014/StartLayout" xmlns:taskbar="http://schemas.microsoft.com/Start/2014/TaskbarLayout" Version="1"^>
echo   ^<CustomTaskbarLayoutCollection PinListPlacement="Replace"^>
echo     ^<defaultlayout:TaskbarLayout^>
echo       ^<taskbar:TaskbarPinList^>
echo         ^<taskbar:DesktopApp DesktopApplicationID="Microsoft.Windows.Explorer" /^>
echo       ^</taskbar:TaskbarPinList^>
echo     ^</defaultlayout:TaskbarLayout^>
echo   ^</CustomTaskbarLayoutCollection^>
echo ^</LayoutModificationTemplate^>
)
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v StartLayoutFile /t REG_EXPAND_SZ /d "%PROGRAMDATA%\provisioning\taskbar_layout.xml" /f >nul 2>&1
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer" /v LockedStartLayout /t REG_DWORD /d 1 /f >nul 2>&1
:: Unlocked on the next login (same as Renan's FixMenuIniciar, but without asking for permission)
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\RunOnce" /v FiveMDestravarIniciar /t REG_SZ /d "reg add \"HKLM\SOFTWARE\Policies\Microsoft\Windows\Explorer\" /v LockedStartLayout /t REG_DWORD /d 0 /f" /f >nul 2>&1

:: Hides the runtimes from the list of programs (Renan)
for %%k in ("WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{710f4c1c-cc18-4c49-8cbf-51240c89a1a2}" "Microsoft\Windows\CurrentVersion\Uninstall\{ad8a2fa1-06e7-4b0d-927d-6e54b3d31028}" "WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{9BE518E6-ECC6-35A9-88E4-87755C07200F}" "Microsoft\Windows\CurrentVersion\Uninstall\{5FCE6D76-F5DC-37AB-B2B8-22AB8CEDB1D4}" "WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{F0C3E5D1-1ADE-321E-8167-68EF0DE699A5}" "Microsoft\Windows\CurrentVersion\Uninstall\{1D8E6291-B0D5-35EC-8441-6616F567A0F7}" "WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{33d1fd90-4274-48a1-9bc1-97e33d9c2d6f}" "WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{ca67548a-5ebe-413a-b50c-4b9ceb6d66c6}" "Microsoft\Windows\CurrentVersion\Uninstall\{37B8F9C7-03FB-3253-8781-2517C99D7C00}" "Microsoft\Windows\CurrentVersion\Uninstall\{CF2BEA3C-26EA-32F8-AA9B-331F7E34BA97}" "WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{9dff3540-fc85-4ed5-ac84-9e3c7fd8bece}" "WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{042d26ef-3dbe-4c25-95d3-4c1b11b235a7}" "WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{47109d57-d746-4f8b-9618-ed6a17cc922b}" "WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\{5af95fd8-a22e-458f-acee-c61bd787178e}") do (
    reg add "HKLM\SOFTWARE\%%~k" /v SystemComponent /t REG_DWORD /d 1 /f >nul 2>&1
)
:: Shortcuts straight in the Start menu, without folders (Renan)
set "SM=%PROGRAMDATA%\Microsoft\Windows\Start Menu\Programs"
move "%SM%\K-Lite Codec Pack\Media Player Classic.lnk" "%SM%\" >nul 2>&1
rmdir /s /q "%SM%\K-Lite Codec Pack" >nul 2>&1
move "%SM%\7-Zip\7-Zip File Manager.lnk" "%SM%\" >nul 2>&1
rmdir /s /q "%SM%\7-Zip" >nul 2>&1

:: ------------------------------------------------------------------ 8b. Automatic cleanup
echo - Limpeza automatica de lixo...
>"%PROG%" echo 93 Limpeza automatica de lixo...
if not exist "%SYSTEMROOT%\FiveMApps" mkdir "%SYSTEMROOT%\FiveMApps"
:: Automatic junk cleanup every time the PC turns on or restarts: temporary files and error reports. It also turns
:: Google Updater and Google Platform Experience Helper off again (by request), which Chrome turns back on when it
:: updates.
copy /y "%X%cleanup.cmd" "%SYSTEMROOT%\FiveMApps\cleanup.cmd" >nul 2>&1
schtasks /create /tn "FiveM OS Limpeza" /sc onstart /ru SYSTEM /rl highest /tr "cmd.exe /c %SYSTEMROOT%\FiveMApps\cleanup.cmd" /f >nul 2>&1
:: schtasks creates the task only for when the PC is plugged in: on a notebook running on battery it did not run. Now it
:: runs on both (tasks.ps1, below).
:: MSI mode on the video card (less latency, by request): only where the card supports it and it was still off. Runs on
:: every boot as SYSTEM, because installing or updating the video driver can put the value back. Takes effect on the
:: next boot. The same script turns off the service that the AMD driver installs for the video inside the processor, on
:: PCs that use an NVIDIA card (by request).
>"%PROG%" echo 93 MSI mode na placa de video...
copy /y "%X%msi.ps1" "%SYSTEMROOT%\FiveMApps\msi.ps1" >nul 2>&1
schtasks /create /tn "FiveM OS MSI" /sc onstart /ru SYSTEM /rl highest /tr "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File %SYSTEMROOT%\FiveMApps\msi.ps1" /f >nul 2>&1
schtasks /run /tn "FiveM OS MSI" >nul 2>&1
schtasks /query /tn "FiveM OS MSI" >nul 2>&1 && (echo MSI mode: tarefa "FiveM OS MSI" criada>> "%LOG%") || (echo AVISO: a tarefa "FiveM OS MSI" nao foi criada>> "%LOG%")
:: The 6 tasks below are created by tasks.ps1, in a single PowerShell (a faster installation, by request: there used to
:: be 6 PowerShells, one after the other, and each one takes about 3 seconds just to open in the VM). It also makes
:: "FiveM OS Limpeza" run on battery (schtasks creates the task only for when the PC is plugged in). All of them as
:: SYSTEM and hidden, except the choice window, which has to show up on the user's screen.
:: - Steam, Discord, Spotify and Rockstar Games Launcher do NOT open by themselves with Windows (by request). Checked at
::   each login (task "FiveM OS Inicializacao"). They still open normally when you click them. Already marked now.
:: - Network (by request; same as LEET): Nagle off on every interface and power saving of the wired network card off
::   (EEE, Green Ethernet and the others of the driver, and "Allow the computer to turn off this device"). Runs on every
::   boot (task "FiveM OS Rede"), because a new card or a new driver (the Realtek one, for example) puts the values back
::   to the default. It already runs now and the result goes to this log; what changes on the card takes effect on the
::   next boot.
:: - USB without power saving (by request; same as LEET): the power saving values of each USB device (keyboard, mouse,
::   hubs, headset...) and of the USB controllers in the registry set to 0, only where the driver created them, and
::   "Allow the computer to turn off this device" of the USB controllers unchecked. That "Allow" on the USB devices and
::   the selective suspend in the power plan are already done by the ISO (ajustes-fps.ps1 and entrada.ps1). Waking the
::   PC with the keyboard and the mouse stays as it is. Runs on every boot (task "FiveM OS USB"; a new device, or the
::   same one on another port, comes with power saving on). It already runs now; takes effect on the next boot (the end
::   of the installation already restarts).
>"%PROG%" echo 93 Steam, Discord, Spotify e Rockstar sem abrir sozinhos, rede e USB...
copy /y "%X%startup.ps1" "%SYSTEMROOT%\FiveMApps\startup.ps1" >nul 2>&1
copy /y "%X%network.ps1" "%SYSTEMROOT%\FiveMApps\network.ps1" >nul 2>&1
copy /y "%X%usb.ps1" "%SYSTEMROOT%\FiveMApps\usb.ps1" >nul 2>&1
:: - Choice window (by request; task "FiveM OS Escolha"): on the first login after the final restart, asks whether to
::   turn the services that a "telagem" checks back on. choice.ps1 is the window; quiet.vbs opens it without a black
::   window flashing.
:: - "Limpar a RAM" of the right-click menu (by request; task "FiveM OS RAM", without a schedule): clear-ram.ps1.
copy /y "%X%choice.ps1" "%SYSTEMROOT%\FiveMApps\choice.ps1" >nul 2>&1
copy /y "%X%clear-ram.ps1" "%SYSTEMROOT%\FiveMApps\clear-ram.ps1" >nul 2>&1
copy /y "%X%quiet.vbs" "%SYSTEMROOT%\FiveMApps\quiet.vbs" >nul 2>&1
:: - 0.5 ms timer (by request; task "FiveM OS Timer"): FivemOS-Timer.exe stays open from the boot on. Its source is
::   timer.c, next to it.
copy /y "%X%FivemOS-Timer.exe" "%SYSTEMROOT%\FiveMApps\FivemOS-Timer.exe" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -File "%X%tasks.ps1" >>"%LOG%" 2>&1
:: USB runs as SYSTEM through the task: waits up to 60 s to put the result in this log
for /l %%i in (1,1,60) do if not exist "%SYSTEMROOT%\FiveMApps\usb-resumo.txt" ping -n 2 127.0.0.1 >nul
ping -n 2 127.0.0.1 >nul
if exist "%SYSTEMROOT%\FiveMApps\usb-resumo.txt" (type "%SYSTEMROOT%\FiveMApps\usb-resumo.txt">> "%LOG%") else (echo AVISO: o USB sem economia de energia nao terminou a tempo, o proximo boot faz de novo>> "%LOG%")

:: ------------------------------------------------------------------ 8c. Taskbar, wallpaper, desktop menu and
:: background apps
echo - Barra de tarefas, papel de parede e apps em segundo plano...
>"%PROG%" echo 94 Barra de tarefas, papel de parede e segundo plano...
:: Right-click menu of the desktop (by request): a single entry, "Fivem OS", with two items. The RAM one starts the task
:: "FiveM OS RAM" (no administrator prompt); the Explorer one is for when the taskbar freezes.
set "MENU=HKLM\SOFTWARE\Classes\DesktopBackground\Shell\FivemOS"
set "QUIETO=%SYSTEMROOT%\System32\wscript.exe //B //Nologo %SYSTEMROOT%\FiveMApps\quiet.vbs"
reg add "%MENU%" /v MUIVerb /t REG_SZ /d "Fivem OS" /f >nul 2>&1
reg add "%MENU%" /v SubCommands /t REG_SZ /d "" /f >nul 2>&1
reg add "%MENU%\shell\01ram" /v MUIVerb /t REG_SZ /d "Limpar a RAM" /f >nul 2>&1
reg add "%MENU%\shell\01ram" /v Icon /t REG_SZ /d "%SYSTEMROOT%\System32\Taskmgr.exe,0" /f >nul 2>&1
reg add "%MENU%\shell\01ram\command" /ve /t REG_SZ /d "%QUIETO% ram" /f >nul 2>&1
reg add "%MENU%\shell\02explorer" /v MUIVerb /t REG_SZ /d "Reiniciar o Explorer" /f >nul 2>&1
reg add "%MENU%\shell\02explorer" /v Icon /t REG_SZ /d "%SYSTEMROOT%\explorer.exe,0" /f >nul 2>&1
reg add "%MENU%\shell\02explorer\command" /ve /t REG_SZ /d "%QUIETO% explorer" /f >nul 2>&1
reg query "%MENU%\shell\02explorer\command" /ve >nul 2>&1 && (echo Menu do botao direito: criado>> "%LOG%") || (echo AVISO: o menu do botao direito nao foi criado>> "%LOG%")
:: "Meet Now" button hidden
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v HideSCAMeetNow /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v HideSCAMeetNow /t REG_DWORD /d 1 /f >nul 2>&1
:: Wallpaper: solid black
reg add "HKCU\Control Panel\Desktop" /v WallPaper /t REG_SZ /d "" /f >nul 2>&1
reg add "HKCU\Control Panel\Colors" /v Background /t REG_SZ /d "0 0 0" /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Wallpapers" /v BackgroundType /t REG_DWORD /d 1 /f >nul 2>&1
del /f /q "%APPDATA%\Microsoft\Windows\Themes\TranscodedWallpaper" >nul 2>&1
:: Background apps: turned off one by one, except the search and the "Windows Feature Experience Pack" of Win+Shift+S.
:: The main switch stays on, for the search (section 9). Only the apps that exist in this ISO (Build-ISO removes the Store apps: Photos, Xbox, Camera, Calculator...).
for %%a in (windows.immersivecontrolpanel_cw5n1h2txyewy Microsoft.Windows.SecHealthUI_cw5n1h2txyewy Microsoft.MicrosoftEdge_8wekyb3d8bbwe Microsoft.Windows.ContentDeliveryManager_cw5n1h2txyewy) do (
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications\%%a" /v Disabled /t REG_DWORD /d 1 /f >nul 2>&1
    reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications\%%a" /v DisabledByUser /t REG_DWORD /d 1 /f >nul 2>&1
)

:: ------------------------------------------------------------------ 9. Makes sure of the ISO's fixes (last, so that
:: nothing above undoes them)
echo - Conferindo Menu Iniciar, pesquisa, segundo plano, print, cores, modo de energia e indexador...
>"%PROG%" echo 95 Conferindo Menu Iniciar, pesquisa, print, cores, energia e indexador...
:: Start search
reg delete "HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsRunInBackground /f >nul 2>&1
:: Background apps: main switch on (Windows default), because the Start search updates its list of apps with background
:: tasks. With it off, the search did not find what was installed later. The apps are off one by one, in section 8.
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BackgroundAppGlobalToggle /t REG_DWORD /d 1 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BingSearchEnabled /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v SearchboxTaskbarMode /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d 0 /f >nul 2>&1
set "BUSCA=%SYSTEMROOT%\SystemApps\Microsoft.Windows.Search_cw5n1h2txyewy"
if exist "%BUSCA%\SearchApp.exe.off" if not exist "%BUSCA%\SearchApp.exe" ren "%BUSCA%\SearchApp.exe.off" SearchApp.exe
:: Screenshots (Win+Shift+S): clipboard service. Notifications stay off, the screenshot is still copied.
reg add "HKLM\SYSTEM\CurrentControlSet\Services\cbdhsvc" /v Start /t REG_DWORD /d 3 /f >nul 2>&1
:: Power mode "Best performance" (Settings, System, Power and sleep). The ISO already comes this way; this makes sure of
:: it the same way Settings does (the registry key is protected: writing to it directly changes nothing while Windows is
:: running). It works with the promax plan, which the task WindowsUltraLite-PlanoEnergia activates on every boot and
:: login.
powercfg /setactive 68929614-24ca-47d8-add0-58c3a8f1066b >nul 2>&1
powershell -NoProfile -Command "Add-Type -Namespace FiveM -Name Energia -MemberDefinition '[DllImport(\"powrprof.dll\")] public static extern uint PowerSetActiveOverlayScheme(Guid g);'; 'Modo de energia Best performance (0 = ok): ' + [FiveM.Energia]::PowerSetActiveOverlayScheme([Guid]'ded574b5-45a0-4f42-8737-46345c09c238')" >>"%LOG%" 2>&1
:: Search indexer ON (back by request: without it the search did not find the apps installed later). Windows default:
:: automatic (delayed). The ISO already comes this way; this makes sure of it and already starts it, to index the apps.
sc config WSearch start= delayed-auto >nul 2>&1
sc start WSearch >nul 2>&1
:: No "Security and Maintenance - Turn on Windows Security Center service" notice (Defender was removed)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.SecurityAndMaintenance" /v Enabled /t REG_DWORD /d 0 /f >nul 2>&1
:: Colors: default blue, "Automatically pick", "Start, taskbar..." and "Title bars..." unchecked
reg add "HKCU\Control Panel\Desktop" /v AutoColorization /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" /v ColorPrevalence /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\DWM" /v ColorPrevalence /t REG_DWORD /d 0 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\DWM" /v AccentColor /t REG_DWORD /d 0xffd77800 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\DWM" /v ColorizationColor /t REG_DWORD /d 0xc40078d7 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\DWM" /v ColorizationAfterglow /t REG_DWORD /d 0xc40078d7 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent" /v AccentColorMenu /t REG_DWORD /d 0xffd77800 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent" /v StartColorMenu /t REG_DWORD /d 0xff9e5a00 /f >nul 2>&1
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Accent" /v AccentPalette /t REG_BINARY /d a6d8ff0076b9ed00429ce3000078d700005a9e000042750000264200f7630c00 /f >nul 2>&1

:: ------------------------------------------------------------------ 10. Cleanup and restart
echo - Limpando...
>"%PROG%" echo 96 Limpando...
if exist "%SYSTEMDRIVE%\Windows.old" (
    rem the "yes" of takeown is Y in English and S in Portuguese
    takeown /F "%SYSTEMDRIVE%\Windows.old" /A /R /D Y >nul 2>&1 || takeown /F "%SYSTEMDRIVE%\Windows.old" /A /R /D S >nul 2>&1
    icacls "%SYSTEMDRIVE%\Windows.old" /grant *S-1-5-32-544:F /T >nul 2>&1
)
rd /s /q "%SYSTEMDRIVE%\Windows.old" >nul 2>&1
echo - Esperando instaladores terminarem...
>"%PROG%" echo 96 Esperando os instaladores terminarem...
powershell -NoProfile -Command "$fim=(Get-Date).AddMinutes(10); while ((Get-Process msiexec,TiWorker,K-Lite*,Spotify-Lite -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -ne 'msiexec' -or $_.SessionId -ne 0 }) -and (Get-Date) -lt $fim) { Start-Sleep 5 }" >nul 2>&1
echo Fim: %date% %time% >> "%LOG%"
echo.
echo ==========================================================================
echo    Pronto! O setup.ps1 termina o resto e reinicia o PC.
echo ==========================================================================
:: No restart here: setup.ps1 (which called this one) restarts at its end
echo ok> "%SYSTEMROOT%\FiveMExtras-ok.txt"
:: Deletes the installers (the whole folder) after it exits
start "" /b cmd /c "ping -n 4 127.0.0.1 >nul & rd /s /q "%X:~0,-1%""
exit
