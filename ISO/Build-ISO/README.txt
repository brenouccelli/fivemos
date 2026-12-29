FIVEM OS - WHAT BUILD-ISO PUTS INTO THE ISO
===========================================

How to use: leave your "Fivem OS v1.iso" in this folder (or in Downloads) and double-click
Build-ISO.bat. It makes the new version next to it: "Fivem OS v4.iso" (with v4 already there, v5,
and so on; item 71). v1 is now the 1.71 GB ISO, renamed: the old v1 has to leave the folder or
get another name first (for example "Fivem OS v1 old.iso"). If it finds more than one Fivem OS, it
uses the one with the lowest version (the result is the same, and a new ISO with a problem does not
become the base).
Without any Fivem OS, it uses, as before, the fivem-final-nova-N.iso with the lowest number, from -3
on, and makes the next fivem-final-nova.
No ISO is deleted or changed. What was already done in the ISO that is used is not repeated, and
what changed after it goes in all the same.
The FiveMExtras folder, setup.ps1 and rockstar-fivem.ps1 have to stay in the same folder.
The first time, it downloads and installs the "Deployment Tools" of the Windows ADK straight from
the Microsoft site (it needs internet; it does not use winget, which the optimized Windows does not
have). The ADK stays only on this PC, to make the ISO: nothing of it goes into the ISO. You can
uninstall it afterwards in Settings > Apps.
If Windows cannot open the ISO, it opens it with 7-Zip.

THE SAME ISO IN PORTUGUESE: Build-ISO-Portuguese.bat makes "Fivem OS v4 PT-BR.iso", with the whole
Windows in Brazilian Portuguese (item 93). It needs two ISOs in this folder or in Downloads:
"Fivem OS v4.iso" and the original Windows 10 ISO in Portuguese (Brazil), made with Microsoft's
Media Creation Tool (any name, about 4.7 GB, build 19045.3803). About 30 GB free on C:.

About the language: the window of the first login and its logs are still in Portuguese, and so are
the names of the scheduled tasks. The texts quoted from the logs are written here exactly as they
show up there: "pronto" = done, "AVISO" = warning.

1) Start menu without delay and search working (same as "Fix search and screenshots")
2) Screenshots (Win+Shift+S) copied to the clipboard (same as "Fix search and screenshots")
3) Colors: default blue, the 2 boxes unchecked (as in the picture sent with the request)
4) First login: a SINGLE window, with a 0 to 100% bar (item 36). FiveMExtras runs inside it, hidden,
   after the tweaks of the ISO. Log: C:\Windows\FiveMExtras-log.txt
5) Taskbar without the "Meet Now" button and without the search button/box (search still works: open
   Start and type)
6) Wallpaper: solid black
7) Background apps: all blocked, also the ones installed later (item 109). Only the Start search is
   free: up to v4 the main switch was off, and then the search did not find the apps installed after
   the first login, because it updates its list with background tasks. Normal programs never
   depended on this. Camera at the Windows default (item 58).
8) Programs: each one is installed only ONCE:
   - Visual C++ 2015-2022: SetupComplete of the ISO (before the first login)
   - 7-Zip, K-Lite (Media Player Classic), Chrome, Steam, Discord and Rockstar Games Launcher:
     FiveMExtras (inside the window with the bar). Chrome, Steam, Discord and Rockstar are
     downloaded: they need internet on the first login (the ISO does not grow). Details in item 28.
     K-Lite had gone out (item 29) and came back (item 80).
   - Spotify Lite and FiveM: setup.ps1, both downloaded on the first login (Spotify Lite is no
     longer inside the ISO, item 30, and installs without a window, item 45). FiveM finishes
     downloading the first time you open it.
   - Ninite: out (FiveMExtras already installs everything that it used to install)
9) Restart: only one, at the very end, after the final screen (item 37). Nothing is cut off halfway.
   Option 1 of the window that opens afterwards (item 87) restarts once more.
10) HEAVY CUT (by request):
   - NO Windows Update (not even driver updates; install the NVIDIA driver from its site)
   - NO Microsoft Store and NONE of its apps (Xbox, Photos, Maps, Weather, Skype, Office, etc.).
     Only Snip & Sketch (screenshots) stays. Pictures open in the classic Windows Photo Viewer.
   - NO Windows Defender / Windows Security / SmartScreen. The PC has NO antivirus: be careful with
     mods, cheats and downloaded programs.
   - NO printer and fax
   - Off: telemetry, error reports, diagnostics, maps, location, Xbox Live, remote desktop,
     biometric/card reader, sensors
   - Still ON: Bluetooth, Wi-Fi, Xbox/PS controllers, Start search, screenshots, network, sound
11) Power Throttling off (the disable-powerthrottling.reg sent with the request): Windows does not
   hold back programs in the background. It applies to PCs and notebooks (it used to come back on
   for notebooks: item 46).
12) Memory compression off (the "Memory Compression" process goes away).
13) Automatic cleanup every time the PC turns on: temporary files of Windows and of the users, error
   reports and crash dumps. It does NOT delete the NVIDIA shader cache (deleting it causes stutter)
   nor the cache of FiveM, Steam or Discord. It is not for FPS: it is there so that the disk does
   not fill up over time. It also turns Google Updater and Google Platform Experience Helper off
   again (items 53 and 56). limp.bat and EmptyStandbyList are gone (item 51).
14) Smaller ISO (by choice):
   - NO Recovery (WinRE): no "Reset this PC"; if Windows breaks, format with the USB drive
   - NO Microsoft Edge and NO Edge Update at all (item 32; Chrome is the browser)
   - NO printer and modem drivers (network, Bluetooth, USB, video and sound stay). They only really
     go out from v2 on (item 74): before that, the script tried and Windows did not allow it
   - NO old copies of WinSxS: updates cannot be uninstalled and extra features cannot be turned on
   - Image in .esd (maximum compression) and boot.wim with only the installer
   - Essenciais folder with only Visual C++ 2015-2022 (by choice): without DirectX from 2010 and
     without the old versions of Visual C++ (158 MB less). If a game asks for DirectX (e.g.
     d3dx9_43.dll or xinput1_3.dll is missing), install the "DirectX End-User Runtime" from the
     Microsoft site.
   - NO MRT (by request, item 25)
   - NO Chinese, Japanese and Korean fonts on the boot screen of the USB drive (item 49)
   The optional features are not cut: cutting them broke the installation (item 25). WebView2 is not
   cut either (see "WHAT WAS LEFT OUT"). The .NET cache (except what PowerShell uses) and the
   lighter boot.wim came later, with cuts of loose files (items 77 and 78).
   At that time 1.5 GB was not possible safely: build -4 had 2.26 GB and build -5 about 2.15 GB
   (without K-Lite, item 29, and without Spotify Lite inside it, item 30). Items 74, 75, 77 and 78
   brought it down to the 1.5 GB of v2.
15) The Memory folder is NO longer copied to the desktop (its tweaks already go in by themselves,
   through tweaks.ps1).
16) "Access denied" error on "Base Profile.nip": ajustes-fps.ps1 no longer copies, changes or
   imports the .nip into the driver. To use a .nip of your own, import it yourself with NVIDIA
   Profile Inspector (both are in C:\Windows\Setup\Scripts\Nvidia). MPO off and P0 State stay (once
   after the driver, and again only if its version changes).
17) tweaks.ps1 without red errors: some logging entries (NetCore, RadioMgr...) are protected by
   Windows and cannot be turned off. Now it skips those silently; the others stay off.
18) Discord: it had gone out because its installation gave an error. It came back in item 28.
19) "Power mode" already comes in "Best performance" (Settings > System > Power & sleep), plugged in
   and on battery. Its registry key is protected by Windows: Build-ISO writes it as SYSTEM. If a
   yellow NOTE still shows up, the ISO comes out all the same and FiveMExtras turns the mode on at
   the first login, the same way Settings does.
20) Power plan: the best one is promax, and it is already selected by itself (the task
   WindowsUltraLite-PlanoEnergia activates it on every boot and every login).
   Why promax: plugged in, it keeps the processor at the maximum (minimum 100%, aggressive turbo, no
   parked cores), like RenanFilg, and it also turns off the power saving of USB and PCIe (less delay
   on the mouse, the keyboard and the video card). And "Power mode" only works with it: with
   RenanFilg the control is locked. The RenanFilg plan is no longer installed: it never stayed
   active (item 55).
21) Chrome is NO longer pinned to the taskbar (only Explorer is).
22) No "Security and Maintenance - Turn on Windows Security Center service" notice. It showed up
   because Defender was removed and its service is off on purpose.
23) Filter Keys is on, and that is on purpose (entrada.ps1 of the ISO): key repeat starts at 200 ms
   and repeats every 10 ms (faster than the limit of the panel), with acceptance and "bounce" at 0,
   so that it neither adds delay nor ignores keys. It is not an error. In builds -8 and -9 it came
   turned off by mistake (item 46).
24) Search indexer (Windows Search) ON again (by request: with it off, the Start search did not find
   Discord, Steam, FiveM, Chrome, 7-Zip...). It is at the Windows default: automatic (delayed
   start). It uses a little RAM.
25) NO MRT (the virus remover of Windows Update), by request.
   The optional features are BACK: Hyper-V, WSL, Sandbox, IIS, SMB1, PowerShell 2.0, Internet
   Explorer, WordPad, Quick Assist, Steps Recorder, speech and Narrator, handwriting, Windows Hello
   Face, Defender definitions, OpenSSH, Fax and Scan, Print to PDF and XPS. Cutting them left the
   image with pending removals, and the installation stopped right before the first restart with
   "Setup cannot continue due to a corrupted installation file" (the two -4 builds that gave this
   error had this cut, and build -3, which installs, did not). They only take up space: none of them
   runs by itself, so they change neither FPS nor delay.
26) Visual effects (System > Advanced system settings > Performance) as in the picture sent with the
   request: Custom, only "Show window contents while dragging" and "Smooth edges of screen fonts"
   on, the rest off.
