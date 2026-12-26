# FiveM OS - downloads and installs Google Chrome, Steam, Discord and Rockstar Games Launcher (needs internet).
# Nothing is left opening with Windows. Discord and Rockstar have a time limit: if the installer hangs, it is closed and
# the rest goes on (the log shows what happened). The progress goes to the bar of setup.ps1 (38 to 84%).
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$tmp = Join-Path $env:TEMP 'FiveMApps'
New-Item -ItemType Directory -Force -Path $tmp | Out-Null

# progress for the 0 to 100% bar of setup.ps1
function Progresso([int]$n, [string]$t) { try { [IO.File]::WriteAllText("$env:SystemRoot\FiveMOS-progresso.txt", "$n $t") } catch { } }

# Early download: setup.ps1 opens download.ps1 right at the start of the first login, and it downloads all the
# installers in advance, to this same folder. This waits for the file to arrive (while download.ps1 is still running)
# and returns its path, or nothing. The bar shows how many MB have arrived.
function Adiantado($arq, $n, $txt) {
    $f = Join-Path $tmp $arq
    while (-not (Test-Path $f) -and -not (Test-Path "$f.falhou")) {
        # is download.ps1 still running? (setup.ps1 wrote down the number of its process)
        $vivo = $false
        try {
            $bp = [Diagnostics.Process]::GetProcessById([int][IO.File]::ReadAllText((Join-Path $tmp 'baixando.pid')))
            $vivo = -not $bp.HasExited -and $bp.ProcessName -eq 'powershell'
        } catch { }
        if (-not $vivo) { break }
        $mb = [Math]::Floor([double](Get-Item "$f.part" -ErrorAction SilentlyContinue).Length / 1MB)
        Progresso $n "$txt $mb MB"
        Start-Sleep -Milliseconds 500
    }
    if ((Test-Path $f) -and (Get-Item $f).Length -gt 100KB) { return $f }
    return $null
}

# Returns only the path of the downloaded file (or nothing). The notices about each try go straight to the log: they
# used to come out together with the path, and a failed try spoiled the path of the next ones.
# First it uses the early download. Only if that failed does it wait for the internet (just once) and download here, as
# before.
$net = $null
function Baixar($url, $arq, $n, $txt) {
    $f = Adiantado $arq $n $txt
    if ($f) { [Console]::Out.WriteLine('  (veio no download adiantado)'); return $f }
    if ($null -eq $script:net) {
        Progresso $n 'Esperando a internet...'
        $script:net = $false
        for ($i = 0; $i -lt 24 -and -not $script:net; $i++) { $script:net = Test-Connection 1.1.1.1 -Count 1 -Quiet; if (-not $script:net) { Start-Sleep 5 } }
        if (-not $script:net) { [Console]::Out.WriteLine('  Sem internet: o que nao veio no download adiantado fica de fora.') }
        Progresso $n $txt
    }
    if (-not $script:net) { return $null }
    $dest = Join-Path $tmp $arq
    for ($i = 1; $i -le 3; $i++) {
        try {
            Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -TimeoutSec 600 -ErrorAction Stop
            if ((Test-Path $dest) -and (Get-Item $dest).Length -gt 100KB) { return $dest }
        } catch { [Console]::Out.WriteLine("  tentativa $i falhou: $($_.Exception.Message)") }
        Start-Sleep 10
    }
    return $null
}

# Waits only for the installer (not for the program it opens at the end), with a time limit
function Instalar($exe, $argumentos, $minutos) {
    $p = Start-Process $exe -ArgumentList $argumentos -PassThru
    $null = $p.Handle
    if ($p.WaitForExit($minutos * 60000)) { return "terminou (codigo $($p.ExitCode))" }
    Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
    return "passou de $minutos minutos e foi fechado"
}

# Windows: minimizes the visible windows of a list of processes (used for Discord)
try {
Add-Type -ErrorAction Stop -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;

public static class JanelasApps {
    delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc cb, IntPtr l);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] static extern bool ShowWindowAsync(IntPtr h, int cmd);
    public static int Minimizar(int[] pids) {
        List<uint> alvo = new List<uint>();
        foreach (int p in pids) alvo.Add((uint)p);
        int n = 0;
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            uint pid;
            GetWindowThreadProcessId(h, out pid);
            if (alvo.Contains(pid) && IsWindowVisible(h) && !IsIconic(h)) { ShowWindowAsync(h, 6); n++; }   // 6 = SW_MINIMIZE
            return true;
        }, IntPtr.Zero);
        return n;
    }
}
'@
} catch { Write-Output "  (o minimizador de janelas nao carregou: $($_.Exception.Message))" }

