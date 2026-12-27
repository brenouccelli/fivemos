# FiveM OS - memory (extras.cmd calls it, in part 6). What it prints goes to FiveMExtras-log.txt.
# - Page Combining and memory compression off (the "Memory Compression" process goes away). SysMain is still off at this
#   point, so the two commands end with an error, but the choice is saved before that, and SysMain follows it later;
# - page file by the amount of RAM (by request): on PCs with less than 32 GB it stays on, managed by Windows (the Windows
#   default); from 32 GB up it is off, as before. It used to be off on every PC, because memory.reg came after tweaks.ps1.
#   Without it, all the memory that the programs ask for has to fit in the RAM; with 8 or 16 GB, a heavy FiveM server can
#   go over that, and the game closes by itself. 31 and not 32: with the video built into the processor on, a 32 GB PC
#   shows a little less than 32.
# Takes effect on the restart at the end of the installation. To switch by hand: Support\Page file.
$ErrorActionPreference = 'SilentlyContinue'
Disable-MMAgent -PageCombining | Out-Null
Disable-MMAgent -MemoryCompression | Out-Null

$mm = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management'
$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
$arquivo = if ($ram -ge 31) { '' } else { '?:\pagefile.sys' }   # "?:" = Windows chooses the drive and the size
New-ItemProperty $mm -Name PagingFiles -Value ([string[]]@($arquivo)) -PropertyType MultiString -Force | Out-Null
$ficou = (Get-ItemProperty $mm).PagingFiles
if ("$ficou" -eq $arquivo) { "Memoria virtual: $(if ($arquivo) { 'ligada, no automatico' } else { 'desligada' }) ($ram GB de RAM)" }
else { 'AVISO: a memoria virtual nao foi gravada (em This PC, Properties, Advanced system settings, Performance da para ligar)' }