27) Settings > Privacy: the pages of "Windows permissions" (General, Speech, Inking & typing,
   Diagnostics & feedback, Activity history) close Settings with the "stack-based buffer" error.
   Turning on the services of connected devices (CDPSvc and CDPUserSvc) did NOT fix it (test in the
   VM), so the ram.ps1 of the ISO turns them off again, same as build -3 (less RAM). Starting from
   build -4, the CDP lines that had become comments in its ram.ps1 go back to what they were.
   The cause has not been found yet. With CFG on (test of builds -9 and -10) it was the same, and
   the decision was to leave it that way.
28) Discord and Rockstar Games Launcher install by themselves again (by request, to be tested in the
   VM). Both are downloaded on the first login, like Chrome and Steam: the ISO does not grow.
   - Discord: the installation changed after the tests in the VM (items 31 and 33). It does not open
     with Windows.
   - Rockstar Games Launcher: now with the official silent mode of Rockstar (/s /f); it used to be
     /S. If the installer takes more than 10 minutes, it is closed and the rest goes on. If the
     launcher opens by itself at the end, it is closed.
   - The log (C:\Windows\FiveMExtras-log.txt) has one line for each: "pronto" or "AVISO".
29) K-Lite Codec Pack (Media Player Classic) had gone out (by request): it changes neither the delay
   nor the smoothness of Windows, it only plays video. But this FiveM OS does not have Windows Media
   Player (checked in v2), so video and music had no program to open them. It came back in item 80.
30) Spotify Lite is NO longer inside the ISO (89 MB less, by choice). setup.ps1 downloads it on the
   first login, from the link of its creators (github.com/TeamAntiLag/SpotifyLite, version v1.0.0),
   and installs it without a window (item 45). The downloaded file is checked (SHA-256): it is only
   installed if it is the same one that used to come in the ISO. It needs internet on the first
   login. If it does not download, the installation goes on without it and the warning is in
   C:\Windows\Setup\Scripts\setup-log.txt. Then just download it from teamantilag.com/downloads.
31) Discord: in the VM it gave "A fatal Javascript error occured (InconsistentInstallerState)
   Attempt to install host that is currently running" when it opened. The cause is the silent mode
   of the installer (-s): it copies the files but does not register Discord in installer.db. Copying
   that file (the Chocolatey way, which was in item 28) did not fix it. Now the installer runs in
   normal mode, as a regular user (no admin): it installs and opens Discord, Discord finishes its
   first run by itself, and the script closes it at the end. The log shows "Discord: pronto" or
   "AVISO". In build -6 it opened in full screen and the script kept waiting: fixed in item 33.
32) Microsoft Edge and Microsoft Edge Update COMPLETELY out (by request): they leave the list of
   apps, and so do their folders, shortcuts, services, update tasks and what they leave in the
   registry. Links, .htm and PDF open in Chrome. WebView2 stays: it is not the browser, and some
   programs need it to open.
33) Discord (in build -6 it opened in full screen, then asked for "Discord System Helper" in an
   administrator prompt, and the script stood still at "Baixando..." (downloading) until Discord was
   closed from the tray):
   - the windows of the installer and of Discord are minimized as soon as they show up;
   - the administrator prompt of Discord is declined by itself. For the script to be able to decline
     it, the administrator prompt shows up on the normal screen, without dimming it, only while
     Discord installs; then it goes back to how it was (if the PC turns off halfway, it goes back by
     itself on the next login);
   - Discord is closed by itself 5 seconds after finishing its first run (the wait changed in item
     38; it was 10 seconds until item 69). Rockstar comes next.
   - If Discord asks for "System Helper" again when you open it later, just click "No": it is only
     there so that the Discord shortcuts work inside games opened as administrator.
   In the log: "Discord: pronto (..., avisos de administrador recusados: N)" (administrator prompts
   declined) or "AVISO".
34) Windows Backup and Settings in the Start menu: they stay there, as in the normal Windows
   (decided after build -11). The mark in the app database of the image (the way of builds -7 and
   -8) did not work and is gone from Build-ISO; the way of builds -9 to -11 did not work either and
   is gone from setup.ps1 (item 43).
35) File Explorer: Documents and Videos in Quick access stay at the Windows default (by choice,
   after testing build -8). The attempt to remove them is gone: item 40. New attempt: item 98.
36) First login in a single window (by request): there used to be two at the same time (the
   setup.ps1 of the ISO and FiveMExtras). Now the setup.ps1 of the ISO is replaced by the setup.ps1
   in this folder. The window only shows the 0 to 100% bar, the current step and the time. The work
   runs hidden, one thing after the other: the tweaks of the ISO (the same as before), FiveMExtras
   (programs, registry, cleanup, MSI mode) and Remote Desktop Connection out (items 39 and 42).
   Do not turn the PC off: the time depends on the internet (there are several downloads). Clicking
   inside the window does not pause anything. If it stops before the end, the window says so; on the
   next login it starts again by itself (task WindowsUltraLite-Retomar).
   Logs: C:\Windows\Setup\Scripts\setup-log.txt (tweaks of the ISO) and
   C:\Windows\FiveMExtras-log.txt.
37) Final screen (by request): in place of the "You're about to be signed out" notice, a closing
   message shows up, with "FiveM OS: instalacao finalizada. O PC vai reiniciar." (installation
   finished, the PC will restart) below it. In 5 seconds (it used to be 15, item 72) the PC restarts
   by itself (a full restart, not just signing out). The Close button only closes the notice: the
   restart comes anyway.
38) Discord: in build -7 it did not even install (it did not show up in Apps & features). The script
   closed everything 10 seconds after the first run started, and the installer, which was still
   creating the shortcuts and the entry in Apps & features, was closed along with it. Now there are
   two stages:
   - installation: waits for the installer to finish by itself (it never closes it before 10
     minutes);
   - first run: with Discord already in Apps & features, waits for it to finish (at most 4 minutes)
     and closes Discord 5 seconds later (10 until item 69).
   Also fixed: a download try that failed spoiled the path of the downloaded file in the next tries
   (Chrome, Steam, Discord and Rockstar).
   In the log: "Discord: pronto (..., aparece em Apps & features, ...)" (shows up in Apps &
   features) or "AVISO".
39) Remote Desktop Connection out (by request). It is NOT for phones: it is the Windows program for
   controlling ANOTHER PC over the network (mstsc.exe). It goes out through the uninstaller of
   Windows itself (the same as the Uninstall button in Apps & features), near the end of the first
   login. Its "restart to finish" notice is closed by itself, because the PC already restarts at the
   end. The "Restrictions" notice and Chrome opening by itself (in this step in build -8, before it
   in build -10): item 47.
40) Quick access: in builds -7 and -8 Documents and Videos were still there. The choice was to leave
   it at the Windows default, so the attempt is completely gone (acesso-rapido.ps1 no longer comes
   and nothing touches Quick access).
41) Options of build -8:
   - Windows Backup and Settings in Start: they stay as they are (items 34 and 43).
   - Task Manager closing with an error: the CFG test (item 44) did not fix it, and the decision was
     to leave it that way.
42) "Restrictions" notice ("This operation has been cancelled due to restrictions in effect on this
   computer") and Chrome opening by itself. In build -8 both showed up at 97%, in the Remote Desktop
   Connection step, and they seemed to come from its uninstaller. In build -10 they showed up at
   63%, in the first run of Discord, so that was not the cause (or not the only one). Now the
   watcher of item 47 takes care of them, during the whole installation.
   The uninstaller of Remote Desktop Connection still runs as SYSTEM, in a Windows session that does
   not show on the screen; if it does not leave Apps & features that way, it runs the way build -8
   did it (in your session).
   In the log (setup-log.txt): "Remote Desktop Connection: desinstalado (como SYSTEM, fora da sua
   tela; ...)" (uninstalled as SYSTEM, off your screen) or an AVISO.
43) Windows Backup and Settings in Start: the attempt to remove them from the list of apps (setting
   AppListEntry="none" in the AppxManifest.xml of each one, at the end of the first login, in builds
   -9 to -11) did not work: in build -11 both were still there. By request, the step is gone from
   setup.ps1 and nothing touches them any more. Both stay as in the normal Windows.
44) CFG (Control Flow Guard) test: in builds -9 and -10 CFG stayed at the Windows default (on) and
   Task Manager still closed with an error, so CFG was not the cause. The memory tweaks came back by
   request: CFG is off again (EnableCfg=0) in the tweaks.ps1 of the ISO and in the memory.reg of
   Memory.7z, as before the test. Starting from build -9 or -10, the line of tweaks.ps1 goes back to
   the original (checked: the file ends up the same as that of build -3, byte by byte). Task Manager
   closing with an error stays that way (by decision, it is not a problem).
45) Spotify Lite installing by itself, without a window (by request; in build -9 the bar stopped at
   14%, and in build -11 the window with Next opened minimized and the bar kept waiting without
   anyone seeing it).
   - Why it stopped in build -9: at 14% it was still DOWNLOADING. The old download (the one of
     PowerShell itself) shows nothing until it finishes and, if the connection chokes, it stands
     still for several minutes without any sign. And its installer (InstallForge) has no silent
     mode: the /S was ignored.
   - The download now: through the curl.exe of Windows, and the bar shows how much has arrived
     ("Baixando o Spotify Lite... 31 de 85 MB"). If it stays below 50 KB/s for 1 minute, it gives up
     and tries again (3 tries; the last one with the download of PowerShell). It is still checked by
     SHA-256.
   - Installation: the installer is a program with the files of Spotify Lite in a 7z package inside.
     The script opens that package with 7-Zip and does the same as clicking Next all the way: it
     copies the files to its default folder (%APPDATA%\Spotify), creates the shortcuts on the
     Desktop and in Start (Team AntiLag > Spotify Lite) and the entry in Apps & features (Uninstall
     works). No window, nothing to click. Only its uninstaller is left out (it needs a file that
     only the installer writes); the Uninstall in Apps & features uses one of its own.
   - Why the window opened in build -11: the package has 5 empty marker files with "\" in the name
     (the others use "/"). In the test (7-Zip for Linux) that went through, but the Windows 7-Zip
     replaces that "\" with another character, the script could not read their names and fell back
     to the last resort (the normal installer). Now those markers are skipped (they are of no use)
     and the names are also read the Windows way. Tested by imitating the Windows 7-Zip: the script
     of build -11 gives the same error, and the new one installs the 33 files, the same as the ones
     inside the installer.
   - If it still fails, the window of its installer opens IN FRONT of everything (restored and on
     top of the window with the bar), and the bar shows "Spotify Lite: clique em Next ate o fim na
     janela dele (na frente)" (click Next to the end in its window, in front). It waits up to 10
     minutes; then it closes the installer and the rest goes on.
   In the log (setup-log.txt): "Spotify Lite: instalado sozinho em ... (33 arquivos, atalhos na Area
   de Trabalho e no Iniciar)" (installed by itself, 33 files, shortcuts on the Desktop and in Start)
   or an AVISO.
