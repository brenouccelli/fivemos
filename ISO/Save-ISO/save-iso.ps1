#Requires -RunAsAdministrator
# SAVE THE ISO FROM THE USB DRIVE - makes "Fivem OS v2.iso" again from the installation USB drive.
# Rufus (and similar programs) does not keep the ISO on the USB drive: it spreads the files of the ISO over it (boot,
# efi, sources, setup.exe...). This script copies those files to C:\FivemOS_usb and makes the ISO again with oscdimg,
# the same way Build-ISO makes it at the end (boot by BIOS and by UEFI). The USB drive is not changed.
# The ISO goes to Downloads. If oscdimg (the "Deployment Tools" of the Windows ADK) is missing, it downloads and
# installs it by itself, as Build-ISO does.
param([string]$Nome = 'Fivem OS v2.iso', [string]$Work = 'C:\FivemOS_usb')
$ErrorActionPreference = 'Stop'
# exact size, in bytes, of the 1.5 GB "Fivem OS v2.iso" that Build-ISO made: with the same files, it comes out the same
$tamanhoV2 = 1629519872

Write-Host '[1/4] Looking for the USB drive with the files of the ISO...' -ForegroundColor Cyan
$pen = $null
foreach ($d in [IO.DriveInfo]::GetDrives()) {
    if (-not $d.IsReady) { continue }
    $r = $d.RootDirectory.FullName
    if ($r -eq "$env:SystemDrive\") { continue }
    $temImagem = (Test-Path -LiteralPath (Join-Path $r 'sources\install.esd')) -or (Test-Path -LiteralPath (Join-Path $r 'sources\install.wim'))
    if ($temImagem -and (Test-Path -LiteralPath (Join-Path $r 'setup.exe')) -and (Test-Path -LiteralPath (Join-Path $r 'efi\microsoft\boot\efisys.bin'))) {
        $pen = $r; $rotuloPen = $d.VolumeLabel; break
    }
}
if (-not $pen) {
    Write-Host 'Could not find the USB drive with the files of the ISO (setup.exe, sources and efi). Plug it into the PC and run this again.' -ForegroundColor Red
    exit 1
}
Write-Host "  USB drive: $pen $rotuloPen"

Write-Host '[2/4] Checking oscdimg (Deployment Tools of the Windows ADK)...' -ForegroundColor Cyan
function AcharOscdimg {
    $raizes = @("${env:ProgramFiles(x86)}\Windows Kits", "$env:ProgramFiles\Windows Kits")
    foreach ($k in 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows Kits\Installed Roots', 'HKLM:\SOFTWARE\Microsoft\Windows Kits\Installed Roots') {
        $r = (Get-ItemProperty $k -ErrorAction SilentlyContinue).KitsRoot10
        if ($r) { $raizes += (Split-Path $r.TrimEnd('\')) }
    }
    foreach ($r in $raizes | Select-Object -Unique) {
        $o = Get-ChildItem "$r\*\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($o) { return $o.FullName }
    }
}
# Installs ONLY the "Deployment Tools" part of the ADK (the one with oscdimg) on this PC. Works whether the ADK is
# already installed or not.
# Without winget (the optimized Windows does not have it, it comes with the Store): downloads the official installer
# straight from Microsoft.
# Official links of adksetup.exe, from the newest to the oldest (if one fails, it tries the next).
$adkLinks = @(
    'https://go.microsoft.com/fwlink/?linkid=2289980',   # ADK 10.1.26100.2454
    'https://go.microsoft.com/fwlink/?linkid=2271337',   # ADK 10.1.26100.1
    'https://go.microsoft.com/fwlink/?linkid=2243390',   # ADK 10.1.25398.1
    'https://go.microsoft.com/fwlink/?linkid=2196127'    # ADK 10.1.22621.1
)
function BaixarAdk($url, $arq) {
    try {
        Remove-Item $arq -Force -ErrorAction SilentlyContinue
        # curl.exe comes with Windows 10; if it fails, tries through PowerShell
        $curl = "$env:SystemRoot\System32\curl.exe"
        if (Test-Path $curl) { & $curl -L -s --fail --retry 2 --connect-timeout 30 -o $arq $url }
        if (-not (Test-Path $arq) -or (Get-Item $arq).Length -lt 100KB) {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
            $ProgressPreference = 'SilentlyContinue'
            Invoke-WebRequest -Uri $url -OutFile $arq -UseBasicParsing
        }
        if (-not (Test-Path $arq) -or (Get-Item $arq).Length -lt 100KB) { return $false }
        # it has to be a program (starts with MZ) with a signature that checks out
        $fs = [IO.File]::OpenRead($arq); $mz = ($fs.ReadByte() -eq 0x4D) -and ($fs.ReadByte() -eq 0x5A); $fs.Close()
        $ass = "$((Get-AuthenticodeSignature $arq).Status)"
        return ($mz -and $ass -ne 'NotSigned' -and $ass -ne 'HashMismatch')
    } catch { return $false }
}
function RodarAdkSetup($setup) {
    Write-Host '  Installing Deployment Tools (downloads about 100 MB, may take a few minutes)...'
    try { Start-Process $setup -ArgumentList '/quiet /norestart /ceip off /features OptionId.DeploymentTools' -Wait } catch { }
    return [bool](AcharOscdimg)
}
function InstalarDeploymentTools {
    # ADK already installed, but without Deployment Tools: uses the installer that was kept on the PC
    $guardado = Get-ChildItem "$env:ProgramData\Package Cache" -Recurse -Filter 'adksetup.exe' -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
    if ($guardado -and (RodarAdkSetup $guardado)) { return }
    $baixar = "$env:TEMP\adk-setup"; New-Item -ItemType Directory -Force $baixar | Out-Null
    foreach ($url in $adkLinks) {
        Write-Host '  Downloading the ADK installer from the Microsoft site...'
        if (-not (BaixarAdk $url "$baixar\adksetup.exe")) { Write-Host '  This link did not work, trying the next one...' -ForegroundColor Yellow; continue }
        if (RodarAdkSetup "$baixar\adksetup.exe") { return }
    }
}
$oscdimg = AcharOscdimg
if (-not $oscdimg) {
    Write-Host 'Installing the "Deployment Tools" part of the Windows ADK (needed to make the ISO, only the first time)...' -ForegroundColor Cyan
    InstalarDeploymentTools
    $oscdimg = AcharOscdimg
}
if (-not $oscdimg) {
    Write-Host 'Could not install Deployment Tools by itself (it needs internet). Do this and run it again:' -ForegroundColor Red
    Write-Host '  1) In Chrome, search for "Download and install the Windows ADK" (site learn.microsoft.com) and download adksetup.exe' -ForegroundColor Red
    Write-Host '  2) Open adksetup.exe, go forward and leave ONLY "Deployment Tools" checked > Install' -ForegroundColor Red
    Write-Host '  If the ADK is already installed: Settings > Apps > "Windows Assessment and Deployment Kit" > Modify > check "Deployment Tools" > Change' -ForegroundColor Red
    exit 1
}
Write-Host "Oscdimg: $oscdimg"

Write-Host "[3/4] Copying the files of the USB drive to $Work (the USB drive is not changed)..." -ForegroundColor Cyan
if (Test-Path -LiteralPath $Work) { Remove-Item -LiteralPath $Work -Recurse -Force }
$src = Join-Path $Work 'iso'
New-Item -ItemType Directory -Force -Path $src | Out-Null
# the folder that Windows itself creates on every USB drive (System Volume Information) and the recycle bin are left out
robocopy $pen $src /E /R:2 /W:2 /XD 'System Volume Information' '$RECYCLE.BIN' /NFL /NDL /NJH /NJS | Out-Null
if ($LASTEXITCODE -ge 8) { throw "Could not copy the USB drive (robocopy, code $LASTEXITCODE)" }
# What Rufus may have put on the USB drive and was not from the ISO:
# - its autorun.inf and autorun.ico (autorun.inf says "Created by Rufus");
# - sources\$OEM$\$$\Panther\unattend.xml: the options of the "Windows User Experience" window of Rufus (local account,
#   no data collection...). Fivem OS never had that folder: it goes out, so that the ISO is the same as the original.
$tirados = @()
$ai = Join-Path $src 'autorun.inf'
if ((Test-Path -LiteralPath $ai) -and ((Get-Content -LiteralPath $ai -Raw) -match 'Rufus')) {
    Remove-Item -LiteralPath $ai -Force; $tirados += 'autorun.inf'
    $ico = Join-Path $src 'autorun.ico'
    if (Test-Path -LiteralPath $ico) { Remove-Item -LiteralPath $ico -Force; $tirados += 'autorun.ico' }
}
$panther = Join-Path $src 'sources\$OEM$\$$\Panther'
if (Test-Path -LiteralPath $panther) { Remove-Item -LiteralPath $panther -Recurse -Force; $tirados += 'sources\$OEM$\$$\Panther' }
if ($tirados.Count) { Write-Host "  Removed what Rufus had put on the USB drive (it was not from the ISO): $($tirados -join ', ')" -ForegroundColor DarkGray }
$nArq = @(Get-ChildItem -LiteralPath $src -Recurse -File -Force).Count
Write-Host "  Copied: $nArq files"

$downloads = Join-Path $env:USERPROFILE 'Downloads'
if (-not (Test-Path -LiteralPath $downloads)) { New-Item -ItemType Directory -Force -Path $downloads | Out-Null }
$saida = Join-Path $downloads $Nome
# never writes over an ISO that is already in Downloads
if (Test-Path -LiteralPath $saida) {
    $saida = Join-Path $downloads ([IO.Path]::GetFileNameWithoutExtension($Nome) + ' (from USB drive).iso')
    if (Test-Path -LiteralPath $saida) { Remove-Item -LiteralPath $saida -Force }
}
Write-Host "[4/4] Making $saida ..." -ForegroundColor Cyan
$boot = if (Test-Path -LiteralPath "$src\boot\etfsboot.com") { "2#p0,e,b$src\boot\etfsboot.com#pEF,e,b$src\efi\microsoft\boot\efisys.bin" } else { "1#pEF,e,b$src\efi\microsoft\boot\efisys.bin" }
& $oscdimg -m -o -u2 -udfver102 '-lFIVEM' "-bootdata:$boot" $src $saida
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $saida)) { throw "oscdimg did not make the ISO (code $LASTEXITCODE)" }
$tam = (Get-Item -LiteralPath $saida).Length
Remove-Item -LiteralPath $Work -Recurse -Force -ErrorAction SilentlyContinue
if ($tam -eq $tamanhoV2) {
    Write-Host '  1.5 GB: exactly the size of the Fivem OS v2.iso that Build-ISO made.' -ForegroundColor Green
} else {
    Write-Host '  The size is not exactly that of the Fivem OS v2.iso that Build-ISO made (1.5 GB). The ISO works, but the files on the USB drive are not exactly those of v2: it may have been written with another ISO, or the program that wrote it changed some file.' -ForegroundColor Yellow
}
Write-Host "`nDONE! ISO saved: $saida" -ForegroundColor Green
