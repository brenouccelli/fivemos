# FiveM OS - automatic tasks of the first login (extras.cmd calls it, in part 8b). There used to be 6 separate
# PowerShells, one after the other, and each one takes about 3 seconds just to open in the VM; now there is only one (a
# faster installation, by request). It does the same as before:
# - the task "FiveM OS Limpeza" (created by extras.cmd) now also runs on battery;
# - creates the tasks "FiveM OS Inicializacao" (at each login), "FiveM OS Rede" and "FiveM OS USB" (at each boot), all
#   of them as SYSTEM and hidden; if PowerShell cannot create them, schtasks does, as before;
# - creates "FiveM OS Escolha", which opens the choice window on the first login after the installation, and "FiveM OS
#   RAM" and "FiveM OS Temp", which the right-click menu starts (by request);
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

# Choice window (by request): opens 10 seconds after the login, on the user's screen and already as administrator, to
# turn the services on without another prompt. It asks nothing before the installation ends, and deletes this task after
# the choice (choice.ps1).
$nome = 'FiveM OS Escolha'
try {
    $eu = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    $gat = New-ScheduledTaskTrigger -AtLogOn -User $eu
    $gat.Delay = 'PT10S'
    Register-ScheduledTask -TaskName $nome -Action (New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\wscript.exe" -Argument "//B //Nologo $fmApps\quiet.vbs choice") -Trigger $gat -Principal (New-ScheduledTaskPrincipal -UserId $eu -LogonType Interactive -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)) -Force -ErrorAction Stop | Out-Null
    "Janela de escolha: tarefa `"$nome`" criada (abre no primeiro login depois da instalacao)"
} catch { "AVISO: a tarefa `"$nome`" nao foi criada: $($_.Exception.Message)" }

# The two items of the right-click menu that need system rights (by request): without a schedule, only the click starts
# them. They run as SYSTEM, and the last line lets any user start the task (and only start it): no administrator prompt
# on each click.
function Criar-Clique([string]$nome, [string]$programa, [string]$arg, [int]$minutos, [string]$texto) {
    try {
        Register-ScheduledTask -TaskName $nome -Action (New-ScheduledTaskAction -Execute $programa -Argument $arg) -Principal (New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest) -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes $minutos)) -Force -ErrorAction Stop | Out-Null
        $agenda = New-Object -ComObject Schedule.Service
        $agenda.Connect()
        $agenda.GetFolder('\').GetTask($nome).SetSecurityDescriptor('D:(A;;FA;;;BA)(A;;FA;;;SY)(A;;GRGX;;;AU)', 0)
        "${texto}: tarefa `"$nome`" criada"
    } catch { "AVISO: a tarefa `"$nome`" nao foi criada: $($_.Exception.Message)" }
}
Criar-Clique 'FiveM OS RAM' 'powershell.exe' "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File $fmApps\clear-ram.ps1" 1 'Limpar a RAM'
Criar-Clique 'FiveM OS Temp' 'cmd.exe' "/c $fmApps\cleanup.cmd temp" 10 'Deletar arquivos temporarios'
# The name of the second one in the menu has an accent, and extras.cmd, which creates the rest of the menu, is a file
# without accents: it is written here.
$item = 'HKLM:\SOFTWARE\Classes\DesktopBackground\Shell\FivemOS\shell\02temp'
$null = New-Item -Path $item -Force
Set-ItemProperty -Path $item -Name MUIVerb -Value "Deletar arquivos tempor$([char]0xE1)rios"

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