46) Review of the tweaks (by request): the 4 packages (Renan Filg v1.3.3, Renan Filg v10.5.6, GGOS
   0.9.4 and Memory.7z) were compared again, line by line, with what the ISO and FiveMExtras apply.
   Almost everything was already in (see "WHAT WENT IN"). This changed:
   - Filter Keys ON again (item 23). Since build -8, FiveMExtras runs after the tweaks of the ISO,
     and Renan's R.reg turned off what entrada.ps1 had turned on. The line is gone from R-fivem.reg.
   - Power Throttling off on notebooks too (item 11). Renan v10 turned it back on for notebooks,
     against disable-powerthrottling.reg. The line is gone from extras.cmd.
   - "CacheIsPowerProtected" (Renan) is out: it tells Windows that the disk has a battery, and
     Windows stops telling the disk to write what is in the cache. In a power failure, or when
     turning off with the button, files and Windows itself can get corrupted. It changes neither FPS
     nor input. The write cache is still on.
   - "Automatic Maintenance OFF" (Renan's R.reg) is out: the maintenance only runs while the PC is
     idle, and it is what does the weekly TRIM of the SSD (Optimize Drives). It changes neither FPS
     nor input (the setup.ps1 of the ISO already said that TRIM stays).
   - Renan v1.3.3 is an old version of the same script as v10.5.6 (which is the one that goes in).
     What only v1.3.3 has was left out (see "WHAT WAS LEFT OUT").
   The conflicts that were already decided stay the same (Game Mode on, visual effects as in the
   picture, promax). CFG went back to off (item 44).
47) Watcher of the installation (by request, after build -10): from the start of the first login
   until the restart, setup.ps1 keeps a watcher running in the background, looking at the open
   windows 10 times per second:
   - "Restrictions" notice: closes it right away (the same as clicking OK), wherever it comes from;
   - Google Chrome window that opens by itself: minimizes it. If it comes back in the first 10
     seconds, minimizes it again; after that, if you open it, it stays open.
   It does not touch anything else and stops at the restart. What opens Chrome and the notice has
   not been confirmed yet (in build -10 it was during the first run of Discord); the watcher works
   the same way, whatever the cause is.
   In the log (setup-log.txt): "Vigia: avisos "Restrictions" fechados: N; janelas do Chrome
   minimizadas: N" (watcher: notices closed, Chrome windows minimized).
48) MSI mode on the video card (by request, for less delay). The card starts signaling the processor
   by message (MSI) instead of the old interrupt line, and each signal arrives with less delay. It
   is only turned on if the card itself says that it supports it and if it is still off; nothing
   else changes.
   - It runs on every boot, hidden (task "FiveM OS MSI", as SYSTEM), because installing or updating
     the video driver can turn it off again. It takes effect from the next boot on: after installing
     the NVIDIA driver, restart twice.
   - The network card stays as its driver left it: new network drivers already use MSI, and when
     they do not, it may be because the driver does not work with it.
   - In the VM, the video card of VirtualBox probably has no MSI: if nothing changes there, that is
     normal.
   - To check on the PC: Device Manager > Display adapters > the card > Properties > Resources: with
     MSI on, the IRQ shows up as a negative number.
   Log: C:\Windows\FiveMApps\msi-log.txt (it only shows up when something is turned on) and, in
   FiveMExtras-log.txt, "MSI mode: tarefa "FiveM OS MSI" criada" (task created) or an AVISO.
49) Smaller ISO (by request): without the Chinese, Japanese and Korean fonts of the boot screen of
   the USB drive. The boot of this ISO is in English and uses none of them (the ones it uses stay),
   and the installed Windows does not use those folders. It is only about 13 MB: the two folders of
   boot fonts have the same files and the ISO already stored each one only once. Build-ISO shows how
   much went out. It was the last safe cut at that time (see "WHAT WAS LEFT OUT").
50) GTA 5 at high priority (by request; FiveM came later, item 92): GTA5.exe (Legacy) and
   GTA5_Enhanced.exe always open with High priority, the same as choosing it in Task Manager, except
   that it happens every time. It works for GTA 5 in any folder (Steam, Rockstar or Epic). It helps
   when Discord, Chrome or Spotify are open at the same time. If the audio of Discord stutters while
   the game is heavy, this is the tweak to look at.
   In the log (FiveMExtras-log.txt): "GTA 5: prioridade alta" (high priority) or an AVISO.
51) limp.bat and EmptyStandbyList: OUT (by request: what changes nothing goes out). Neither of them
   changes FPS or delay: EmptyStandbyList emptied the "standby" RAM, which is a file cache that
   Windows already hands over to the game the moment it asks for it (and right after boot it is
   almost empty). From limp.bat only caches and logs went in: deleting a cache only makes sites and
   programs open more slowly the first time, and Prefetch and the Remote Desktop cache were already
   empty in this ISO.
   The task "FiveM OS Limpeza" (item 13) stays, with the temporary files and error reports from
   before, and now it also runs on battery (notebooks; it used to run only when plugged in).
52) Steam, Discord, Spotify and Rockstar Games Launcher do NOT open by themselves with Windows (by
   request). The task "FiveM OS Inicializacao" checks on every login (as SYSTEM, without a window)
   and also runs once at the end of the installation: it removes their startup entry (Run of the
   user and of the PC, and the shortcut in the Startup folder) and leaves them as "Disabled" in the
   Startup tab of Task Manager. That way Windows does not open any of them, not even if the app puts
   itself back (Steam, Discord and Spotify do that when their "open with Windows" option is on).
   They still open normally when you click them. The other programs (Radmin VPN, for example) are
   not touched.
   Log: C:\Windows\FiveMApps\inicializacao-log.txt (only when something is removed). For one of them
   to open with Windows again, the task "FiveM OS Inicializacao" has to be turned off.
53) Google Updater off (by request; the same as unchecking it in Autoruns): the services
   GoogleUpdaterService and GoogleUpdaterInternalService are "Disabled" and the Google Updater task
   is disabled, at the end of the installation and again on every boot (installing or updating
   Chrome turns everything on again, with another name in each version). Chrome stops updating
   itself, and "About Google Chrome" cannot update it. To update: download and run the Chrome
   installer again (on the next boot the Updater is turned off again). "Google Chrome Elevation
   Service" is NOT touched: Chrome uses it to open the saved cookies and passwords; without it, you
   get signed out of the sites.
   In the log (FiveMExtras-log.txt): "Google Updater: servico ... desativado" (service off) and
   "tarefa ... desabilitada" (task disabled).
54) Name of the ISO (by request): Build-ISO uses your "Fivem OS v1.iso" and makes "Fivem OS v2.iso".
   That v2 came out with everything that was already in v1 plus items 50 and 52 to 58 (item 51 went
   out).
55) Review (by request): everything known to change nothing went out. Only what makes a difference
   is left.
   - RenanFilg power plan (RenanFilg.pow), its 4 processor settings and its "screen never turns
     off": the plan was activated on the first login, but promax comes back on every boot and login
     (item 20), so it never stayed active. promax already comes with a screen that never turns off.
     On notebooks, the "Balanced" plan that Renan's script activated is also gone (same reason).
   - bcdedit "deletevalue useplatformclock" (extras.cmd and setup.ps1): it deleted a value that a
     freshly installed Windows does not have.
   - bcdedit "hypervisorlaunchtype off" of extras.cmd: the tweaks.ps1 of the ISO already does the
     same.
   - Teredo "default": it only left Teredo at the default, which it already is (and its service, IP
     Helper, already comes turned off by the ram.ps1 of the ISO).
   - Cleanup of the SoftwareDistribution\Download folder: without Windows Update it is always empty.
   - R-fivem.reg: 4 values in the wrong key, which Windows never reads (HidePeopleBar,
     DisableWindowsSpotlightOnSettings, DisableWindowsSpotlightWindowsWelcomeExperience and
     TaskbarNoNotification); the Widgets policy (Dsh), which only exists on Windows 11 (the "News
     and interests" of Windows 10 is already turned off by EnableFeeds); the empty VisualEffects
     key; and values that are already the Windows default: VirtualDesktopAltTabFilter=1 and, in the
     priority of games (Tasks\Games), Affinity, Background Only, Clock Rate and GPU Priority. In the
     priority of games, the ones that change something stay: Priority 6, Scheduling Category High
     and SFIO Priority High.
   - memory.reg (Memory.7z): the values that are already the Windows default
     (ClearPageFileAtShutdown, LargeSystemCache, NonPagedPool and PagedPool Quota/Size,
     SecondLevelDataCache, SessionPoolSize, SessionViewSize, SystemPages, PhysicalAddressExtension
     and the DisableExternalDMAUnderLock of BitLocker) and 3 in the wrong key
     (DisablePagingExecutive outside Memory Management, and EnablePrefetcher and EnableSuperfetch
     outside PrefetchParameters; the ones in the right key stay).
   - extras.cmd: the line that hid K-Lite from the list of programs (it went out in item 29; if you
     installed it again, the line would hide it from Apps & features) and "background off" for apps
     that do not even exist in this ISO (Photos, Store, Xbox, Camera, Calculator, People and Your
     Phone; Build-ISO removes the Store apps).
   Left in on purpose: the repeated lines that make sure of the same tweak if a step of the ISO
   fails (hibernation, visual effects, Spectre/Meltdown...), and what is not certain to change
   nothing (lodctr /r, BITS/cdfs/mssmbios/vdrvroot on manual, the hidden list of Visual C++). The
   bcdedit "timeout 7" also stayed, by request: with a single Windows, the boot menu does not even
   show up (the PC turns on straight away), and msconfig still shows 7.
56) Google Platform Experience Helper unchecked (by request): it is the Chrome helper that sends
   Windows notifications so that you use Chrome more. Chrome works normally without it. It leaves
   Active Setup the same way Autoruns does it when you uncheck it (the entry is kept in
   "AutorunsDisabled"; checking it again in Autoruns brings it back). Done at the end of the
   installation and checked on every boot by the task "FiveM OS Limpeza", because updating Chrome
   can put it back. In the log (FiveMExtras-log.txt): "Google Platform Experience Helper: desmarcado
   (...)" (unchecked).
