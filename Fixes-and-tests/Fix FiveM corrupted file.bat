@echo off
:: For the FiveM error "Failed to call inflate() for streaming file platform:/textures/graphics.ytd" with "Read bytes: 00 00 00...":
:: the file came empty from the disk. FiveM uses its own copy of parts of GTA V and only checks its size, not its content.
:: The content is checked here: only the corrupted copy is deleted (FiveM downloads it again), and a mod that replaces graphics.ytd
:: is kept in another folder. If the FiveM side is fine, the corrupted one is GTA V, and its verification is opened
title Fivem OS - Fix FiveM corrupted file
set "BAT=%~f0"
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:BAT); Invoke-Expression $t.Substring($t.LastIndexOf('#START'+'-PS'))"
echo.
echo  Press any key to close.
pause >nul
exit /b

#START-PS
$ErrorActionPreference = 'Stop'
$reg = [Microsoft.Win32.Registry]
$app = ([string]$reg::GetValue('HKEY_CURRENT_USER\SOFTWARE\CitizenFX\FiveM', 'Last Run Location', '')).TrimEnd('\')
if (-not $app -or -not (Test-Path -LiteralPath "$app\citizen")) { $app = "$env:LOCALAPPDATA\FiveM\FiveM.app" }
if (-not (Test-Path -LiteralPath $app)) { ' FiveM was not found on this PC.'; return }
$aside = "$([IO.Path]::GetDirectoryName($app))\Removed from FiveM"

function Set-Aside($f) {
    $to = $aside + $f.FullName.Substring($app.Length)
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($to))
    Move-Item -LiteralPath $f.FullName -Destination $to -Force
    "mod that replaces this file: $($f.FullName.Substring($app.Length + 1)) (kept in $aside)"
}
function Test-Replaces($f) {
    $s = [IO.File]::OpenRead($f.FullName)
    try {
        $h = New-Object byte[] 16
        if ($s.Read($h, 0, 16) -lt 16 -or [Text.Encoding]::ASCII.GetString($h, 0, 4) -ne '7FPR') { return $false }
        $size = [Math]::Min($s.Length, [long][BitConverter]::ToUInt32($h, 4) * 16 + ([long][BitConverter]::ToUInt32($h, 8) -band 0xFFFFFFF))
        $b = New-Object byte[] $size
        return [Text.Encoding]::ASCII.GetString($b, 0, $s.Read($b, 0, $size)) -match 'graphics\.ytd'
    } finally { $s.Dispose() }
}

try {
    $open = @(Get-Process FiveM* -ErrorAction SilentlyContinue)
    if ($open) { ' Closing FiveM...'; $open | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 3 }
    $done = @()
    # FiveM itself does not bring any graphics.ytd: one in here came from a pack
    foreach ($f in @(Get-ChildItem -LiteralPath "$app\citizen" -Recurse -File -Filter graphics.ytd -ErrorAction SilentlyContinue)) { $done += Set-Aside $f }
    # mods and addons: the names of the files are at the start of the .rpf
    foreach ($d in 'mods', 'addons') {
        foreach ($f in @(Get-ChildItem -LiteralPath "$app\$d" -File -Filter *.rpf -ErrorAction SilentlyContinue)) { if (Test-Replaces $f) { $done += Set-Aside $f } }
    }
    # the name of each copy ends with the SHA-1 that its content must have
    foreach ($f in @(Get-ChildItem -LiteralPath "$app\data\game-storage" -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match '_[0-9a-f]{40}$' })) {
        $name = $f.Name.Substring(0, $f.Name.Length - 41).Replace('+', '\')
        " Checking the FiveM copy: $name"
        $sum = ''
        try { $sum = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA1).Hash } catch { }
        if ($sum -ne $f.Name.Substring($f.Name.Length - 40)) { Remove-Item -LiteralPath $f.FullName -Force; $done += "corrupted FiveM copy: $name" }
    }
    ''
    if ($done) {
        ' Found the problem and removed it:'
        $done | ForEach-Object { "  - $_" }
        ''
        ' Now open FiveM and test it. If it asks to update the game data, click Yes.'
        ' If the error comes back, run this file again.'
        return
    }
    $gta = ''
    foreach ($l in @(Get-Content -LiteralPath "$app\CitizenFX.ini" -ErrorAction SilentlyContinue)) { if ($l -match '^\s*IVPath\s*=\s*(.+?)[\\\s]*$') { $gta = $Matches[1] } }
    ' The FiveM side is fine. The corrupted file is in the GTA V folder:'
    "  $gta"
    ''
    if ($gta -match '\\steamapps\\') { $go = 'steam://validate/271590'; $how = 'Steam will open and verify GTA V by itself.' }
    elseif ($gta -and (Test-Path -LiteralPath "$gta\.egstore")) { $go = 'com.epicgames.launcher:'; $how = 'On Epic: Library, three dots of GTA V, Manage, Verify.' }
    else { $go = ([string]$reg::GetValue('HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Rockstar Games\Launcher', 'InstallFolder', '')).TrimEnd('\') + '\Launcher.exe'; $how = 'In the Rockstar Games Launcher: Settings, Grand Theft Auto V Legacy, Verify Integrity.' }
    try { Start-Process $go } catch { if ($go -like 'steam*') { $how = 'On Steam: right-click GTA V, Properties, Installed Files, Verify integrity.' } }
    " $how"
    ' Wait until it finishes, and only then open FiveM.'
} catch { ''; " It did not work: $($_.Exception.Message)"; ' Restart the PC and run this file again.' }
