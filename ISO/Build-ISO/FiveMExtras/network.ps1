# FIVEM OS - network (by request; same as LEET): Nagle off and power saving of the wired network card off
# - Nagle and delayed ACK off on every network interface (TcpAckFrequency=1, TcpDelAckTicks=0, TCPNoDelay=1): the answer
#   to each TCP packet leaves right away, without waiting to be grouped. FiveM and GTA send the game over UDP, where
#   this does not exist; it helps a little in games and programs that use TCP.
# - Wired network card (Ethernet): EEE, Green Ethernet, Power Saving Mode, Gigabit Lite and the other power saving
#   options of the driver set to "Off" (only the ones the driver has), and "Allow the computer to turn off this device
#   to save power" unchecked (PnPCapabilities=24; it also unchecks "turn the PC on through the network"). Wake on LAN,
#   Flow Control, Jumbo Packet and the rest stay as the driver left them. Wi-Fi is not touched (battery).
# Runs on every boot, as SYSTEM (task "FiveM OS Rede"), and once on the first login: a new card, or a new or reinstalled
# driver (the Realtek one, for example), puts everything back to the default, and this turns it off again. What changes
# on the card takes effect from the next boot on.
# Log: C:\Windows\FiveMApps\rede-log.txt (only written when something changes)
param([switch]$Resumo)   # -Resumo: on the first login, writes the result for FiveMExtras-log.txt
$ErrorActionPreference = 'SilentlyContinue'
$log = "$env:SystemRoot\FiveMApps\rede-log.txt"
function Log($t) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')  $t" }
if ((Test-Path -LiteralPath $log) -and (Get-Item -LiteralPath $log).Length -gt 100KB) { Remove-Item -LiteralPath $log -Force }
$hklm = [Microsoft.Win32.Registry]::LocalMachine
$DW = [Microsoft.Win32.RegistryValueKind]::DWord
$SZ = [Microsoft.Win32.RegistryValueKind]::String
$avisos = 0

# writes the number only if it is not the same yet; returns $true when it changed
function Set-Numero($k, $nome, $valor) {
    $atual = $k.GetValue($nome, $null)
    if ($null -ne $atual -and $k.GetValueKind($nome) -eq $DW -and [int]$atual -eq $valor) { return $false }
    $k.SetValue($nome, $valor, $DW)
    return $true
}

# 1) Nagle and delayed ACK: every interface (a card that shows up later is covered on the next boot)
$nInterfaces = 0
$ifs = 'SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces'
$raiz = $hklm.OpenSubKey($ifs)
if ($raiz) {
    foreach ($id in $raiz.GetSubKeyNames()) {
        try {
            $k = $hklm.OpenSubKey("$ifs\$id", $true)
            if (-not $k) { continue }
            try {
                $mudou = @()
                foreach ($par in @(@('TcpAckFrequency', 1), @('TcpDelAckTicks', 0), @('TCPNoDelay', 1))) {
                    if (Set-Numero $k $par[0] $par[1]) { $mudou += $par[0] }
                }
                $nInterfaces++
                if ($mudou.Count) { Log "Nagle desligado na interface $id ($($mudou -join ', '))" }
            } finally { $k.Close() }
        } catch { $avisos++; Log "AVISO: nao deu para desligar o Nagle na interface ${id}: $($_.Exception.Message)" }
    }
    $raiz.Close()
}

# 2) Power saving of the wired card (LEET's list, only the power part)
$placas = @()
$rede = 'SYSTEM\CurrentControlSet\Control\Class\{4d36e972-e325-11ce-bfc1-08002be10318}'
$economia = @('*EEE', 'AdvancedEEE', 'EEELinkAdvertisement', 'EeePhyEnable', 'EnableGreenEthernet', 'GigaLite', 'PowerSavingMode',
              'EnablePowerManagement', 'AutoPowerSaveModeEnabled', 'SavePowerNowEnabled', 'EnableSavePowerNow', 'PowerDownPll',
              'ReduceSpeedOnPowerDown', 'AutoDisableGigabit', 'ULPMode', 'EnableDynamicPowerGating', 'EnableConnectedPowerGating',
              'EnableModernStandby', '*SelectiveSuspend', '*DeviceSleepOnDisconnect')
$raiz = $hklm.OpenSubKey($rede)
if ($raiz) {
    foreach ($n in @($raiz.GetSubKeyNames() | Where-Object { $_ -match '^\d{4}$' })) {
        try {
            $k = $hklm.OpenSubKey("$rede\$n", $true)
            if (-not $k) { continue }
            try {
                if ($null -eq $k.GetValue('*SpeedDuplex', $null)) { continue }   # only wired cards (Ethernet)
                $nome = [string]$k.GetValue('DriverDesc', "placa $n")
                $mudou = @()
                foreach ($v in $economia) {
                    $atual = $k.GetValue($v, $null)
                    if ($null -eq $atual -or [string]$atual -eq '0') { continue }
                    if ($k.GetValueKind($v) -eq $DW) { $k.SetValue($v, 0, $DW) } else { $k.SetValue($v, '0', $SZ) }
                    $mudou += $v
                }
                if (Set-Numero $k 'PnPCapabilities' 24) { $mudou += 'PnPCapabilities' }
                if ($null -ne $k.GetValue('DefaultPnPCapabilities', $null) -and (Set-Numero $k 'DefaultPnPCapabilities' 24)) { $mudou += 'DefaultPnPCapabilities' }
                $placas += $nome
                if ($mudou.Count) { Log "Economia de energia desligada (vale no proximo boot): $nome ($($mudou -join ', '))" }
            } finally { $k.Close() }
        } catch { $avisos++; Log "AVISO: nao deu para mexer na placa de rede ${n}: $($_.Exception.Message)" }
    }
    $raiz.Close()
}

if ($Resumo) {
    if ($nInterfaces) { "Nagle: desligado ($nInterfaces interfaces de rede)" } else { 'AVISO: nenhuma interface de rede achada para o Nagle (o proximo boot tenta de novo)' }
    if ($placas.Count) { 'Placa de rede: economia de energia desligada (' + ($placas -join ', ') + ')' } else { 'Placa de rede: nenhuma placa de cabo achada (o Wi-Fi fica como esta)' }
    if ($avisos) { "AVISO: $avisos itens de rede nao foram gravados (ver $log)" }
}