57) QoS "Limit reservable bandwidth" enabled at 0, as in a gpedit screenshot (by request). It goes
   into the registry and into the local Group Policy, so gpedit shows "Enabled" with 0. Honestly:
   Microsoft explains that Windows does not hold back 20% of the internet (that is a myth). That
   limit only applies to programs that reserve bandwidth through QoS, and games and browsers do not
   do that. Do not expect any gain in ping or download; it is applied as requested.
   In the log (FiveMExtras-log.txt): "QoS: politica local gravada (...)" (local policy saved) or an
   AVISO.
58) Camera at the Windows default (by choice): the lines that kept the camera off (on the device,
   for apps and for programs) are gone. It comes as in Windows: on. The "Windows Camera Frame
   Server" service is still turned off by Build-ISO (list of services); some apps may need it to use
   the webcam.
59) Name of the ISO (by request): the base became "Fivem OS v2.iso", and "Fivem OS v3.iso" came out
   with everything that was already in v2 plus items 60 to 63 (it changed again in items 64 and 71).
60) FTH (Fault Tolerant Heap) off (by request; GGOS and LEET do the same). When a program closes
   with an error several times, Windows starts running it with a slower memory protection, and this
   stays on from then on. With it off, a FiveM or GTA that crashed a few times does not get heavier
   afterwards. It is the way Microsoft documents it (FTH, Enabled=0).
   In the log (FiveMExtras-log.txt): "FTH: desligado" (off) or an AVISO.
61) Launcher helpers at low priority (by request; GGOS's list): steamwebhelper (Steam),
   SocialClubHelper (Rockstar), EpicWebHelper (Epic), OriginWebHelperService (EA/Origin),
   UplayWebCore (Ubisoft), RiotClientUx and RiotClientUxRender (Riot) always open at "Below normal",
   with the disk at low priority too. It is the "web page" part of each launcher (store, library,
   friends). With the game open, they stay behind the game when both want the processor. It is a
   small gain, only when they are using the processor at the same time as the game. Left out:
   Discord, Spotify and Chrome (voice, music and video), Steam Overlay (GameOverlayUI, it would be
   slow right when you open it in the game) and QtWebEngineProcess (it is not only used by
   launchers).
   In the log: "Launchers: prioridade baixa" (low priority) or an AVISO.
62) Devices (by request): "System CMOS/real time clock" (the system clock) is now also disabled in
   Device Manager, as LEET does. HPET ("High precision event timer") and AMD PSP were already
   disabled since the Renan/GGOS package (on a real PC both are disabled, and the TPM still works).
   Honestly: none of the three changes FPS or RAM. Windows reads and sets the time directly on the
   motherboard clock, without going through this device. If the time of the PC starts to go wrong
   after turning it off, enable it again in Device Manager (System devices).
63) More services turned off (by request, as little RAM as possible):
   - DPS, WdiServiceHost and WdiSystemHost (diagnostics): they were already in the list of
     Build-ISO, but their registry key does not let the Administrator write to it, so they stayed on
     (on a real PC, DPS was running). Without them, the troubleshooters of Windows, the data usage
     history and the "App history" tab of Task Manager are empty.
   - TrkWks (repairs shortcuts to files that moved to another disk or to another PC on the network):
     same case, it was running.
   - wuauserv (Windows Update): Windows turned it back on during the installation. Windows Update
     was already out (item 10); now it does not turn on even by itself.
   - StorSvc (Storage Service): on manual, same as GGOS. It turns on by itself when something needs
     it.
   Done through the service manager (sc), which works even with the protected key. In the log:
   "Servico ...: desativado" (service off) or an AVISO.
   Honestly: it is little RAM (about 5 to 15 MB). With the services grouped (ram.ps1), almost all of
   them share the same process, so removing one only frees its part. What uses the most RAM are the
   open programs (Discord, Chrome, Steam). What stayed on on purpose is in "WHAT WAS LEFT OUT".
64) Name of the ISO (by request): that v3 was renamed to "Fivem OS v1.iso", so it became the base
   and "Fivem OS v1.1.iso" came out (with v1.1 already there, v1.2, and so on), with items 65 to 70
   added. Then it changed again: the next whole version comes out (item 71).
65) csrss.exe at high priority (by request; same as GGOS): processor and disk at "High". csrss is
   the Windows process that handles the reading of the mouse and the keyboard and the console
   windows. Honestly: on the processor it already runs at "High" (priority 13, checked on a real
   PC), and the reading of the mouse has a fixed priority of its own, which this does not change;
   what changes is the disk, which leaves "Normal". No measured gain, but it does not get in the way
   either. The memory protections of csrss, which GGOS also turns off, are NOT touched. In the log:
   "csrss: prioridade alta" (high priority) or an AVISO.
66) Nagle off (by request; same as LEET): on every network interface, the reply to each TCP packet
   goes out right away, without waiting to be grouped with others (TcpAckFrequency=1,
   TcpDelAckTicks=0, TCPNoDelay=1). Honestly: FiveM and GTA send the game over UDP, where this does
   not exist, so the ping does not change in them; it may help a little in games and programs that
   use TCP.
67) Power saving of the network card off (by request; same as LEET), only on the wired card:
   - the power saving options that the driver has (Energy-Efficient Ethernet, Advanced EEE, Green
     Ethernet, Power Saving Mode, Gigabit Lite, Auto Disable Gigabit, Selective Suspend and similar
     ones) are set to "Disabled";
   - "Allow the computer to turn off this device to save power" is unchecked: Device Manager >
     Network adapters > the card > Power Management. The ISO already unchecked it on every login
     (ajustes-fps.ps1); now it is also saved directly in the driver. The "Allow this device to wake
     the computer" of that card (turning the PC on over the network) goes along with it.
   Flow Control, Jumbo Packet, the Wake on LAN options of the driver and the rest stay as the driver
   left them. Wi-Fi is not touched (on a notebook it would use battery).
   On the PC where it was checked, the driver of the card (Realtek 2.5G) is the one that comes in
   Windows, and it does not have those power saving options: there, only "Allow the computer to turn
   off this device" saved in the driver and "Allow this device to wake the computer" change. If the
   driver from Realtek, which has them, is installed one day, the next boot turns everything off by
   itself.
   Items 66 and 67 run on every boot (task "FiveM OS Rede", as SYSTEM), because a new card or a new
   driver puts the values back to the default. What changes on the card takes effect on the next
   boot (the end of the installation already restarts). In FiveMExtras-log.txt: "Rede: tarefa "FiveM
   OS Rede" criada" (task created), "Nagle: desligado (N interfaces de rede)" (off) and "Placa de
   rede: economia de energia desligada (nome da placa)" (power saving off), or an AVISO. Log of the
   next boots (only when something changes): C:\Windows\FiveMApps\rede-log.txt.
68) Power saving of USB off (by request; same as LEET), on every USB device (keyboard, mouse, hubs,
   headset, controller...) and on the USB controllers.
   What the ISO already did: "Allow the computer to turn off this device to save power" unchecked on
   every USB device on each login (ajustes-fps.ps1) and "USB selective suspend setting" off in the
   power plan (entrada.ps1).
   What came in now, from LEET:
   - the power saving values of each USB device and of each USB controller in the registry
     (EnhancedPowerManagementEnabled, AllowIdleIrpInD3, SelectiveSuspendEnabled, IdleInWorkingState,
     D3ColdSupported and similar ones) at 0, only where the driver created them;
   - the "Allow the computer to turn off this device to save power" of the USB controllers
     unchecked.
   LEET does this on every device of the PC; here it is only on USB, as requested. "Waking the PC
   with the keyboard or the mouse" (WaitWakeEnabled and WakeEnabled of LEET) was left out: it is not
   power saving, and without it the keyboard and the mouse stop waking the PC from sleep.
   It runs on every boot (task "FiveM OS USB", as SYSTEM), because a new USB device, or the same one
   on another port, comes with power saving on. It takes effect on the next boot (the end of the
   installation already restarts). Honestly: with selective suspend already off in the power plan,
   the gain is almost none. On a notebook it uses a little more battery.
   In FiveMExtras-log.txt: "USB: tarefa "FiveM OS USB" criada" (task created) and "USB sem economia
   de energia: N aparelhos USB e N controladores USB conferidos, N valores desligados agora"
   (devices and controllers checked, values turned off now), or an AVISO. Log of the next boots
   (only when something changes): C:\Windows\FiveMApps\usb-log.txt.
