#Requires -RunAsAdministrator
# FIX SEARCH AND SCREENSHOTS - fixes:
#   1) Start menu: Windows button with a delay and search not working
#   2) screenshots (Win+Shift+S): the snipping screen shows up, but the picture does not reach the clipboard
# Use Fix.cmd (double-click). It can run more than once.
$ErrorActionPreference = 'Continue'
if (-not (Test-Path "$env:windir\WindowsUltraLite")) { Write-Host 'This Windows was not installed with our ISO. Nothing was changed.' -ForegroundColor Yellow; return }

# Start search
$pasta = "$env:windir\SystemApps\Microsoft.Windows.Search_cw5n1h2txyewy"
if ((Test-Path "$pasta\SearchApp.exe.off") -and -not (Test-Path "$pasta\SearchApp.exe")) { Rename-Item "$pasta\SearchApp.exe.off" 'SearchApp.exe' }
$cv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion'
$pol = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy'
# (with the search on its list of exceptions, as in the newest ISOs, the policy does not break it and stays)
$livre = @((Get-ItemProperty $pol -ErrorAction SilentlyContinue).LetAppsRunInBackground_ForceAllowTheseApps) -contains 'Microsoft.Windows.Search_cw5n1h2txyewy'
if (-not $livre) { Remove-ItemProperty $pol -Name LetAppsRunInBackground -ErrorAction SilentlyContinue }
foreach ($v in @("$cv\BackgroundAccessApplications", 'GlobalUserDisabled', 0),
               @("$cv\Search", 'BackgroundAppGlobalToggle', 1),
               @("$cv\Search", 'BingSearchEnabled', 0),
               @('HKCU:\Software\Policies\Microsoft\Windows\Explorer', 'DisableSearchBoxSuggestions', 1)) {
    if (-not (Test-Path $v[0])) { New-Item $v[0] -Force | Out-Null }
    Set-ItemProperty $v[0] $v[1] $v[2] -Type DWord
}

# The scripts of the ISO that run again (e.g. ajustes-fps on every login) must not turn the search off again. It does
# not replace the scripts: it only comments out, inside them, the lines that turn the search off. The rest of them stays
# the same.
$quebra = '(?im)^(?![ \t]*#)([^\r\n]*(?:LetAppsRunInBackground[''"]?\s+(?:(?:REG_DWORD|/t|/d|-Value|-Type|-PropertyType|DWord)\s+)*2\b|GlobalUserDisabled[''"]?\s+(?:(?:REG_DWORD|/t|/d|-Value|-Type|-PropertyType|DWord)\s+)*1\b|BackgroundAppGlobalToggle[''"]?\s+(?:(?:REG_DWORD|/t|/d|-Value|-Type|-PropertyType|DWord)\s+)*0\b|(?=[^\r\n]*(?:SearchApp|busca))Rename-Item\s+(?:-Path\s+)?([''"]?)(?:(?!\.off)[^\s''"])+\2\s+(?:-NewName\s+)?[''"]?[^\s''"]*\.off[''"]?(?:\s|\)|\}|$))[^\r\n]*)(?=\r?$)'
foreach ($d in "$env:windir\WindowsUltraLite", "$env:windir\Setup\Scripts") {
    Get-ChildItem $d -Filter *.ps1 -File -ErrorAction SilentlyContinue | ForEach-Object {
        $t = [IO.File]::ReadAllText($_.FullName)
        $n = [regex]::Replace($t, $quebra, '# (turned off by the fix: it broke the search) $1')
        $bom = ([IO.File]::ReadAllBytes($_.FullName))[0] -eq 0xEF   # keeps the file in the same format
        if ($n -ne $t) { [IO.File]::WriteAllText($_.FullName, $n, (New-Object Text.UTF8Encoding($bom))); Write-Host "  Line that turned the search off commented out in: $($_.Name)" }
    }
}

# Screenshots: Snipping Tool copies the picture through the clipboard service (cbdhsvc). The ram.ps1 of the ISO turned
# it off (Start 4). Back to the Windows default (3 = manual): in the template and in the copy of the user.
$svc = 'HKLM:\SYSTEM\CurrentControlSet\Services'
Get-ChildItem $svc | Where-Object { $_.PSChildName -match '^cbdhsvc(_[0-9a-f]+)?$' } |
    ForEach-Object { Set-ItemProperty $_.PSPath Start 3 -Type DWord }
Get-Service 'cbdhsvc_*' -ErrorAction SilentlyContinue | Start-Service -ErrorAction SilentlyContinue
# If ram.ps1 runs again, it must not turn the service off again: comments out only the cbdhsvc line
foreach ($d in "$env:windir\WindowsUltraLite", "$env:windir\Setup\Scripts") {
    $f = "$d\ram.ps1"
    if (Test-Path $f) {
        $t = [IO.File]::ReadAllText($f)
        $n = [regex]::Replace($t, '(?m)^([ \t]*cbdhsvc[ \t]*=[^\r\n]*)(?=\r?$)', '# (turned off by the fix: it broke the screenshots) $1')
        $bom = ([IO.File]::ReadAllBytes($f))[0] -eq 0xEF
        if ($n -ne $t) { [IO.File]::WriteAllText($f, $n, (New-Object Text.UTF8Encoding($bom))); Write-Host "  cbdhsvc line commented out in: $f" }
    }
}

# Check
$ok = (Test-Path "$pasta\SearchApp.exe") -and ($livre -or $null -eq (Get-ItemProperty $pol -ErrorAction SilentlyContinue).LetAppsRunInBackground)
Write-Host ''
Write-Host "Start menu / Search:        $(if ($ok) { 'fixed' } else { 'NOT fixed (SearchApp.exe not found or policy stuck)' })"
$ok2 = (Get-ItemProperty "$svc\cbdhsvc" -ErrorAction SilentlyContinue).Start -eq 3
Write-Host "Screenshots (Win+Shift+S):  $(if ($ok2) { 'fixed' } else { 'NOT fixed (cbdhsvc service not found)' })"
Write-Host ''
Write-Host 'RESTART the PC for it to take effect.' -ForegroundColor Green
