#Requires -RunAsAdministrator
# BUILD THE ISO - puts into the ISO the same as "Fix search and screenshots" does, plus the colors and the extras:
#   1) Start menu with a delay and without search
#   2) Screenshots (Win+Shift+S) that do not reach the clipboard
#   3) Colors: accent color in the default blue of Windows, "Automatically pick" unchecked, "Start, taskbar, and action
#      center" and "Title bars and window borders" unchecked
#   4) FiveMExtras: Renan Filg v10.5.6 + GGOS 0.9.4 + Memory.7z combined (see README.txt), running on the first login
#      after the installation, inside setup.ps1
#   5) setup.ps1 (the script of the first login): the one in this folder goes in. A single window, with a 0 to 100% bar,
#      the final screen and the restart
#   6) CFG off again (EnableCfg=0, as in Memory.7z): the test with it on did not fix Task Manager
#   7) Chinese, Japanese and Korean fonts of the boot screen out (about 13 MB): the boot of this ISO is in English
#   8) Cuts in the style of GGOS (about 640 MB less inside Windows, before compression): Asian keyboards, extra weights
#      of the Asian fonts, Migration, leftovers of Defender, RAW codec, Mixed Reality, Maps, telemetry and the printer
#      and modem drivers (which used to stay). Only loose files: no Windows package or feature
#   9) sources folder of the ISO with only what the installation from boot uses (about 220 MB less)
#  10) FiveM and GTA V with FSO (fullscreen optimizations) off, in exclusive fullscreen as always (back by request,
#      after v2). Starting from the 1.71 GB ISO, the FSO lines go back into ajustes-fps.ps1
#  11) More cuts in the style of GGOS (about 135 MB less in the ISO): the OneDrive installer, wallpapers and lock screen
#      pictures, the English spell checker, Asian boot fonts, 8 unused system apps, alarm and ring sounds, MS Gothic and
#      the .NET NativeImages (the ones PowerShell uses stay)
#  12) Lighter installer (boot.wim) (about 85 MB): old copies of WinSxS, 32-bit servicing, the Narrator voice, network
#      and server drivers and Asian boot fonts. Nothing changes in the installed Windows
#  13) Handwriting out (by request, after the 1.71 GB ISO; about 7 MB): only the handwriting recognizer and its
#      personalization, as in GGOS. The touch keyboard and Windows ink stay
#  14) The two files of the DiagTrack service back (by request, after v2): after the installation, a window asks whether to
#      turn on the services that a "telagem" checks, and this was the only one without its file. They come from Microsoft
# The other scripts of the ISO are NOT replaced: only the lines that break 1, 2 and 3 become comments.
#
# Use Build-ISO.bat (double-click). It needs ~20 GB free on C:. It uses your "Fivem OS v1.iso" (the Fivem OS with the
# lowest version, counting v1.1, v1.2...) and makes the next free whole version next to it (Fivem OS v4.iso; with v4
# already there, v5), without deleting any. Without any Fivem OS, it uses, as before, the fivem-final-nova-N.iso with
# the lowest number, from -3 on, and makes the next fivem-final-nova.
# The Windows image is compressed again at the end: the new ISO ends up the size of the original.
# If Oscdimg (Windows ADK) is missing, it downloads and installs it by itself from the Microsoft site (without winget).
# The ADK stays only on this PC, to make the ISO: nothing of it goes into the ISO.
#
# The same ISO, with the whole Windows in Brazilian Portuguese: Build-ISO-Portuguese.bat (it runs this script with
# -Portugues). It starts from the original ISO of Microsoft in Portuguese (-IsoOriginal) and takes the scripts from the
# highest "Fivem OS vN.iso", from v4 on. What only it does is in portuguese.ps1. Makes "Fivem OS v4 PT-BR.iso".
#
# Only scripts of the first login changed: Update-Portuguese-ISO.bat (it runs this script with -SoSetup). It takes the
# newest "Fivem OS vN PT-BR.iso", changes only setup.ps1 and the files of $soltos and makes a new ISO next to it. The
# Windows image stays exactly the same, so it takes little time.
param([string]$Iso = "", [string]$Work = "C:\FivemOS_build", [string]$Saida = "", [switch]$Portugues, [string]$IsoOriginal = "", [switch]$SoSetup)
$ErrorActionPreference = 'Stop'

