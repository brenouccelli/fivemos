# Support

`.bat` files to enable or disable Windows features on an installed Fivem OS. Each folder contains two files: **Enable** and **Disable**.

## How to use

1. **Download the file.** Open the folder, select the file and use the **Download raw file** arrow. Each file works independently.
2. **Run the file.** Double-click it. If Windows asks for confirmation, select **Run** and then **Yes** to run it as administrator.
3. **Restart the PC.** UAC takes effect immediately and does not require a restart. For exclusive fullscreen, only the game needs to be restarted.

To revert, run the other file of the same folder.

## Folders

| Folder | Description | Enabled by default |
| :-- | :-- | :-- |
| [Anticheat](Anticheat) | CFG, SEHOP and ASLR, required by some anticheats, such as the one in Valorant | No |
| [Bluetooth](Bluetooth) | Bluetooth headphones, controllers, keyboards and mice | Yes |
| [Competitive mode](Competitive%20mode) | Prefetch and the Windows services that FiveM servers usually check during a screen-share inspection | No |
| [Exclusive fullscreen](Exclusive%20fullscreen) | FiveM and GTA&nbsp;V without FSO. When disabled, switching with Alt+Tab is faster | Yes |
| [HDD and SSD](HDD%20and%20SSD) | SysMain and Prefetch. Recommended when Windows is installed on a hard drive | No |
| [Lanman Workstation](Lanman%20Workstation) | Access to shared folders on the local network | Yes |
| [Notifications](Notifications) | On-screen notifications and the Action Center | No |
| [Page file](Page%20file) | Extra memory on the disk, used when the RAM is full. Recommended for PCs with less than 32 GB of RAM | No |
| [Printer](Printer) | Printing services | No |
| [Shell Hardware Detection](Shell%20Hardware%20Detection) | AutoPlay, the window displayed when a USB drive is connected | No |
| [Troubleshooting](Troubleshooting) | Windows diagnostics and the Troubleshoot page, in Settings | No |
| [UAC](UAC) | Administrator permission prompt | Yes |
| [VPN and PPPoE](VPN%20and%20PPPoE) | Built-in Windows VPN and PPPoE connections, which ask for a username and password on the PC itself, without a router | Yes |
| [WiFi](WiFi) | Wireless network | Yes |

## Important notes

- **Page file:** on PCs with less than 32 GB of RAM, the game may close by itself on heavy servers when the page file is disabled.
- **Competitive mode:** it changes PcaSvc, DPS, DiagTrack, SysMain, DusmSvc, BAM and Prefetch, some of which are also used by HDD mode and Troubleshooting. The last file run applies. Fivem OS v2 does not include DiagTrack, which stays disabled.
- **Printer:** the ISO does not include the Windows printer drivers. After enabling it, install the full driver, available on the manufacturer’s website. Some models may not be compatible.
- **Anticheat:** DEP remains enabled in both files, as FACEIT requires it.
- **UAC:** when disabled, any program can obtain administrator access without warning.
- **WiFi, VPN and PPPoE:** disabling them may leave the PC without internet access.
- **Bluetooth:** when disabled, Bluetooth keyboards and mice stop working.
