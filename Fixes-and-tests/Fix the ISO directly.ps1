# ===========================================================
#  Changes fivem.iso: Start without delay, search working,
#  screenshots (Win+Shift+S) copied to the clipboard.
#
#  Run in PowerShell as ADMINISTRATOR:
#    Set-ExecutionPolicy -Scope Process Bypass -Force
#    & ".\Fix the ISO directly.ps1" -Iso "C:\Users\YOU\Downloads\fivem.iso"
#
#  Needs ~15 GB free on C: and "Oscdimg" (Windows ADK, only the
#  "Deployment Tools" part) to make the new ISO at the end.
# ===========================================================
param(
    [Parameter(Mandatory = $true)][string]$Iso,
    [string]$Work = "C:\ISO_work",
    [string]$Saida = ""
)
$ErrorActionPreference = "Stop"

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Open PowerShell as ADMINISTRATOR." -ForegroundColor Red; exit 1
}
$Iso = (Resolve-Path $Iso).Path
if (-not $Saida) { $Saida = Join-Path (Split-Path $Iso) "fivem-fixed.iso" }

$src   = "$Work\iso"
$mount = "$Work\mount"

# --- find oscdimg early, so as not to work for nothing ---
$oscdimg = Get-ChildItem "C:\Program Files (x86)\Windows Kits\*\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (-not $oscdimg) {
    Write-Host "Oscdimg not found. Install the Windows ADK with only 'Deployment Tools' checked:" -ForegroundColor Yellow
    Write-Host "  winget install Microsoft.WindowsADK" -ForegroundColor Yellow
    Write-Host "Then run this script again." -ForegroundColor Yellow
    exit 1
}

# --- 1. copy the contents of the ISO ---
Write-Host "`n[1/6] Extracting the ISO..." -ForegroundColor Cyan
if (Test-Path $Work) { Write-Host "The folder $Work already exists. Delete it before running this." -ForegroundColor Red; exit 1 }
New-Item -ItemType Directory -Path $src, $mount | Out-Null
$img = Mount-DiskImage -ImagePath $Iso -PassThru
$letra = ($img | Get-Volume).DriveLetter
robocopy "$($letra):\" $src /E /NFL /NDL /NJH /NJS | Out-Null
Dismount-DiskImage -ImagePath $Iso | Out-Null
attrib -r "$src\*.*" /s /d | Out-Null

# --- 2. install.esd -> install.wim, if needed ---
$wim = "$src\sources\install.wim"
$esd = "$src\sources\install.esd"
if (-not (Test-Path $wim) -and (Test-Path $esd)) {
    Write-Host "[2/6] Converting install.esd to install.wim (takes a while)..." -ForegroundColor Cyan
    $idx = (Get-WindowsImage -ImagePath $esd).ImageIndex
    foreach ($i in $idx) {
        dism /Export-Image /SourceImageFile:$esd /SourceIndex:$i /DestinationImageFile:$wim /Compress:max /CheckIntegrity | Out-Null
    }
    Remove-Item $esd -Force
} elseif (-not (Test-Path $wim)) {
    Write-Host "Found neither install.wim nor install.esd in \sources. Strange ISO, stopping." -ForegroundColor Red; exit 1
}

# --- files that go inside the image ---
# Script that runs once on the first login of each user
$primeiroLogin = @'
# Runs on the first login: registers the Start menu and Search again
$pkgs = "MicrosoftWindows.Client.CBS","Microsoft.Windows.StartMenuExperienceHost","Microsoft.Windows.Search"
foreach ($p in $pkgs) {
  Get-AppxPackage -Name $p -ErrorAction SilentlyContinue | ForEach-Object {
    Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppxManifest.xml" -ErrorAction SilentlyContinue
  }
}
Stop-Process -Name StartMenuExperienceHost, SearchHost -Force -ErrorAction SilentlyContinue
'@