if ($Portugues) {
    if (-not (Test-Path "$PSScriptRoot\portuguese.ps1")) { Write-Host 'portuguese.ps1 is missing next to this script.' -ForegroundColor Red; exit 1 }
    . "$PSScriptRoot\portuguese.ps1"
    Write-Host 'Looking for the two ISOs (Fivem OS v4 and the original one in Portuguese)...'
    $isos = @(TodasAsIsos)
    if (-not $Iso) { $Iso = AcharFivemOs $isos }
    if (-not $Iso) { Write-Host 'Could not find "Fivem OS v4.iso". Put it in the same folder as this script (or in Downloads) and run it again.' -ForegroundColor Red; exit 1 }
    if (-not $IsoOriginal) { $IsoOriginal = AcharOriginal $isos }
    if (-not $IsoOriginal) { Write-Host 'Could not find the original Windows 10 ISO in Portuguese (the one of the Media Creation Tool, about 4.7 GB). Put it in the same folder as this script (or in Downloads) and run it again.' -ForegroundColor Red; exit 1 }
    $IsoOriginal = (Resolve-Path $IsoOriginal).Path
    Write-Host "Original ISO in Portuguese: $IsoOriginal"
    if (-not $Saida) {
        # "v4 PT-BR" is not taken as a base by Build-ISO.bat. It never writes over one that exists
        $nome = [IO.Path]::GetFileNameWithoutExtension($Iso) + ' PT-BR'
        $Saida = Join-Path (Split-Path (Resolve-Path $Iso).Path) "$nome.iso"
        for ($n = 2; Test-Path -LiteralPath $Saida; $n++) { $Saida = Join-Path (Split-Path (Resolve-Path $Iso).Path) "$nome ($n).iso" }
    }
}
# files of FiveMExtras that changed since the image was made: they go loose in the ISO and setup.ps1 puts them in place
$soltos = 'choice.ps1', 'tasks.ps1', 'first-login.ps1', 'cleanup.cmd', 'quiet.vbs'
if ($SoSetup) {
    foreach ($n in $soltos) { if (-not (Test-Path "$PSScriptRoot\FiveMExtras\$n")) { Write-Host "FiveMExtras\$n is missing: extract the whole zip." -ForegroundColor Red; exit 1 } }
    . "$PSScriptRoot\portuguese.ps1"
    if (-not $Iso) {
        $Iso = TodasAsIsos | Where-Object { $_.Name -match '^fivem\s*os\s*v\d+(?:\.\d+)? pt-br(?: ?\(\d+\))?\.iso$' } |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
    }
    if (-not $Iso) { Write-Host 'Could not find "Fivem OS v4 PT-BR.iso". Put it in the same folder as this script (or in Downloads) and run it again.' -ForegroundColor Red; exit 1 }
    if (-not $Saida) {
        # never writes over one that exists
        $pastaIso = Split-Path (Resolve-Path -LiteralPath $Iso).Path
        $nome = [IO.Path]::GetFileNameWithoutExtension($Iso) -replace ' ?\(\d+\)$', ''
        for ($n = 2; Test-Path -LiteralPath ($Saida = Join-Path $pastaIso "$nome ($n).iso"); $n++) { }
    }
}
if (-not $Iso) {
    # Base: the Fivem OS with the lowest version (now the 1.71 GB ISO, renamed to "Fivem OS v1.iso": v2 comes out). It
    # also counts vN.M (v1.1, v1.2...). Without any Fivem OS, the fivem-final-nova-N.iso with the lowest number, from -3
    # on, as before.
    # All of them came out of this script, which does not redo what is already in them: starting from any of them gives
    # the same result.
    # Looks in this folder, in Downloads and in the folders inside Downloads (with the same version, the one in this
    # folder wins).
    $Iso = $null
    $achadas = @(@(Get-ChildItem -LiteralPath $PSScriptRoot, "$env:USERPROFILE\Downloads" -Filter 'fivem*.iso' -File -ErrorAction SilentlyContinue) +
                 @(Get-ChildItem -LiteralPath "$env:USERPROFILE\Downloads" -Recurse -Depth 3 -Filter 'fivem*.iso' -File -ErrorAction SilentlyContinue))
    $menor = $null
    foreach ($f in $achadas) {
        if ($f.Name -match '^fivem\s*os\s*v(\d+)(?:\.(\d+))?\.iso$') {
            $v = [version]::new([int]$Matches[1], [int]('0' + $Matches[2]))
            if ($null -eq $menor -or $v -lt $menor) { $menor = $v; $Iso = $f.FullName }
        }
    }
    if (-not $Iso) {
        $menorN = [int]::MaxValue
        foreach ($f in $achadas) {
            if ($f.Name -match '^fivem-final-nova-(\d+)\.iso$' -and [int]$Matches[1] -ge 3 -and [int]$Matches[1] -lt $menorN) { $menorN = [int]$Matches[1]; $Iso = $f.FullName }
        }
    }
    if (-not $Iso) { Write-Host 'Could not find "Fivem OS v1.iso" (nor another Fivem OS, nor a fivem-final-nova-N.iso). Put yours in the same folder as this script (or in Downloads) and run it again.' -ForegroundColor Red; exit 1 }
}
$Iso = (Resolve-Path $Iso).Path
# the input ISO is never deleted: makes the next free whole version in its folder, with the same name (by request: v2
# comes out with all the updates). Fivem OS v1.iso, v2 or v3 -> Fivem OS v4.iso; with v4 already there, v5.
# A fivem-final-nova-12.iso -> fivem-final-nova-13.iso
if (-not $Saida) {
    $pastaIso = Split-Path $Iso
    if ((Split-Path $Iso -Leaf) -match '^(fivem\s*os\s*v)(\d+)(?:\.(\d+))?\.iso$') {
        $prefixo = $Matches[1]; $maior = [int]$Matches[2]
        foreach ($f in @(Get-ChildItem -LiteralPath $pastaIso -Filter 'fivem*.iso' -File -ErrorAction SilentlyContinue)) {
            if ($f.Name -match '^fivem\s*os\s*v(\d+)(?:\.(\d+))?\.iso$' -and [int]$Matches[1] -gt $maior) { $maior = [int]$Matches[1] }
        }
        # never less than v4, which is what this Build-ISO makes: with v3 in another folder, the new ISO came out as "v3" too
        $Saida = Join-Path $pastaIso "$prefixo$([Math]::Max($maior + 1, 4)).iso"
    } else {
        $maior = 3
        foreach ($f in @(Get-ChildItem "$pastaIso\fivem-final-nova*.iso" -File -ErrorAction SilentlyContinue)) {
            if ($f.Name -match '^fivem-final-nova-(\d+)\.iso$' -and [int]$Matches[1] -gt $maior) { $maior = [int]$Matches[1] }
        }
        $Saida = Join-Path $pastaIso "fivem-final-nova-$($maior + 1).iso"
    }
}
# never writes over the input ISO: fivem-final-nova.iso -> fivem-final-nova-2.iso
if ($Saida -eq $Iso) { $Saida = Join-Path (Split-Path $Iso) ([IO.Path]::GetFileNameWithoutExtension($Iso) + '-2.iso') }
Write-Host "Will make: $Saida" 
if (-not $SoSetup -and -not (Test-Path "$PSScriptRoot\rockstar-fivem.ps1")) { Write-Host 'rockstar-fivem.ps1 is missing next to this script.' -ForegroundColor Red; exit 1 }
if (-not (Test-Path "$PSScriptRoot\setup.ps1")) { Write-Host 'setup.ps1 is missing next to this script.' -ForegroundColor Red; exit 1 }
if (-not $SoSetup -and -not (Test-Path "$PSScriptRoot\FiveMExtras\extras.cmd")) { Write-Host 'The FiveMExtras folder is missing next to this script.' -ForegroundColor Red; exit 1 }
Write-Host "ISO: $Iso"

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
function Baixar($url, $arq) {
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
        return ((Test-Path $arq) -and (Get-Item $arq).Length -ge 100KB)
    } catch { return $false }
}
function BaixarAdk($url, $arq) {
    if (-not (Baixar $url $arq)) { return $false }
    try {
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
if (Test-Path $Work) {
    # leftovers of an earlier run: unmounts what stayed mounted and deletes them by itself
    Write-Host "Cleaning $Work (leftovers of the earlier run)..." -ForegroundColor Yellow
    foreach ($h in 'ISO_SYS', 'ISO_SW', 'ISO_DEF') { cmd /c "reg unload HKLM\$h >nul 2>&1" }
    $montadas = try { @(Get-WindowsImage -Mounted | Where-Object { $_.Path -like "$Work*" }) } catch { @() }
    foreach ($m in $montadas) { dism /Unmount-Image /MountDir:"$($m.Path)" /Discard | Out-Null }
    if (Test-Path "$Work\mount\Windows") { dism /Unmount-Image /MountDir:"$Work\mount" /Discard | Out-Null }
    dism /Cleanup-Wim | Out-Null
    # unmounts any FiveM ISO that stayed mounted (from an interrupted run)
    foreach ($i in @(Get-ChildItem "$PSScriptRoot\*.iso", "$env:USERPROFILE\Downloads\*fivem*.iso" -ErrorAction SilentlyContinue)) {
        try { Dismount-DiskImage -ImagePath $i.FullName | Out-Null } catch { }
    }
    try { Dismount-DiskImage -ImagePath $Iso | Out-Null } catch { }
    Remove-Item $Work -Recurse -Force -ErrorAction SilentlyContinue
    if (Test-Path $Work) {
        Write-Host "Could not delete $Work (file in use). Restart the PC and run this again." -ForegroundColor Red; exit 1
    }
}

$src = "$Work\iso"; $mount = "$Work\mount"
New-Item -ItemType Directory -Path $src, $mount | Out-Null
$total = 0

# ---------- The two files of the DiagTrack service (by request) ----------
# After the installation, a window asks whether to turn on the services that a "telagem" checks (README.txt, item 87).
# DiagTrack is the only one of them whose files the cuts deleted, up to v2. They come from the server where Microsoft keeps
# the files of Windows, in the version of this image (19045.3803, KB5033372), and only go in if the SHA-256 is the right
# one. An image that still has them keeps its own. Without internet the ISO comes out all the same, without this service.
$diagtrack = @(
    @{ Nome = 'diagtrack.dll'; Pasta = '615974D93b8000'; Sha = '7090525a25891f2c5e3f60a7fa53d1a402341edc9fad833fbad516e9c34a4122' }
    @{ Nome = 'tellib.dll'; Pasta = '3F6F4E7E3c6000'; Sha = 'acaf499ca936a10408230a4bfc0aaf3658758023e49f45af24c5071762ef3952' }
)
function VoltarDiagTrack($raiz) {
    try {
        $faltam = @($diagtrack | Where-Object { -not (Test-Path -LiteralPath "$raiz\Windows\System32\$($_.Nome)") })
        foreach ($a in $faltam) {
            $arq = "$Work\$($a.Nome)"
            if (Test-Path -LiteralPath $arq) { continue }   # already downloaded and checked, for another edition
            Write-Host "  Downloading $($a.Nome) from the Microsoft site..."
            if (-not (Baixar "https://msdl.microsoft.com/download/symbols/$($a.Nome)/$($a.Pasta)/$($a.Nome)" $arq)) { return $false }
            if ((Get-FileHash -LiteralPath $arq -Algorithm SHA256).Hash -ne $a.Sha) { Remove-Item -LiteralPath $arq -Force; return $false }
        }
        # they only go in with both of them here: one without the other is of no use
        foreach ($a in $faltam) { Copy-Item -LiteralPath "$Work\$($a.Nome)" -Destination "$raiz\Windows\System32\$($a.Nome)" -Force }
        return $true
    } catch { return $false }
}

# ---------- Lines that break each thing (they become comments; the rest of the file stays the same) ----------
# The Portuguese texts written into the ISO's scripts, from here down, stay as they are on purpose: the ISOs already
# made have them, and this script looks for some of them.
$naoComentario = '(?![ \t]*(?:#|rem\b|::))'
$quebra = '(?im)^(?![ \t]*(?:#|rem\b|::))([^\r\n]*(?:LetAppsRunInBackground[''"]?\s+(?:(?:REG_DWORD|/t|/d|-Value|-Type|-PropertyType|DWord)\s+)*2\b|BackgroundAppGlobalToggle[''"]?\s+(?:(?:REG_DWORD|/t|/d|-Value|-Type|-PropertyType|DWord)\s+)*0\b|(?=[^\r\n]*(?:SearchApp|busca))Rename-Item\s+(?:-Path\s+)?([''"]?)(?:(?!\.off)[^\s''"])+\2\s+(?:-NewName\s+)?[''"]?[^\s''"]*\.off[''"]?(?:\s|\)|\}|$))[^\r\n]*)(?=\r?$)'
$regras = @(
    @{ Nome = 'pesquisa'; Regex = $quebra },
    @{ Nome = 'print';    Regex = "(?im)^$naoComentario([^\r\n]*\bcbdhsvc\b[^\r\n]*)(?=\r?$)" },
    @{ Nome = 'cores';    Regex = "(?im)^$naoComentario([^\r\n]*\b(?:ColorPrevalence|AccentColor|AccentColorMenu|StartColorMenu|AccentPalette|ColorizationColor|ColorizationAfterglow|AutoColorization)\b[^\r\n]*)(?=\r?$)" }
)
function Neutralizar($raiz) {
    $n = 0
    Get-ChildItem $raiz -Recurse -File -Include '*.ps1', '*.cmd', '*.bat' -ErrorAction SilentlyContinue | ForEach-Object {
        $arq = $_.FullName
        $pref = if ($_.Extension -eq '.ps1') { '#' } else { 'rem' }
        $b = [IO.File]::ReadAllBytes($arq)
        $bom = $b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF
        $t = [IO.File]::ReadAllText($arq); $novo = $t
        foreach ($r in $regras) {
            $novo = [regex]::Replace($novo, $r.Regex, "$pref (desligado pela correcao: quebrava $($r.Nome)) `$1")
        }
        if ($novo -ne $t -and $_.Extension -eq '.ps1') {
            # If commenting out the line breaks the script (a command that spans several lines), leaves it alone and
            # warns
            $erros = $null; [System.Management.Automation.Language.Parser]::ParseInput($novo, [ref]$null, [ref]$erros) | Out-Null
            if ($erros.Count) { Write-Host "  WARNING: could not comment out the lines of $($arq.Substring($raiz.Length)) without breaking the script. Send me that file." -ForegroundColor Yellow; $novo = $t }
        }
        if ($novo -ne $t) {
            [IO.File]::WriteAllText($arq, $novo, (New-Object Text.UTF8Encoding($bom)))
            Write-Host "  Lines commented out in: $($arq.Substring($raiz.Length))" -ForegroundColor Green
            $n++
        }
    }
    # Files that cannot be commented out line by line: only warns
    Get-ChildItem $raiz -Recurse -File -Include '*.xml', '*.reg', '*.theme' -ErrorAction SilentlyContinue | ForEach-Object {
        $t = Get-Content $_.FullName -Raw -ErrorAction SilentlyContinue
        if ($t -match 'SearchApp|LetAppsRunInBackground|cbdhsvc|ColorPrevalence|AccentColor|AccentPalette|ColorizationColor') {
            Write-Host "  WARNING: $($_.FullName.Substring($raiz.Length)) also changes the search, the screenshots or the colors. Send me that file." -ForegroundColor Yellow
        }
    }
    return $n
}
# Build -4 was made with CDP on: the CDP lines in its ram.ps1 became comments ("quebrava privacidade"). Here they go
# back to what they were in build -3, and ram.ps1 turns CDP off again on the first login. In build -3 there is nothing
# to put back.
function DesfazerPrivacidade($raiz) {
    Get-ChildItem $raiz -Recurse -File -Include '*.ps1', '*.cmd', '*.bat' -ErrorAction SilentlyContinue | ForEach-Object {
        $arq = $_.FullName
        $b = [IO.File]::ReadAllBytes($arq)
        $bom = $b.Length -ge 3 -and $b[0] -eq 0xEF -and $b[1] -eq 0xBB -and $b[2] -eq 0xBF
        $t = [IO.File]::ReadAllText($arq)
        $novo = [regex]::Replace($t, '(?im)^(?:#|rem) \(desligado pela correcao: quebrava privacidade\) ', '')
        if ($novo -eq $t) { return }
        if ($_.Extension -eq '.ps1') {
            $erros = $null; [System.Management.Automation.Language.Parser]::ParseInput($novo, [ref]$null, [ref]$erros) | Out-Null
            if ($erros.Count) { Write-Host "  WARNING: could not put the CDP lines back in $($arq.Substring($raiz.Length)). Send me that file." -ForegroundColor Yellow; return }
        }
        [IO.File]::WriteAllText($arq, $novo, (New-Object Text.UTF8Encoding($bom)))
        Write-Host "  CDP off again on the first login, same as build -3 (lines back in: $($arq.Substring($raiz.Length)))" -ForegroundColor Green
    }
}

# ---------- 1) Extract the ISO ----------
function FazerIso {
    $boot = if (Test-Path "$src\boot\etfsboot.com") { "2#p0,e,b$src\boot\etfsboot.com#pEF,e,b$src\efi\microsoft\boot\efisys.bin" } else { "1#pEF,e,b$src\efi\microsoft\boot\efisys.bin" }
    & $oscdimg -m -o -u2 -udfver102 "-l$rotulo" "-bootdata:$boot" $src $Saida
    if ($LASTEXITCODE -ne 0) { throw 'oscdimg failed' }
}
Write-Host "`n[1/$(if ($SoSetup) { 2 } else { 4 })] Extracting the ISO..." -ForegroundColor Cyan
$rotulo = 'FIVEM'
# in Portuguese, the ISO that is extracted is the original one; from Fivem OS only its loose files come, right below
$isoFivem = $Iso
if ($Portugues) { $Iso = $IsoOriginal }
try {
    $img = Mount-DiskImage -ImagePath $Iso -PassThru
    $vol = $img | Get-Volume
    if ($vol.FileSystemLabel -and -not $Portugues) { $rotulo = $vol.FileSystemLabel }
    robocopy "$($vol.DriveLetter):\" $src /E /NFL /NDL /NJH /NJS | Out-Null
} catch { Write-Host "  Windows did not mount the ISO ($($_.Exception.Message)). Trying with 7-Zip..." -ForegroundColor Yellow }
try { Dismount-DiskImage -ImagePath $Iso | Out-Null } catch { }
# Optimized Windows without ISO mounting: extracts with 7-Zip (FiveMExtras installs it)
if (-not (Test-Path "$src\sources\install.*")) {
    $seteZip = @("$env:ProgramFiles\7-Zip\7z.exe", "${env:ProgramFiles(x86)}\7-Zip\7z.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
    if ($seteZip) {
        & $seteZip x $Iso "-o$src" -y '-x![BOOT]' | Out-Null
        if (-not (Test-Path "$src\sources\install.*")) { & $seteZip x -tudf $Iso "-o$src" -y | Out-Null }
    }
}
if (-not (Test-Path "$src\sources\install.*")) {
    Write-Host 'Could not open the ISO (neither with Windows nor with 7-Zip). Double-click it to see if Windows opens it and run this again.' -ForegroundColor Red
    exit 1
}
attrib -r "$src\*.*" /s /d | Out-Null
# The name of the PC (by request), in the answers of the installation: Windows already starts with it, before the user and
# the tasks are created
function NomeDoPc($xml) {
    if (-not (Test-Path -LiteralPath $xml)) { Write-Host '  NOTE: no autounattend.xml: the name of the PC stays random' -ForegroundColor Yellow; return }
    $t = [IO.File]::ReadAllText($xml)
    if ($t -match '<ComputerName>') { return }
    $fase = '<settings pass="specialize">'
    $n = $t.Replace($fase, $fase + "`r`n    <component name=`"Microsoft-Windows-Shell-Setup`" processorArchitecture=`"amd64`" publicKeyToken=`"31bf3856ad364e35`" language=`"neutral`" versionScope=`"nonSxS`">`r`n      <ComputerName>FIVEM-OS</ComputerName>`r`n    </component>")
    $x = New-Object Xml.XmlDocument
    try { $x.LoadXml($n) } catch { $n = $t }
    if ($n -eq $t) { Write-Host '  NOTE: the name of the PC could not go into autounattend.xml: it stays random' -ForegroundColor Yellow; return }
    [IO.File]::WriteAllText($xml, $n, (New-Object Text.UTF8Encoding $false))
    Write-Host '  Name of the PC: FIVEM-OS' -ForegroundColor Green
}
# -SoSetup: changes setup.ps1 and goes straight to making the ISO
if ($SoSetup) {
    NomeDoPc "$src\autounattend.xml"
    $sp = "$src\sources\`$OEM`$\`$`$\Setup\Scripts\setup.ps1"
    # only the ISO made with the third zip has the Calculator: its setup.ps1 is the first one with the still text cursor
    if (-not (Test-Path -LiteralPath $sp) -or -not (Select-String -LiteralPath $sp -SimpleMatch 'CursorBlinkRate' -Quiet)) {
        Write-Host 'This ISO is older than the one with the Calculator (Build-ISO-Portuguese-3.zip). Leave only the newest Portuguese ISO in the folder and run this again.' -ForegroundColor Red
        Remove-Item $Work -Recurse -Force; exit 1
    }
    Copy-Item "$PSScriptRoot\setup.ps1" $sp -Force
    if ((Get-FileHash -LiteralPath $sp).Hash -ne (Get-FileHash -LiteralPath "$PSScriptRoot\setup.ps1").Hash) { throw "Could not replace $sp" }
    $dx = Join-Path (Split-Path $sp) 'FiveMExtras'
    # (only the ones of now: what an earlier update left there goes out)
    if (Test-Path -LiteralPath $dx) { Remove-Item -LiteralPath $dx -Recurse -Force }
    New-Item -ItemType Directory -Force $dx | Out-Null
    foreach ($n in $soltos) {
        Copy-Item "$PSScriptRoot\FiveMExtras\$n" $dx -Force
        if ((Get-FileHash -LiteralPath "$dx\$n").Hash -ne (Get-FileHash -LiteralPath "$PSScriptRoot\FiveMExtras\$n").Hash) { throw "Could not copy $n" }
    }
    Write-Host '[2/2] Scripts of the first login changed. The Windows image stays the same.' -ForegroundColor Green
    FazerIso
    Remove-Item $Work -Recurse -Force
    Write-Host "`nDONE! New ISO: $Saida" -ForegroundColor Green
    exit
}
if ($Portugues) {
    CopiarDoFivemOs $isoFivem $src
    Write-Host "  Scripts and answers of the installation: from $(Split-Path $isoFivem -Leaf), now in Portuguese" -ForegroundColor Green
}

# ---------- 2) Loose scripts in the ISO (e.g. sources\$OEM$) ----------
Write-Host "[2/4] Scripts in the files of the ISO..." -ForegroundColor Cyan
NomeDoPc "$src\autounattend.xml"
DesfazerPrivacidade $src
$total += Neutralizar $src

# setup.ps1 (the script of the first login): the setup.ps1 in this folder goes in, which does everything in a single
# window, with a 0 to 100% bar: the tweaks of the ISO (the same as before), FiveMExtras (it used to be the second
# window, through RunOnce), Remote Desktop Connection out and the final screen. setup.ps1 is loose in the ISO (folder
# sources\$OEM$, which the installer copies to C:\Windows) and sometimes inside the image: it is replaced in both.
# FiveM (rockstar-fivem.ps1) goes along. Ninite, the Memory folder and the Spotify Lite installer (89 MB) go out: the
# new setup.ps1 downloads Spotify Lite from its creators' GitHub (TeamAntiLag) and checks that it is the same file.
# Returns $true if Spotify Lite was in the ISO (for the message about the 89 MB).
function TrocarSetup($sp) {
    $d = Split-Path $sp
    Copy-Item "$PSScriptRoot\rockstar-fivem.ps1" (Join-Path $d 'rockstar-fivem.ps1') -Force
    foreach ($n in @(Get-ChildItem $d -Recurse -Filter 'Ninite.exe' -File -ErrorAction SilentlyContinue)) { Remove-Item $n.FullName -Force }
    # left by Update-Portuguese-ISO.bat: the whole FiveMExtras goes in the image now
    if (Test-Path "$d\FiveMExtras") { Remove-Item "$d\FiveMExtras" -Recurse -Force }
    $memDir = Join-Path (Split-Path $d) 'Memory'
    if (Test-Path $memDir) { Remove-Item $memDir -Recurse -Force }
    $spot = Join-Path $d 'Apps\Spotify-Lite.exe'
    $tinha = Test-Path -LiteralPath $spot
    if ($tinha) { Remove-Item -LiteralPath $spot -Force }
    Copy-Item "$PSScriptRoot\setup.ps1" $sp -Force
    if ((Get-FileHash -LiteralPath $sp).Hash -ne (Get-FileHash -LiteralPath "$PSScriptRoot\setup.ps1").Hash) { throw "Could not replace $sp" }
    return $tinha
}
# FiveMExtras now runs from inside the new setup.ps1. Its old RunOnce (in SetupComplete.cmd and in the registry of the
# image) opened the second window at the same time: it goes out of builds -4 and later, which came with it.
function TirarRunOnceExtras($sc) {
    if (-not (Test-Path -LiteralPath $sc)) { return }
    $a = [IO.File]::ReadAllText($sc)
    $b = [regex]::Replace($a, '(?im)^[^\r\n]*FiveMExtras[^\r\n]*(\r?\n|\z)', '')
    if ($b -eq $a) { return }
    $cod = if ($b -match '[^\x00-\x7F]') { New-Object Text.UTF8Encoding $false } else { New-Object Text.ASCIIEncoding }
    [IO.File]::WriteAllText($sc, $b, $cod)
}
# The part of the games of ajustes-fps.ps1 (see ArrumarAjustesFps, below)
$listaJogos = @'
# ---------- FiveM e GTA V em "Alto desempenho" (Configuracoes > Elementos graficos) ----------
# (Fivem OS: this part comes from Build-ISO, by request.) Puts FiveM, the program that runs its game and GTA V in the
# "High performance" list, wherever they are installed. A choice that the person made there is never changed.
$ini = $ErrorActionPreference; $ErrorActionPreference = 'SilentlyContinue'
$jogos = New-Object Collections.Generic.List[IO.FileInfo]
function JuntarJogo([string]$c) { if ($c -and -not ($jogos | Where-Object { $_.FullName -eq $c })) { $jogos.Add([IO.FileInfo]$c) } }
# FiveM: the default folder and the last one it was opened from. FiveM.exe and the two versions in use (3258 is the one
# that opens with FiveM, 3889 the default of the servers) go in even before the files exist
$apps = @("$env:LOCALAPPDATA\FiveM\FiveM.app")
$ultima = "$((Get-ItemProperty 'HKCU:\Software\CitizenFX\FiveM').'Last Run Location')".TrimEnd('\')
if ($ultima -and (Test-Path -LiteralPath $ultima) -and $apps -notcontains $ultima) { $apps += $ultima }
$gta = @("${env:ProgramFiles(x86)}\Steam\steamapps\common\Grand Theft Auto V", "$env:ProgramFiles\Rockstar Games\Grand Theft Auto V",
    "$env:ProgramFiles\Epic Games\GTAV")
foreach ($a in $apps) {
    JuntarJogo "$(Split-Path $a)\FiveM.exe"
    $sub = "$a\data\cache\subprocess"
    foreach ($v in 3258, 3889) { JuntarJogo "$sub\FiveM_b${v}_GTAProcess.exe" }
    foreach ($x in Get-ChildItem -LiteralPath $sub -File) { if ($x.Name -match '^FiveM.*GTAProcess\.exe$') { JuntarJogo $x.FullName } }
    # the GTA V folder that FiveM uses
    foreach ($l in Get-Content -LiteralPath "$a\CitizenFX.ini") { if ($l -match '^\s*IVPath\s*=\s*(.+?)\s*$') { $gta += $Matches[1] } }
}
# GTA V: the folders that Rockstar, Steam (every library) and Epic have on record
foreach ($k in 'HKLM:\SOFTWARE\WOW6432Node\Rockstar Games', 'HKLM:\SOFTWARE\Rockstar Games') {
    foreach ($n in Get-ChildItem $k) {
        foreach ($v in 'InstallFolder', 'InstallFolderSteam', 'InstallFolderEpic') { if ($d = $n.GetValue($v)) { $gta += $d; $gta += ($d -replace '\\GTAV\\?$', '') } }
    }
}
$steam = "$((Get-ItemProperty 'HKCU:\Software\Valve\Steam').SteamPath)".Replace('/', '\')
if ($steam) {
    foreach ($m in [regex]::Matches("$(Get-Content -Raw -LiteralPath "$steam\steamapps\libraryfolders.vdf")", '"path"\s+"([^"]+)"')) {
        $c = "$($m.Groups[1].Value.Replace('\\', '\'))\steamapps\common"
        $gta += "$c\Grand Theft Auto V", "$c\Grand Theft Auto V Enhanced"
    }
}
foreach ($x in Get-ChildItem "$env:ProgramData\Epic\EpicGamesLauncher\Data\Manifests\*.item") {
    if ($d = (Get-Content -Raw -LiteralPath $x.FullName | ConvertFrom-Json).InstallLocation) { $gta += $d.Replace('/', '\') }
}
foreach ($d in $gta) { $c = "$($d.TrimEnd('\'))\GTA5.exe"; if (Test-Path -LiteralPath $c) { JuntarJogo $c } }
$gpuPref = 'HKCU:\Software\Microsoft\DirectX\UserGpuPreferences'
if (-not (Test-Path $gpuPref)) { New-Item $gpuPref -Force | Out-Null }
function AltoDesempenho([string]$c) {
    if ((Get-Item $gpuPref).GetValue($c)) { return }   # the person's choice stays
    New-ItemProperty $gpuPref -Name $c -Value 'GpuPreference=2;' -PropertyType String -Force | Out-Null
    Log "Alto desempenho: $c"
}
# Exclusive fullscreen: without the "fullscreen optimizations". It holds for GTA5.exe; FiveM erases it from its own
# files every time it opens, and has its own option for that ("Full Screen (Exclusive)")
$camadas = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers'
if (-not (Test-Path $camadas)) { New-Item $camadas -Force | Out-Null }
$ifeo = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options'
foreach ($j in $jogos) {
    if (-not (Get-Item $camadas).GetValue($j.FullName)) {
        New-ItemProperty $camadas -Name $j.FullName -Value '~ DISABLEDXMAXIMIZEDWINDOWEDMODE' -PropertyType String -Force | Out-Null
        Log "Tela cheia exclusiva: $($j.FullName)"
    }
    AltoDesempenho $j.FullName
    # high processor priority for a version of FiveM that came out after this ISO (extras.cmd does the ones of today)
    $po = "$ifeo\$($j.Name)\PerfOptions"
    if ($j.Name -match '^FiveM.*GTAProcess\.exe$' -and -not (Test-Path -LiteralPath $po)) {
        New-Item $po -Force | Out-Null
        New-ItemProperty $po -Name CpuPriorityClass -Value 3 -PropertyType DWord -Force | Out-Null
        Log "Prioridade alta: $($j.Name)"
    }
}
# GTA V Enhanced: only the list
foreach ($d in $gta) { $c = "$($d.TrimEnd('\'))\GTA5_Enhanced.exe"; if (Test-Path -LiteralPath $c) { AltoDesempenho $c } }
$ErrorActionPreference = $ini


'@
# ajustes-fps.ps1: it no longer copies, changes or imports "Base Profile.nip" (everyone uses their own). The Save of
# that file was what gave "access denied". MPO and P0 State stay (once per driver version).
# And FSO (fullscreen optimizations) of FiveM and GTA V stays off, as it always was (back by request; see further
# below).
function ArrumarAjustesFps($af) {
    if (-not (Test-Path $af)) { return }
    $a = [IO.File]::ReadAllText($af)
    $nl = if ($a -match "`r`n") { "`r`n" } else { "`n" }
    $b = $a
    # Changing and saving the .nip (the error)
    $b = ([regex]'(?ms)^[ \t]*# Modo de baixa latencia da NVIDIA[^\r\n]*\r?\n.*?^[^\r\n]*\$x\.Save\(\$n\)[^\r\n]*\r?\n[ \t]*\}[ \t]*\r?\n').Replace($b, '', 1)
    $b = ([regex]'(?m)^[ \t]*# \(FiveM OS: o Base Profile\.nip fica como veio, sem mexer\)[ \t]*\r?\n').Replace($b, '', 1)
    # Copy of Profile Inspector and of the .nip to C:\Windows\WindowsUltraLite (it was only there for the import)
    $b = ([regex]'(?m)^[ \t]*foreach[ \t]*\(\$f in[^\r\n]*nvidiaProfileInspector\.exe[^\r\n]*\)[ \t]*\{[ \t]*\r?\n[^\r\n]*\r?\n[ \t]*\}[ \t]*\r?\n').Replace($b, '', 1)
    $b = ([regex]'(?m)^(?:[ \t]*#[^\r\n]*\.NET 4\.8[^\r\n]*\r?\n)?[ \t]*Set-Content[^\r\n]*nvidiaProfileInspector\.exe\.config[^\r\n]*\r?\n').Replace($b, '', 1)
    # Import of the .nip into the driver. The mark with the driver version stays, so that MPO and P0 State do not repeat
    # on every login
    $b = ([regex]'(?ms)^[ \t]*# Perfil do NVIDIA Profile Inspector[^\r\n]*\r?\n.*?^[ \t]*if \(\$perfilOk\) \{[ \t]*([^\r\n]*?)[ \t]*\}[ \t]*(\r?\n|\z)').Replace($b, "# (FiveM OS: sem importar o Base Profile.nip)$nl" + '$1$2', 1)
    $semNip = $b
    # FSO off again in FiveM and GTA V (by request, after v2). On every login the script writes "Disable fullscreen
    # optimizations" for FiveM.exe, for FiveM's GTAProcess and for GTA5.exe (exclusive fullscreen), as it was until
    # v1.1. The ISO made with the previous Build-ISO (the 1.71 GB one) came without those lines, with only the comment
    # line below in their place: they go back exactly as in the original. The GPU preference stays the same.
    $marcaFso = '# (FiveM OS: FiveM e GTA V com as otimizacoes de tela inteira do Windows, como no original: Alt+Tab rapido)'
    if ($b.Contains($marcaFso)) {
        $fso = '# Tela cheia exclusiva de verdade: sem as "otimizacoes de tela inteira" (so nos executaveis do jogo)' + $nl +
            '$camadas = ''HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers''' + $nl +
            'if (-not (Test-Path $camadas)) { New-Item $camadas -Force | Out-Null }' + $nl +
            'foreach ($j in Get-Item $jogos -ErrorAction SilentlyContinue) {' + $nl +
            '    if (-not (Get-Item $camadas).GetValue($j.FullName)) {' + $nl +
            '        New-ItemProperty $camadas -Name $j.FullName -Value ''~ DISABLEDXMAXIMIZEDWINDOWEDMODE'' -PropertyType String -Force | Out-Null' + $nl +
            '        Log "Tela cheia exclusiva: $($j.FullName)"' + $nl +
            '    }' + $nl
        # in the replacement text of a regex the $ is special: $$ becomes a single $
        $b = ([regex]('(?m)^[ \t]*' + [regex]::Escape($marcaFso) + '[ \t]*\r?\n[ \t]*foreach[ \t]*\(\$j in Get-Item \$jogos -ErrorAction SilentlyContinue\)[ \t]*\{[ \t]*\r?\n')).Replace($b, $fso.Replace('$', '$$'), 1)
        if ($b.Contains($marcaFso)) {
            $b = $semNip
            Write-Host "  WARNING: did not recognize the FSO part in $af. FiveM and GTA V keep FSO on. Send me that file." -ForegroundColor Yellow
        }
    }
    # "High performance" list (by request): the whole part of the games is replaced by the one in $listaJogos, and it
    # goes to before the USB one, so that nothing slow or stuck there holds it back
    $antesLista = $b
    $parte = [regex]'(?ms)^# -{10} FiveM e GTA V em [^\r\n]*\r?\n.*?(?=^# -{10} )'
    $usb = [regex]'(?m)^# -{10} USB e rede'
    if ($parte.Matches($b).Count -eq 1 -and $usb.Matches($b).Count -eq 1) {
        $b = $parte.Replace($b, '', 1)
        $b = $b.Insert($usb.Match($b).Index, $listaJogos.Replace("`r", '').Replace("`n", $nl))
    } else { Write-Host "  WARNING: did not recognize the part of the games in $af. The High performance list stays as it was. Send me that file." -ForegroundColor Yellow }
    if ($b -eq $a) { return }
    $erros = $null; [System.Management.Automation.Language.Parser]::ParseInput($b, [ref]$null, [ref]$erros) | Out-Null
    if ($erros.Count) { Write-Host "  WARNING: could not fix $af without breaking the script. Send me that file." -ForegroundColor Yellow; return }
    $cod = if ($b -match '[^\x00-\x7F]') { New-Object Text.UTF8Encoding $true } else { New-Object Text.ASCIIEncoding }
    [IO.File]::WriteAllText($af, $b, $cod)
    if ($semNip -ne $a) { Write-Host "  ajustes-fps.ps1: no longer copies, changes or imports Base Profile.nip ($af)" -ForegroundColor Green }
    if ($b -ne $antesLista) { Write-Host "  ajustes-fps.ps1: FiveM and GTA V go into the High performance list by themselves, from any folder ($af)" -ForegroundColor Green }
    if ($antesLista -ne $semNip) { Write-Host "  ajustes-fps.ps1: FiveM and GTA V with FSO off again (exclusive fullscreen, as until v1.1) ($af)" -ForegroundColor Green }
}
# tweaks.ps1: some "Autologger" entries (NetCore, RadioMgr...) are protected by Windows, and Set-ItemProperty filled the
# screen with red errors. Now it skips those silently (the others stay off).
function ArrumarTweaks($tw) {
    if (-not (Test-Path $tw)) { return }
    $a = [IO.File]::ReadAllText($tw)
    $b = ([regex]'(Set-ItemProperty \$k (?:Start|WULStart) (?:\$o|0) -Type DWord)(?! -ErrorAction)').Replace($a, '$1 -ErrorAction SilentlyContinue')
    $b = ([regex]'(Remove-ItemProperty \$k -Name WULStart)(?! -ErrorAction)').Replace($b, '$1 -ErrorAction SilentlyContinue')
    $autolog = $b -ne $a
    # CFG off again (by request: with it on, in the test of builds -9 and -10, Task Manager still closed with an error).
    # If the ISO used came from build -9 or -10, the EnableCfg line writes 0 again, same as the original tweaks.ps1.
    $c = ([regex]'@\(\s*\$mm\s*,\s*''EnableCfg''\s*,\s*\$null\s*,\s*\$null\s*\)[ \t]*,[ \t]*(?:#[^\r\n]*)?').Replace($b, '@($$mm, ''EnableCfg'', 0, $$null),')
    $cfg = $c -ne $b
    if ($c -notmatch '''EnableCfg''\s*,\s*0\s*,') { Write-Host "  WARNING: did not find the CFG line in $tw. The memory.reg of FiveMExtras turns CFG off all the same." -ForegroundColor Yellow }
    if ($c -eq $a) { return }
    $erros = $null; [System.Management.Automation.Language.Parser]::ParseInput($c, [ref]$null, [ref]$erros) | Out-Null
    if ($erros.Count) { Write-Host "  WARNING: could not fix $tw without breaking the script. Send me that file." -ForegroundColor Yellow; return }
    $cod = if ($c -match '[^\x00-\x7F]') { New-Object Text.UTF8Encoding $true } else { New-Object Text.ASCIIEncoding }
    [IO.File]::WriteAllText($tw, $c, $cod)
    if ($autolog) { Write-Host "  tweaks.ps1: no red errors on the protected Autologgers" -ForegroundColor Green }
    if ($cfg) { Write-Host "  tweaks.ps1: CFG off again (EnableCfg=0, as before the test)" -ForegroundColor Green }
}
# Essenciais (the folder with the runtimes): only Visual C++ 2015-2022 is left (FiveM needs it). DirectX (98 MB) and
# Visual C++ 2005-2013 (59 MB) go out: Steam installs the ones GTA V uses the first time it opens. Makes the ISO
# smaller.
function EmagrecerEssenciais($ess) {
    if (-not (Test-Path $ess)) { return }
    $sair = @(Get-ChildItem "$ess\Visual C++" -File -Filter 'vcredist20*.exe' -ErrorAction SilentlyContinue | Where-Object { $_.Name -notmatch '^vcredist2015_' })
    if (Test-Path "$ess\DirectX") { $sair += Get-Item "$ess\DirectX" }
    foreach ($s in $sair) { Remove-Item $s.FullName -Recurse -Force }
    if ($sair.Count) { Write-Host "  Essenciais: only Visual C++ 2015-2022, without DirectX and the old Visual C++ ($ess)" -ForegroundColor Green }
}
# SetupComplete.cmd: installs only the Visual C++ that exists. A "start" of a file that does not exist opens an
# invisible error window and freezes the installation of Windows.
function ArrumarSetupComplete($sc) {
    if (-not (Test-Path $sc)) { return }
    $a = [IO.File]::ReadAllText($sc)
    $b = ([regex]'(?im)^([ \t]*)(start[ \t]+/wait[ \t]+""[ \t]+"?(vcredist[^\s"]+\.exe)"?)').Replace($a, '${1}if exist "${3}" ${2}')
    if ($b -eq $a) { return }
    $cod = if ($b -match '[^\x00-\x7F]') { New-Object Text.UTF8Encoding $false } else { New-Object Text.ASCIIEncoding }
    [IO.File]::WriteAllText($sc, $b, $cod)
}
# Visual effects (Performance Options) as in the picture sent with the request: Custom, everything off except "Show
# window contents while dragging" and "Smooth edges of screen fonts". The visual.ps1 of the ISO left those two off as
# well.
function ArrumarVisual($vf) {
    if (-not (Test-Path $vf)) { return }
    $a = [IO.File]::ReadAllText($vf)
    $b = $a
    foreach ($t in @(@('TUDO desligado \(melhor desempenho\)', 'tudo desligado menos o conteudo ao arrastar e as fontes suavizadas'),
                     @('VisualFXSetting REG_DWORD 2\b', 'VisualFXSetting REG_DWORD 3'),
                     @('# Ajustar para obter um melhor desempenho', '# Personalizado (igual a foto)'),
                     @('DragFullWindows REG_SZ 0\b', 'DragFullWindows REG_SZ 1'),
                     @('FontSmoothing REG_SZ 0\b', 'FontSmoothing REG_SZ 2'),
                     @('SetUi\(0x25, 0, 3\)', 'SetUi(0x25, 1, 3)'),
                     @('SetUi\(0x4B, 0, 3\)', 'SetUi(0x4B, 1, 3)'),
                     @('Get\(0x26\) -ne 0\)', 'Get(0x26) -ne 1)'),
                     @('Get\(0x4A\) -ne 0\)', 'Get(0x4A) -ne 1)'))) {
        $b = [regex]::Replace($b, $t[0], $t[1])
    }
    if ($b -eq $a) { return }
    $erros = $null; [System.Management.Automation.Language.Parser]::ParseInput($b, [ref]$null, [ref]$erros) | Out-Null
    if ($erros.Count) { Write-Host "  WARNING: could not fix $vf without breaking the script. Send me that file." -ForegroundColor Yellow; return }
    $cod = if ($b -match '[^\x00-\x7F]') { New-Object Text.UTF8Encoding $true } else { New-Object Text.ASCIIEncoding }
    [IO.File]::WriteAllText($vf, $b, $cod)
    Write-Host "  visual.ps1: visual effects as in the picture (window contents while dragging and smooth fonts on)" -ForegroundColor Green
}
$fivemOk = $false
foreach ($f in @(Get-ChildItem $src -Recurse -Filter 'setup.ps1' -File -ErrorAction SilentlyContinue | Where-Object { $_.Directory.Name -eq 'Scripts' -and $_.Directory.Parent.Name -eq 'Setup' })) {
    $spotNaIso = TrocarSetup $f.FullName
    $fivemOk = $true
    Write-Host "  setup.ps1 of the ISO: the new one (everything in a single window, 0 to 100% bar, final screen) ($($f.FullName.Substring($src.Length)))" -ForegroundColor Green
    if ($spotNaIso) { Write-Host '  Spotify Lite: out of the ISO (89 MB less); setup.ps1 downloads it on the first login (GitHub TeamAntiLag)' -ForegroundColor Green }
    else { Write-Host '  Spotify Lite: already out of this ISO; setup.ps1 downloads it on the first login (GitHub TeamAntiLag)' -ForegroundColor Green }
}
if ($fivemOk) { foreach ($f in @(Get-ChildItem $src -Recurse -Filter 'SetupComplete.cmd' -File -ErrorAction SilentlyContinue)) { TirarRunOnceExtras $f.FullName } }
foreach ($f in @(Get-ChildItem $src -Recurse -Filter 'ajustes-fps.ps1' -File -ErrorAction SilentlyContinue)) { ArrumarAjustesFps $f.FullName }
foreach ($f in @(Get-ChildItem $src -Recurse -Filter 'tweaks.ps1' -File -ErrorAction SilentlyContinue)) { ArrumarTweaks $f.FullName }
foreach ($f in @(Get-ChildItem $src -Recurse -Filter 'SetupComplete.cmd' -File -ErrorAction SilentlyContinue)) { ArrumarSetupComplete $f.FullName }
foreach ($d in @(Get-ChildItem $src -Recurse -Directory -Filter 'Essenciais' -ErrorAction SilentlyContinue)) { EmagrecerEssenciais $d.FullName }
foreach ($f in @(Get-ChildItem $src -Recurse -Filter 'visual.ps1' -File -ErrorAction SilentlyContinue)) { ArrumarVisual $f.FullName }

# ---------- 3) Inside the Windows image ----------
$wim = "$src\sources\install.wim"; $esd = "$src\sources\install.esd"
$eraEsd = -not (Test-Path $wim) -and (Test-Path $esd)   # at the end it goes back to .esd, so that the ISO does not get bigger
if ($eraEsd) {
    Write-Host "  install.esd found: converting to .wim (takes a while)..." -ForegroundColor Cyan
    # in Portuguese: only the Pro edition of the original ISO, like the English Fivem OS
    foreach ($i in $(if ($Portugues) { AcharPro $esd } else { (Get-WindowsImage -ImagePath $esd).ImageIndex })) {
        dism /Export-Image /SourceImageFile:$esd /SourceIndex:$i /DestinationImageFile:$wim /Compress:max /CheckIntegrity | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Failed to convert install.esd (index $i)" }
    }
    Remove-Item $esd -Force
}
function RegX($argumentos) { Start-Process reg.exe -ArgumentList $argumentos -Wait -WindowStyle Hidden }
# The same reg.exe, but through the SYSTEM account: some keys of the image (e.g. Power\User\PowerSchemes, the one of the
# power mode) are protected and refuse the Administrator. Uses a temporary scheduled task, deleted right after.
function RegComoSistema([string[]]$comandos) {
    $tarefa = 'BuildISO-SystemRegistry'
    $arq = Join-Path $Work 'system-registry.cmd'
    try {
        [IO.File]::WriteAllLines($arq, [string[]](@('@echo off') + @($comandos | ForEach-Object { "reg.exe $_ >nul 2>&1" })), (New-Object Text.ASCIIEncoding))
        $acao  = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\cmd.exe" -Argument "/c `"$arq`""
        $conta = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
        $cfg   = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
        Register-ScheduledTask -TaskName $tarefa -Action $acao -Principal $conta -Settings $cfg -Force | Out-Null
        Start-ScheduledTask -TaskName $tarefa
        # waits for it to finish (at most 30 seconds). 267009 = still running, 267011 = has not started yet
        for ($i = 0; $i -lt 60; $i++) {
            Start-Sleep -Milliseconds 500
            if ((Get-ScheduledTaskInfo -TaskName $tarefa).LastTaskResult -notin 267009, 267011) { break }
        }
    } catch {
        Write-Host "  The task as SYSTEM did not run: $($_.Exception.Message)" -ForegroundColor DarkYellow
    } finally {
        Unregister-ScheduledTask -TaskName $tarefa -Confirm:$false -ErrorAction SilentlyContinue
        Remove-Item $arq -Force -ErrorAction SilentlyContinue
    }
}
$avisos = @()

foreach ($e in Get-WindowsImage -ImagePath $wim) {
    Write-Host "[3/4] Edition $($e.ImageIndex): $($e.ImageName)" -ForegroundColor Cyan
    dism /Mount-Image /ImageFile:$wim /Index:$($e.ImageIndex) /MountDir:$mount | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Failed to mount edition $($e.ImageIndex)" }
    if ($Portugues) { PrimeiroCorte $mount }
    foreach ($d in "$mount\Windows\Setup\Scripts", "$mount\Windows\WindowsUltraLite") {
        if (Test-Path $d) { DesfazerPrivacidade $d; $total += Neutralizar $d }
    }

    # FiveMExtras: copied to C:\Windows\FiveMExtras; setup.ps1 runs it on the first login (as administrator)
    # fivem-final.iso already has the folder: it is replaced by the new version
    if (Test-Path "$mount\Windows\FiveMExtras") { Remove-Item "$mount\Windows\FiveMExtras" -Recurse -Force }
    Copy-Item "$PSScriptRoot\FiveMExtras" "$mount\Windows\FiveMExtras" -Recurse -Force
    # the new setup.ps1 inside the image too, if it has one
    $sp = "$mount\Windows\Setup\Scripts\setup.ps1"
    if (Test-Path $sp) {
        TrocarSetup $sp | Out-Null
        $fivemOk = $true
        Write-Host '  setup.ps1 of the image: the new one (everything in a single window, 0 to 100% bar, final screen)' -ForegroundColor Green
    }
    $sc = "$mount\Windows\Setup\Scripts\SetupComplete.cmd"
    if ($fivemOk) {
        # the new setup.ps1 calls FiveMExtras: without the old RunOnce (the second window)
        TirarRunOnceExtras $sc
        Write-Host '  FiveMExtras copied (setup.ps1 runs it on the first login, in the same window as the bar)' -ForegroundColor Green
    } else {
        # without setup.ps1 in the ISO: FiveMExtras runs by itself through RunOnce, as before
        New-Item -ItemType Directory -Force -Path (Split-Path $sc) | Out-Null
        $linha = 'reg add "HKLM\Software\Microsoft\Windows\CurrentVersion\RunOnce" /v FiveMExtras /t REG_SZ /d "cmd.exe /c C:\Windows\FiveMExtras\extras.cmd" /f'
        $atual = if (Test-Path $sc) { [IO.File]::ReadAllText($sc) } else { "@echo off`r`n" }
        if ($atual -notmatch 'FiveMExtras') {
            # goes BEFORE an "exit" at the end of the file, if there is one
            $novo = if ($atual -match '(?im)^\s*exit\b') { ([regex]'(?im)^(\s*exit\b)').Replace($atual, "$linha`r`n`$1", 1) } else { $atual.TrimEnd() + "`r`n$linha`r`n" }
            [IO.File]::WriteAllText($sc, $novo, (New-Object Text.ASCIIEncoding))
        }
        Write-Host '  FiveMExtras copied (runs by itself on the first login, through RunOnce)' -ForegroundColor Green
    }
    # ajustes-fps.ps1 inside the image (if there is one)
    foreach ($d in "$mount\Windows\Setup\Scripts", "$mount\Windows\WindowsUltraLite") { ArrumarAjustesFps "$d\ajustes-fps.ps1" }
    foreach ($d in "$mount\Windows\Setup\Scripts", "$mount\Windows\WindowsUltraLite") { ArrumarTweaks "$d\tweaks.ps1" }
    foreach ($d in "$mount\Windows\Setup\Scripts", "$mount\Windows\WindowsUltraLite") { ArrumarVisual "$d\visual.ps1" }
    ArrumarSetupComplete "$mount\Windows\Setup\Scripts\SetupComplete.cmd"
    EmagrecerEssenciais "$mount\Windows\Setup\Essenciais"

    # Search: SearchApp.exe turned off (renamed to .off) comes back
    $busca = "$mount\Windows\SystemApps\Microsoft.Windows.Search_cw5n1h2txyewy"
    if ((Test-Path "$busca\SearchApp.exe.off") -and -not (Test-Path "$busca\SearchApp.exe")) {
        Rename-Item "$busca\SearchApp.exe.off" 'SearchApp.exe'
        Write-Host '  SearchApp.exe is back on' -ForegroundColor Green
    }

    # Microsoft Store apps: all of them go out. Snip & Sketch (screenshots) and the libraries it uses stay.
    $manter = 'VCLibs|UI\.Xaml|NET\.Native|ScreenSketch'
    if ($Portugues) { $manter = 'VCLibs|WindowsCalculator' }   # v4 has only VCLibs; the Calculator stays by request
    $apps = try { @(Get-AppxProvisionedPackage -Path $mount) } catch { @() }
    foreach ($ap in $apps) {
        if ($ap.DisplayName -notmatch $manter) {
            # an app that Windows does not let go does not stop the script: it only warns and goes on
            try {
                Remove-AppxProvisionedPackage -Path $mount -PackageName $ap.PackageName -ErrorAction Stop | Out-Null
                Write-Host "  App removed: $($ap.DisplayName)" -ForegroundColor DarkGray
            } catch {
                Write-Host "  App kept (Windows does not let it go): $($ap.DisplayName)" -ForegroundColor DarkYellow
            }
        }
    }

    reg load HKLM\ISO_SYS "$mount\Windows\System32\config\SYSTEM"   | Out-Null
    reg load HKLM\ISO_SW  "$mount\Windows\System32\config\SOFTWARE" | Out-Null
    reg load HKLM\ISO_DEF "$mount\Users\Default\NTUSER.DAT"         | Out-Null
    try {
        $D = 'HKLM\ISO_DEF'; $cv = "$D\Software\Microsoft\Windows\CurrentVersion"
        # In Portuguese: first what the English base already had
        if ($Portugues) {
            $fora = @(RegistroDaBase)
            if ($fora.Count) { $avisos += "part of the registry of v4 was not saved in the ISO: $($fora -join ', ')"; Write-Host "  NOTE: $($avisos[-1])" -ForegroundColor Yellow }
        }
        # 1) Start menu and search (same as the fix)
        # Background apps: all blocked, by request, also the ones installed later, through the Windows policy. Only the
        # search stays on its list of exceptions, which goes first: it updates its list of apps with background tasks
        # (AppProviderTask), and with the main switch off it did not find what was installed later. So that switch stays
        # ON, the Windows default.
        $fundo = @('add "HKLM\ISO_SW\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsRunInBackground_ForceAllowTheseApps /t REG_MULTI_SZ /d Microsoft.Windows.Search_cw5n1h2txyewy /f',
                   'add "HKLM\ISO_SW\Policies\Microsoft\Windows\AppPrivacy" /v LetAppsRunInBackground /t REG_DWORD /d 2 /f')
        $fundo | ForEach-Object { RegX $_ }
        RegX "add `"$cv\BackgroundAccessApplications`" /v GlobalUserDisabled /t REG_DWORD /d 0 /f"
        RegX "add `"$cv\Search`" /v BackgroundAppGlobalToggle /t REG_DWORD /d 1 /f"
        RegX "add `"$cv\Search`" /v BingSearchEnabled /t REG_DWORD /d 0 /f"
        RegX "add `"$D\Software\Policies\Microsoft\Windows\Explorer`" /v DisableSearchBoxSuggestions /t REG_DWORD /d 1 /f"
        # 2) Screenshots (same as the fix): clipboard service at the default (3 = manual)
        RegX 'add "HKLM\ISO_SYS\ControlSet001\Services\cbdhsvc" /v Start /t REG_DWORD /d 3 /f'
        # 3) Default colors of Windows (blue 0078D7) and the 2 boxes unchecked
        RegX "add `"$D\Control Panel\Desktop`" /v AutoColorization /t REG_DWORD /d 0 /f"
        RegX "add `"$cv\Themes\Personalize`" /v ColorPrevalence /t REG_DWORD /d 0 /f"
        RegX "add `"$D\Software\Microsoft\Windows\DWM`" /v ColorPrevalence /t REG_DWORD /d 0 /f"
        RegX "add `"$D\Software\Microsoft\Windows\DWM`" /v AccentColor /t REG_DWORD /d 0xffd77800 /f"
        RegX "add `"$D\Software\Microsoft\Windows\DWM`" /v ColorizationColor /t REG_DWORD /d 0xc40078d7 /f"
        RegX "add `"$D\Software\Microsoft\Windows\DWM`" /v ColorizationAfterglow /t REG_DWORD /d 0xc40078d7 /f"
        RegX "delete `"$D\Software\Microsoft\Windows\DWM`" /v AccentColorInactive /f"
        RegX "add `"$cv\Explorer\Accent`" /v AccentColorMenu /t REG_DWORD /d 0xffd77800 /f"
        RegX "add `"$cv\Explorer\Accent`" /v StartColorMenu /t REG_DWORD /d 0xff9e5a00 /f"
        RegX "add `"$cv\Explorer\Accent`" /v AccentPalette /t REG_BINARY /d a6d8ff0076b9ed00429ce3000078d700005a9e000042750000264200f7630c00 /f"

        # 4) Heavy cut: no Windows Update, no Store, no Defender, no printer
        $desligar = @(   # SysMain: extras.cmd turns it back on at the end of the installation (by request)
            # Windows Update and Store
            'wuauserv', 'UsoSvc', 'WaaSMedicSvc', 'DoSvc', 'InstallService',
            # Defender, Windows Security
            'WinDefend', 'WdNisSvc', 'WdNisDrv', 'WdFilter', 'WdBoot', 'Sense', 'SecurityHealthService', 'wscsvc', 'MsSecFlt',
            # printer and fax
            'Spooler', 'PrintNotify', 'Fax',
            # diagnostics, error reports, telemetry
            'DiagTrack', 'dmwappushservice', 'diagnosticshub.standardcollector.service', 'DPS', 'WdiServiceHost', 'WdiSystemHost',
            'WerSvc', 'wercplsupport', 'TroubleshootingSvc',
            # things that a FiveM PC does not use
            'MapsBroker', 'lfsvc', 'RetailDemo', 'WalletService', 'wisvc', 'SEMgrSvc', 'PhoneSvc', 'icssvc', 'SharedAccess',
            'TrkWks', 'WpcMonSvc', 'SensorService', 'SensrSvc', 'SensorDataService', 'RemoteRegistry', 'RemoteAccess',
            'SCardSvr', 'ScDeviceEnum', 'SCPolicySvc', 'WbioSrvc', 'stisvc', 'FrameServer', 'workfolderssvc', 'AJRouter', 'ALG',
            'NetTcpPortSharing', 'XblAuthManager', 'XblGameSave', 'XboxNetApiSvc', 'CscService', 'WMPNetworkSvc',
            'MixedRealityOpenXRSvc', 'spectrum', 'perceptionsimulation', 'SessionEnv', 'TermService', 'UmRdpService', 'SysMain',
            'edgeupdate', 'edgeupdatem', 'MicrosoftEdgeElevationService'
        )
        foreach ($sv in $desligar) {
            if (Test-Path "HKLM:\ISO_SYS\ControlSet001\Services\$sv") { RegX "add `"HKLM\ISO_SYS\ControlSet001\Services\$sv`" /v Start /t REG_DWORD /d 4 /f" }
        }
        # Search indexer ON again (by request: without it the search did not find Discord, Steam, FiveM, Chrome,
        # 7-Zip...). Back to the Windows default: automatic (delayed). Builds -4 and later came with it off.
        if (Test-Path 'HKLM:\ISO_SYS\ControlSet001\Services\WSearch') {
            RegX 'add "HKLM\ISO_SYS\ControlSet001\Services\WSearch" /v Start /t REG_DWORD /d 2 /f'
            RegX 'add "HKLM\ISO_SYS\ControlSet001\Services\WSearch" /v DelayedAutostart /t REG_DWORD /d 1 /f'
        }
        $P = 'HKLM\ISO_SW\Policies\Microsoft'
        RegX "add `"$P\Windows\WindowsUpdate\AU`" /v NoAutoUpdate /t REG_DWORD /d 1 /f"
        RegX "add `"$P\Windows\WindowsUpdate`" /v DoNotConnectToWindowsUpdateInternetLocations /t REG_DWORD /d 1 /f"
        RegX "add `"$P\Windows\WindowsUpdate`" /v ExcludeWUDriversInQualityUpdate /t REG_DWORD /d 1 /f"
        RegX "add `"$P\WindowsStore`" /v RemoveWindowsStore /t REG_DWORD /d 1 /f"
        RegX "add `"$P\WindowsStore`" /v AutoDownload /t REG_DWORD /d 2 /f"
        RegX "add `"$P\Windows Defender`" /v DisableAntiSpyware /t REG_DWORD /d 1 /f"
        foreach ($v in 'DisableRealtimeMonitoring', 'DisableBehaviorMonitoring', 'DisableOnAccessProtection', 'DisableScanOnRealtimeEnable') {
            RegX "add `"$P\Windows Defender\Real-Time Protection`" /v $v /t REG_DWORD /d 1 /f"
        }
        RegX "add `"$P\Windows Defender\Spynet`" /v SpynetReporting /t REG_DWORD /d 0 /f"
        RegX "add `"$P\Windows Defender\Spynet`" /v SubmitSamplesConsent /t REG_DWORD /d 2 /f"
        RegX "add `"$P\Windows Defender Security Center\Notifications`" /v DisableNotifications /t REG_DWORD /d 1 /f"
        RegX "add `"$P\Windows\System`" /v EnableSmartScreen /t REG_DWORD /d 0 /f"
        RegX 'add "HKLM\ISO_SW\Microsoft\Windows\CurrentVersion\Explorer" /v SmartScreenEnabled /t REG_SZ /d Off /f'
        RegX 'delete "HKLM\ISO_SW\Microsoft\Windows\CurrentVersion\Run" /v SecurityHealth /f'
        RegX "add `"$P\Edge`" /v StartupBoostEnabled /t REG_DWORD /d 0 /f"
        RegX "add `"$P\Edge`" /v BackgroundModeEnabled /t REG_DWORD /d 0 /f"
        # Edge and Edge Update completely out (by request). Folders and shortcuts go out in step 8 (slimming); here goes
        # the rest: "Microsoft Edge" and "Microsoft Edge Update" in Settings > Apps, the 3 services, the update tasks
        # and its registration as a browser (default programs, Win+R msedge, Active Setup).
        # Only WebView2 stays: it is not the browser, and some programs use it to show their screens.
        # Returns the reg.exe commands that are still left to run (empty list = everything out).
        function RestosEdge {
            $sw = 'HKLM\ISO_SW'; $tc = 'Microsoft\Windows NT\CurrentVersion\Schedule\TaskCache'
            foreach ($u in 'Microsoft\Windows\CurrentVersion\Uninstall', 'WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall') {
                foreach ($k in @(Get-ChildItem "HKLM:\ISO_SW\$u" -ErrorAction SilentlyContinue)) {
                    if ((Get-ItemProperty $k.PSPath -ErrorAction SilentlyContinue).DisplayName -in 'Microsoft Edge', 'Microsoft Edge Update') { "delete `"$sw\$u\$($k.PSChildName)`" /f" }
                }
            }
            foreach ($sv in 'edgeupdate', 'edgeupdatem', 'MicrosoftEdgeElevationService') {
                if (Test-Path "HKLM:\ISO_SYS\ControlSet001\Services\$sv") { "delete `"HKLM\ISO_SYS\ControlSet001\Services\$sv`" /f" }
            }
            foreach ($t in @(Get-ChildItem "HKLM:\ISO_SW\$tc\Tree" -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -like 'MicrosoftEdgeUpdate*' })) {
                $id = (Get-ItemProperty $t.PSPath -ErrorAction SilentlyContinue).Id
                if ($id) { foreach ($s in 'Tasks', 'Plain', 'Boot', 'Logon', 'Maintenance') { if (Test-Path "HKLM:\ISO_SW\$tc\$s\$id") { "delete `"$sw\$tc\$s\$id`" /f" } } }
                "delete `"$sw\$tc\Tree\$($t.PSChildName)`" /f"
            }
            # Edge and Edge Update itself in the list of the updater (WebView2 has its own, which stays)
            foreach ($id in '{56EB18F8-B008-4CBD-B6D2-8C97FE7E9062}', '{F3C4FE00-EFD5-403B-9569-398A20F1BA4A}') {
                foreach ($s in 'Clients', 'ClientState', 'ClientStateMedium') {
                    if (Test-Path "HKLM:\ISO_SW\WOW6432Node\Microsoft\EdgeUpdate\$s\$id") { "delete `"$sw\WOW6432Node\Microsoft\EdgeUpdate\$s\$id`" /f" }
                }
            }
            foreach ($k in 'Clients\StartMenuInternet\Microsoft Edge', 'WOW6432Node\Clients\StartMenuInternet\Microsoft Edge',
                           'Microsoft\Windows\CurrentVersion\App Paths\msedge.exe', 'Classes\MSEdgeHTM', 'Classes\MSEdgePDF', 'Classes\MSEdgeMHT') {
                if (Test-Path "HKLM:\ISO_SW\$k") { "delete `"$sw\$k`" /f" }
            }
            if ($null -ne (Get-ItemProperty 'HKLM:\ISO_SW\RegisteredApplications' -ErrorAction SilentlyContinue).'Microsoft Edge') { "delete `"$sw\RegisteredApplications`" /v `"Microsoft Edge`" /f" }
            $as = 'Microsoft\Active Setup\Installed Components'
            foreach ($k in @(Get-ChildItem "HKLM:\ISO_SW\$as" -ErrorAction SilentlyContinue)) {
                if ("$((Get-ItemProperty $k.PSPath -ErrorAction SilentlyContinue).StubPath)" -match 'msedge\.exe|\\Microsoft\\Edge\\') { "delete `"$sw\$as\$($k.PSChildName)`" /f" }
            }
        }
        $edgeAchados = @(RestosEdge)
        foreach ($c in $edgeAchados) { RegX $c }
        # Without the Photos app: the classic Windows Photo Viewer opens the pictures
        foreach ($x in '.jpg', '.jpeg', '.png', '.bmp', '.gif', '.tif', '.tiff', '.ico') {
            RegX "add `"HKLM\ISO_SW\Microsoft\Windows Photo Viewer\Capabilities\FileAssociations`" /v $x /t REG_SZ /d PhotoViewer.FileAssoc.Tiff /f"
        }

        # 5) Power Throttling off (disable-powerthrottling.reg): Windows does not "hold back" programs in the background
        RegX 'add "HKLM\ISO_SYS\ControlSet001\Control\Power\PowerThrottling" /v PowerThrottlingOff /t REG_DWORD /d 1 /f'

        # 6) Power mode "Best performance" (Settings > System > Power & sleep), plugged in and on battery. It works with
        #    a plan of the Balanced type, like promax, which plano-energia.ps1 keeps active on every boot. Its key is
        #    protected: if the Administrator cannot write it, the check below writes it as SYSTEM.
        $pe = 'ControlSet001\Control\Power\User\PowerSchemes'; $melhor = 'ded574b5-45a0-4f42-8737-46345c09c238'
        foreach ($v in 'ActiveOverlayAcPowerScheme', 'ActiveOverlayDcPowerScheme') { RegX "add `"HKLM\ISO_SYS\$pe`" /v $v /t REG_SZ /d $melhor /f" }
        # 7) No "Turn on Windows Security Center service" notice (Security and Maintenance): the Security Center stays
        #    off on purpose (no Defender)
        $aviso = 'Software\Microsoft\Windows\CurrentVersion\Notifications\Settings\Windows.SystemToast.SecurityAndMaintenance'
        RegX "add `"$D\$aviso`" /v Enabled /t REG_DWORD /d 0 /f"

        # FiveMExtras: with the new setup.ps1 it runs from inside it, so the old RunOnce (the second window) goes out of
        # the registry of the image. Without setup.ps1 in the ISO, the RunOnce stays, as before (if SetupComplete does
        # not run, this one makes sure).
        if ($fivemOk) { RegX 'delete "HKLM\ISO_SW\Microsoft\Windows\CurrentVersion\RunOnce" /v FiveMExtras /f' }
        else { RegX 'add "HKLM\ISO_SW\Microsoft\Windows\CurrentVersion\RunOnce" /v FiveMExtras /t REG_SZ /d "cmd.exe /c C:\Windows\FiveMExtras\extras.cmd" /f' }

        # Check of the main part: if something is missing, it stops here
        $ok = (Get-ItemProperty 'HKLM:\ISO_SYS\ControlSet001\Services\cbdhsvc').Start -eq 3 -and
              (Get-ItemProperty 'HKLM:\ISO_DEF\Software\Microsoft\Windows\DWM').ColorPrevalence -eq 0 -and
              (Get-ItemProperty 'HKLM:\ISO_DEF\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize').ColorPrevalence -eq 0 -and
              (Get-ItemProperty 'HKLM:\ISO_DEF\Software\Microsoft\Windows\CurrentVersion\Search').BackgroundAppGlobalToggle -eq 1 -and
              ($fivemOk -ne [bool](Get-ItemProperty 'HKLM:\ISO_SW\Microsoft\Windows\CurrentVersion\RunOnce' -ErrorAction SilentlyContinue).FiveMExtras) -and
              (Get-ItemProperty 'HKLM:\ISO_SYS\ControlSet001\Services\wuauserv').Start -eq 4 -and
              (Get-ItemProperty 'HKLM:\ISO_SYS\ControlSet001\Control\Power\PowerThrottling').PowerThrottlingOff -eq 1
        if (-not $ok) { throw 'The registry changes of the image were not applied' }
        # Best performance, notice and indexer: checked one by one. What is missing is written again as SYSTEM. If it is
        # still missing, it only warns and the ISO comes out all the same (FiveMExtras applies it again on the first
        # login).
        $novos = @(
            @{ Nome = 'best performance'
               Ok   = { $p = Get-ItemProperty "HKLM:\ISO_SYS\$pe" -ErrorAction SilentlyContinue
                        $p.ActiveOverlayAcPowerScheme -eq $melhor -and $p.ActiveOverlayDcPowerScheme -eq $melhor }
               Reg  = @(foreach ($v in 'ActiveOverlayAcPowerScheme', 'ActiveOverlayDcPowerScheme') { "add `"HKLM\ISO_SYS\$pe`" /v $v /t REG_SZ /d $melhor /f" }) },
            @{ Nome = 'no Security Center notice'
               Ok   = { (Get-ItemProperty "HKLM:\ISO_DEF\$aviso" -ErrorAction SilentlyContinue).Enabled -eq 0 }
               Reg  = @("add `"$D\$aviso`" /v Enabled /t REG_DWORD /d 0 /f") },
            @{ Nome = 'indexer on'
               Ok   = { -not (Test-Path 'HKLM:\ISO_SYS\ControlSet001\Services\WSearch') -or
                        (Get-ItemProperty 'HKLM:\ISO_SYS\ControlSet001\Services\WSearch' -ErrorAction SilentlyContinue).Start -eq 2 }
               Reg  = @('add "HKLM\ISO_SYS\ControlSet001\Services\WSearch" /v Start /t REG_DWORD /d 2 /f',
                        'add "HKLM\ISO_SYS\ControlSet001\Services\WSearch" /v DelayedAutostart /t REG_DWORD /d 1 /f') },
            @{ Nome = 'list of apps of the search'
               Ok   = { (Get-ItemProperty 'HKLM:\ISO_DEF\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications' -ErrorAction SilentlyContinue).GlobalUserDisabled -eq 0 }
               Reg  = @("add `"$cv\BackgroundAccessApplications`" /v GlobalUserDisabled /t REG_DWORD /d 0 /f") },
            @{ Nome = 'background apps blocked'
               Ok   = { $p = Get-ItemProperty 'HKLM:\ISO_SW\Policies\Microsoft\Windows\AppPrivacy' -ErrorAction SilentlyContinue
                        $p.LetAppsRunInBackground -eq 2 -and @($p.LetAppsRunInBackground_ForceAllowTheseApps) -contains 'Microsoft.Windows.Search_cw5n1h2txyewy' }
               Reg  = $fundo },
            @{ Nome  = "Edge and Edge Update out (registry: $($edgeAchados.Count) items)"
               Ok    = { -not @(RestosEdge).Count }
               Reg   = @(RestosEdge)
               Aviso = 'part of its registry stayed in the ISO (the files go out all the same, so it neither opens nor updates)' }
        )
        $faltam = @($novos | Where-Object { -not (& $_.Ok) })
        if ($faltam.Count) {
            Write-Host "  Protected key, writing as SYSTEM: $(@($faltam | ForEach-Object { $_.Nome }) -join ', ')" -ForegroundColor DarkGray
            RegComoSistema @($faltam | ForEach-Object { $_.Reg })
            $faltam = @($faltam | Where-Object { -not (& $_.Ok) })
        }
        $feitos = @($novos | Where-Object { $faltam -notcontains $_ } | ForEach-Object { $_.Nome })
        Write-Host "  Registry: Start/search, screenshots, colors, heavy cut (Update/Store/Defender)$(if ($feitos.Count) { ', ' + ($feitos -join ', ') })" -ForegroundColor Green
        foreach ($f in $faltam) {
            $avisos += if ($f.Aviso) { "$($f.Nome): $($f.Aviso)" } else { "$($f.Nome): was not saved in the ISO. FiveMExtras applies it again on the first login." }
            Write-Host "  NOTE: $($avisos[-1])" -ForegroundColor Yellow
        }
        $total++
    } finally {
        [gc]::Collect(); Start-Sleep 2
        foreach ($h in 'ISO_SYS', 'ISO_SW', 'ISO_DEF') { reg unload "HKLM\$h" | Out-Null }
    }

    # 8) Slimming the image (by request): no Recovery (WinRE), no Edge, no old copies of WinSxS. Network, Bluetooth,
    #    USB, video and sound stay. No MRT either (by request). The printer and modem drivers go out in 8b, after the
    #    cleanup of WinSxS. The optional features NO longer go out: removing them left the image with pending removals,
    #    and the installation stopped before the first restart ("Setup cannot continue due to a corrupted installation
    #    file").
    Write-Host '  Slimming the image (MRT, WinRE, Edge and Edge Update, WinSxS)...' -ForegroundColor Cyan
    # The files of Windows belong to TrustedInstaller: icacls alone does not change that owner, and the file did not go
    # out (that is why the printer and modem drivers had never gone out). takeown changes it. The "yes" of takeown
    # depends on the language of Windows (Y, S, J, O...): the letter comes from Windows itself, through choice.
    $sim = 'Y'
    if ("$(cmd /c 'choice <nul 2>nul')" -match '\[(\w),') { $sim = $Matches[1] }
    function Apagar($p) {
        if (-not (Test-Path -LiteralPath $p)) { return }
        if (Test-Path -LiteralPath $p -PathType Container) {
            cmd /c "takeown /f `"$p`" /a /r /d $sim >nul 2>&1 & icacls `"$p`" /grant *S-1-5-32-544:F /t /c /q >nul 2>&1"
        } else {
            cmd /c "takeown /f `"$p`" /a >nul 2>&1 & icacls `"$p`" /grant *S-1-5-32-544:F /c /q >nul 2>&1"
        }
        Remove-Item -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue
    }
    Apagar "$mount\Windows\System32\MRT.exe"   # virus remover of Windows Update (Update is already off), only if it exists
    Apagar "$mount\Windows\System32\Recovery\Winre.wim"
    # Edge and Edge Update: the folders (in both Program Files), the shortcuts (Start, desktop, taskbar, also those of
    # the default profile, which becomes your user) and the files of the update tasks. WebView2 stays.
    foreach ($pf in 'Program Files (x86)', 'Program Files') { foreach ($ed in 'Edge', 'EdgeCore', 'EdgeUpdate') { Apagar "$mount\$pf\Microsoft\$ed" } }
    # (the link folders of the profile, like "Default User" and "All Users", point to the C: of THIS PC, so they are
    # left out)
    $perfis = @(Get-ChildItem "$mount\Users" -Directory -Force -ErrorAction SilentlyContinue | Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) })
    Apagar "$mount\ProgramData\Microsoft\Windows\Start Menu\Programs\Microsoft Edge.lnk"
    foreach ($u in $perfis) {
        foreach ($sub in 'Desktop', 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs', 'AppData\Roaming\Microsoft\Internet Explorer\Quick Launch',
                         'AppData\Roaming\Microsoft\Internet Explorer\Quick Launch\User Pinned\TaskBar') { Apagar "$($u.FullName)\$sub\Microsoft Edge.lnk" }
    }
    foreach ($t in @(Get-ChildItem "$mount\Windows\System32\Tasks" -Force -File -Filter 'MicrosoftEdgeUpdate*' -ErrorAction SilentlyContinue)) { Apagar $t.FullName }
    dism /Image:$mount /Cleanup-Image /StartComponentCleanup /ResetBase | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host '  NOTE: the cleanup of WinSxS did not run (the rest goes on)' -ForegroundColor Yellow }
    if ($Portugues) {
        PararSePendente $mount
        $difer = @(ConferirPortugues $mount)
        if ($difer.Count) { foreach ($x in $difer) { $avisos += "different from v4: $x"; Write-Host "  NOTE: $($avisos[-1])" -ForegroundColor Yellow } }
        else { Write-Host '  Checked: the same parts, features and apps as v4' -ForegroundColor Green }
        $x = EsvaziarWinSxS $mount
        if ($x) { $avisos += $x; Write-Host "  NOTE: $x" -ForegroundColor Yellow }
    }

    # 8b) Cuts in the style of GGOS (by request). Only loose files, after the cleanup of WinSxS: no Windows package or
    #     feature goes out, so nothing stays pending for the installation (the "corrupted installation file" came from
    #     that). Checked before: the installation uses none of them (installation log of a real PC); except for those of
    #     Maps itself, no program that stays needs them to open; FiveM, GTA, Steam, Discord and Chrome, when open, use
    #     none of them; and GGOS comes without all of them. Left in on purpose: WMI (FiveM uses it to identify the PC),
    #     speech (the /tts of Discord and Chrome use it), the .NET NativeImages that PowerShell uses (it opens much
    #     faster with them; the others go out) and AllJoyn (the "Add a device" of Bluetooth loads it).
    Write-Host '  GGOS-style cuts (Asian keyboards and extra fonts, Migration, Defender, RAW codec, Mixed Reality, Maps, telemetry, printer/modem, OneDrive, wallpapers, spell checker, unused apps, sounds, handwriting, NativeImages)...' -ForegroundColor Cyan
    function Tamanho($p) {
        if (-not (Test-Path -LiteralPath $p)) { return [int64]0 }
        if (Test-Path -LiteralPath $p -PathType Leaf) { return [int64](Get-Item -LiteralPath $p -Force).Length }
        [int64](@(Get-ChildItem -LiteralPath $p -Recurse -Force -File -ErrorAction SilentlyContinue) | Measure-Object Length -Sum).Sum
    }
    # Path inside the image (without the $mount\ at the start), for the list of cuts
    function Relativo($itens) { @($itens | ForEach-Object { $_.FullName.Substring($mount.Length + 1) }) }
    # .NET NativeImages (the already compiled "cache" of the .NET programs): the 22 that PowerShell loads while running
    # the commands of the ISO's scripts stay (measured on a real PC), so PowerShell and the FiveM OS tasks open just as
    # fast. Out go the 32-bit ones and the 64-bit ones that none of these use (those of WPF windows, for example): a
    # .NET program that used one of them opens a little slower (Windows compiles it on the spot, every time it opens).
    # With FiveM, GTA, Steam, Discord, Chrome and Spotify open on a real PC, only PowerShell was using .NET.
    $niPowerShell = 'mscorlib', 'System', 'System.Core', 'System.Management.Automation', 'Microsoft.PowerShell.ConsoleHost',
        'Microsoft.PowerShell.Commands.Utility', 'Microsoft.PowerShell.Commands.Management', 'Microsoft.PowerShell.Security',
        'Microsoft.Management.Infrastructure', 'Microsoft.Management.Infrastructure.Native', 'Microsoft.Management.Infrastructure.CimCmdlets',
        'System.Management', 'System.DirectoryServices', 'System.Xml', 'System.Numerics', 'System.Data', 'System.Configuration',
        'System.Configuration.Install', 'System.Transactions', 'System.ServiceProcess', 'System.Drawing', 'System.Windows.Forms'
    $niSai = @(foreach ($r in 'Windows\assembly\NativeImages_v4.0.30319_32', 'Windows\assembly\NativeImages_v4.0.30319_64') {
        foreach ($d in @(Get-ChildItem -LiteralPath "$mount\$r" -Directory -Force -ErrorAction SilentlyContinue)) {
            if ($r -like '*_64') {
                $doPs = @(Get-ChildItem -LiteralPath $d.FullName -Recurse -Force -File -Filter '*.ni.dll' -ErrorAction SilentlyContinue |
                    Where-Object { $niPowerShell -contains ($_.Name -replace '\.ni\.dll$', '') })
                if ($doPs.Count) { continue }
            }
            "$r\$($d.Name)"
        }
    })
    # Handwriting (by request, after the 1.71 GB ISO): from the 64-bit and 32-bit ink folders only the handwriting
    # recognizer (with its language models), the pen gesture recognizer and the handwriting personalization
    # (ShapeCollector, InputPersonalization and the ips*.xml) go out, plus their .mui files. The touch keyboard (TabTip,
    # tiptsf, tabskb, the fsdefinitions folders...) and Windows ink (InkObj, InkDiv, rtscom, tpcps, Microsoft.Ink) stay.
    # GGOS comes without them, and on a real PC no open program was loading anything from the ink folder.
    $ink = "$mount\Program Files\Common Files\microsoft shared\ink", "$mount\Program Files (x86)\Common Files\Microsoft Shared\ink"
    $escrita = '^(mshw\w*\.dll|hwr\w*\.dat|pen(chs|cht|jpn|kor|usa)\.dll|ips\w+\.xml|Alphabet\.xml|Content\.xml|ShapeCollector\.exe|InputPersonalization\.exe|TabIpsps\.dll|IpsMigrationPlugin\.dll|ThirdPartyNotices\.MSHWLatin\.txt)'
    $cortes = [ordered]@{
        # only the keyboards (IME) of Japanese, Korean and Chinese: ABNT2 and English stay, and Asian letters still show
        # up
        'Asian keyboards' = @('Windows\IME\IMEJP', 'Windows\IME\IMEKR', 'Windows\IME\IMETC', 'Windows\InputMethod\CHS', 'Windows\InputMethod\CHT',
            'Windows\System32\IME\IMEJP', 'Windows\System32\IME\IMEKR', 'Windows\System32\IME\IMETC', 'Windows\System32\IME\SHARED',
            'Windows\SysWOW64\IME\IMEJP', 'Windows\SysWOW64\IME\IMEKR', 'Windows\SysWOW64\IME\IMETC', 'Windows\SysWOW64\IME\SHARED',
            'Program Files\Windows NT\TableTextService', 'Program Files (x86)\Windows NT\TableTextService')
        # only the extra weights (bold, light, ExtB): the regular one of each stays (YaHei, JhengHei, Malgun, SimSun and
        # the Yu Gothic UI of YuGothM, which Windows uses for Japanese letters), so a nickname with Asian letters still
        # shows up. StaticCache.dat is the cache of those fonts: Windows builds another one by itself.
        'extra Asian fonts' = @('Windows\Fonts\msyhbd.ttc', 'Windows\Fonts\msyhl.ttc', 'Windows\Fonts\msjhbd.ttc', 'Windows\Fonts\msjhl.ttc',
            'Windows\Fonts\malgunbd.ttf', 'Windows\Fonts\malgunsl.ttf', 'Windows\Fonts\YuGothB.ttc', 'Windows\Fonts\YuGothL.ttc', 'Windows\Fonts\YuGothR.ttc',
            'Windows\Fonts\mingliub.ttc', 'Windows\Fonts\simsunb.ttf', 'Windows\Fonts\StaticCache.dat')
        # "Migration": it is only used to upgrade an old Windows in place
        'Migration' = @('Windows\System32\migwiz', 'Windows\SysWOW64\migwiz')
        # Defender was already off (services and policies): these are the files of it that were left
        'leftovers of Defender' = @('Program Files\Windows Defender', 'Program Files (x86)\Windows Defender', 'Program Files\Windows Defender Advanced Threat Protection')
        # RAW photos of professional cameras (.CR2, .NEF, .ARW, .DNG); JPG, PNG, GIF, BMP and TIFF still open
        'camera RAW codec' = @('Windows\System32\windowscodecsraw.dll', 'Windows\SysWOW64\windowscodecsraw.dll')
        # Mixed Reality headsets (Windows Mixed Reality)
        'Mixed Reality' = @('Windows\System32\hydrogen.dll', 'Windows\System32\hologramworld.dll', 'Windows\System32\windows.mirage.dll',
            'Windows\System32\dholographicdisplay.dll', 'Windows\System32\hologramcompositor.dll', 'Windows\SysWOW64\windows.mirage.dll')
        # the Maps app no longer exists in this ISO, and MapsBroker was already off
        'Maps' = @('Windows\System32\bingmaps.dll', 'Windows\System32\maprouter.dll', 'Windows\System32\mapgeocoder.dll', 'Windows\System32\Windows.UI.Xaml.Maps.dll',
            'Windows\SysWOW64\bingmaps.dll', 'Windows\SysWOW64\maprouter.dll', 'Windows\SysWOW64\mapgeocoder.dll', 'Windows\SysWOW64\Windows.UI.Xaml.Maps.dll')
        # telemetry: only this program. The two files of the DiagTrack service stay since v3 (right below)
        'telemetry' = @('Windows\System32\aitstatic.exe')
        # printer and modem: the choice was "no printer" (the Spooler was already off)
        'printer and modem drivers' = @(Get-ChildItem "$mount\Windows\System32\DriverStore\FileRepository" -Directory -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^(prn|ntprint|mdm)' } | ForEach-Object { $_.FullName.Substring($mount.Length + 1) })
        # From here down: the second round of GGOS cuts (by request, after v2). GGOS comes without all of them.
        # the OneDrive installer: OneDrive is already blocked (DisableFileSyncNGSC policy of R.reg) and never got
        # installed
        'OneDrive installer' = @('Windows\SysWOW64\OneDriveSetup.exe', 'Windows\System32\OneDriveSetup.exe')
        # wallpapers and lock screen pictures: the background is already black (padrao.ps1); the lock screen gets a
        # solid color
        'wallpapers and lock screen pictures' = @('Windows\Web')
        # Windows spell checker: it only had the English one (this ISO never had the Portuguese one)
        'English spell checker' = @('Windows\Globalization\ELS\SpellDictionaries')
        # Chinese, Japanese and Korean fonts of the boot screen of the installed Windows (the boot is in English)
        'Asian boot fonts' = Relativo @(Get-ChildItem "$mount\Windows\Boot\Fonts" -File -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^(chs|cht|jpn|kor|malgunn?|meiryon?|msjhn?|msyhn?)_boot\.ttf$' })
        # unused system apps: Windows Security (Defender no longer exists), the dev tools of Edge (Edge is already out),
        # Eye Control, Take a Test, phone calls, the welcome of Narrator (Narrator stays), People and the kiosk lock
        # (Assigned Access)
        '8 unused system apps' = Relativo @(Get-ChildItem "$mount\Windows\SystemApps" -Directory -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^Microsoft\.(Windows\.(SecHealthUI|SecureAssessmentBrowser|CallingShellApp|NarratorQuickStart|PeopleExperienceHost|AssignedAccessLockApp)|MicrosoftEdgeDevToolsClient|ECApp)_' })
        # alarm and ring sounds: they belonged to the Alarms app, which no longer exists
        'alarm and ring sounds' = Relativo @(Get-ChildItem "$mount\Windows\Media" -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(Alarm|Ring)' })
        # MS Gothic (old Japanese font): Yu Gothic UI still shows Japanese letters
        'MS Gothic' = @('Windows\Fonts\msgothic.ttc')
        # handwriting: the files above are only at the top of each ink folder (in the subfolders, only their .mui files)
        'handwriting recognition' = Relativo @(@(Get-ChildItem -LiteralPath $ink -File -Force -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -match ($escrita + '$') }) +
            @(Get-ChildItem -LiteralPath $ink -Recurse -File -Force -Filter '*.mui' -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -match ($escrita + '\.mui$') }))
        '.NET NativeImages (except those of PowerShell)' = $niSai
    }
    if ($Portugues) { foreach ($k in $cortesPortugues.Keys) { $cortes[$k] = $cortesPortugues[$k] } }
    $menos = [int64]0; $sobrou = @()
    foreach ($k in $cortes.Keys) {
        $antes = [int64]0; $depois = [int64]0
        foreach ($c in $cortes[$k]) { $p = "$mount\$c"; $antes += Tamanho $p; Apagar $p; $depois += Tamanho $p }
        $menos += $antes - $depois
        if ($depois -gt 0) { $sobrou += '{0} ({1:N1} MB)' -f $k, ($depois / 1MB) }
    }
    Write-Host ('  GGOS-style cuts: {0:N0} MB less inside Windows (before compression)' -f ($menos / 1MB)) -ForegroundColor Green
    if ($sobrou.Count) {
        $avisos += "Windows did not let everything be deleted from: $($sobrou -join ', '). The rest went out and the ISO works the same."
        Write-Host "  NOTE: $($avisos[-1])" -ForegroundColor Yellow
    }
    # DiagTrack: comes off, as always. Its files are there for option 1 of the window that opens after the installation
    if (VoltarDiagTrack $mount) { Write-Host '  DiagTrack: its two files are in the ISO (the service comes off)' -ForegroundColor Green }
    else {
        $avisos += 'could not download the two files of the DiagTrack service from the Microsoft site (it needs internet). The ISO works the same; option 1 of the window after the installation turns on the other services, without this one.'
        Write-Host "  NOTE: $($avisos[-1])" -ForegroundColor Yellow
    }

    dism /Unmount-Image /MountDir:$mount /Commit | Out-Null
    if ($LASTEXITCODE -ne 0) { dism /Unmount-Image /MountDir:$mount /Discard | Out-Null; throw "Failed to save edition $($e.ImageIndex)" }
}

# ---------- Compress again: the new ISO does not get bigger than the original ----------
# .esd: goes back to .esd (maximum compression, "recovery"). .wim: exports it again and drops the space left by the
# editions.
if (-not $fivemOk) { Write-Host '  NOTE: did not find the setup.ps1 of the ISO: no 0 to 100% bar and no FiveM; FiveMExtras runs by itself through RunOnce, as before' -ForegroundColor Yellow }
Write-Host "`n[3b] Compressing the Windows image again (the longest part: it can take more than 1 hour, do NOT close this)..." -ForegroundColor Cyan
# always .esd with "recovery" compression (the highest one that the Windows installer accepts)
$destino = $esd
$compressao = 'recovery'
foreach ($i in (Get-WindowsImage -ImagePath $wim).ImageIndex) {
    dism /Export-Image /SourceImageFile:$wim /SourceIndex:$i /DestinationImageFile:$destino /Compress:$compressao /CheckIntegrity | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Failed to compress edition $i again" }
}
Remove-Item $wim -Force

# boot.wim: only the installer part stays (index 2 "Setup"); the WinPE of index 1 is not used
$bw = "$src\sources\boot.wim"
$bi = @(Get-WindowsImage -ImagePath $bw)
if ($bi.Count -ge 2 -and $bi[1].ImageName -match 'Setup') {
    dism /Export-Image /SourceImageFile:$bw /SourceIndex:2 /DestinationImageFile:"$src\sources\boot-novo.wim" /Compress:max /Bootable | Out-Null
    if ($LASTEXITCODE -eq 0) { Remove-Item $bw -Force; Rename-Item "$src\sources\boot-novo.wim" 'boot.wim' }
    else { Remove-Item "$src\sources\boot-novo.wim" -Force -ErrorAction SilentlyContinue; Write-Host '  NOTE: boot.wim kept as it was' -ForegroundColor Yellow }
}

# Lighter installer (boot.wim), in the style of GGOS (by request). Only what the installation screen does not use goes
# out; nothing changes in the installed Windows (it comes from install.esd). They are loose files, as in 8b:
#   - WinSxS: the old copies (the differences of the updates), the packages and the 32-bit servicing. The 64-bit
#     servicing, the common controls, GDI+ and the manifests stay (GGOS leaves even less)
#   - the Narrator voice of the installation screen
#   - drivers of network cards (the installation from boot does not use the internet) and of server storage (Fibre
#     Channel, iSCSI, InfiniBand, tape). Those of SSD, HDD, NVMe, PC RAID, USB, keyboard, mouse and of the disks of
#     virtual machines stay
#   - Chinese, Japanese and Korean boot fonts
Write-Host '  Installer (boot.wim): removing what the installation screen does not use...' -ForegroundColor Cyan
$bi = @(Get-WindowsImage -ImagePath $bw)
$bix = @($bi | Where-Object { $_.ImageName -match 'Setup' } | ForEach-Object { $_.ImageIndex })
$bix = if ($bix.Count) { $bix[-1] } else { $bi[-1].ImageIndex }
$bwAntes = (Get-Item -LiteralPath $bw).Length
$bmount = "$Work\bootmount"
New-Item -ItemType Directory -Force -Path $bmount | Out-Null
dism /Mount-Image /ImageFile:$bw /Index:$bix /MountDir:$bmount | Out-Null
if ($LASTEXITCODE -ne 0) {
    dism /Unmount-Image /MountDir:$bmount /Discard | Out-Null
    $avisos += 'the installer (boot.wim) did not mount and stayed as it was (the ISO works the same, it is just about 85 MB bigger)'
    Write-Host "  NOTE: $($avisos[-1])" -ForegroundColor Yellow
} else {
    $sxs = "$bmount\Windows\WinSxS"
    $sxsFica = '^amd64_microsoft\.windows\.(common-controls|c\.\.-controls\.resources|gdiplus|isolationautomation|i\.\.utomation\.proxystub|systemcompatible)_|^amd64_microsoft-windows-(servicingstack|s\.\.(ck|-installers|ingstack|stack|cingstack|gstack|ngstack|llers|formers|ransformers|k-transformers)[-.])'
    $sxsSai = @(Get-ChildItem -LiteralPath $sxs -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(amd64|x86|wow64|msil)_' -and $_.Name -notmatch $sxsFica })
    $redes = '^(net(evbda|qevbda|bnad8|mlx5|mlx4eth63|1ix64|nvma|nvm64|40i68|xix64|l1c63x64|k57a|bvbda|bxnda|elx|myk64|e1e3e|e1g6032e|1ic64|qenda|t4x64|bc63a|bc64|ax88179_178a|ax88772|e1i63x64|ix64|ixn|ixb|i40ea|i40eb|ianw|iwm|ixs|e1q|e1r|e1c|e1d|e2f|rtwlane|rtwlane01|rtwlanu|rwifi|athw8x|athwnx|wtw|wew|wlv64)|rt640x64|rtux64w10|msux64w10|b57nd60a|bnxtnd|mwlu97w8x64|ipoib6x|mlx4_bus|cht4vx64|cht4sx64|wnetvsc|bfad|bfadfcoe|ql2300|ql40xx2i|qlfcoei|qeois|qefcoe|bxois|bxfcoe|elxstor|elxfcoe|mchgr|1394)\.inf_amd64_[0-9a-f]{16}$'
    $pacotes = @(Get-ChildItem -LiteralPath "$bmount\Windows\System32\DriverStore\FileRepository" -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match $redes })
    # the .sys files of those packages are also in System32\drivers (no other package of the installer uses those names)
    $sysRede = @($pacotes | ForEach-Object { Get-ChildItem -LiteralPath $_.FullName -Recurse -Force -File -Filter '*.sys' -ErrorAction SilentlyContinue } | ForEach-Object { $_.Name } | Sort-Object -Unique)
    $bItens = @(@($pacotes | ForEach-Object { $_.FullName }) +
        @($sysRede | ForEach-Object { "$bmount\Windows\System32\drivers\$_" }) +
        @('Windows\Speech', 'Windows\Speech_OneCore', 'Windows\System32\Speech', 'Windows\System32\Speech_OneCore', 'Windows\SysWOW64\Speech' | ForEach-Object { "$bmount\$_" }) +
        @(Get-ChildItem -LiteralPath "$bmount\Windows\Boot\Fonts" -File -Force -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^(chs|cht|jpn|kor|malgunn?|meiryon?|msjhn?|msyhn?)_boot\.ttf$' } | ForEach-Object { $_.FullName }) |
        Where-Object { Test-Path -LiteralPath $_ })
    if (-not ($sxsSai.Count + $bItens.Count)) {
        dism /Unmount-Image /MountDir:$bmount /Discard | Out-Null
        Write-Host '  Installer (boot.wim): already without those files' -ForegroundColor DarkGray
    } else {
        if ($sxsSai.Count) {
            # there are thousands of folders: the owner of the installer's WinSxS is changed only once, and not once per
            # folder
            cmd /c "takeown /f `"$sxs`" /a /r /d $sim >nul 2>&1 & icacls `"$sxs`" /grant *S-1-5-32-544:F /t /c /q >nul 2>&1"
            foreach ($d in $sxsSai) { Remove-Item -LiteralPath $d.FullName -Recurse -Force -ErrorAction SilentlyContinue }
        }
        foreach ($p in $bItens) { Apagar $p }
        $bSobrou = @($sxsSai | Where-Object { Test-Path -LiteralPath $_.FullName }).Count + @($bItens | Where-Object { Test-Path -LiteralPath $_ }).Count
        dism /Unmount-Image /MountDir:$bmount /Commit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            dism /Unmount-Image /MountDir:$bmount /Discard | Out-Null
            $avisos += 'could not save the lighter installer (boot.wim): it stayed as it was (the ISO works the same, it is just about 85 MB bigger)'
            Write-Host "  NOTE: $($avisos[-1])" -ForegroundColor Yellow
        } else {
            # saving only adds to the file: exporting it again is what drops the space of what was deleted
            dism /Export-Image /SourceImageFile:$bw /SourceIndex:$bix /DestinationImageFile:"$src\sources\boot-novo.wim" /Compress:max /Bootable | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Remove-Item -LiteralPath $bw -Force; Rename-Item "$src\sources\boot-novo.wim" 'boot.wim'
                Write-Host ('  Installer (boot.wim): {0:N0} MB less' -f (($bwAntes - (Get-Item -LiteralPath $bw).Length) / 1MB)) -ForegroundColor Green
            } else {
                Remove-Item "$src\sources\boot-novo.wim" -Force -ErrorAction SilentlyContinue
                $avisos += 'the installer (boot.wim) got the cuts, but did not shrink (the ISO works the same, it is just about 85 MB bigger)'
                Write-Host "  NOTE: $($avisos[-1])" -ForegroundColor Yellow
            }
            if ($bSobrou) { Write-Host "  (Windows did not let $bSobrou item(s) of the installer be deleted; the rest went out)" -ForegroundColor DarkGray }
        }
    }
}
# only deletes the folder if it is empty: with boot.wim still mounted in it, deleting would change boot.wim
if (-not (Test-Path -LiteralPath "$bmount\Windows")) { Remove-Item -LiteralPath $bmount -Recurse -Force -ErrorAction SilentlyContinue }

# Chinese, Japanese and Korean fonts of the boot screen: the boot of this ISO is in English and uses none of them. The
# ones that the boot in English uses stay (wgl4, segmono, segoe_sl and segoen_sl). The installed Windows does not use
# these folders. It is about 13 MB: the two folders have the same files, and oscdimg (-o) already stored each repeated
# file only once in the ISO.
$fontesMenos = @{}
foreach ($fd in "$src\boot\fonts", "$src\efi\microsoft\boot\fonts") {
    foreach ($f in @(Get-ChildItem -LiteralPath $fd -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '^(chs|cht|jpn|kor|malgunn?|meiryon?|msjhn?|msyhn?)_boot\.ttf$' })) {
        try { Remove-Item -LiteralPath $f.FullName -Force; $fontesMenos["$($f.Name)|$($f.Length)"] = $f.Length } catch { }
    }
}
if ($fontesMenos.Count) { Write-Host ('  Chinese, Japanese and Korean boot fonts: {0:N0} MB less' -f (($fontesMenos.Values | Measure-Object -Sum).Sum / 1MB)) }

# sources folder of the ISO (the GGOS cuts, by request): the installation from boot uses the setup inside boot.wim,
# install.esd and $OEM$ (checked in the installation log of a real PC). The rest (about 220 MB) is for opening setup.exe
# from inside a Windows that is already installed (upgrading in place), plus the .NET 3.5 package to turn it on later.
# GGOS also leaves only this. The small ones stay too: setup.exe, lang.ini, ei.cfg and pid.txt.
$fica = 'boot.wim', 'install.esd', 'install.wim', '$OEM$', 'setup.exe', 'lang.ini', 'ei.cfg', 'pid.txt'
$srcMenos = [int64]0
foreach ($it in @(Get-ChildItem -LiteralPath "$src\sources" -Force -ErrorAction SilentlyContinue)) {
    if ($fica -contains $it.Name -or $it.Name -like 'install*.swm') { continue }
    $t = if ($it.PSIsContainer) { [int64](@(Get-ChildItem -LiteralPath $it.FullName -Recurse -Force -File -ErrorAction SilentlyContinue) | Measure-Object Length -Sum).Sum } else { [int64]$it.Length }
    Remove-Item -LiteralPath $it.FullName -Recurse -Force -ErrorAction SilentlyContinue
    if (-not (Test-Path -LiteralPath $it.FullName)) { $srcMenos += $t }
}
if ($srcMenos) { Write-Host ('  sources folder of the ISO: {0:N0} MB less (boot.wim, install.esd, $OEM$ and setup.exe stayed)' -f ($srcMenos / 1MB)) -ForegroundColor Green }

# ---------- 4) Make the new ISO (boot BIOS + UEFI, same as the original) ----------
Write-Host "`n[4/4] Making $Saida ..." -ForegroundColor Cyan
FazerIso

Remove-Item $Work -Recurse -Force
Write-Host "`nDONE! New ISO: $Saida" -ForegroundColor Green
foreach ($a in $avisos) { Write-Host "NOTE: $a" -ForegroundColor Yellow }
