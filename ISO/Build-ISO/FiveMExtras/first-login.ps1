# FIVEM OS - runs once, hidden, at the first login after the installation (RunOnce of setup.ps1), as the normal user.
# 1) Start search: deletes the list of apps made during the installation; Windows makes a new one with everything.
# 2) Quick access (by request, optional): Documents unpinned and Videos out; Desktop and Downloads stay. The request goes
#    to the Explorer that is already open, as a right click there does. If it does not work, everything stays as it was.
# Log: %LOCALAPPDATA%\FivemOS-first-login.txt
$ErrorActionPreference = 'SilentlyContinue'
$log = "$env:LOCALAPPDATA\FivemOS-first-login.txt"
function Log($t) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')  $t" }

# the search opens again by itself and locks its files: closes it and tries again
$p = "$env:LOCALAPPDATA\Packages\Microsoft.Windows.Search_cw5n1h2txyewy"
$limpa = $false
for ($i = 0; $i -lt 20 -and -not $limpa; $i++) {
    if ($i) { Start-Sleep 1 }
    Stop-Process -Name SearchApp -Force
    Remove-Item "$p\LocalState\ConstraintIndex", "$p\LocalState\DeviceSearchCache", "$p\LocalState\AppIconCache" -Recurse -Force
    Remove-Item "$p\Settings\settings.dat*" -Force
    $limpa = -not (Test-Path "$p\Settings\settings.dat") -and -not (Test-Path "$p\LocalState\DeviceSearchCache")
}
Log $(if ($limpa) { 'Pesquisa: lista antiga apagada' } else { 'AVISO: Pesquisa: a lista antiga nao saiu toda' })

$qa = 'shell:::{679f85cb-0220-4080-b29b-5540cc05aab6}'
$sh = New-Object -ComObject Shell.Application
# the desktop is a window of Explorer: the object that comes from it runs inside Explorer, not in this PowerShell
$ex = $null
for ($i = 0; $i -lt 30 -and -not $ex; $i++) {
    if ($i) { Start-Sleep 1 }
    $h = 0
    try { $ex = $sh.Windows().FindWindowSW(0, $null, 8, [ref]$h, 1).Document.Application } catch { }
}
if (-not $ex) { Log 'Acesso rapido: sem a janela do Explorador, tentando direto'; $ex = $sh }
# always counted inside @( ): with a single item of Explorer, .Count alone may come out empty
function Itens { @($ex.Namespace($qa).Items()) }
function Achar($c) { @(Itens | Where-Object { $_.Path -eq $c }) }
for ($i = 0; $i -lt 10 -and -not @(Itens).Count; $i++) { Start-Sleep 1 }
Log "Acesso rapido antes: $((Itens | ForEach-Object { $_.Name }) -join ', ')"
foreach ($par in @('Documentos', [Environment]::GetFolderPath('MyDocuments')), @('Videos', [Environment]::GetFolderPath('MyVideos'))) {
    # a pinned folder comes out with the first one, and a frequent folder with the second one
    foreach ($verbo in 'unpinfromhome', 'removefromhome') {
        foreach ($it in (Achar $par[1])) { try { $it.InvokeVerb($verbo) } catch { Log "  $($par[0]), ${verbo}: $($_.Exception.Message)" } }
        for ($i = 0; $i -lt 6 -and @(Achar $par[1]).Count; $i++) { Start-Sleep -Milliseconds 500 }
    }
    Log $(if (@(Achar $par[1]).Count) { "AVISO: $($par[0]) continua no Acesso rapido" } else { "$($par[0]): fora do Acesso rapido" })
}
