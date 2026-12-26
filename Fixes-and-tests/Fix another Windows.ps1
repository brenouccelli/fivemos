# ===========================================================
#  Fixes: Start menu (no delay + search) and screenshots (Win+Shift+S)
#  Run as ADMINISTRATOR in PowerShell:
#    Set-ExecutionPolicy -Scope Process Bypass -Force; & ".\Fix another Windows.ps1"
# ===========================================================

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Open PowerShell as ADMINISTRATOR and run this again." -ForegroundColor Red
    exit 1
}

Write-Host "Creating a restore point (just in case)..." -ForegroundColor Cyan
try { Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue; Checkpoint-Computer -Description "Before the Start/screenshots fix" -RestorePointType MODIFY_SETTINGS -ErrorAction Stop } catch { Write-Host "  (could not create a restore point, going on)" }

function Set-Reg($path, $name, $value, $type = "DWord") {
    if (-not (Test-Path $path)) { New-Item -Path $path -Force | Out-Null }
    Set-ItemProperty -Path $path -Name $name -Value $value -Type $type -Force
}
function Remove-Reg($path, $name) {
    if (Test-Path $path) { Remove-ItemProperty -Path $path -Name $name -ErrorAction SilentlyContinue }
}

# -----------------------------------------------------------
# 1) START MENU WITHOUT DELAY
# -----------------------------------------------------------
Write-Host "`n[1/3] Removing the delay of the Start menu..." -ForegroundColor Cyan
Set-Reg "HKCU:\Control Panel\Desktop" "MenuShowDelay" "0" "String"
Set-Reg "HKCU:\Control Panel\Desktop\WindowMetrics" "MinAnimate" "0" "String"
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarAnimations" 0
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" "VisualFXSetting" 3
# Turns "Animation effects" off (Settings > Accessibility > Visual effects)
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public class SPI { [DllImport("user32.dll")] public static extern bool SystemParametersInfo(uint a, uint b, IntPtr c, uint d); }
"@
[SPI]::SystemParametersInfo(0x1043, 0, [IntPtr]::Zero, 3) | Out-Null   # SPI_SETCLIENTAREAANIMATION = off
# Removes recommendations/ads that make Start slow
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_IrisRecommendations" 0
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Start_AccountNotifications" 0

# -----------------------------------------------------------
# 2) SEARCH IN THE START MENU
# -----------------------------------------------------------
Write-Host "`n[2/3] Fixing the search..." -ForegroundColor Cyan

# Windows Search service (debloaters often turn it off)
Set-Service -Name WSearch -StartupType Automatic -ErrorAction SilentlyContinue
Start-Service -Name WSearch -ErrorAction SilentlyContinue

# Removes policies that block the search
$pol = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search"
foreach ($n in "DisableSearch","AllowSearchToUseLocation","PreventIndexingOutlook","PreventIndexOnBattery","AllowCloudSearch") { Remove-Reg $pol $n }
Remove-Reg "HKCU:\Software\Policies\Microsoft\Windows\Explorer" "DisableSearchBoxSuggestions"
Remove-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer" "DisableSearchBoxSuggestions"
Remove-Reg "HKCU:\Software\Policies\Microsoft\Windows\Explorer" "NoSearchBox"
Remove-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoFind"
Remove-Reg "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoFind"
# Leaves the search local only (fast) but WORKING
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "BingSearchEnabled" 0
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "CortanaConsent" 0
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings" "IsDynamicSearchBoxEnabled" 0
# Search icon visible on the taskbar (1 = icon)
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "SearchboxTaskbarMode" 1

# Registers the Start and Search packages again
$pkgs = "MicrosoftWindows.Client.CBS","Microsoft.Windows.StartMenuExperienceHost","Microsoft.Windows.Search","Microsoft.Windows.ShellExperienceHost","MicrosoftWindows.Client.Core"
foreach ($p in $pkgs) {
    Get-AppxPackage -AllUsers -Name $p -ErrorAction SilentlyContinue | ForEach-Object {
        Write-Host "  Registering again: $($_.Name)"
        Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppxManifest.xml" -ErrorAction SilentlyContinue
    }
}

# Rebuilds the search index
Write-Host "  Rebuilding the search index..."
Stop-Service WSearch -Force -ErrorAction SilentlyContinue
Set-Reg "HKLM:\SOFTWARE\Microsoft\Windows Search" "SetupCompletedSuccessfully" 0
Start-Service WSearch -ErrorAction SilentlyContinue

# -----------------------------------------------------------
# 3) SCREENSHOTS (Win+Shift+S) COPIED TO THE CLIPBOARD
# -----------------------------------------------------------
Write-Host "`n[3/3] Fixing the screenshots / clipboard..." -ForegroundColor Cyan

# Clipboard service (cbdhsvc) - if it is off, the screenshot is NOT copied
Set-Reg "HKLM:\SYSTEM\CurrentControlSet\Services\cbdhsvc" "Start" 3
Get-Service "cbdhsvc_*" -ErrorAction SilentlyContinue | Start-Service -ErrorAction SilentlyContinue

# Removes policies that block the clipboard
foreach ($n in "AllowClipboardHistory","AllowCrossDeviceClipboard") { Remove-Reg "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" $n }
# Turns the history on (Win+V) - helps to find the screenshot
Set-Reg "HKCU:\Software\Microsoft\Clipboard" "EnableClipboardHistory" 1

# Unlocks shortcuts that were turned off (Win+S, Win+Shift+S)
Remove-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "DisabledHotkeys"
Remove-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" "NoWinKeys"

# The PrintScreen key opens the snipping tool
Set-Reg "HKCU:\Control Panel\Keyboard" "PrintScreenKeyForSnippingEnabled" 1

# Notifications of Snipping Tool (to click and edit/save the screenshot)
Set-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications" "ToastEnabled" 1
Remove-Reg "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Microsoft.ScreenSketch_8wekyb3d8bbwe!App" "Enabled"

# Is Snipping Tool installed? If not, installs it again
$snip = Get-AppxPackage -Name Microsoft.ScreenSketch -ErrorAction SilentlyContinue
if (-not $snip) {
    Write-Host "  Snipping Tool is NOT installed. Installing it with winget..." -ForegroundColor Yellow
    winget install --id 9MZ95KL8MR0L --source msstore --accept-package-agreements --accept-source-agreements
} else {
    Write-Host "  Registering Snipping Tool again"
    Add-AppxPackage -DisableDevelopmentMode -Register "$($snip.InstallLocation)\AppxManifest.xml" -ErrorAction SilentlyContinue
}

# -----------------------------------------------------------
Write-Host "`nRestarting Explorer..." -ForegroundColor Cyan
Stop-Process -Name StartMenuExperienceHost, SearchHost, ShellExperienceHost -Force -ErrorAction SilentlyContinue
Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
Start-Sleep 2
if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer }

Write-Host "`nDONE! RESTART the PC to apply everything." -ForegroundColor Green
Write-Host "The search may take a few minutes to find everything while the index is rebuilt."
