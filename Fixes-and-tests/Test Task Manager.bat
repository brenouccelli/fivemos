@echo off
fltmc >nul 2>&1 || (powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs" & exit /b)
title Task Manager test
powershell -NoProfile -ExecutionPolicy Bypass -Command "$f='%~f0'; $s=[IO.File]::ReadAllText($f); $i=$s.LastIndexOf('#BEGIN'+'-PS'); Invoke-Expression $s.Substring($i)"
echo.
pause
exit /b

#BEGIN-PS
# Task Manager test (FiveM OS): does the error on closing come from a service that the ISO turns off?
# Turns on one service (or group) at a time, opens Task Manager, you close it on the X, and the test checks for an error.
# Changes nothing else. At the end all the services go back to how they were.
$ErrorActionPreference = 'Continue'
$txt = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Task-Manager-test.txt'
Set-Content -Path $txt -Value "Task Manager test - $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -Encoding ASCII
function Log([string]$t, [string]$cor = 'Gray') { Write-Host $t -ForegroundColor $cor; Add-Content -Path $txt -Value $t -Encoding ASCII }

$svcKey = 'HKLM:\SYSTEM\CurrentControlSet\Services'
$orig = @{}
function Guardar([string]$s) {
    if ($orig.ContainsKey($s)) { return }
    if (-not (Test-Path "$svcKey\$s")) { $orig[$s] = $null; return }
    $p = Get-ItemProperty "$svcKey\$s" -ErrorAction SilentlyContinue
    $orig[$s] = @{ Start = $p.Start; Delayed = $p.DelayedAutostart; Rodando = ((Get-Service -Name $s -ErrorAction SilentlyContinue).Status -eq 'Running') }
}
function Ligar([string[]]$lista) {
    foreach ($s in $lista) {
        Guardar $s
        if ($null -eq $orig[$s]) { Log "   ($s does not exist on this Windows)" 'DarkGray'; continue }
        if ($orig[$s].Start -eq 4) { & sc.exe config $s start= demand | Out-Null }
    }
    foreach ($s in $lista) {
        if ($null -eq $orig[$s]) { continue }
        Start-Service -Name $s -ErrorAction SilentlyContinue -WarningAction SilentlyContinue
        Log "   $s -> $((Get-Service -Name $s -ErrorAction SilentlyContinue).Status)" 'DarkGray'
    }
}
function Voltar([string[]]$lista) {
    foreach ($s in $lista) {
        $o = $orig[$s]
        if ($null -eq $o) { continue }
        if (-not $o.Rodando) { Stop-Service -Name $s -Force -ErrorAction SilentlyContinue -WarningAction SilentlyContinue }
        $tipo = switch ($o.Start) { 2 { if ($o.Delayed -eq 1) { 'delayed-auto' } else { 'auto' } } 3 { 'demand' } 4 { 'disabled' } default { '' } }
        if ($tipo) { & sc.exe config $s start= $tipo | Out-Null }
    }
}

$tm = Join-Path $env:windir 'System32\Taskmgr.exe'
function AbrirEsperar {
    Get-Process -Name Taskmgr -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    $p = [Diagnostics.Process]::Start($tm)
    $null = $p.Handle
    $p.WaitForExit()
    return $p.ExitCode
}
# $true = error on closing, $false = closed normally, $null = did not open
function Testar([string]$nome, [switch]$Abas) {
    Write-Host ''
    Write-Host "== $nome" -ForegroundColor Cyan
    if ($Abas) { Write-Host '   Task Manager will open: click "More details", go through all the tabs and then CLOSE it on the X.' -ForegroundColor White }
    else { Write-Host '   Task Manager will open: wait about 5 seconds and CLOSE it on the X.' -ForegroundColor White }
    Write-Host '   If an error window shows up, click OK (or Close program).' -ForegroundColor White
    $ini = Get-Date
    try { $c = AbrirEsperar } catch { Log "   ${nome}: could not open Task Manager ($($_.Exception.Message))" 'Red'; return $null }
    if ($c -lt 0) {
        Log ('   {0}: ERROR on closing (code 0x{1:X8})' -f $nome, $c) 'Red'
        Start-Sleep -Seconds 2
        Get-WinEvent -FilterHashtable @{ LogName = 'Application'; Id = 1000, 1001; StartTime = $ini } -ErrorAction SilentlyContinue |
            Where-Object { $_.Message -match 'taskmgr' } | ForEach-Object {
                ($_.Message -split "`r?`n") | Where-Object { $_ -match '^\s*(Faulting module name|Exception code|Fault offset|P4|P7|P8|P9):' } |
                    ForEach-Object { Log "      $($_.Trim())" 'DarkGray' }
            }
        return $true
    }
    Log ('   {0}: closed normally (code {1})' -f $nome, $c) 'Green'
    return $false
}

$grupos = [ordered]@{
    'Remote Desktop (TermService)'                             = @('TermService')
    'Windows diagnostics (DPS, WdiServiceHost, WdiSystemHost)' = @('DPS', 'WdiServiceHost', 'WdiSystemHost')
    'Error reporting (WerSvc)'                                 = @('WerSvc', 'wercplsupport')
    'Telemetry (DiagTrack)'                                    = @('DiagTrack')
    'Data usage (DusmSvc)'                                     = @('DusmSvc')
    'Compatibility assistant (PcaSvc)'                         = @('PcaSvc')
    'SysMain'                                                  = @('SysMain')
    'Others (iphlpsvc, LanmanServer, WpnService, CDPSvc, ShellHWDetection, lmhosts, TrkWks)' =
        @('iphlpsvc', 'LanmanServer', 'WpnService', 'CDPSvc', 'ShellHWDetection', 'lmhosts', 'TrkWks')
}

Write-Host 'TASK MANAGER TEST' -ForegroundColor Cyan
Write-Host 'Turns on, one at a time, services that the ISO turns off and checks with which of them Task Manager stops giving an error on closing.'
Write-Host 'In each step Task Manager opens by itself: just close it on the X. At the end everything goes back to how it was.'
$cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction SilentlyContinue
Log ('Windows {0} build {1}.{2}' -f $cv.DisplayVersion, $cv.CurrentBuild, $cv.UBR)
$todos = @($grupos.Values | ForEach-Object { $_ })
foreach ($s in $todos) { Guardar $s }
Log ('Before the test (Start: 2 auto, 3 manual, 4 off): ' + (($todos | ForEach-Object { if ($orig[$_]) { "$_=$($orig[$_].Start)" } else { "$_=does not exist" } }) -join ', '))

$achou = $null
$base = Testar 'Test 1 - without changing anything'
if ($base -eq $false) { $base = Testar 'Test 1b - without changing anything, going through the tabs' -Abas }
if ($base -ne $true) {
    Log ''
    Log 'Task Manager closed without an error (or did not open), so there is nothing to compare.' 'Yellow'
    Log 'Tell me what you do before closing it when the error shows up.' 'Yellow'
} else {
    foreach ($g in $grupos.GetEnumerator()) {
        Write-Host ''
        Log "Turning on: $($g.Key)" 'Cyan'
        Ligar $g.Value
        $r = Testar "With $($g.Key) on"
        if ($r -eq $true -and $g.Value -contains 'WerSvc') {
            $resp = Read-Host '   Did the error window show up this time? (Y/N)'
            Log "   Error window with WerSvc on: $resp"
        }
        Voltar $g.Value
        if ($r -eq $false) {
            $achou = $g.Key
            $conf = Testar "Confirmation: $($g.Key) off again"
            Log ''
            if ($conf -eq $true) { Log "FOUND IT: the error goes away with $achou on and comes back when it is turned off." 'Green' }
            else { Log "With $achou on there was no error, but with it off again there was none either. Inconclusive result." 'Yellow' }
            break
        }
    }
    if (-not $achou) {
        Write-Host ''
        Log 'None of them alone fixed it. Turning ALL of them on together...' 'Cyan'
        Ligar $todos
        $r = Testar 'With all the services above on'
        Voltar $todos
        Log ''
        if ($r -eq $false) {
            Log 'All of them together fixed it: it takes more than one. Now all but one, one at a time...' 'Cyan'
            foreach ($g in $grupos.GetEnumerator()) {
                $sem = @($grupos.GetEnumerator() | Where-Object { $_.Key -ne $g.Key } | ForEach-Object { $_.Value } | ForEach-Object { $_ })
                Ligar $sem
                $r2 = Testar "All but $($g.Key)"
                Voltar $sem
                if ($r2 -eq $true) { Log "   -> needs this one: $($g.Key)" 'Yellow' }
            }
        } elseif ($r -eq $true) {
            Log 'Not even all of them together fixed it: the cause is not a service that is off (the next test needs a restart).' 'Yellow'
        }
    }
}
Voltar @($orig.Keys)
Get-Process -Name Taskmgr -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Write-Host ''
Log 'Done. All the services are back to how they were.' 'Green'
Write-Host "Result saved in: $txt" -ForegroundColor Green
Write-Host 'Send me a screenshot of this screen (or that file).' -ForegroundColor Green
