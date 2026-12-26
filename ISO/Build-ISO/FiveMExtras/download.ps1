# FiveM OS - early downloads of the first login (a faster installation, by request).
# setup.ps1 opens this script hidden right at the start of the first login, while Windows is still preparing the desktop
# (in the VM that part takes more than 1 minute). Each installer used to be downloaded only when it was time to install
# it; now they are already there when their turn comes. It uses the curl.exe of Windows, 2 downloads at a time, in the
# order in which they will be used: Spotify Lite, FiveM, Google Chrome, Steam, Discord and Rockstar Games Launcher.
# - each file is downloaded as <name>.part and only gets its real name when it is complete (curl without errors and more
#   than 100 KB);
# - up to 3 tries per file, 10 seconds apart; if none works, it creates <name>.falhou and whoever uses the file
#   (setup.ps1, rockstar-fivem.ps1 and apps.ps1) downloads it the old way;
# - no internet: waits up to 90 seconds for it to show up; if it does not, gives up (each step still tries the old way);
# - it does not install anything: the installation is still one thing at a time, in the same order as before.
# What happened goes to baixar-log.txt, which apps.ps1 copies to FiveMExtras-log.txt.
param([string]$Pasta = (Join-Path $env:TEMP 'FiveMApps'))
$ErrorActionPreference = 'SilentlyContinue'
New-Item -ItemType Directory -Force -Path $Pasta | Out-Null
$log = Join-Path $Pasta 'baixar-log.txt'
function Log($t) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format 'HH:mm:ss')  $t" }

# in the order in which they will be used. Pular: if this file already exists, no download is needed (the PC restarted
# halfway, for example)
$lista = @(
    @{ Nome = 'Spotify-Lite.exe'; Url = 'https://github.com/TeamAntiLag/SpotifyLite/releases/download/v1.0.0/Spotify-Lite.exe'; Pular = 'C:\Windows\Setup\Scripts\Apps\Spotify-Lite.exe' },
    @{ Nome = 'FiveM.exe'; Url = 'https://runtime.fivem.net/client/FiveM.exe'; Pular = "$env:LOCALAPPDATA\FiveM\FiveM.exe" },
    @{ Nome = 'chrome.msi'; Url = 'https://dl.google.com/dl/chrome/install/googlechromestandaloneenterprise64.msi' },
    @{ Nome = 'SteamSetup.exe'; Url = 'https://cdn.cloudflare.steamstatic.com/client/installer/SteamSetup.exe' },
    @{ Nome = 'DiscordSetup.exe'; Url = 'https://discord.com/api/downloads/distributions/app/installers/latest?channel=stable&platform=win&arch=x64' },
    @{ Nome = 'Rockstar-Games-Launcher.exe'; Url = 'https://gamedownloads.rockstargames.com/public/installer/Rockstar-Games-Launcher.exe' }
)

$fila = @()
foreach ($i in $lista) {
    $f = Join-Path $Pasta $i.Nome
    Remove-Item -LiteralPath "$f.falhou", "$f.part", "$f.erro" -Force
    if ($i.Pular -and (Test-Path -LiteralPath $i.Pular)) { continue }
    if ((Test-Path -LiteralPath $f) -and (Get-Item -LiteralPath $f).Length -gt 100KB) { Log "$($i.Nome): ja estava baixado"; continue }
    $fila += [pscustomobject]@{ Nome = $i.Nome; Url = $i.Url; Arq = $f; Tentativa = 0; Proc = $null; Quando = [DateTime]::MinValue; Inicio = [DateTime]::MinValue; Fim = $false }
}

# gives up on a file: whoever uses it sees the .falhou and downloads it the old way
function Desistir($it, [string]$motivo) {
    Remove-Item -LiteralPath "$($it.Arq).part", "$($it.Arq).erro" -Force
    Set-Content -LiteralPath "$($it.Arq).falhou" -Value $motivo
    $it.Fim = $true
    Log "$($it.Nome): NAO baixou ($motivo); o passo dele baixa do jeito de antes"
}

if (-not $fila.Count) { Log 'nada para baixar'; exit }
$curl = "$env:SystemRoot\System32\curl.exe"
if (-not (Test-Path -LiteralPath $curl)) { foreach ($it in $fila) { Desistir $it 'o Windows nao tem o curl.exe' }; exit }

