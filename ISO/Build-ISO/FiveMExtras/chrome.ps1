# FiveM OS - Chrome tries again (by request). If there was no internet on the first boot and Google Chrome was not
# installed, tasks.ps1 creates the task "FiveM OS Chrome" (as SYSTEM, hidden), which runs this script at each boot and
# at each login. It waits for the internet to come back, downloads Chrome from Google's site and installs it without a
# window. Then it turns off Google Updater and Platform Experience Helper (the same thing the task "FiveM OS Limpeza"
# does on every boot, because the Chrome installer turns both on) and deletes the task and itself. With Chrome
# installed, nothing runs anymore. Chrome is already the default browser since the first boot (extras.cmd sets it even
# before it exists): links start opening in it as soon as it is installed.
# Log: C:\Windows\FiveMApps\chrome-log.txt
$ErrorActionPreference = 'SilentlyContinue'
$ProgressPreference = 'SilentlyContinue'
$fmApps = "$env:SystemRoot\FiveMApps"
$tarefa = 'FiveM OS Chrome'
$log = Join-Path $fmApps 'chrome-log.txt'
$pasta = Join-Path $fmApps 'ChromeTemp'   # outside the Windows Temp folder, which the task "FiveM OS Limpeza" empties on boot
$msi = Join-Path $pasta 'chrome.msi'
$url = 'https://dl.google.com/dl/chrome/install/googlechromestandaloneenterprise64.msi'

function Log([string]$t) { try { Add-Content -LiteralPath $log -Value "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $t" -Encoding ASCII } catch { } }
function TemChrome { (Test-Path "$env:ProgramFiles\Google\Chrome\Application\chrome.exe") -or (Test-Path "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe") }
function Fim([string]$t) {
    Log $t
    $lp = Join-Path $fmApps 'cleanup.cmd'
    if (Test-Path -LiteralPath $lp) {
        & cmd.exe /c $lp google | Out-Null
        Log 'Google Updater e Platform Experience Helper: desligados de novo'
    }
    Remove-Item -LiteralPath $pasta -Recurse -Force
    Unregister-ScheduledTask -TaskName $tarefa -Confirm:$false
    $null = schtasks.exe /query /tn $tarefa 2>$null
    if ($LASTEXITCODE -eq 0) { $null = schtasks.exe /delete /tn $tarefa /f 2>$null }
    Log "tarefa `"$tarefa`" apagada (nao precisa mais)"
    Remove-Item -LiteralPath $PSCommandPath -Force
    exit
}

if (TemChrome) { Fim 'o Chrome ja estava instalado' }
Log 'comecou: o Chrome nao esta instalado'
New-Item -ItemType Directory -Force -Path $pasta | Out-Null
$curl = Join-Path $env:SystemRoot 'System32\curl.exe'
$esperando = $false
$falhas = 0
while ($true) {
    if (TemChrome) { Fim 'o Chrome apareceu (instalado por fora)' }
    # internet: does the download address answer?
    $net = $false
    try { $net = @([Net.Dns]::GetHostAddresses('dl.google.com')).Count -gt 0 } catch { }
    if (-not $net) {
        if (-not $esperando) { Log 'sem internet: esperando ela voltar (confere a cada 20 segundos)'; $esperando = $true }
        Start-Sleep 20
        continue
    }
    if ($esperando) { Log 'a internet voltou'; $esperando = $false }
    Remove-Item -LiteralPath $msi, "$msi.part" -Force
    $relogio = [Diagnostics.Stopwatch]::StartNew()
    $cod = -1
    if (Test-Path -LiteralPath $curl) {
        # the same way as the early download (download.ps1): below 50 KB/s for 60 s, it gives up and tries again
        $p = Start-Process $curl -WindowStyle Hidden -PassThru -Wait -ArgumentList "-L -f -s -S --ssl-no-revoke --connect-timeout 20 --speed-limit 51200 --speed-time 60 --max-time 1800 -o `"$msi.part`" `"$url`""
        if ($p) { $cod = $p.ExitCode }
    } else {
        try { Invoke-WebRequest -Uri $url -OutFile "$msi.part" -UseBasicParsing -TimeoutSec 1800 -ErrorAction Stop; $cod = 0 } catch { }
    }
    $tam = [double](Get-Item -LiteralPath "$msi.part").Length
    if ($cod -eq 0 -and $tam -gt 1MB) {
        Move-Item -LiteralPath "$msi.part" -Destination $msi -Force
        Log ('baixado ({0:N0} MB em {1} s)' -f ($tam / 1MB), [int]$relogio.Elapsed.TotalSeconds)
        $i = Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart" -Wait -PassThru
        $ic = if ($i) { $i.ExitCode } else { '?' }
        if (TemChrome) { Fim "instalado (codigo do instalador: $ic)" }
        Log "AVISO: o instalador terminou (codigo $ic) e o Chrome nao apareceu; tenta de novo"
    } else {
        Log ('AVISO: o download falhou (codigo do curl: {0}; {1:N0} KB); tenta de novo' -f $cod, ($tam / 1KB))
    }
    $falhas++
    Start-Sleep ([Math]::Min(300, 30 * $falhas))   # 30 s, 60 s, 90 s... at most 5 minutes between the tries
}