# --- 3..5. apply to each Windows edition inside the ISO ---
$edicoes = Get-WindowsImage -ImagePath $wim
foreach ($e in $edicoes) {
    Write-Host "`n[3/6] Mounting edition $($e.ImageIndex): $($e.ImageName)" -ForegroundColor Cyan
    dism /Mount-Image /ImageFile:$wim /Index:$($e.ImageIndex) /MountDir:$mount | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Failed to mount edition $($e.ImageIndex)" }

    try {
        # Diagnosis: did the ISO really remove components?
        $faltando = @()
        if (-not (Test-Path "$mount\Windows\System32\SearchIndexer.exe")) { $faltando += "Windows Search (SearchIndexer.exe)" }
        if (-not (Get-ChildItem "$mount\Windows\SystemApps" -Filter "*StartMenuExperienceHost*" -ErrorAction SilentlyContinue) -and
            -not (Get-ChildItem "$mount\Windows\SystemApps" -Filter "MicrosoftWindows.Client.CBS*" -ErrorAction SilentlyContinue)) { $faltando += "Start menu (SystemApps)" }
        if (-not (Get-ChildItem "$mount\Program Files\WindowsApps" -Filter "Microsoft.ScreenSketch*" -ErrorAction SilentlyContinue)) { $faltando += "Snipping Tool (Microsoft.ScreenSketch)" }
        if ($faltando) { Write-Host "  Components REMOVED by this ISO:`n   - $($faltando -join "`n   - ")" -ForegroundColor Yellow }

        Write-Host "[4/6] Applying the fixes to the registry of the image..." -ForegroundColor Cyan
        reg load HKLM\OFF_SYS "$mount\Windows\System32\config\SYSTEM"   | Out-Null
        reg load HKLM\OFF_SW  "$mount\Windows\System32\config\SOFTWARE" | Out-Null
        reg load HKLM\OFF_DEF "$mount\Users\Default\NTUSER.DAT"         | Out-Null

        $snip = "Microsoft.ScreenSketch_8wekyb3d8bbwe"
        $cmds = @(
            # ===== START MENU WITHOUT DELAY =====
            'add "HKLM\OFF_DEF\Control Panel\Desktop" /v MenuShowDelay /t REG_SZ /d 0 /f',
            'add "HKLM\OFF_DEF\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAnimations /t REG_DWORD /d 0 /f',

            # ===== SEARCH IN THE START MENU =====
            'add "HKLM\OFF_SYS\ControlSet001\Services\WSearch" /v Start /t REG_DWORD /d 2 /f',
            'add "HKLM\OFF_SYS\ControlSet001\Services\WSearch" /v DelayedAutostart /t REG_DWORD /d 1 /f',
            'delete "HKLM\OFF_SW\Policies\Microsoft\Windows\Windows Search" /v DisableSearch /f',
            'delete "HKLM\OFF_SW\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions /f',
            'delete "HKLM\OFF_SW\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoFind /f',
            'delete "HKLM\OFF_DEF\Software\Policies\Microsoft\Windows\Explorer" /v DisableSearchBoxSuggestions /f',
            'delete "HKLM\OFF_DEF\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" /v NoFind /f',
            'add "HKLM\OFF_DEF\Software\Microsoft\Windows\CurrentVersion\RunOnce" /v FixStartMenu /t REG_SZ /d "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\Windows\Setup\Scripts\first-login.ps1" /f',

            # ===== SCREENSHOTS (Win+Shift+S) COPIED =====
            # Clipboard service
            'add "HKLM\OFF_SYS\ControlSet001\Services\cbdhsvc" /v Start /t REG_DWORD /d 3 /f',
            'add "HKLM\OFF_SYS\ControlSet001\Services\cbdhsvc" /v UserServiceFlags /t REG_DWORD /d 3 /f',
            # Only Snipping Tool may run in the background (the rest stays blocked)
            "add `"HKLM\OFF_SW\Policies\Microsoft\Windows\AppPrivacy`" /v LetAppsRunInBackground_ForceAllowTheseApps /t REG_MULTI_SZ /d $snip /f",
            "delete `"HKLM\OFF_SW\Policies\Microsoft\Windows\AppPrivacy`" /v LetAppsRunInBackground_ForceDenyTheseApps /f",
            "add `"HKLM\OFF_DEF\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications\$snip`" /v Disabled /t REG_DWORD /d 0 /f",
            "add `"HKLM\OFF_DEF\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications\$snip`" /v DisabledByUser /t REG_DWORD /d 0 /f"
        )
        # (deleting a value that does not exist just fails silently, that is normal)
        foreach ($c in $cmds) { Start-Process reg.exe -ArgumentList $c -Wait -WindowStyle Hidden }
        $ok = (Get-ItemProperty "HKLM:\OFF_DEF\Control Panel\Desktop" -Name MenuShowDelay -ErrorAction SilentlyContinue).MenuShowDelay
        if ($ok -ne "0") { throw "The registry changes of the image were not applied" }

        $scripts = "$mount\Windows\Setup\Scripts"
        New-Item -ItemType Directory -Force -Path $scripts | Out-Null
        Set-Content -Path "$scripts\first-login.ps1" -Value $primeiroLogin -Encoding UTF8
    }
    finally {
        [gc]::Collect(); Start-Sleep 2
        foreach ($h in "OFF_SYS","OFF_SW","OFF_DEF") { cmd /c "reg unload HKLM\$h >nul 2>&1" }
    }

    Write-Host "[5/6] Saving edition $($e.ImageIndex)..." -ForegroundColor Cyan
    dism /Unmount-Image /MountDir:$mount /Commit | Out-Null
    if ($LASTEXITCODE -ne 0) { dism /Unmount-Image /MountDir:$mount /Discard | Out-Null; throw "Failed to save edition $($e.ImageIndex)" }
}

# --- 6. make the new ISO ---
Write-Host "`n[6/6] Making $Saida ..." -ForegroundColor Cyan
$boot = "2#p0,e,b$src\boot\etfsboot.com#pEF,e,b$src\efi\microsoft\boot\efisys.bin"
& $oscdimg -m -o -u2 -udfver102 -l"FIVEM_FIX" "-bootdata:$boot" $src $Saida
if ($LASTEXITCODE -ne 0) { throw "oscdimg failed" }

Write-Host "`nDONE! New ISO: $Saida" -ForegroundColor Green
Write-Host "You can delete the folder $Work after testing."
