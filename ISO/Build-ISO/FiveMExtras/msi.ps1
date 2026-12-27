# FIVEM OS - MSI mode on the video card (less latency, by request)
# Turns on "Message Signaled Interrupts" (MSI) on the video card: it tells the processor through a message instead of
# the old interrupt line, and each notice arrives with less delay. It is only turned on if the card itself says that it
# supports it (MSI or MSI-X) and if it is still off; nothing else changes. Runs on every boot, as SYSTEM (task "FiveM OS
# MSI"), because installing or updating the video driver can put the value back. Takes effect from the next boot on.
# The network card stays the way its driver left it: new network drivers already turn MSI on by themselves, and when
# they do not, it may be because the driver does not work with it.
# It also takes care of the AMD video that comes inside the processor, for those who only use an NVIDIA card (by request;
# at the end of this file).
# Log: C:\Windows\FiveMApps\msi-log.txt (only written when something changes)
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

# AMD video inside the processor + NVIDIA card: nothing from AMD has to be installed, and Fivem OS never downloads its
# driver. If that driver is installed anyway, the service "AMD External Events Utility" of the versions before 26.12.1
# keeps writing logs to the SSD (AMD, PA-365), and an NVIDIA card has no use for it: off. PCs without an NVIDIA card are
# left alone (FreeSync and the AMD shortcuts need it), and so are notebooks, where the screen may be on the AMD video.
$amd = Get-Service -Name 'AMD External Events Utility'
if ($amd -and $amd.StartType -ne 'Disabled') {
    $nvidia = @(Get-PnpDevice -PresentOnly -Class Display | Where-Object { $_.InstanceId -like 'PCI\VEN_10DE*' })
    if ($nvidia.Count -and -not (Get-CimInstance Win32_Battery)) {
        Stop-Service -InputObject $amd -Force
        Set-Service -Name $amd.Name -StartupType Disabled
        if ((Get-Service -Name $amd.Name).StartType -eq 'Disabled') { Log 'AMD External Events Utility desligado (o video em uso e o da NVIDIA)' }
        else { Log 'AVISO: nao deu para desligar o AMD External Events Utility' }
    }
}