69) Faster installation on the first login (by request; in the VM it took 3 to 4 minutes):
   - the downloads (Spotify Lite, FiveM, Google Chrome, Steam, Discord and Rockstar Games Launcher)
     start right at the beginning, hidden, 2 at a time (FiveMExtras\download.ps1), while Windows is
     still preparing the desktop. Each one used to be downloaded only when it was time to install
     it. The installation is still one thing at a time, in the same order as before. If a download
     fails, that program is downloaded the old way, when its turn comes;
   - less fixed waiting: the welcome screen of Windows is checked every 1 second (it used to be
     every 5) and, after it goes away, the wait is 5 seconds (it used to be 20); restarting Explorer
     waits only until it comes back (it always used to be 5 s); Discord closes 5 s after the first
     run (it used to be 10); the script checks for 2 s if Rockstar Games Launcher opened by itself
     (it always used to wait 5);
   - 7-Zip is not installed twice (the Spotify Lite step already installs the same 7-Zip);
   - fewer PowerShells opening, because each one takes about 3 seconds just to open in the VM: the 6
     calls of part 8b (tasks "FiveM OS Inicializacao", "FiveM OS Rede" and "FiveM OS USB", and the
     cleanup on battery) became 1 (FiveMExtras\tasks.ps1), and the 2 of the memory part became 1.
     They do the same as before.
   Honestly: about 1 minute at the start is Windows itself preparing the first login (the welcome
   screen); that cannot be shortened from here. In the VM it should drop from about 3:56 to close to
   3 minutes; on a real PC, which is much faster, it drops more. The final screen stayed the same
   (later it went down to 5 seconds, item 72). In FiveMExtras-log.txt: "Downloads adiantados:"
   (early downloads), with one line per file ("ok (X MB em N s)" or what went wrong), and "(veio no
   download adiantado)" (came in the early download) in each program. In setup-log.txt: "Spotify
   Lite: veio no download adiantado (conferido)" and "FiveM: veio no download adiantado".
70) No error noise during the installation (by request):
   - the Windows sound (Windows Audio service) is stopped during the installation and comes back at
     99% (and on the restart at the end, in any case). The noise came from the "Restrictions" notice
     and from the administrator prompt that Discord asks for at the end of its installation
     ("Discord System Helper", which is still declined by itself; Discord works without it);
   - Chrome becomes the default browser right after it installs (it used to be only at 92%). Until
     then the links went to Edge, which no longer exists, and most likely a link opened in the
     middle of the Discord installation gave the "Restrictions" notice. The watcher still closes the
     notice and minimizes Chrome if it opens by itself;
   - setup-log.txt now shows the time of each notice that was closed and which program it came from
     and, if Chrome opens by itself, with which address and who opened it. If the notice still shows
     up, those lines help to find the exact cause.
   In setup-log.txt: "Som: parado durante a instalacao (volta em 99%)" (sound stopped) and "Som: de
   volta" (sound back).
71) Name of the ISO (by request): the base is still the Fivem OS with the lowest version that it
   finds, and the next whole version comes out (with v2 already there, v3, and so on). The 1.71 GB
   ISO (the one that came out with items 72 to 76) became "Fivem OS v1.iso": Build-ISO starts from
   it and makes "Fivem OS v2.iso", with items 77 to 81 added. If a v2 made before item 81 is in the
   folder together with v1, it starts from v1 and makes v3. To get a v2 again, rename that v2 to v1
   (taking the 1.71 GB one out of the folder): then it only adds what is missing.
72) Final screen of 5 seconds (by request; it used to be 15). If its window does not open, the
   backup notice of Windows also restarts in 5 seconds.
73) Chrome tries again if there is no internet (by request): if Chrome does not install on the first
   boot (the internet was down, for example), FiveMExtras creates the task "FiveM OS Chrome" (as
   SYSTEM, hidden). It runs on every boot and every login, waits for the internet to come back
   (checks every 20 seconds), downloads Chrome from the Google site and installs it without a
   window. Then it turns Google Updater and Platform Experience Helper off again (items 53 and 56)
   and deletes the task and itself. Links open in Chrome as soon as it installs (it is already the
   default browser since the first boot). With Chrome installed on the first boot, none of this is
   created. Only Chrome tries again (only it was requested). Log:
   C:\Windows\FiveMApps\chrome-log.txt. In FiveMExtras-log.txt: "Chrome: instalado" (installed) or
   "Chrome: nao instalou agora (faltou internet?). Tarefa "FiveM OS Chrome" criada..." (did not
   install now, no internet?, task created).
74) Cuts in the style of GGOS (by request, without causing the "corrupted installation file"): about
   640 MB less inside Windows, before compression. This goes out:
   - Asian keyboards (the IMEs of Japanese, Korean and Chinese, about 115 MB). ABNT2 and English
     stay, and Asian letters (a nickname in Japanese, for example) still show up. Only TYPING in
     Japanese, Korean or Chinese is no longer possible;
   - extra weights of the Asian fonts (185 MB): bold, light and the "ExtB" ones (rare Chinese
     ideograms). The regular version of each one stays (YaHei, JhengHei, Malgun, SimSun and Yu
     Gothic UI; MS Gothic went out later, item 77), which is the one that Windows uses to show
     letters of another language. Asian bold looks a little different (Windows thickens the regular
     one). Windows rebuilds their cache (StaticCache.dat) by itself;
   - Migration (migwiz, 45 MB): it is only used to upgrade an old Windows in place;
   - leftovers of Defender (90 MB): it was already off (services and policies, item 10). Its tasks
     stay in Task Scheduler, they just stop running;
   - camera RAW codec (60 MB): RAW photos of professional cameras (.CR2, .NEF, .ARW, .DNG) neither
     open nor show a thumbnail. JPG, PNG, GIF, BMP and TIFF open as usual;
   - Mixed Reality (55 MB): the Windows Mixed Reality headsets;
   - Maps (27 MB): the Maps app no longer existed, and MapsBroker was already off;
   - telemetry: aitstatic.exe. The two files of DiagTrack went out too until v2, and stay since v3
     (item 87);
   - printer and modem drivers (about 50 MB): "no printer" had already been chosen (item 14), but
     they had never gone out. The files of Windows belong to TrustedInstaller, and the script only
     used icacls, which does not change that owner: Windows refused and the script went on without
     warning. Now it uses takeown, which changes the owner before deleting, and checks what is left.
   Why it should not cause the "corrupted installation file": that error came from removing Windows
   features through DISM (item 25), which left things pending for the installation. Here only loose
   files go out, after the cleanup of WinSxS, without removing any package or feature. The image has
   had no copy of these files in WinSxS since build -3 and installs normally. Checked before (only
   reading, nothing ran): the installation log of a real PC (the installation uses none of these
   files); no Windows program that stays needs them to open (except those of Maps itself); FiveM,
   GTA, Steam, Discord and Chrome, open on a real PC, use none of them; and GGOS comes without all
   of them. FPS and input lag: they do not change, it is only space. Build-ISO shows "GGOS-style
   cuts: N MB less inside Windows". If Windows does not let something be deleted, a NOTE shows what
   was left (the ISO works the same).
75) sources folder of the ISO with only what the installation uses (the GGOS cuts, by request; about
   220 MB less): boot.wim, install.esd, $OEM$ (the scripts and programs of the first boot),
   setup.exe and lang.ini stay. The rest goes out: the files for upgrading a Windows that is already
   installed, by opening setup.exe from inside it, and the .NET Framework 3.5 package. Installing
   from boot (USB drive, Ventoy, VM) works the same: the installation uses the setup inside boot.wim
   (checked in the log of a real PC), and GGOS also leaves only that. What changes: (1) opening
   setup.exe from inside a Windows to upgrade it in place no longer works (to install, boot from the
   USB drive); (2) .NET 3.5 can no longer be turned on later (without the package and without
   Windows Update). FiveM, GTA, Steam, Discord and Rockstar do not use .NET 3.5; only some programs
   and very old games ask for it.
   With items 74 and 75, the ISO went from about 2.18 GB to 1.71 GB (the 640 MB inside Windows are
   compressed in install.esd, so they count for less in the ISO).
76) FSO on in FiveM and GTA V (by request, because of the slow Alt+Tab): it was like that in the
   1.71 GB ISO. Later FSO was turned off again, by request: item 79.
77) More cuts in the style of GGOS (by request, after v2; about 135 MB less in the ISO). This goes
   out of the installed Windows:
   - the OneDrive installer (27 MB): OneDrive was already blocked (R.reg) and never installed;
   - the wallpapers and the lock screen pictures (Windows\Web folder, 16 MB): the desktop background
     is already black. The lock screen and the login screen have no Windows picture, and Settings >
     Background has none of the ready-made pictures (a picture of your own still works);
   - the Windows spell checker (12 MB). It only had the English one: a misspelled English word no
     longer gets the red underline where Windows does the checking, and the touch keyboard stops
     suggesting words. The Windows of this ISO never had the Portuguese one; the one in Chrome is
     its own and stays the same;
   - the Chinese, Japanese and Korean fonts of the boot screen of the installed Windows (6 MB);
   - 8 unused system apps (5 MB): Windows Security (Defender was already out), the developer tools
     of Edge (Edge was already out), Eye Control, Take a Test, phone calls, the welcome of Narrator
     (Narrator stays), People and the kiosk mode (Assigned Access);
   - the alarm and ring sounds (5 MB): they belonged to the Alarms app, which no longer exists. The
     other Windows sounds stay;
   - the MS Gothic font (old Japanese font, 3 MB): Japanese letters still show up;
   - the .NET cache (NativeImages, about 60 MB), except the part that PowerShell uses: everything
     that the FiveM OS scripts load stays (measured on a real PC), so the first boot and the tasks
     open just as fast. A .NET program that used a part that went out opens a little slower (Windows
     compiles it on the spot, every time it opens). With FiveM, GTA, Steam, Discord, Chrome and
     Spotify open on a real PC, only PowerShell was using .NET.
   Same as item 74: only loose files go out, without removing any package or feature through DISM,
   so it should not cause the "corrupted installation file". GGOS comes without all of them. FPS and
   input lag: they do not change, it is only space. In Build-ISO, the line "GGOS-style cuts: N MB
   less" now counts these too.