# Discord: the silent mode (-s) installs the files but does not register Discord in installer.db, and then it gives "A
# fatal Javascript error occured (InconsistentInstallerState)" when it opens (the error in the VM). That is why the
# installer runs in normal mode, as a regular user (without admin, through a scheduled task): it installs and opens
# Discord, which finishes the first run by itself.
# In build -6 it opened full screen, asked for the "Discord System Helper" (administrator prompt) and the script waited
# until you closed Discord. Since build -7 (by request):
#  - the windows of the installer and of Discord are minimized as soon as they show up;
#  - the administrator prompt is declined by itself: only during Discord, it shows up on the normal screen (and not on
#    the dark UAC screen), where the script can close it (closing = declining). Then it goes back to normal;
#  - Discord is closed by itself 5 seconds after it finishes the first run (it used to be 10).
# In build -7 Discord did not show up in Apps & features: the script closed everything 10 seconds after the first run
# started, and the installer, which was still creating the shortcuts and the entry in Apps & features, was closed along
# with it. Now there are two stages:
#  1) installation: waits for the installer (DiscordSetup.exe and its Update.exe, in SquirrelTemp) to finish by itself.
#     It is never closed before 10 minutes;
#  2) first run: with the entry in Apps & features (or the shortcut in Start) already created, waits for installer.db to
#     leave the app-* folder or for the login window to open, plus 5 seconds, and closes Discord. Limit: 4 minutes. If
#     the first run does not finish, it finishes by itself when you open Discord.
function AppDiscord($dir) {
    Get-ChildItem $dir -Directory -Filter 'app-*' -ErrorAction SilentlyContinue |
        Where-Object { Test-Path (Join-Path $_.FullName 'Discord.exe') } |
        Sort-Object { try { [version]$_.Name.Substring(4) } catch { [version]'0.0' } } -Descending | Select-Object -First 1
}
function InstalarDiscord($setup) {
    $dir = Join-Path $env:LOCALAPPDATA 'Discord'
    $arp = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Discord'
    $atalho = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Discord Inc\Discord.lnk'
    $tarefa = 'FiveM OS - Discord'
    $como = 'como usuario comum'
    $uac = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
    $runOnce = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce'
    $telaSegura = (Get-ItemProperty $uac -ErrorAction SilentlyContinue).PromptOnSecureDesktop
    # if something interrupts the script halfway, the next login puts UAC back on the dark screen
    Set-ItemProperty $runOnce -Name 'FiveMOS-UAC' -Value 'reg.exe add HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System /v PromptOnSecureDesktop /t REG_DWORD /d 1 /f' -ErrorAction SilentlyContinue
    Set-ItemProperty $uac -Name PromptOnSecureDesktop -Value 0 -Type DWord -ErrorAction SilentlyContinue
    try { [Diagnostics.Process]::EnterDebugMode() } catch { }   # to be able to close the prompt (it runs as SYSTEM)
    $conta = @{ recusados = 0 }
    # only closes the prompt if it is on the normal screen (with UAC on the dark screen it does nothing: then it is up
    # to you)
    $recusar = {
        if ((Get-ItemProperty $uac -ErrorAction SilentlyContinue).PromptOnSecureDesktop -ne 0) { return }
        foreach ($c in @(Get-Process consent -ErrorAction SilentlyContinue)) {
            Stop-Process -Id $c.Id -Force -ErrorAction SilentlyContinue
            if (Get-Process -Id $c.Id -ErrorAction SilentlyContinue) { taskkill.exe /f /pid $c.Id 2>&1 | Out-Null }
            $conta.recusados++
        }
    }
    # (Update.exe is the one from Discord or from its installation, in SquirrelTemp; the ones from other programs are
    # left alone)
    $doDiscord = { @(Get-Process Discord, DiscordSetup, Update -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'Update' -or $_.Path -like "$dir\*" -or $_.Path -like "$env:LOCALAPPDATA\SquirrelTemp\*" }) }
    # the installer: DiscordSetup.exe and the Update.exe that it runs in SquirrelTemp (the one that creates the entry in
    # Apps & features)
    $ehInstalador = { param($p) $p.Name -eq 'DiscordSetup' -or ($p.Name -eq 'Update' -and $p.Path -like "$env:LOCALAPPDATA\SquirrelTemp\*") }
    $instalado = $null; $viuInstalador = $false; $pronto = $null; $parou = $false; $estourou = ''; $minimizadas = 0
    try {
        try {
            $acao = New-ScheduledTaskAction -Execute $setup
            $quem = New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
            $cfg = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 30)
            Register-ScheduledTask -TaskName $tarefa -Action $acao -Principal $quem -Settings $cfg -Force -ErrorAction Stop | Out-Null
            Start-ScheduledTask -TaskName $tarefa -ErrorAction Stop
        } catch {
            $como = "como administrador (a tarefa agendada falhou: $($_.Exception.Message))"
            Start-Process $setup
        }
        $inicio = Get-Date; $vivo = $inicio
        while ($true) {
            Start-Sleep -Milliseconds 300
            & $recusar
            $procs = & $doDiscord
            $pids = @($procs | ForEach-Object { $_.Id })
            if ($pids.Count -and ('JanelasApps' -as [type])) { try { $minimizadas += [JanelasApps]::Minimizar([int[]]$pids) } catch { } }
            $agora = Get-Date
            if (-not $instalado) {
                # 1) installation: only ends when the installer closes by itself (if it does not even show up within 30
                #    s, goes on)
                if (@($procs | Where-Object { & $ehInstalador $_ }).Count) { $viuInstalador = $true }
                elseif ($viuInstalador -or ($agora - $inicio).TotalSeconds -ge 30) {
                    $instalado = $agora; $vivo = $agora
                    Progresso 63 'Discord: primeira execucao (fica minimizado, nao precisa mexer)...'
                    continue
                }
                if (($agora - $inicio).TotalMinutes -ge 10) { $estourou = 'a instalacao passou de 10 minutos'; break }
                continue
            }
            # 2) first run
            if ($pids.Count) { $vivo = $agora }
            if ($pronto) { if (($agora - $pronto).TotalSeconds -ge 5) { break } else { continue } }
            if (($agora - $vivo).TotalSeconds -ge 20) { $parou = $true; break }   # nothing from Discord running for 20 s
            if (($agora - $instalado).TotalMinutes -ge 4) { $estourou = 'a primeira execucao passou de 4 minutos'; break }
            if (-not ((Test-Path $arp) -or (Test-Path $atalho))) { continue }
            $app = AppDiscord $dir
            if (-not $app) { continue }
            $movido = (Test-Path (Join-Path $dir 'installer.db')) -and -not (Test-Path (Join-Path $app.FullName 'installer.db'))
            $login = @(Get-Process Discord -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -eq 'Discord' }).Count -gt 0
            if ($movido -or $login) { $pronto = $agora }
        }
    } finally {
        & $doDiscord | Stop-Process -Force -ErrorAction SilentlyContinue
        # a prompt that Discord asked for right before it was closed is declined too
        for ($i = 0; $i -lt 10; $i++) { Start-Sleep -Milliseconds 300; & $recusar }
        Stop-ScheduledTask -TaskName $tarefa -ErrorAction SilentlyContinue
        Unregister-ScheduledTask -TaskName $tarefa -Confirm:$false -ErrorAction SilentlyContinue
        if ($null -eq $telaSegura) { Remove-ItemProperty $uac -Name PromptOnSecureDesktop -ErrorAction SilentlyContinue }
        else { Set-ItemProperty $uac -Name PromptOnSecureDesktop -Value $telaSegura -Type DWord -ErrorAction SilentlyContinue }
        Remove-ItemProperty $runOnce -Name 'FiveMOS-UAC' -ErrorAction SilentlyContinue
    }
    $app = AppDiscord $dir
    $extra = "janelas minimizadas: $minimizadas, avisos de administrador recusados: $($conta.recusados)"
    $lista = if (Test-Path $arp) { 'aparece em Apps & features' } else { 'NAO aparece em Apps & features' }
    if (-not $app) { return "AVISO: o Discord NAO instalou ($(if ($estourou) { "$estourou; " })$como; $extra)" }
    if ($pronto) { return "pronto ($($app.Name), $lista, instalado $como; $extra)" }
    if (-not $instalado) { return "AVISO: a instalacao do Discord ($($app.Name), $lista) passou de 10 minutos e foi fechada ($como; $extra). Se ele nao abrir, instale de novo pelo discord.com." }
    $porque = if ($estourou) { $estourou } elseif ($parou) { 'ele fechou antes' } else { 'parou de esperar' }
    return "AVISO: o Discord ($($app.Name), $lista) nao terminou a primeira execucao ($porque; $como; $extra). Ela termina quando voce abrir o Discord."
}