# internet: waits for the name github.com to answer (at most 90 seconds). No ping: some networks block it.
$relogio = [Diagnostics.Stopwatch]::StartNew()
$net = $false
while (-not $net -and $relogio.Elapsed.TotalSeconds -lt 90) {
    try { [void][Net.Dns]::GetHostAddresses('github.com'); $net = $true } catch { Start-Sleep 2 }
}
if (-not $net) { foreach ($it in $fila) { Desistir $it 'sem internet' }; exit }
if ($relogio.Elapsed.TotalSeconds -ge 3) { Log "internet: apareceu depois de $([int]$relogio.Elapsed.TotalSeconds) s" }

# the same "browser name" as the PowerShell download, which these sites already accepted before
$ua = "Mozilla/5.0 (Windows NT; Windows NT 10.0; $([Globalization.CultureInfo]::CurrentCulture.Name)) WindowsPowerShell/$($PSVersionTable.PSVersion)"
$max = 2                                    # downloads at the same time
$limite = (Get-Date).AddMinutes(30)         # at most 30 minutes for everything
while ($true) {
    $agora = Get-Date
    $ativos = 0
    foreach ($it in $fila) {
        if ($it.Fim -or -not $it.Proc) { continue }
        if (-not $it.Proc.HasExited) { $ativos++; continue }
        # a download finished: checks it and gives it the real name
        $cod = $it.Proc.ExitCode
        $it.Proc = $null
        $part = "$($it.Arq).part"
        $tam = [double](Get-Item -LiteralPath $part).Length
        if ($cod -eq 0 -and $tam -gt 100KB) {
            Move-Item -LiteralPath $part -Destination $it.Arq -Force
            if (Test-Path -LiteralPath $it.Arq) {
                $it.Fim = $true
                Log "$($it.Nome): ok ($([Math]::Round($tam / 1MB, 1)) MB em $([int]($agora - $it.Inicio).TotalSeconds) s)"
                continue
            }
        }
        $erro = ((Get-Content -LiteralPath "$($it.Arq).erro") -join ' ').Trim()
        Log "$($it.Nome): tentativa $($it.Tentativa) falhou (curl $cod; $([Math]::Round($tam / 1KB)) KB; $erro)"
        Remove-Item -LiteralPath $part, "$($it.Arq).erro" -Force
        if ($it.Tentativa -ge 3) { Desistir $it '3 tentativas'; continue }
        $it.Quando = $agora.AddSeconds(10)
    }
    # starts the next ones in the queue
    foreach ($it in $fila) {
        if ($it.Fim -or $it.Proc -or $ativos -ge $max -or $agora -lt $it.Quando) { continue }
        $it.Tentativa++
        $it.Inicio = $agora
        $linha = "-L -f -s -S --ssl-no-revoke --connect-timeout 20 --speed-limit 51200 --speed-time 60 --max-time 1800 -A `"$ua`" --stderr `"$($it.Arq).erro`" -o `"$($it.Arq).part`" `"$($it.Url)`""
        $p = $null
        try { $p = Start-Process -FilePath $curl -ArgumentList $linha -WindowStyle Hidden -PassThru -ErrorAction Stop } catch { }
        if ($p) {
            $null = $p.Handle   # without this, PowerShell 5.1 sometimes loses the exit code
            $it.Proc = $p
            $ativos++
        } else {
            Log "$($it.Nome): o curl.exe nao abriu (tentativa $($it.Tentativa))"
            if ($it.Tentativa -ge 3) { Desistir $it 'o curl.exe nao abriu' } else { $it.Quando = $agora.AddSeconds(10) }
        }
    }
    if (-not @($fila | Where-Object { -not $_.Fim }).Count) { break }
    if ($agora -gt $limite) {
        foreach ($it in $fila) {
            if ($it.Fim) { continue }
            if ($it.Proc) { Stop-Process -Id $it.Proc.Id -Force; $it.Proc.WaitForExit(5000) | Out-Null }
            Desistir $it 'passou de 30 minutos'
        }
        break
    }
    Start-Sleep -Milliseconds 300
}
Log "fim ($([int]$relogio.Elapsed.TotalSeconds) s)"
