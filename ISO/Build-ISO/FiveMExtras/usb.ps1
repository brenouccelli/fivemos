# FIVEM OS - USB without power saving (by request; same as LEET)
# What the ISO already did: "Allow the computer to turn off this device to save power" unchecked on every USB device at
# each login (ajustes-fps.ps1) and USB selective suspend off in the power plan (entrada.ps1).
# What this script does (the part of LEET that was missing), only on USB devices (keyboard, mouse, hubs, headset...) and
# on the USB controllers:
# - the power saving values of each one in the registry (EnhancedPowerManagementEnabled, AllowIdleIrpInD3,
#   SelectiveSuspendEnabled, IdleInWorkingState, D3ColdSupported and similar ones) set to 0, only where the driver
#   created them;
# - "Allow the computer to turn off this device to save power" of the USB controllers unchecked.
# Left out: "wake the PC with the keyboard or mouse" (WaitWakeEnabled and WakeEnabled in LEET). It is not power saving,
# and without it the keyboard and the mouse stop waking the PC from sleep.
# Runs on every boot, as SYSTEM (task "FiveM OS USB"): a new USB device, or the same one on a different port, comes with
# power saving on. What changes in the registry takes effect from the next boot on.
# Log: C:\Windows\FiveMApps\usb-log.txt (only when something changes). Result of the last boot: usb-resumo.txt
$ErrorActionPreference = 'SilentlyContinue'
$pasta = "$env:SystemRoot\FiveMApps"
$log = "$pasta\usb-log.txt"
function Log($t) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')  $t" }
if ((Test-Path -LiteralPath $log) -and (Get-Item -LiteralPath $log).Length -gt 100KB) { Remove-Item -LiteralPath $log -Force }
$hklm = [Microsoft.Win32.Registry]::LocalMachine
$nomes = @('EnhancedPowerManagementEnabled', 'AllowIdleIrpInD3', 'EnableSelectiveSuspend', 'DeviceSelectiveSuspended',
           'SelectiveSuspendEnabled', 'SelectiveSuspendOn', 'D3ColdSupported', 'WdfDirectedPowerTransitionEnable',
           'EnableIdlePowerManagement', 'IdleInWorkingState')
$usbGuid = '{36fc9e60-c465-11cf-8056-444553540000}'   # class "Universal Serial Bus controllers"
$classes = 'SYSTEM\CurrentControlSet\Control\Class'
$avisos = 0; $mudados = 0; $aparelhos = 0; $desmarcados = 0
$controladores = @()

# the value exists and is not 0 (DWORD, QWORD, binary or text)
function Test-Ligado($k, $nome) {
    $v = $k.GetValue($nome, $null)
    if ($null -eq $v) { return $false }
    switch ([string]$k.GetValueKind($nome)) {
        'DWord'  { return ([long]$v -ne 0) }
        'QWord'  { return ([long]$v -ne 0) }
        'Binary' { return [bool](@($v | Where-Object { $_ -ne 0 }).Count) }
        'String' { return ($v -ne '0') }
    }
    return $false
}

# sets it to 0 without changing the type of the value
function Set-Zero($k, $nome) {
    $v = $k.GetValue($nome, $null)
    switch ([string]$k.GetValueKind($nome)) {
        'DWord'  { $k.SetValue($nome, 0, [Microsoft.Win32.RegistryValueKind]::DWord) }
        'QWord'  { $k.SetValue($nome, [long]0, [Microsoft.Win32.RegistryValueKind]::QWord) }
        'Binary' { $k.SetValue($nome, (New-Object byte[] $v.Length), [Microsoft.Win32.RegistryValueKind]::Binary) }
        'String' { $k.SetValue($nome, '0', [Microsoft.Win32.RegistryValueKind]::String) }
    }
}

# sets the values of the list to zero in this key and in the ones below (WDF, StorPort...), down to $nivel keys below
function Clear-Economia($caminho, $lista, $nivel) {
    $k = $null
    try {
        $k = $hklm.OpenSubKey($caminho)
        if (-not $k) { return }
        $falta = @($lista | Where-Object { Test-Ligado $k $_ })
        if ($falta.Count) {
            $w = $hklm.OpenSubKey($caminho, $true)
            try { foreach ($n in $falta) { Set-Zero $w $n } } finally { $w.Close() }
            $script:mudados += $falta.Count
            Log "Economia de energia desligada (vale no proximo boot): $caminho ($($falta -join ', '))"
        }
        if ($nivel -gt 0) { foreach ($s in $k.GetSubKeyNames()) { Clear-Economia "$caminho\$s" $lista ($nivel - 1) } }
    } catch { $script:avisos++; Log "AVISO: nao deu para mexer em ${caminho}: $($_.Exception.Message)" }
    finally { if ($k) { $k.Close() } }
}

# each device (Enum\<bus>\<id>\<instance>): Device Parameters and the key of its driver
# (WdkSelectiveSuspendEnable, which LEET sets to zero in the class key). For PCI, only the controllers.
foreach ($bus in 'USB', 'PCI') {
    $enum = "SYSTEM\CurrentControlSet\Enum\$bus"
    $raiz = $hklm.OpenSubKey($enum)
    if (-not $raiz) { continue }
    foreach ($id in $raiz.GetSubKeyNames()) {
        $instancias = @()
        try { $kid = $hklm.OpenSubKey("$enum\$id"); if ($kid) { $instancias = $kid.GetSubKeyNames(); $kid.Close() } } catch { }
        foreach ($inst in $instancias) {
            $classe = ''; $drv = ''
            try {
                $ki = $hklm.OpenSubKey("$enum\$id\$inst")
                if (-not $ki) { continue }
                $classe = [string]$ki.GetValue('ClassGUID', ''); $drv = [string]$ki.GetValue('Driver', ''); $ki.Close()
            } catch { continue }
            if ($bus -eq 'PCI') {
                if ($classe -ne $usbGuid) { continue }   # video card, network, disk...: left as they are
                $controladores += "PCI\$id\$inst"
            } else { $aparelhos++ }
            Clear-Economia "$enum\$id\$inst\Device Parameters" $nomes 3
            if ($drv) { Clear-Economia "$classes\$drv" @('WdkSelectiveSuspendEnable') 0 }
        }
    }
    $raiz.Close()
}

# "Allow the computer to turn off this device to save power" of the USB controllers (the ISO already does the USB
# devices)
if ($controladores.Count) {
    foreach ($p in @(Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue)) {
        if (-not $p.Enable) { continue }
        $nome = [string]$p.InstanceName
        foreach ($c in $controladores) {
            if (-not $nome.StartsWith($c + '_', [StringComparison]::OrdinalIgnoreCase)) { continue }
            Set-CimInstance -InputObject $p -Property @{ Enable = $false } -ErrorAction SilentlyContinue
            if ($?) { $desmarcados++; Log "Allow the computer to turn off this device desmarcado: $c" }
            else { $avisos++; Log "AVISO: nao deu para desmarcar o Allow the computer to turn off this device em $c" }
        }
    }
}

$linhas = @("USB sem economia de energia: $aparelhos aparelhos USB e $($controladores.Count) controladores USB conferidos, $mudados valores desligados agora (vale no proximo boot)")
if ($desmarcados) { $linhas += "USB: Allow the computer to turn off this device desmarcado em $desmarcados controladores USB" }
if ($avisos) { $linhas += "AVISO: $avisos itens de USB nao foram gravados (ver $log)" }
Set-Content -LiteralPath "$pasta\usb-resumo.txt" -Value $linhas
