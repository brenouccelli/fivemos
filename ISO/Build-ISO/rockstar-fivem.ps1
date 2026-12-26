# FIVEM OS - FiveM. Called by setup.ps1 (runs as the user).
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$desk = [Environment]::GetFolderPath('Desktop')

function Baixar($url, $dest) {
    for ($i = 1; $i -le 3; $i++) {
        try {
            Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -TimeoutSec 600
            if ((Test-Path $dest) -and (Get-Item $dest).Length -gt 100KB) { return $true }
        } catch { Write-Host "  tentativa $i falhou: $($_.Exception.Message)" }
        Start-Sleep 10
    }
    return $false
}

$fd = "$env:LOCALAPPDATA\FiveM"
# Normally FiveM.exe already came in the early download of setup.ps1 (it is already in the folder): then there is no
# need to wait for the internet or download it again, only to create the shortcuts.
$ja = (Test-Path "$fd\FiveM.exe") -and (Get-Item "$fd\FiveM.exe").Length -gt 100KB

# 2) Internet (up to 2 min)
if (-not $ja) {
    $net = $false
    for ($i = 0; $i -lt 24 -and -not $net; $i++) { $net = Test-Connection 1.1.1.1 -Count 1 -Quiet; if (-not $net) { Start-Sleep 5 } }
    if (-not $net) { Write-Host 'Sem internet: FiveM nao instalado.' -ForegroundColor Yellow; return }
}

# 3) FiveM: it is a single executable; the first time it opens, it downloads the rest and asks for the GTA V folder
Write-Host 'Instalando FiveM...' -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $fd, "$fd\FiveM.app" | Out-Null
if ($ja -or (Baixar 'https://runtime.fivem.net/client/FiveM.exe' "$fd\FiveM.exe")) {
    $ws = New-Object -ComObject WScript.Shell
    foreach ($lnk in "$desk\FiveM.lnk", "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\FiveM.lnk") {
        $s = $ws.CreateShortcut($lnk); $s.TargetPath = "$fd\FiveM.exe"; $s.WorkingDirectory = $fd; $s.Save()
    }
    Write-Host '  FiveM pronto (atalho na Area de Trabalho).'
} else { Write-Host '  Nao consegui baixar o FiveM.' -ForegroundColor Yellow }
