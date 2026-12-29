# Support

`.bat` files to enable or disable Windows features on an installed Fivem OS. Each folder contains two files: **Enable** and **Disable**, or **Fix** and **Undo** in the folder of a game.

## How to use

1. **Download the file.** Open the folder, select the file and use the **Download raw file** arrow. Each file works independently.
2. **Run the file.** Double-click it. If Windows asks for confirmation, select **Executar** (Run) and then **Sim** (Yes) to run it as administrator.
3. **Restart the PC.** UAC takes effect immediately and does not require a restart. For exclusive fullscreen, only the game needs to be restarted.

To revert, run the other file of the same folder.

## Folders

| Folder | Description | Enabled by default |
| :-- | :-- | :-- |
| [Anticheat](Anticheat) | CFG, SEHOP and ASLR, required by some anticheats, such as the one in Valorant | No |
| [Bluetooth](Bluetooth) | Bluetooth headphones, controllers, keyboards and mice | Yes |
| [Competitive mode](Competitive%20mode) | The Windows services that FiveM servers usually check during a screen-share inspection | No (the window after the installation offers it) |
| [Exclusive fullscreen](Exclusive%20fullscreen) | GTA&nbsp;V without FSO. When disabled, switching with Alt+Tab is faster | Yes |
| [Fortnite](Fortnite) | Fix for when the game opens and closes: DirectX, Visual C++, its anticheat, the Windows protections and the page file | No |
| [HDD and SSD](HDD%20and%20SSD) | SysMain and Prefetch, which speed up opening programs, mainly on a hard drive | Yes |
| [Lanman Workstation](Lanman%20Workstation) | Access to shared folders on the local network | Yes |
| [Microsoft Store and Xbox](Microsoft%20Store%20and%20Xbox) | The Store and the services of the Xbox app | No |
| [Notifications](Notifications) | On-screen notifications and the Action Center | No |
| [Page file](Page%20file) | Extra memory on the disk, used when the RAM is full | With less than 32 GB of RAM |
| [Printer](Printer) | Printing services | No |
| [Shell Hardware Detection](Shell%20Hardware%20Detection) | AutoPlay, the window displayed when a USB drive is connected | No |
| [Troubleshooting](Troubleshooting) | Windows diagnostics and the Troubleshoot page, in Settings | No |
| [UAC](UAC) | Administrator permission prompt | Yes |
| [Valorant](Valorant) | Fix for when the game does not open or displays a VAN error: DirectX, Visual C++, the Windows protections and Vanguard. It also shows whether TPM 2.0 and Secure Boot are on | No |
| [VPN and PPPoE](VPN%20and%20PPPoE) | Built-in Windows VPN and PPPoE connections, which ask for a username and password on the PC itself, without a router | Yes |
| [WiFi](WiFi) | Wireless network | Yes |

## Important notes

- **Page file:** on PCs with less than 32 GB of RAM, the game may close by itself on heavy servers when the page file is disabled.
- **Competitive mode:** it changes PcaSvc, DPS, DiagTrack, DusmSvc and BAM. DPS is also used by Troubleshooting. The Enable file also makes sure that SysMain and Prefetch, used by HDD mode, are on. The last file run applies.
- **Fortnite:** install the game before running the Fix file, which needs the internet and takes a few minutes. The Undo file returns the protections and the page file to how Fivem OS comes. DirectX, Visual C++ and the anticheat remain installed.
- **Valorant:** the Fix file needs the internet and takes a few minutes. When Vanguard is not working, the file removes it, and the Riot Client installs it again and asks for one more restart. TPM 2.0 and Secure Boot, which Riot requires on Windows 10 from the Ascendant rank up, are enabled in the BIOS: the file only shows whether they are on. The Undo file returns the protections to how Fivem OS comes. DirectX, Visual C++ and Vanguard remain installed.
- **Exclusive fullscreen:** FiveM undoes this setting when it opens. There, select *Full Screen (Exclusive)* in the graphics settings of the game.
- **Printer:** the ISO does not include the Windows printer drivers. After enabling it, install the full driver, available on the manufacturer’s website. Some models may not be compatible.
- **Microsoft Store and Xbox:** the Enable file downloads the Store and can take up to 10 minutes. These services use more RAM. Automatic Windows updates remain disabled. The Disable file removes the Store, and the installed games stay on the PC.
- **Anticheat:** DEP remains enabled in both files, as FACEIT requires it.
- **UAC:** when disabled, any program can obtain administrator access without warning.
- **WiFi, VPN and PPPoE:** disabling them may leave the PC without internet access.
- **Bluetooth:** when disabled, Bluetooth keyboards and mice stop working.