Write-Output 'Google Chrome...'
Progresso 40 'Baixando o Google Chrome...'
$f = Baixar 'https://dl.google.com/dl/chrome/install/googlechromestandaloneenterprise64.msi' 'chrome.msi' 40 'Baixando o Google Chrome...'
if ($f) {
    Progresso 44 'Instalando o Google Chrome...'
    Start-Process msiexec.exe -ArgumentList "/i `"$f`" /qn /norestart" -Wait
    # Chrome becomes the default browser right here (it used to be only at 92%, in extras.cmd, which does it again).
    # Until then Windows still sent the links to Edge, which no longer exists: a link opened in the middle of the
    # installation (in the first run of Discord) gave the "Restrictions" notice, with the error sound.
    $fta = Join-Path $PSScriptRoot 'SetUserFTA.exe'
    if ((Test-Path "$env:ProgramFiles\Google\Chrome\Application\chrome.exe") -and (Test-Path $fta)) {
        foreach ($e in 'http', 'https', '.htm', '.html', '.pdf') { & $fta $e ChromeHTML | Out-Null }
        Write-Output '  Chrome: ja e o navegador padrao (links abertos durante a instalacao vao para ele)'
    }
}
else { Write-Output '  AVISO: nao consegui baixar o Google Chrome agora (ele tenta de novo depois: veja "Chrome:" mais abaixo neste log).' }

Write-Output 'Steam...'
Progresso 48 'Baixando a Steam...'
$f = Baixar 'https://cdn.cloudflare.steamstatic.com/client/installer/SteamSetup.exe' 'SteamSetup.exe' 48 'Baixando a Steam...'
if ($f) { Progresso 50 'Instalando a Steam...'; Start-Process $f -ArgumentList '/S' -Wait }
else { Write-Output '  AVISO: nao consegui baixar a Steam.' }

# the Steam installer may open it by itself: closes it and takes it out of the Windows startup
Get-Process Steam, steamwebhelper -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Remove-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'Steam' -ErrorAction SilentlyContinue

Write-Output 'Discord...'
Progresso 53 'Baixando o Discord...'
$f = Baixar 'https://discord.com/api/downloads/distributions/app/installers/latest?channel=stable&platform=win&arch=x64' 'DiscordSetup.exe' 53 'Baixando o Discord...'
if ($f) {
    Progresso 57 'Instalando o Discord (fica minimizado, nao precisa mexer)...'
    Write-Output "  Discord: $(InstalarDiscord $f)"
    Remove-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'Discord' -ErrorAction SilentlyContinue
} else { Write-Output '  AVISO: nao consegui baixar o Discord.' }

# Rockstar Games Launcher: "/s /f" is the official silent mode (release notes of version 1.0.105.2705 of the launcher)
Write-Output 'Rockstar Games Launcher...'
Progresso 70 'Baixando o Rockstar Games Launcher...'
$f = Baixar 'https://gamedownloads.rockstargames.com/public/installer/Rockstar-Games-Launcher.exe' 'Rockstar-Games-Launcher.exe' 70 'Baixando o Rockstar Games Launcher...'
if ($f) {
    Progresso 76 'Instalando o Rockstar Games Launcher...'
    Write-Output "  instalador: $(Instalar $f '/s /f' 10)"
    # if the launcher opens by itself at the end, closes it (it asks for a login and would stay open). In the VM it did
    # not open by itself: now it checks for 2 seconds (it always used to wait 5)
    for ($i = 0; $i -lt 4; $i++) {
        Start-Sleep -Milliseconds 500
        Get-Process Launcher, LauncherPatcher, SocialClubHelper -ErrorAction SilentlyContinue |
            Where-Object { $_.Path -like '*\Rockstar Games\*' } | Stop-Process -Force -ErrorAction SilentlyContinue
    }
    if (Test-Path "$env:ProgramFiles\Rockstar Games\Launcher\Launcher.exe") { Write-Output '  Rockstar Games Launcher: pronto' }
    else { Write-Output '  AVISO: o Rockstar Games Launcher NAO instalou (instale pelo site da Rockstar e me avise).' }
} else { Write-Output '  AVISO: nao consegui baixar o Rockstar Games Launcher.' }

# what the early download (download.ps1) did, for this log
$bl = Join-Path $tmp 'baixar-log.txt'
if (Test-Path $bl) { Write-Output 'Downloads adiantados:'; Get-Content $bl | ForEach-Object { "  $_" } }
Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
Progresso 84 'Programas instalados.'
Write-Output 'Apps: fim.'
