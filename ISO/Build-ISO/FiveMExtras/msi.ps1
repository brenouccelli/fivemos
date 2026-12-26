# FIVEM OS - MSI mode on the video card (less latency, by request)
# Turns on "Message Signaled Interrupts" (MSI) on the video card: it tells the processor through a message instead of
# the old interrupt line, and each notice arrives with less delay. It is only turned on if the card itself says that it
# supports it (MSI or MSI-X) and if it is still off; nothing else changes. Runs on every boot, as SYSTEM (task "FiveM OS
# MSI"), because installing or updating the video driver can put the value back. Takes effect from the next boot on.
# The network card stays the way its driver left it: new network drivers already turn MSI on by themselves, and when
# they do not, it may be because the driver does not work with it.
# Log: C:\Windows\FiveMApps\msi-log.txt (only written when something is turned on)
$ErrorActionPreference = 'SilentlyContinue'
$log = "$env:SystemRoot\FiveMApps\msi-log.txt"
function Log($t) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')  $t" }
if ((Test-Path -LiteralPath $log) -and (Get-Item -LiteralPath $log).Length -gt 100KB) { Remove-Item -LiteralPath $log -Force }
# DEVPKEY_PciDevice_InterruptSupport (the same value, by name or by code): 1 = line, 2 = MSI, 4 = MSI-X
$suporte = @('DEVPKEY_PciDevice_InterruptSupport', '{3ab22e31-8264-4b4e-9af5-a8d2d8e33e62} 14')
foreach ($d in @(Get-PnpDevice -PresentOnly -Class Display | Where-Object { $_.InstanceId -like 'PCI\*' })) {
    $tipos = 0
    foreach ($pr in @(Get-PnpDeviceProperty -InstanceId $d.InstanceId)) {
        if ($suporte -contains $pr.KeyName) { try { $tipos = [long]$pr.Data } catch { $tipos = 0 } }
    }
    if (($tipos -band 6) -eq 0) { continue }   # the card does not say that it has MSI: left as it is
    $sub = "SYSTEM\CurrentControlSet\Enum\$($d.InstanceId)\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
    try {
        $k = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey($sub)
        try {
            if ($k.GetValue('MSISupported') -ne 1) {
                $k.SetValue('MSISupported', 1, [Microsoft.Win32.RegistryValueKind]::DWord)
                Log "MSI ligado (vale no proximo boot): $($d.FriendlyName)"
            }
        } finally { $k.Close() }
    } catch { Log "AVISO: nao deu para ligar o MSI em $($d.FriendlyName): $($_.Exception.Message)" }
}