78) Lighter installer (by request; about 85 MB less in the ISO): it is boot.wim, the installation
   screen that opens from the USB drive, Ventoy or VM. Nothing changes in the installed Windows,
   which comes from install.esd. This goes out of boot.wim:
   - the old copies of WinSxS (the differences of the updates) and the 32-bit servicing (58 MB): the
     64-bit servicing, the common controls of Windows, GDI+ and the manifests stay;
   - the Narrator voice of the installation screen (11 MB): Narrator (Ctrl+Win+Enter) is silent only
     there;
   - drivers of network cards and of server storage (10 MB; Fibre Channel, iSCSI, InfiniBand and
     tape): the installation from boot does not use the internet. Those of SSD, HDD, NVMe, PC RAID,
     USB, keyboard, mouse and of the disks of virtual machines stay. The installed Windows still has
     all the drivers (the one of your network card too);
   - the Chinese, Japanese and Korean boot fonts (6 MB).
   Checked before (reading the copy of v2 and testing the code on a mock copy): none of these
   drivers is "critical" (if one is missing, Windows only writes it in the log and goes on), no
   deleted .sys is used by a driver that stays, and the code deletes only what is on the list. GGOS
   comes without all of this: its boot.wim has 224 MB (the one of v2 had 418 MB before this).
   Build-ISO shows "Installer (boot.wim): N MB less". If Windows does not let it be saved, a NOTE
   shows up and boot.wim stays as it was (the ISO works the same, it is just bigger).
   With items 77 and 78, and with the 38 MB of K-Lite back (item 80), the ISO went from 1.71 GB to
   1.5 GB.
79) FSO off again in FiveM and GTA V (by request; tested while playing FiveM on a real PC). On every
   login, the ajustes-fps.ps1 of the ISO marks "Disable fullscreen optimizations" again for
   FiveM.exe, for FiveM's GTAProcess and for GTA5.exe (Steam, Rockstar and Epic), as it was until
   v1.1: the game takes the exclusive fullscreen, and Alt+Tab to Windows takes a moment again (the
   screen goes black for an instant). The 1.71 GB ISO came without those lines: Build-ISO puts them
   back, the same as the originals (tested on a copy of the file of that ISO: the part ended up the
   same as the original, and the rest of the file did not change). Build-ISO shows
   "ajustes-fps.ps1: FiveM and GTA V with FSO off again".
   Found later in the public source of FiveM: every time it opens, FiveM erases this mark from the
   files in its own folder. So count on it only in GTA V; in FiveM, the option that does this is in
   its own settings: "Full Screen (Exclusive)" ("Full Screen" there is a window without borders).
80) K-Lite Codec Pack back (by request), the same way as in Renan's Windows: the same installer as
   in that package (K-Lite 18.5.5 Standard, about 38 MB more in the ISO), installed without a window
   on the first login and without a desktop icon. Video and music (mp4, mkv, avi, mov, mp3, wav and
   the others of Renan's list) open in Media Player Classic, with Renan's settings
   (MPC-HCDefault.reg and MPC-HCConfigs.reg). Only the video history of the PC where those settings
   were made (4 files, which showed up in the recent ones) and its screenshot folder went out of
   MPC-HCConfigs.reg (by request): the player uses the default folder again, and the rest stayed the
   same. The shortcut is directly in the Start menu (without the K-Lite folder), and the "play / add
   to playlist" of Media Player Classic leaves the right-click menu of the folders. It shows up in
   Apps & features, as in Renan's Windows. It only plays video and music: it changes neither FPS nor
   input lag. The log (C:\Windows\FiveMExtras-log.txt) shows "K-Lite: instalado" (installed) or an
   AVISO.
81) Handwriting out (by request; about 7 MB in Windows, a few MB in the ISO): only the handwriting
   recognizer (with its language models), the pen gesture recognizer and the handwriting
   personalization (ShapeCollector and InputPersonalization) go out, in the 64-bit and 32-bit ink
   folders. Writing with a pen or a finger on a touch screen no longer becomes text. The touch
   keyboard and Windows ink (drawing with a pen) stay, and nothing changes for a real keyboard. GGOS
   comes without all of them. Same as items 74 and 77: only loose files go out, without DISM. On a
   real PC, no open program was loading anything from that folder. It counts in the line "GGOS-style
   cuts: N MB less".
82) Page file by the amount of RAM (by request, after a report of FiveM closing by itself on heavy
   servers, on a PC with less RAM). Up to v2 it was off on every PC: tweaks.ps1 already decided by
   the amount of RAM, but memory.reg was imported after it and turned it off again. Now memory.ps1
   decides: with less than 32 GB it stays on, managed by Windows (the Windows default); with 32 GB
   or more it is off, as before. Without a page file, all the memory that the programs ask for has
   to fit in the RAM; when it does not fit, the game closes by itself. The log
   (C:\Windows\FiveMExtras-log.txt) shows "Memoria virtual: ligada" (on) or "desligada" (off), with
   the amount of RAM. To switch it by hand: Support\Page file.
83) useplatformtick back to the Windows default (by request). GGOS turned it on, and it makes
   Windows keep time with another, slower clock; Microsoft documents it only for debugging. If there
   is any difference in FPS or input lag, it is very small (not measured).
84) The task of the Xbox game save (XblGameSaveTask) is off for real (by request): setup.ps1 looked
   for it in the wrong folder of Task Scheduler, so it had never been turned off.
85) Windows Update off again on every boot (by request): on a real PC, its service was found back on
   "Manual" some days after the installation. cleanup.cmd (task "FiveM OS Limpeza") now turns it off
   every time the PC starts.
86) "Fivem OS" in the right-click menu of the desktop (by request), with two items:
   - "Limpar a RAM" (clear the RAM): empties the part of the RAM where Windows keeps files that were
     already read ("Cached" in Task Manager). Nothing is taken from the open programs. It gives no
     FPS: Windows already hands that memory over when a game asks for it. It runs through the task
     "FiveM OS RAM", without an administrator prompt, and no window opens; the result of the last
     time is in C:\Windows\FiveMApps\ram-log.txt;
   - "Reiniciar o Explorer" (restart Explorer), for when the taskbar freezes: it closes the taskbar
     and the open folders and opens the taskbar again. The other programs stay open.
   Nothing stays open in the background because of the menu.
87) Window for those who play competitively (by request). In many FiveM servers, the staff checks
   the PC of a player by screen share (the "telagem"), and one of the things they look at is whether
   some services of Windows are running. Fivem OS comes with them off. On the first login after the
   installation has ended and the PC has restarted, a window asks what to do:
   - 1 (recommended): turns on PcaSvc, DPS, DiagTrack, DusmSvc, EventLog, WdiServiceHost,
     WdiSystemHost and bam, the same as in a normal Windows, makes sure that SysMain and Prefetch
     are on (item 89) and restarts the PC once;
   - 2: leaves them off, the way the ISO comes (SysMain and Prefetch stay on: item 89).
   Closed without a choice, nothing changes and it asks again on the next login. After the choice it
   does not come back; to switch later there is Support\Competitive mode, and the window has a link
   to the Support page of the site. Log: C:\Windows\FiveMApps\choice-log.txt
   In FPS and input lag the difference is minimal: the services use a little RAM and some disk in
   the background (not measured). Each server has its own rules, so the window does not promise a
   clean check. DiagTrack is the telemetry service of Windows, and option 1 turns it on as well. Its
   two files (diagtrack.dll and tellib.dll) had gone out in item 74. Now they stay, and if the ISO
   that is used as the base does not have them (v2 does not), Build-ISO downloads them from the
   Microsoft site and only accepts the exact files of this Windows (SHA-256). Without internet a
   NOTE shows up, the ISO comes out all the same, and option 1 turns on the other services.
88) Video built into an AMD processor, on a PC with an NVIDIA card (by request): no AMD driver has
   to be installed. Fivem OS never downloads it by itself, and nothing of it is missing for the
   NVIDIA card. If the AMD driver is installed anyway, msi.ps1 turns off the service "AMD External
   Events Utility" on every boot, because older versions of the driver keep writing logs to the SSD
   through it (AMD, PA-365). Only on desktop PCs with an NVIDIA card: with an AMD card the service
   is needed (FreeSync), and there the fix is to update the driver to 26.12.1 or newer.
89) SysMain and Prefetch on, whatever is chosen in the window of item 87 (by request). In the VM of
   2 GB, the same Windows uses about 565 MB with option 1 and about 730 MB without it, and SysMain
   is the likely reason (still to be confirmed with option 2 in the VM). Memory compression and page
   combining stay off (item 12): Windows keeps that choice, and SysMain follows it. It gives no FPS.
   In the log (FiveMExtras-log.txt): "Servico SysMain: ligado" (on) or an AVISO.
90) 0.5 ms timer (by request; the famous "timer resolution"). A program that is waiting only wakes
   up on a tick of Windows: every 15.6 ms by default, and FiveM already asks for 1 ms by itself.
   FivemOS-Timer.exe asks for 0.5 ms and then sleeps; on this Windows, every program that asks for
   faster ticks gets the fastest one asked for. In FiveM it goes from 1 ms to 0.5 ms, not from 15.
   - Good: some waits of the game end up to half a millisecond or so closer to the right time.
   - Bad: one more process open all the time, the processor wakes up more often (a little more power
     and, on notebooks, less battery), and the gain is too small to feel in most PCs (not measured
     here). In a "telagem", somebody may ask what it is: "Fivem OS - timer 0,5 ms".
   It asks for 0.507 and not 0.500: in public measurements, a wait of 1 ms takes 2 ms with the 1 ms
   timer, 1.5 ms with 0.500 and 1.01 ms with 0.507. It is a program of ours, without anything from
   other people; the source is FiveMExtras\timer.c. The task "FiveM OS Timer" opens it with Windows.
   To turn it off: disable that task in Task Scheduler and restart the PC.
   In the log: "Timer 0,5 ms: tarefa "FiveM OS Timer" criada" (task created) or an AVISO.
91) FiveM and GTA V in the "High performance" list by themselves (by request; Settings > System >
   Display > Graphics settings). The ISO already did it on every login, but only with files that
   already existed, in the default folders. Now:
   - FiveM.exe and the two versions of the game in use (3258, which opens with FiveM, and 3889, the
     default of the servers) go in before FiveM is opened for the first time;
   - FiveM is also found in another folder, and GTA V in any folder known to FiveM, Rockstar, Steam
     (all its libraries) or Epic. GTA V Enhanced goes in too;
   - a version of FiveM or a game installed later goes in on the next login;
   - what was chosen by hand there is never changed.
   The list only chooses the video card: with a single card, it changes neither FPS nor input lag.
   It matters on notebooks and on PCs that also use the video built into the processor.
   Log: C:\Windows\WindowsUltraLite\ajustes-fps-log.txt
