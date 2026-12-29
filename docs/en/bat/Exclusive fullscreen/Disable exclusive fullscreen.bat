@echo off
:: FiveM and GTA V with the Windows fullscreen optimizations: faster Alt+Tab
title Fivem OS - Disable exclusive fullscreen
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  You need to click Sim/Yes when Windows asks for permission.& pause)
    exit /b
)
set "failed="
echo.
echo  Disabling exclusive fullscreen in FiveM and GTA V...

powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:BAT); Invoke-Expression $t.Substring($t.LastIndexOf('#START'+'-PS'))"
echo.
echo  Press any key to close.
pause >nul
exit /b

#START-PS
$ErrorActionPreference = 'Stop'
$fso = 'DISABLEDXMAXIMIZEDWINDOWEDMODE'
$key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers')
# Fivem OS runs this script at every login, and it is the one that turns exclusive fullscreen on in the games that do not have it yet.
# The path and the two lines below are written as they are inside the ISO: do not change them
$login = "$env:windir\WindowsUltraLite\ajustes-fps.ps1"
$turnsOn = 'if (-not (Get-Item $camadas).GetValue($j.FullName)) {'
$leavesOff = 'if ($false -and -not (Get-Item $camadas).GetValue($j.FullName)) {'
function Switch-Line([string]$from, [string]$to) {
    if (-not (Test-Path $login)) { return }
    $t = [IO.File]::ReadAllText($login)
    if (-not $t.Contains($from)) { return }
    $bom = [IO.File]::ReadAllBytes($login)[0] -eq 0xEF
    [IO.File]::WriteAllText($login, $t.Replace($from, $to), (New-Object Text.UTF8Encoding $bom))
}
try {
    Switch-Line $turnsOn $leavesOff
    foreach ($n in $key.GetValueNames()) {
        $v = [string]$key.GetValue($n)
        if ($n -notmatch '\\(FiveM|FiveM[^\\]*GTAProcess|GTA5)\.exe$' -or $v -notmatch $fso) { continue }
        # removes only this option; if the person checked others in the Compatibility tab, they stay
        $v = ($v -replace "\s*$fso", '').Trim()
        if ($v -in '', '~') { $key.DeleteValue($n) } else { $key.SetValue($n, $v) }
        " Disabled: $($n.Substring($n.LastIndexOf('\') + 1))"
    }
    ''
    ' Done. Close the game and open it again for it to take effect.'
} catch { " Failed: $($_.Exception.Message)" }
