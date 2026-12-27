# FiveM OS - "Limpar a RAM" of the right-click menu (by request). Empties the standby list: the RAM where Windows keeps
# files that were already read, "Cached" in Task Manager. Nothing is taken from the open programs (taking it from them
# makes a game stutter). It gives no FPS: Windows already hands that memory over when a game asks for it.
# Runs as SYSTEM, through the task "FiveM OS RAM", which has no schedule: only the click starts it.
# The result of the last time stays in C:\Windows\FiveMApps\ram-log.txt
$ErrorActionPreference = 'Stop'
$log = "$env:SystemRoot\FiveMApps\ram-log.txt"
try {
    Add-Type -Namespace FiveMOS -Name Memoria -MemberDefinition @'
[DllImport("ntdll.dll")] public static extern int RtlAdjustPrivilege(int privilege, [MarshalAs(UnmanagedType.U1)] bool enable, [MarshalAs(UnmanagedType.U1)] bool thread, [MarshalAs(UnmanagedType.U1)] out bool before);
[DllImport("ntdll.dll")] public static extern int NtSetSystemInformation(int what, ref int command, int size);
'@
    $antes = $false
    [void][FiveMOS.Memoria]::RtlAdjustPrivilege(13, $true, $false, [ref]$antes)   # SeProfileSingleProcessPrivilege
    $comando = 4                                                                 # MemoryPurgeStandbyList
    $r = [FiveMOS.Memoria]::NtSetSystemInformation(80, [ref]$comando, 4)         # SystemMemoryListInformation
    $t = if ($r -eq 0) { 'RAM limpa' } else { 'AVISO: o Windows recusou (codigo 0x{0:X8})' -f $r }
} catch { $t = "AVISO: nao deu para limpar a RAM: $($_.Exception.Message)" }
Set-Content -LiteralPath $log -Value "$(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')  $t"