92) FiveM and other games at high priority (by request; from a friend's "complete optimization"
   .bat). The same setting of item 50, so no program stays open for it: the program that runs the
   game of FiveM (versions 3258 to 3889; the login script adds the newer ones), the one that draws
   its HUD (FiveM_ChromeBrowser), and Red Dead 2, Valorant, CS2, CS:GO, Roblox, Fortnite, Apex,
   Elden Ring, Rainbow Six, Overwatch, LoL, Destiny 2, Call of Duty, Rocket League, PUBG, Cyberpunk,
   The Witcher 3, Horizon, Hogwarts Legacy, Starfield, Baldur's Gate 3, Warframe, Dota 2, Palworld,
   Rust, Tarkov, Forza Horizon 4 and 5, FIFA 23, FC 24 to 26, NBA 2K24 to 26, Diablo IV, Path of
   Exile, Last Epoch, Lost Ark, WoW, FFXIV, Terraria, Stardew Valley, Genshin, Star Rail and Zenless
   Zone Zero. It helps when the processor is at its limit with other programs open (weaker PCs);
   otherwise it changes almost nothing. If Discord stutters while the game is heavy, look at this
   one. In the log: "FiveM: prioridade alta" and "Outros jogos: prioridade alta", or an AVISO.
93) The whole ISO in Brazilian Portuguese (by request): Build-ISO-Portuguese.bat. It starts from the
  original ISO of Microsoft in Portuguese, because the English one cannot change its language without
  mixing old files. The build is the same (19045.3803); with another one it stops.
  - The first slimming, which the English ISO had before Build-ISO existed, is done again from lists
    taken by comparing the original English ISO with v4: 17 parts of Windows, 9 features, all the
    Store apps but the Calculator, the folders of WinSxS that only updates use and 83 registry
    values. After it, the same steps as always. The lists are in portuguese.ps1.
  - Also out, found when the first Portuguese ISO came out with 1.70 GB: the virus definitions of
    Defender and Application Guard (about 175 MB) and the OneDrive shortcut, which v4 does not have.
    Remote Desktop Connection goes out of the image itself (by request).
  - From "Fivem OS v4.iso" come the scripts and the answers of the installation, now with the
    installer and Windows in Portuguese.
  - Scripts that depended on English work in both languages now: the devices that go off (item 72
    and before) have their names in Portuguese (devices-pt.ps1), and so do Google Updater and
    Remote Desktop Connection.
  - At the end it compares the image with v4 and shows a yellow NOTE for each difference. If some
    removal stays pending, it stops, because that ISO would not install.
  - The voice of Windows is Maria, in Portuguese (by request), and it is the default one: /tts reads
    with it. v4 in English has only Zira. It takes about 43 MB of disk and no RAM while it is quiet.
  - The Calculator of Windows stays (by request), with the library it uses: about 10 MB on the disk
    and no RAM while it is closed. v4 in English does not have it: its base came without it.
  - The first one was built and installed in a virtual machine in December 2026. Test each new ISO
    there first.

94) Text cursor without blinking (by request): "None" in Control Panel > Keyboard > "Cursor blink
  rate" (CursorBlinkRate = -1). Set on the first login.
95) Start search finds every app (by request; the cause is in item 7). Besides the switch, the list
  made during the installation is deleted once, at the login after the restart, and Windows makes a
  new one (FiveMExtras\first-login.ps1, log in %LOCALAPPDATA%\FivemOS-first-login.txt). For a
  Windows already installed: Fixes-and-tests\Fix Start search.bat.
  Update-Portuguese-ISO.bat puts only setup.ps1 and five small scripts, with this fix and items 96
  to 109, in the newest "Fivem OS v4 PT-BR (N).iso" (the one with the Calculator, item 93) and makes
  the next number next to it. The Windows image inside stays the same, so it takes little time.
96) The choice window opens 3 seconds after the login (by request; it used to wait 10), its task
  runs at normal priority, and what it compiled at each opening is now ready since the installation.
97) File Explorer with "Hidden items" checked (by request). The protected files of Windows stay
  hidden.
98) Quick access with only Desktop and Downloads (by request, optional): at the login after the
  installation, first-login.ps1 asks Explorer itself to unpin Documents and to remove Videos. The
  attempts of builds -7 and -8 (item 40) did not work; if this one does not either, everything stays
  as Windows brings it, and the log above says so.
99) Windows Backup and Settings in Start: a second attempt to take them out of the list of apps (the
  mark of the internal apps with a higher version number) did not work either, and its script is
  gone, by request. Both stay as in the normal Windows.
100) Calculator without an update stuck in Start: the tasks that ask for updates of the Store apps
  are off, like the service that does them (cleanup.cmd checks it at every boot).
101) Icons of the Store apps in the Start search (Settings, NVIDIA Control Panel, Claude...): the
  visual effects turned thumbnails off ("Show thumbnails instead of icons"), and the search then
  showed the icon of a picture file for them. Thumbnails are on now, so folders with pictures and
  videos show them too. For a Windows already installed: Fixes-and-tests\Fix Start search.bat.
102) FiveM already in its current version, with the new icon (by request): the FiveM.exe of the download
  page is from 2023, with the orange icon, and only changes itself when it is opened. The first
  login now downloads the current one from FiveM's own server and checks its SHA-256. If that fails,
  the one from the download page stays (setup-log.txt says so).
103) "Fivem OS" as the name (by request), where Renan's ISO puts its own: manufacturer and model in
  Settings > System > About, owner and organization in winver, the start menu of the PC (msconfig
  shows it), drive C: and the name of the PC (FIVEM-OS). The name and the edition of Windows itself
  stay, because programs and the activation read them. Two PCs with this ISO on the same network
  have the same name: to use shared folders between them, rename one of them.
104) "Network" out of the side panel of File Explorer (by request), also in the Open and Save windows.
  The internet and shared folders (\\PC\folder in the address bar) work as before.
105) No PowerShell window at the login (by request): the one that flashed every time was the task
  WindowsUltraLite-AjustesFPS (graphics list, USB, network and NVIDIA). It still runs, through
  quiet.vbs, without a window. The one that ran once, at the first login, too.
106) "Limpar arquivos temporarios" in the right-click menu (by request), below "Limpar a RAM": what the
  cleanup of every boot deletes, plus the logs of Windows, leftovers of updates and the page cache
  of the browsers that are closed. Logins, passwords, history, Prefetch, the event log, the Recycle
  Bin and the caches of NVIDIA, FiveM, Steam and Discord stay. Task "FiveM OS Temp".
107) American keyboard (by request): it comes added beside the Brazilian one, for the 60% keyboards.
  ABNT2 stays first. Win+Space, or the POR/ENG button next to the clock, switches. To always start
  with the American one: Settings > Time & Language > Language > Keyboard, default input method.
108) Four fixes after a complete check (by request):
  - disabledynamictick stays out of notebooks again: tweaks.ps1 left them out, and extras.cmd turned
    it on for every PC;
  - the check of Focus Assist at the first login also runs without a window (quiet.vbs focus);
  - IPv6 off for the whole Windows (DisabledComponents = 0xFF), also on a network card whose driver
    is installed later. To turn it on again: delete the value DisabledComponents in
    HKLM\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters and restart;
  - an account created later gets the right icons in the Start search too (IconsOnly 0 in the default
    profile, as in the first account).
109) Background apps blocked completely (by request), also the ones installed later: the policy "Let
  Windows apps run in the background" is on "Force deny" (LetAppsRunInBackground = 2), with only the
  Start search on its list of exceptions (LetAppsRunInBackground_ForceAllowTheseApps), so that it
  goes on finding the apps installed later (item 7). In Settings > Privacy > Background apps
  everything shows off and locked. Store apps give no notice while they are closed; normal programs
  (Chrome, Discord, Steam, FiveM) are not affected. To undo it: delete the two values in
  HKLM\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy and restart. For a Windows already installed:
  Fixes-and-tests\Turn off background apps.bat.


WHAT WENT IN (Renan Filg v10.5.6 + GGOS 0.9.4 + Memory.7z)
----------------------------------------------------------
Renan v10.5.6
  - No hibernation (the RenanFilg plan is gone: it never stayed active, item 55)
  - Default programs: Chrome (internet), 7-Zip (zip/rar) and the Media Player Classic of K-Lite
    (video and music, item 80)
  - BCDEdit: dynamic tick off (not on notebooks, item 108), classic boot menu (F8), Last Known Good and timeout 7 (hypervisor off
    is in the tweaks.ps1 of the ISO)
  - R.reg (privacy, Game Bar off, notifications off, taskbar, Explorer, Steam etc.), without turning
    off Filter Keys and without turning off Automatic Maintenance (item 46)
  - Turns off useless devices (HPET, System Timer, SMBus, PSP, COM1, Fax...; the system clock came
    later, item 62)
  - Disk write cache on (without CacheIsPowerProtected, item 46)
  - PC x notebook: bam and DisplayEnhancement off on PCs; Power Throttling off on both (item 11)
  - Network: NetBIOS, LMHOSTS, IPv6 and LLDP off
  - Taskbar with only Explorer (Chrome does not come pinned); runtimes hidden from the list of
    programs
GGOS 0.9.4
  - autologger.reg (turns off diagnostic logs), telemetry 0
  - Hidden power options, custom visual effects + dark mode (useplatformtick went out, item 83)
  - More devices off (Wavetable Synth, Kernel Debug, Legacy device...)
  - Internet icon working (probing), BITS/cdfs/mssmbios/vdrvroot services on manual
Memory.7z (by choice, without what was already the Windows default, item 55; CFG off came back after
the test, item 44)
  - DisablePagingExecutive, DisablePageCombining, MoveImages off, CFG off, SEHOP off,
    Spectre/Meltdown off (Prefetch and Superfetch are on again: item 89)
  - NO page file on PCs with 32 GB of RAM or more (item 82)


CONFLICTS FOUND AND HOW THEY WERE SOLVED
----------------------------------------
- Renan v10 turns off "background apps" (LetAppsRunInBackground=2, GlobalUserDisabled=1,
  BackgroundAppGlobalToggle=0). The policy (=2) and the search switch (=0) BREAK the Start menu
  search, and the main switch (=1) stops its list of apps from being updated. -> Only the policy
  went in, with the search on its list of exceptions (item 109).
