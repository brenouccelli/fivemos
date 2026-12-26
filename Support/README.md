# Support

`.bat` files to enable and disable parts of Windows on an installed Fivem OS. Each folder has two: an **Enable** file and a **Disable** file.

## How to use

1. Open the folder, click the file and download it with the **Download raw file** arrow. Each file works on its own.
2. Double-click it. If Windows asks, click **Run** and then **Yes**, to run it as administrator.
3. Restart the PC. UAC takes effect right away, no restart needed. For exclusive fullscreen, just close the game and open it again.

To undo it, run the other file of the same folder.

## What is in each folder

| Folder | What it is for | Comes enabled? |
| :-- | :-- | :-- |
| [Anticheat](Anticheat) | CFG, SEHOP and ASLR, protections that some anticheats ask for, such as the one in Valorant | No |
| [Bluetooth](Bluetooth) | Bluetooth headphones, controllers, keyboards and mice | Yes |
| [Exclusive fullscreen](Exclusive%20fullscreen) | FiveM and GTA&nbsp;V without FSO. When disabled, Alt+Tab gets faster | Yes |
| [HDD and SSD](HDD%20and%20SSD) | SysMain and Prefetch. Enabling them helps when Windows is on a hard drive | No |
| [Lanman Workstation](Lanman%20Workstation) | Opening folders of other PCs on the network | Yes |
| [Notifications](Notifications) | Notifications and the Action Center | No |
| [Printer](Printer) | Printing services | No |
| [Shell Hardware Detection](Shell%20Hardware%20Detection) | AutoPlay, the window that shows up when you plug in a USB drive | No |
| [Troubleshooting](Troubleshooting) | The Windows diagnostics and the Troubleshoot page in Settings | No |
| [UAC](UAC) | The administrator permission prompt | Yes |
| [VPN and PPPoE](VPN%20and%20PPPoE) | The VPN of Windows itself, and internet with a username and password, without a router | Yes |
| [WiFi](WiFi) | Wireless network | Yes |

## Before you change anything

- **Printer:** the ISO comes without the Windows printer drivers. After enabling it, install the full driver from the website of the brand. Even so, some models may not install.
- **Anticheat:** DEP stays on in both files, because FACEIT does not open without it.
- **UAC:** when disabled, any program becomes administrator without asking.
- **WiFi, VPN and PPPoE:** disabling them can leave the PC without internet.
- **Bluetooth:** if your keyboard or mouse is Bluetooth, it stops working when you disable it.
