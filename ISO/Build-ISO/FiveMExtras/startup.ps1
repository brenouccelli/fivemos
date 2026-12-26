# FiveM OS - Steam, Discord, Spotify and Rockstar Games Launcher do NOT open by themselves with Windows (by request).
# Runs at each login, through the task "FiveM OS Inicializacao" (as SYSTEM, hidden), and once on the first login.
# They still open normally when you click them. For each logged-in user and for the PC:
#  - removes their startup entry (Run of the user and of the PC, 64 and 32 bits, and a shortcut in the Startup folder);
#  - marks them as "Disabled" in the Startup tab of Task Manager. This way Windows does not open any of them even if the
#    app puts itself back while it is being used (Steam, Discord and Spotify do that when their "open with Windows"
#    option is on).
# Log: C:\Windows\FiveMApps\inicializacao-log.txt (only when something is removed).
$ErrorActionPreference = 'SilentlyContinue'
$log = "$env:SystemRoot\FiveMApps\inicializacao-log.txt"
function Log($t) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')  $t" }
if ((Test-Path -LiteralPath $log) -and (Get-Item -LiteralPath $log).Length -gt 100KB) { Remove-Item -LiteralPath $log -Force }

# the names they use at startup, and the program (it also catches them if the name changes)
$nomes = @('Steam', 'Discord', 'Spotify', 'Spotify Web Helper', 'Rockstar Games Launcher')
$programas = '\\steam\.exe|\\Discord\\Update\.exe|\\Discord\.exe|\\Spotify\.exe|\\SpotifyWebHelper\.exe|\\Rockstar Games\\Launcher\\'
# "Disabled" in Task Manager: 03 00 00 00 and the date when it was disabled
$desabilitado = [byte[]](@(3, 0, 0, 0) + [BitConverter]::GetBytes([DateTime]::Now.ToFileTime()))

function Desabilitar($raiz, [string]$aprovado, [string[]]$lista) {
    $k = $null
    try { $k = $raiz.CreateSubKey($aprovado) } catch { }
    if (-not $k) { return }
    try {
        foreach ($n in @($lista | Select-Object -Unique)) {
            $v = $k.GetValue($n)
            # even number in the first byte = "Enabled": changes it. Odd = already "Disabled": leaves it as it is.
            if (-not ($v -is [byte[]]) -or $v.Length -lt 4 -or ($v[0] % 2) -eq 0) {
                $k.SetValue($n, $desabilitado, [Microsoft.Win32.RegistryValueKind]::Binary)
            }
        }
    } finally { $k.Close() }
}

function LimparRun($raiz, [string]$run, [string]$aprovado, [string]$onde) {
    $tirados = @()
    $k = $null
    try { $k = $raiz.OpenSubKey($run, $true) } catch { }
    if ($k) {
        try {
            foreach ($n in @($k.GetValueNames())) {
                if (-not $n) { continue }
                $d = [string]$k.GetValue($n, '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
                if ($nomes -contains $n -or $d -match $programas) {
                    try { $k.DeleteValue($n, $false); $tirados += $n; Log "${onde}: tirado da inicializacao '$n' ($d)" }
                    catch { Log "AVISO ${onde}: nao deu para tirar '$n': $($_.Exception.Message)" }
                }
            }
        } finally { $k.Close() }
    }
    Desabilitar $raiz $aprovado (@($nomes) + $tirados)
}

$cv = 'Software\Microsoft\Windows\CurrentVersion'
# each logged-in user (the HKEY_CURRENT_USER of each one)
$hku = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::Users, [Microsoft.Win32.RegistryView]::Registry64)
foreach ($sid in @($hku.GetSubKeyNames() | Where-Object { $_ -match '^S-1-5-21-[\d-]+$' })) {
    LimparRun $hku "$sid\$cv\Run" "$sid\$cv\Explorer\StartupApproved\Run" "usuario $sid"
}
# the whole PC (HKEY_LOCAL_MACHINE), 64 and 32 bits
$hklm = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryView]::Registry64)
LimparRun $hklm "$cv\Run" "$cv\Explorer\StartupApproved\Run" 'PC'
LimparRun $hklm "Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run" "$cv\Explorer\StartupApproved\Run32" 'PC (32 bits)'

# shortcuts in the Startup folder (the one for everybody and the one of each user)
$pastas = @("$env:ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp")
foreach ($u in @(Get-ChildItem -LiteralPath "$env:SystemDrive\Users" -Directory -Force)) {
    $pastas += Join-Path $u.FullName 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup'
}
$sh = $null
try { $sh = New-Object -ComObject WScript.Shell } catch { }
foreach ($pasta in $pastas) {
    foreach ($a in @(Get-ChildItem -LiteralPath $pasta -Filter '*.lnk' -File -Force)) {
        $alvo = ''
        if ($sh) { try { $alvo = [string]$sh.CreateShortcut($a.FullName).TargetPath } catch { } }
        if ($nomes -contains $a.BaseName -or $alvo -match $programas) {
            try { Remove-Item -LiteralPath $a.FullName -Force -ErrorAction Stop; Log "pasta Inicializar: apagado '$($a.FullName)' ($alvo)" }
            catch { Log "AVISO pasta Inicializar: nao deu para apagar '$($a.FullName)': $($_.Exception.Message)" }
        }
    }
}