- Renan v10 turns on "Memory Integrity" (HVCI) and at the same time turns off the hypervisor in
  bcdedit. The two do not work together, and HVCI lowers FPS. -> HVCI NOT applied.
- Renan v10 turns off the "fullscreen optimizations" of the whole Windows
  (GameDVR_FSEBehaviorMode=2). That is what gave a black screen on Alt+Tab in FiveM. -> NOT applied
  (GameDVR stays off).
- GGOS theme.reg paints everything dark gray and turns on the color on the taskbar/windows. It
  conflicts with the colors that were requested. -> Only the visual effects and the dark mode went
  in; the colors stay in the default blue.
- Renan uses "best performance" in the visual effects (jagged fonts); GGOS uses custom with smooth
  fonts. -> It is as in the picture sent with the request (item 26): the visual.ps1 of the ISO and
  GGOS do the same.
- Game Mode: the ajustes-fps of the ISO turns it off, Renan v10 turns it on. -> It is ON (Renan
  v10).
- Filter Keys: the ISO (entrada.ps1) turns it on, Renan's R.reg turns it off. -> It is ON (item 23).
  In builds -8 and -9 Renan's won by mistake (item 46).
- Power Throttling: disable-powerthrottling.reg turns it off, Renan v10 turns it back on for
  notebooks. -> Off on PCs and notebooks (item 11).
- Power plan: GGOS and Renan have one each, and the ISO has promax. -> Only promax stays (item 20);
  RenanFilg is no longer installed (item 55).
- Visual C++, DirectX, 7-Zip and Chrome came in Renan/GGOS and in the ISO. -> Only the ISO installs
  them (DirectX from 2010 no longer comes, item 14).
- Notifications off (by choice): the screenshot is still COPIED normally with Win+Shift+S; only the
  notice in the corner of the screen does not show up. To paste, just press Ctrl+V.
- extras runs last and checks again: search, background apps, screenshots, colors, Start menu
  without delay, power mode and indexer.

Bugs of Renan v10 that were fixed
- The "do not search the web" policy had a space in the name of the key and of the value, so it did
  nothing.
- "SilentInstalledAppsEnabled" had no key and ended up in the wrong place.


WHAT WAS LEFT OUT (and why)
---------------------------
- LightShot (by request; the Windows screenshots already work).
- JPEGView and "Windows 11" cursors: Renan's .reg files point to files that do NOT come in the
  package (C:\Program Files\JPEGView64_1.3.46 and C:\Windows\Cursors\CursoresAlternativosWindows11).
  Applying them would break the opening of pictures and the cursor.
- RenanFilgCleaner.exe pinned to the taskbar: the program does not come in the package. It is a
  cleaner of temporary files, and cleanup.cmd already does that on every boot.
- Renaming mcupdate_GenuineIntel.dll / mcupdate_AuthenticAMD.dll (Renan v10): it stops Windows from
  loading microcode fixes for the processor. On Intel 13th/14th gen that is risky.
- Turning off "Intel Management Engine", "Microsoft Virtual Drive Enumerator" (without it ISO files
  cannot be opened), "NDIS Virtual Network Adapter Enumerator" (VPN), "Composite Bus" and "UMBus"
  (some controllers and USB devices).
- GGOS: turning off Bluetooth, CD-ROM and printers (Bluetooth headphones would stop), and the tasks
  "GGOS Startup Optimizer" / devicecleanup / devcon / NSudoL: those programs do not come in
  Setup.7z.
- GGOS: turning off memory compression was left out at first; later it was turned off (item 12).
- GGOS: two FeatureManagement settings without a description (there is no way to know what they do;
  nothing documented was found about their numbers).
- GGOS: "Realtek USB 2.0 Card Reader" (turning it off only removes the SD card reader) and the
  devices ACPI\HP* and ACPI\MSFT01* (the HP ones are of HP notebooks; MSFT0101 is the TPM),
  attributes of the power options (they only change what shows up in the panel), "nx AlwaysOff"
  (only for build 19042.631), the environment variables and its Start layout (empty blocks).
- Renan: "CacheIsPowerProtected" and "Automatic Maintenance OFF" (item 46).
- Renan v1.3.3 (old version of the same script; v10.5.6 goes in). What only it has:
  "Hardware-accelerated GPU scheduling" on (HwSchMode=2; v10 itself removed it, but this ISO
  already has it on, see below), the "Ultimate Performance" plan that deletes the other plans (promax stays,
  item 20), turning off "Remote Desktop Device Redirector Bus" (removed in v10), hiding 3 more pages
  of Settings (Focus Assist, Windows Update and Defender) and the ribbon of Explorer.
- Automatic NVIDIA profile (Low Latency Mode, V-Sync, shader cache etc.): use a .nip of your own
  (item 16).
- HAGS ("Hardware-accelerated GPU scheduling") comes on (HwSchMode=2, from the first base image, kept by
  request): it helps on some PCs and makes others worse. To turn it off: Settings > System > Display >
  Graphics settings, then restart.
- "Interrupt Moderation" of the network card off: the gain is almost zero, and without it the
  processor works more (Nagle came later, item 66).
- MSI mode on the network card (item 48).
- More size cuts: optional features (they broke the installation, item 25), WebView2 (some programs
  need it), the .NET cache that PowerShell uses (NativeImages: without it PowerShell opens much more
  slowly, and the FiveM OS tasks run PowerShell on every boot; the rest of the cache went out in
  item 77) and the cleanup of the WinSxS of boot.wim through DISM (it changes the installer itself;
  its file cuts went in with item 78). The file cuts of GGOS and the sources folder went in with
  items 74, 75, 77 and 78.
- From GGOS, left out: the voices of Windows (about 40 MB: the /tts of Discord and the voice of
  Chrome would be silent; only the Narrator voice of the installer went out, item 78), the other
  sounds of Windows (small; the alarm and ring ones went out in item 77), WMI (FiveM uses it to
  identify the PC), AllJoyn (the "Add a device" of Bluetooth loads it) and, in the installed
  Windows, the server, RAID and Hyper-V drivers (small, and some PCs use RAID; in the installer, the
  network and server ones went out in item 78).
- All of Windows in Portuguese through the language pack: the one of this version is from 2020
  (19041). It is done another way now, from the original ISO in Portuguese (item 93).
- From the GGOS, LEET and Renan ISOs (compared with windowscleandms), left out:
  - DEP (nx AlwaysOff) and all the memory protections of Windows turned off: it gives no FPS, leaves
    the PC open to viruses, and some anti-cheats (Vanguard, from Valorant, for example) require DEP
    on.
  - Deleting all the Firewall rules (LEET): Steam, Discord and the games lose their permissions, and
    LAN games may stop working. It does not change FPS.
  - Svchost at low priority (GGOS): the audio services of Windows run inside svchost. GGOS separates
    them first; without that, the sound of the game, of Discord and of music may stutter or crackle.
  - DSCP 46 per game (GGOS and LEET): home routers normally ignore that mark, and on the internet it
    is erased.
  - MSSMBIOS off: LEET itself warns that it breaks GTA V.
  - Services that stay on on purpose: RasMan and SstpSvc (VPN and PPPoE of Windows itself, not of
    Radmin; GGOS and LEET turn them off, but whoever connects to the internet directly on the PC
    with a user name and a password, PPPoE, would be left without internet), WpnUserService
    (Microsoft warns not to turn it off: some apps depend on it and may not open), FontCache (it
    frees almost nothing, and without it each program reads the fonts by itself and opens more
    slowly), Workstation (opening shared folders of other PCs), Themes (without it, buttons and
    windows get the old gray look), Touch Keyboard (TabletInputService: without it, typing in the
    Start search may stop working), Bluetooth, audio, network, Wi-Fi, clipboard (screenshots) and
    search.
  - Radmin VPN: nothing of it comes in the ISO, and IP Helper already comes turned off in it
    (ram.ps1). The Radmin installer turns IP Helper on again (seen on a real PC).
- From another optimized Windows 10 ISO, analysed in December 2026 (what is good in it was already
  here): a command prompt in the place of the accessibility program of the login screen (it opens
  the PC without a password), UAC off for good, the services of Windows at the lowest priority, the
  TRIM of the SSD off, and no recovery of the video driver after it hangs. The 0.5 ms timer was left
  out at first and went in later, with a program of our own (item 90).
- From a friend's "complete optimization" .bat, analysed in the same month. Already here: Game Mode,
  Game DVR off, the "Games" profile, visual effects, temporary files. What was missing went in: the
  high priority of FiveM and of the other games (item 92). Left out, because it conflicts:
  - SystemResponsiveness 0: Microsoft documents that values below 10 count as 20. Here it is 10;
  - a hidden script that sets the priority of the game every 3 seconds: it uses the processor all
    the time and looks suspicious in a "telagem". Here a setting of Windows does it when the game
    opens;
  - taking the RAM away from every program every 5 minutes: the game has to load it back, and it can
    stutter;
  - Chrome, Edge, Firefox and Spotify at low priority: music and video can stutter;
  - SysMain and DiagTrack off: it goes against items 87 and 89;
  - its power plan ("Ultimate Performance"): promax stays (item 20);
  - HAGS on: this ISO already has it on (see above);
  - repairing Windows with SFC and DISM: this slim image has no copies of the files to repair from;
  - emptying the Recycle Bin and Prefetch without asking.


WARNING
-------
- No page file on PCs with 32 GB of RAM or more (Memory.7z, by choice; item 82): if FiveM/GTA closes
  by itself or gives a memory error, turn it on again with Support\Page file, or in: System > About
  > Advanced system settings > Performance > Advanced > Virtual memory > "Automatically manage
  paging file size for all drives".
- Spectre/Meltdown, SEHOP and CFG off (Memory.7z): the PC is less protected against viruses.
- The scripts are checked by reading (files, syntax and conflicts), not on a real Windows. v2 was
  then tested in a virtual machine and installed on a real PC. Test each new ISO in a virtual
  machine before using it on your main PC.
