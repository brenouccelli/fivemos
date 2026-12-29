# FiveM OS - automatic tasks of the first login (extras.cmd calls it, in part 8b). There used to be 6 separate
# PowerShells, one after the other, and each one takes about 3 seconds just to open in the VM; now there is only one (a
# faster installation, by request). It does the same as before:
# - the task "FiveM OS Limpeza" (created by extras.cmd) now also runs on battery;
# - creates the tasks "FiveM OS Inicializacao" (at each login), "FiveM OS Rede" and "FiveM OS USB" (at each boot), all
#   of them as SYSTEM and hidden; if PowerShell cannot create them, schtasks does, as before;
# - creates "FiveM OS Escolha", which opens the choice window on the first login after the installation, and "FiveM OS
#   RAM", which the right-click menu starts (by request);
# - creates "FiveM OS Timer", which keeps the 0.5 ms timer on from the boot (by request);
# - already runs USB now (as SYSTEM, through the task; extras.cmd waits for the result), startup.ps1 and network.ps1;
# - if Chrome was not installed (no internet), creates the task "FiveM OS Chrome", which tries again by itself
#   (chrome.ps1).
# The scripts were already copied to C:\Windows\FiveMApps by extras.cmd. What this prints goes to FiveMExtras-log.txt.
$ErrorActionPreference = 'SilentlyContinue'
$fmApps = "$env:SystemRoot\FiveMApps"

# Cleanup: on battery too (schtasks creates the task only for when the PC is plugged in)
try { Set-ScheduledTask -TaskName 'FiveM OS Limpeza' -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 30)) -ErrorAction Stop | Out-Null } catch { }

# a task as SYSTEM, hidden, that runs a script from C:\Windows\FiveMApps at each login or at each boot
function Criar-Tarefa([string]$nome, [string]$script, [bool]$login, [string]$texto) {
    $arg = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File $fmApps\$script"
    try {
        $gat = if ($login) { New-ScheduledTaskTrigger -AtLogOn } else { New-ScheduledTaskTrigger -AtStartup }
        Register-ScheduledTask -TaskName $nome -Action (New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arg) -Trigger $gat -Principal (New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)) -Force -ErrorAction Stop | Out-Null
    } catch { }
    $null = schtasks.exe /query /tn $nome 2>$null
    if ($LASTEXITCODE -ne 0) {
        $sc = if ($login) { 'onlogon' } else { 'onstart' }
        $null = schtasks.exe /create /tn $nome /sc $sc /ru SYSTEM /rl highest /tr "powershell.exe $arg" /f 2>$null
        $null = schtasks.exe /query /tn $nome 2>$null
    }
    if ($LASTEXITCODE -eq 0) { "${texto}: tarefa `"$nome`" criada" } else { "AVISO: a tarefa `"$nome`" nao foi criada" }
}

Criar-Tarefa 'FiveM OS Inicializacao' 'startup.ps1' $true 'Inicializacao'
Criar-Tarefa 'FiveM OS Rede' 'network.ps1' $false 'Rede'
Criar-Tarefa 'FiveM OS USB' 'usb.ps1' $false 'USB'

