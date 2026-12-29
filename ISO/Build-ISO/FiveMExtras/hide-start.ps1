# FIVEM OS - takes "Windows Backup" and "Settings" out of the list of apps of the Start menu (by request). setup.ps1 runs it
# at the end of the first login, as administrator.
# Nothing is uninstalled: Settings opens with the gear of Start and Win+I, and Windows Backup is part of the package of
# Win+Shift+S, so it cannot be removed. Each one gets the mark that Windows uses for its internal apps
# (AppListEntry="none" in AppxManifest.xml) and the package is registered again with the last number of the version
# raised: with the same number Windows ignores the change (that is why the attempt of builds -9 to -11 did not work).
# If Windows refuses it, or the package does not come out right, the original file goes back and is registered again.
$ErrorActionPreference = 'Stop'

# robocopy /B reads and writes the protected files of Windows without changing their owner or permissions
function Copiar([string]$de, [string]$para, [string]$arq) {
    robocopy.exe $de $para $arq /B /IS /IT /R:1 /W:1 /NJH /NJS /NP /NFL /NDL | Out-Null
    if ($LASTEXITCODE -ge 8 -or -not (Test-Path -LiteralPath (Join-Path $para $arq))) { throw "nao consegui copiar o $arq para $para" }
}
function Registrar([string]$man) { Add-AppxPackage -DisableDevelopmentMode -Register $man -ForceApplicationShutdown -ErrorAction Stop }

# writes in $novo the same manifest, with the mark and the new version; returns that version, or nothing if already marked
function Marcar([string]$orig, [string]$novo, [string]$appId) {
    $xml = New-Object Xml.XmlDocument; $xml.PreserveWhitespace = $true; $xml.Load($orig)
    $app = @($xml.SelectNodes("//*[local-name()='Applications']/*[local-name()='Application']") | Where-Object { $_.GetAttribute('Id') -eq $appId })[0]
    if (-not $app) { throw 'nao existe nesta versao do Windows' }
    $ve = @($app.ChildNodes | Where-Object { $_.LocalName -eq 'VisualElements' })[0]
    if (-not $ve) { throw 'o app nao tem VisualElements' }
    if ($ve.GetAttribute('AppListEntry') -eq 'none') { return }
    $ve.SetAttribute('AppListEntry', 'none')
    $id = $xml.SelectSingleNode("/*[local-name()='Package']/*[local-name()='Identity']")
    $v = [Version]$id.GetAttribute('Version')
    $nova = "$($v.Major).$($v.Minor).$($v.Build).$($v.Revision + 1)"
    $id.SetAttribute('Version', $nova)
    $ws = New-Object Xml.XmlWriterSettings
    $ws.Encoding = New-Object Text.UTF8Encoding($false)
    $ws.NewLineHandling = [Xml.NewLineHandling]::None
    $w = [Xml.XmlWriter]::Create($novo, $ws)
    try { $xml.Save($w) } finally { $w.Close() }
    return $nova
}

function Esconder([string]$pacote, [string]$appId, [string]$nome) {
    $p = Get-AppxPackage -Name $pacote | Select-Object -First 1
    if (-not $p) { return "${nome}: nao existe nesta versao do Windows" }
    $pasta = $p.InstallLocation; $arq = 'AppxManifest.xml'; $man = Join-Path $pasta $arq
    $tmp = Join-Path $env:TEMP "FivemOS-Iniciar-$appId"
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force -Path "$tmp\original", "$tmp\novo" | Out-Null
    $mexeu = $false
    try {
        Copiar $pasta "$tmp\original" $arq
        $nova = Marcar "$tmp\original\$arq" "$tmp\novo\$arq" $appId
        if (-not $nova) { return "${nome}: ja estava com a marca" }
        $mexeu = $true
        Copiar "$tmp\novo" $pasta $arq
        if ((Get-FileHash -LiteralPath $man).Hash -ne (Get-FileHash -LiteralPath "$tmp\novo\$arq").Hash) { throw 'o arquivo novo nao ficou gravado' }
        Registrar $man
        $d = @(Get-AppxPackage -Name $pacote)
        if ($d.Count -ne 1 -or "$($d[0].Version)" -ne $nova -or "$($d[0].Status)" -ne 'Ok') { throw "o Windows nao ficou com a versao $nova" }
        return "${nome}: fora da lista do Iniciar (versao $nova)"
    } catch {
        $erro = $_.Exception.Message; $volta = ''
        if ($mexeu) {
            try {
                Copiar "$tmp\original" $pasta $arq
                $volta = '; o original voltou'
                $d = @(Get-AppxPackage -Name $pacote)
                if ($d.Count -ne 1 -or "$($d[0].Version)" -ne "$($p.Version)" -or "$($d[0].Status)" -ne 'Ok') {
                    # the new one was left half done: takes it out and registers the original again
                    foreach ($x in $d) { if ("$($x.Version)" -ne "$($p.Version)") { try { Remove-AppxPackage -Package $x.PackageFullName -ErrorAction Stop } catch { } } }
                    Registrar $man
                }
            } catch { $volta = "; e o original nao voltou: $($_.Exception.Message)" }
        }
        return "AVISO: ${nome}: continua no Iniciar ($erro$volta)"
    } finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}

foreach ($a in @('MicrosoftWindows.Client.CBS', 'WindowsBackup', 'Backup do Windows'),
              @('windows.immersivecontrolpanel', 'microsoft.windows.immersivecontrolpanel', 'Configuracoes')) {
    try { Esconder $a[0] $a[1] $a[2] } catch { "AVISO: $($a[2]): $($_.Exception.Message)" }
}