# Choice window (by request): opens 3 seconds after the login, when the PowerShell window of the first login is already gone
# (it used to wait 10 seconds and looked like a stray message), and at normal priority (4; the default of a task is 7, below normal, also on the disk), on the user's screen and already as administrator, to
# turn the services on without another prompt. It asks nothing before the installation ends, and deletes this task after
# the choice (choice.ps1).
$nome = 'FiveM OS Escolha'
try {
    $eu = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $gat = New-ScheduledTaskTrigger -AtLogOn -User $eu
    $gat.Delay = 'PT3S'
    Register-ScheduledTask -TaskName $nome -Action (New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\wscript.exe" -Argument "//B //Nologo $fmApps\quiet.vbs choice") -Trigger $gat -Principal (New-ScheduledTaskPrincipal -UserId $eu -LogonType Interactive -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -Priority 4 -ExecutionTimeLimit ([TimeSpan]::Zero)) -Force -ErrorAction Stop | Out-Null
    "Janela de escolha: tarefa `"$nome`" criada (abre no primeiro login depois da instalacao)"
} catch { "AVISO: a tarefa `"$nome`" nao foi criada: $($_.Exception.Message)" }

# "Limpar a RAM" of the right-click menu (by request): without a schedule, only the click starts it. Clearing the RAM
# needs system rights, so the script runs as SYSTEM, and the last line lets any user start this task (and only start it):
# no administrator prompt on each click.
$nome = 'FiveM OS RAM'
try {
    Register-ScheduledTask -TaskName $nome -Action (New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File $fmApps\clear-ram.ps1") -Principal (New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 1)) -Force -ErrorAction Stop | Out-Null
    $agenda = New-Object -ComObject Schedule.Service
    $agenda.Connect()
    $agenda.GetFolder('\').GetTask($nome).SetSecurityDescriptor('D:(A;;FA;;;BA)(A;;FA;;;SY)(A;;GRGX;;;AU)', 0)
    "Limpar a RAM: tarefa `"$nome`" criada"
} catch { "AVISO: a tarefa `"$nome`" nao foi criada: $($_.Exception.Message)" }

# "Limpar arquivos temporarios" of the right-click menu (by request), below "Limpar a RAM": cleanup.cmd temp, as SYSTEM.
# Only the click starts it, as in the RAM one. The menu itself comes from extras.cmd.
$nome = 'FiveM OS Temp'
try {
    Register-ScheduledTask -TaskName $nome -Action (New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\cmd.exe" -Argument "/c $fmApps\cleanup.cmd temp") -Principal (New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -Priority 4 -ExecutionTimeLimit (New-TimeSpan -Minutes 15)) -Force -ErrorAction Stop | Out-Null
    $agenda = New-Object -ComObject Schedule.Service
    $agenda.Connect()
    $agenda.GetFolder('\').GetTask($nome).SetSecurityDescriptor('D:(A;;FA;;;BA)(A;;FA;;;SY)(A;;GRGX;;;AU)', 0)
    # between 01ram and 02explorer
    $item = 'HKLM:\SOFTWARE\Classes\DesktopBackground\Shell\FivemOS\shell\01temp'
    New-Item -Path "$item\command" -Force -ErrorAction Stop | Out-Null
    Set-ItemProperty -Path $item -Name MUIVerb -Value "Limpar arquivos tempor$([char]0xE1)rios"
    Set-ItemProperty -Path $item -Name Icon -Value "$env:SystemRoot\System32\cleanmgr.exe,0"
    Set-Item -Path "$item\command" -Value "$env:SystemRoot\System32\wscript.exe //B //Nologo $fmApps\quiet.vbs temp"
    "Limpar arquivos temporarios: tarefa `"$nome`" e item do menu criados"
} catch { "AVISO: `"$nome`" nao foi criada: $($_.Exception.Message)" }

# The blue PowerShell window that flashed at each login (by request): the task of ajustes-fps.ps1 runs in the user's
# session, where "-WindowStyle Hidden" still shows the window for a moment. Through quiet.vbs it never shows up.
try {
    if (-not (Test-Path -LiteralPath "$fmApps\quiet.vbs") -or -not (Select-String -LiteralPath "$fmApps\quiet.vbs" -SimpleMatch 'Case "fps"' -Quiet)) { throw 'faltou o quiet.vbs novo' }
    Set-ScheduledTask -TaskName 'WindowsUltraLite-AjustesFPS' -Action (New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\wscript.exe" -Argument "//B //Nologo $fmApps\quiet.vbs fps") -ErrorAction Stop | Out-Null
    'Ajustes de FPS no login: sem janela'
} catch { "AVISO: os ajustes de FPS no login continuam com a janela: $($_.Exception.Message)" }

# 0.5 ms timer (by request; timer.c explains it): opens FivemOS-Timer.exe with Windows, and it stays open. No time limit:
# with the default one, Windows would close it after 3 days. On battery too, like the others. To turn it off: disable
# this task in Task Scheduler and restart.
$nome = 'FiveM OS Timer'
try {
    if (-not (Test-Path -LiteralPath "$fmApps\FivemOS-Timer.exe")) { throw 'faltou o FivemOS-Timer.exe' }
    Register-ScheduledTask -TaskName $nome -Action (New-ScheduledTaskAction -Execute "$fmApps\FivemOS-Timer.exe") -Trigger (New-ScheduledTaskTrigger -AtStartup) -Principal (New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew -ExecutionTimeLimit ([TimeSpan]::Zero)) -Force -ErrorAction Stop | Out-Null
    "Timer 0,5 ms: tarefa `"$nome`" criada"
} catch { "AVISO: a tarefa `"$nome`" nao foi criada: $($_.Exception.Message)" }

# Chrome (by request): if it was not installed now (no internet), the task "FiveM OS Chrome" tries again by itself at
# each boot and at each login (as SYSTEM, hidden), until it is installed; then it deletes itself. With Chrome installed,
# none of this is created. No short limit: it waits for the internet to come back (up to 3 days; then it starts over on
# the next boot).
if ((Test-Path "$env:ProgramFiles\Google\Chrome\Application\chrome.exe") -or (Test-Path "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe")) {
    'Chrome: instalado'
} else {
    $nome = 'FiveM OS Chrome'
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'chrome.ps1') -Destination "$fmApps\chrome.ps1" -Force
    $arg = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File $fmApps\chrome.ps1"
    try {
        $gat = @((New-ScheduledTaskTrigger -AtStartup), (New-ScheduledTaskTrigger -AtLogOn))
        $cfg = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Days 3)
        Register-ScheduledTask -TaskName $nome -Action (New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arg) -Trigger $gat -Principal (New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest) -Settings $cfg -Force -ErrorAction Stop | Out-Null
    } catch { }
    $null = schtasks.exe /query /tn $nome 2>$null
    if ($LASTEXITCODE -ne 0) {
        # schtasks only allows one trigger: at each login
        $null = schtasks.exe /create /tn $nome /sc onlogon /ru SYSTEM /rl highest /tr "powershell.exe $arg" /f 2>$null
        $null = schtasks.exe /query /tn $nome 2>$null
    }
    if ((Test-Path "$fmApps\chrome.ps1") -and $LASTEXITCODE -eq 0) { "Chrome: nao instalou agora (faltou internet?). Tarefa `"$nome`" criada: ele tenta de novo sozinho a cada boot e login, ate instalar (log: $fmApps\chrome-log.txt)" }
    else { "AVISO: o Chrome nao instalou e a tarefa `"$nome`" nao foi criada" }
}

# USB: already runs now, as SYSTEM (the keys of the devices belong to the system); it runs along with the rest of this
# script
Remove-Item -LiteralPath "$fmApps\usb-resumo.txt" -Force
$null = schtasks.exe /run /tn 'FiveM OS USB' 2>$null

# Steam, Discord, Spotify and Rockstar: already marked now, before the first real login
try { & "$fmApps\startup.ps1" *> $null } catch { }
# Network: already turned off now; the result goes to the log
try { & "$fmApps\network.ps1" -Resumo } catch { "AVISO: o network.ps1 parou: $($_.Exception.Message)" }
