# FIVEM OS - choice window (by request). It shows up on the first login after the installation has ended and the PC has
# restarted, and asks whether you play FiveM competitively: in a "telagem" (a check by screen share), the staff of a
# server usually looks at whether some Windows services are running, and Fivem OS comes with them off.
#   1 (recommended)  turns them back on, the same as in a normal Windows, and restarts the PC once, so that they start
#                    together with Windows
#   2                leaves them off, the way the ISO comes: nothing changes
# At the top it also asks which keyboard the PC has (by request): Brazilian (ABNT2, how the ISO comes) or American (the 60%
# ones, without the letter c with a cedilla). The answer is applied together with 1 or 2.
# SysMain and Prefetch already come on, whatever is chosen (extras.cmd); option 1 only makes sure of them.
# Closed without a choice, nothing changes and it asks again on the next login. After the choice, it does not come back:
# to switch later, there is Support\Competitive mode (the two .bat files do the same as this window).
# The task "FiveM OS Escolha" (tasks.ps1) opens it, through quiet.vbs. Log: C:\Windows\FiveMApps\choice-log.txt
# This file has accents: keep it in UTF-8 with BOM, or Windows PowerShell shows them wrong.
# setup.ps1 runs it once with -Preparar during the installation: it only leaves escolha.dll ready (the two Windows functions
# used below), so that the window does not have to compile it at the login and opens faster.
param([switch]$Preparar)
$ErrorActionPreference = 'SilentlyContinue'
$dll = "$env:SystemRoot\FiveMApps\escolha.dll"
$funcoes = '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c); [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);'
if ($Preparar) { Add-Type -Namespace FiveMOS -Name Escolha -MemberDefinition $funcoes -OutputAssembly $dll; exit }
$log = "$env:SystemRoot\FiveMApps\choice-log.txt"
function Log($t) { Add-Content -LiteralPath $log -Value "$(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')  $t" }
# the installation has not ended yet (it writes this file right before the final restart): next login
if (-not (Test-Path -LiteralPath "$env:SystemRoot\Setup\Scripts\concluido.txt")) { exit }

# The services of the check, with the way each one starts in a normal Windows. EventLog is the event log, which Fivem OS
# never turns off. WdiServiceHost and WdiSystemHost are the ones that DPS calls when it needs them.
$servicos = [ordered]@{ PcaSvc = 'auto'; DPS = 'auto'; DiagTrack = 'auto'; SysMain = 'auto'; DusmSvc = 'auto'; EventLog = 'auto'
    WdiServiceHost = 'demand'; WdiSystemHost = 'demand'; bam = 'system' }
$numero = @{ system = 1; auto = 2; demand = 3 }

# Option 1. Returns the ones that did not come back on.
function Ativar {
    $falta = @()
    foreach ($s in $servicos.Keys) {
        # DiagTrack is the only one whose file may not be in Windows (README.txt, item 87)
        if ($s -eq 'DiagTrack' -and -not (Test-Path -LiteralPath "$env:SystemRoot\System32\diagtrack.dll")) { $falta += $s; Log 'DiagTrack: o arquivo dele nao veio nesta ISO'; continue }
        # sc and not the registry: the keys of DPS, WdiServiceHost and WdiSystemHost do not let the Administrator write
        $r = "$(& "$env:SystemRoot\System32\sc.exe" config $s start= $servicos[$s] 2>&1)"
        if ((Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\$s").Start -eq $numero[$servicos[$s]]) { Log "${s}: ligado ($($servicos[$s]))" }
        else { $falta += $s; Log "AVISO: ${s}: nao ligou ($($r.Trim()))" }
    }
    # Prefetch at the Windows default, the same as Support\HDD and SSD
    $pf = 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters'
    foreach ($n in 'EnablePrefetcher', 'EnableSuperfetch') { Set-ItemProperty $pf -Name $n -Value 3 -Type DWord }
    foreach ($n in 'EnableBootTrace', 'SfTracingState') { Remove-ItemProperty $pf -Name $n }
    $rb = 'HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot'
    if (Test-Path $rb) { Set-ItemProperty $rb -Name Start -Value 1 -Type DWord }
    if ((Get-ItemProperty $pf).EnablePrefetcher -eq 3) { Log 'Prefetch: ligado' } else { $falta += 'Prefetch'; Log 'AVISO: Prefetch: nao ligou' }
    return $falta
}

# American keyboard: Windows stays in the same language, only the layout of the keys changes (with English as the language,
# as a .reg of Preload 00000409 does, Chrome and other programs could open in English). It counts right away for what is
# opened from now on. Without the module of Windows, the registry does it, and it counts after a restart.
function TecladoUS {
    $lcid = '0416'
    try {
        $l = Get-WinUserLanguageList -ErrorAction Stop
        if ("$($l[0].InputMethodTips[0])" -match '^([0-9A-Fa-f]{4}):') { $lcid = $Matches[1] }
        $dica = "${lcid}:00000409"
        $l[0].InputMethodTips.Clear()
        $l[0].InputMethodTips.Add($dica)
        Set-WinUserLanguageList $l -Force -ErrorAction Stop -WarningAction SilentlyContinue
        if (@((Get-WinUserLanguageList)[0].InputMethodTips) -notcontains $dica) { throw 'o Windows nao guardou' }
        Log "Teclado: americano ($dica)"
        $raizes = @('Registry::HKEY_USERS\.DEFAULT')
    } catch {
        Log "Teclado: americano, pelo registro ($($_.Exception.Message))"
        $raizes = 'HKCU:', 'Registry::HKEY_USERS\.DEFAULT'
    }
    # (.DEFAULT is the login screen: a password with symbols has to be typed with the same keys)
    foreach ($r in $raizes) {
        foreach ($k in 'Preload', 'Substitutes') {
            Remove-Item "$r\Keyboard Layout\$k" -Recurse -Force
            New-Item "$r\Keyboard Layout\$k" -Force | Out-Null
        }
        Set-ItemProperty "$r\Keyboard Layout\Preload" -Name '1' -Value "0000$lcid" -Type String
        if ($lcid -ne '0409') { Set-ItemProperty "$r\Keyboard Layout\Substitutes" -Name "0000$lcid" -Value '00000409' -Type String }
    }
}

# ------------------------------------------------------------------ Window
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
if (Test-Path -LiteralPath $dll) { Add-Type -Path $dll }
if (-not ('FiveMOS.Escolha' -as [type])) { Add-Type -Namespace FiveMOS -Name Escolha -MemberDefinition $funcoes }
[Windows.Forms.Application]::EnableVisualStyles()
[Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false)
function Cor([int]$n) { [Drawing.Color]::FromArgb($n, $n, $n) }
$margem = 36; $largura = 660; $util = $largura - 2 * $margem
$site = 'https://brenouccelli.github.io/fivemos/suporte'

$f = New-Object Windows.Forms.Form
$f.Text = 'Fivem OS'
$f.FormBorderStyle = [Windows.Forms.FormBorderStyle]::None
$f.StartPosition = [Windows.Forms.FormStartPosition]::Manual
$f.BackColor = Cor 28
$f.ForeColor = Cor 255
$f.TopMost = $true
$f.KeyPreview = $true

# Each piece goes below the one before: the height comes from the text itself, whatever the font.
$script:y = 0
function Texto([string]$t, [int]$antes, [string]$fonte, [single]$tam, [int]$cor, [string]$link) {
    if ($link) {
        $l = New-Object Windows.Forms.LinkLabel
        $l.TabStop = $false
        $l.LinkColor = Cor 255
        $l.ActiveLinkColor = Cor 205
        $l.LinkArea = New-Object Windows.Forms.LinkArea($t.IndexOf($link), $link.Length)
        # through Explorer: the site opens in the browser as in any click, and not as administrator, which is how this
        # window runs. The window stops staying on top of everything, so that the site shows up.
        $l.Add_LinkClicked({ $f.TopMost = $false; $f.ActiveControl = $null; Start-Process "$env:SystemRoot\explorer.exe" -ArgumentList $site })
    } else { $l = New-Object Windows.Forms.Label }
    $l.UseMnemonic = $false
    $l.AutoSize = $true
    $l.MaximumSize = New-Object Drawing.Size($util, 0)
    $l.Font = New-Object Drawing.Font($fonte, $tam)
    $l.ForeColor = Cor $cor
    $l.Text = $t
    $script:y += $antes
    $l.Location = New-Object Drawing.Point(($margem - 3), $script:y)
    $f.Controls.Add($l)
    $script:y += $l.PreferredSize.Height
}
function Botao([string]$t, [int]$antes, [int]$fundo, [int]$cor, [int]$emCima) {
    $b = New-Object Windows.Forms.Button
    $b.UseMnemonic = $false
    $b.TabStop = $false   # no button starts selected: a stray Enter or Space does not choose anything
    $b.FlatStyle = [Windows.Forms.FlatStyle]::Flat
    $b.FlatAppearance.BorderSize = 0
    $b.FlatAppearance.MouseOverBackColor = Cor $emCima
    $b.FlatAppearance.MouseDownBackColor = Cor $emCima
    $b.BackColor = Cor $fundo
    $b.ForeColor = Cor $cor
    $b.Font = New-Object Drawing.Font('Segoe UI Semibold', 11)
    $b.TextAlign = [Drawing.ContentAlignment]::MiddleLeft
    $b.Padding = New-Object Windows.Forms.Padding(12, 0, 0, 0)
    $b.Cursor = [Windows.Forms.Cursors]::Hand
    $b.Text = $t
    $b.Size = New-Object Drawing.Size($util, 46)
    $script:y += $antes
    $b.Location = New-Object Drawing.Point($margem, $script:y)
    $f.Controls.Add($b)
    $script:y += 46
    return $b
}
# the size follows the content, and the window stays in the middle of the screen
function Ajustar {
    $f.ClientSize = New-Object Drawing.Size($largura, ($script:y + 30))
    $a = [Windows.Forms.Screen]::PrimaryScreen.WorkingArea
    $f.Location = New-Object Drawing.Point(($a.X + [int](($a.Width - $f.Width) / 2)), ($a.Y + [int](($a.Height - $f.Height) / 2)))
}

# Keyboard: two buttons side by side, and the one that counts has a border
$script:us = $false
Texto 'Qual é o seu teclado?' 24 'Segoe UI' 11 255
$script:y += 10
$teclas = foreach ($i in 0, 1) {
    $b = New-Object Windows.Forms.Button
    $b.UseMnemonic = $false
    $b.TabStop = $false
    $b.FlatStyle = [Windows.Forms.FlatStyle]::Flat
    $b.FlatAppearance.MouseOverBackColor = Cor 64
    $b.FlatAppearance.MouseDownBackColor = Cor 64
    $b.BackColor = Cor 48
    $b.Font = New-Object Drawing.Font('Segoe UI', 10)
    $b.Cursor = [Windows.Forms.Cursors]::Hand
    $b.Text = ('Brasileiro (ABNT2, com Ç)', 'Americano (60%, sem Ç)')[$i]
    $b.Size = New-Object Drawing.Size((($util - 12) / 2), 40)
    $b.Location = New-Object Drawing.Point(($margem + $i * (($util - 12) / 2 + 12)), $script:y)
    $f.Controls.Add($b)
    $b
}
$script:y += 40
function MarcarTeclado([bool]$us) {
    $script:us = $us
    foreach ($i in 0, 1) {
        $sim = ($i -eq 1) -eq $us
        $teclas[$i].FlatAppearance.BorderSize = [int]$sim
        $teclas[$i].FlatAppearance.BorderColor = Cor 255
        $teclas[$i].ForeColor = Cor $(if ($sim) { 255 } else { 160 })
    }
    $f.ActiveControl = $null
}
$teclas[0].Add_Click({ MarcarTeclado $false })
$teclas[1].Add_Click({ MarcarTeclado $true })
MarcarTeclado $false

Texto 'Você joga FiveM competitivamente?' 24 'Segoe UI Light' 20 255
Texto "Na telagem, o servidor geralmente confere se alguns serviços do Windows estão ligados.`nNo Fivem OS eles vêm desligados, e isso pode virar suspeita de hack ou ban." 10 'Segoe UI' 10 205
$b1 = Botao '1    Ativar (recomendado)' 22 255 28 225
Texto 'Liga os serviços de volta, como em um Windows comum. O PC reinicia uma vez.' 6 'Segoe UI' 9.5 160
$b2 = Botao '2    Deixar desligado' 18 48 255 64
Texto 'Para quem não joga em servidor com telagem. Nada muda.' 6 'Segoe UI' 9.5 160
Texto 'No FPS e no input lag, a diferença é mínima.' 20 'Segoe UI' 9.5 160
# the link opens the Support page of the site (by request), where the choice can be switched later
Texto 'Para trocar depois, abra a nossa página de suporte do site.' 2 'Segoe UI' 9.5 160 'página de suporte do site'
Ajustar

$tempo = New-Object Windows.Forms.Timer
$tempo.Add_Tick({ $tempo.Stop(); $f.Close() })
$script:escolha = 0
function Escolher([int]$n) {
    if ($script:escolha) { return }
    $script:escolha = $n
    if ($n -eq 2) { if ($script:us) { $f.UseWaitCursor = $true; TecladoUS }; $f.Close(); return }
    foreach ($b in @($b1, $b2) + $teclas) { $b.Enabled = $false }
    $f.UseWaitCursor = $true
    $f.Refresh()
    if ($script:us) { TecladoUS }
    Log 'Escolha 1: ligando os servicos'
    $falta = @(Ativar)
    $f.Controls.Clear(); $script:y = 0
    Texto 'Pronto' 28 'Segoe UI Light' 20 255
    Texto 'Os serviços voltam junto com o Windows. O PC vai reiniciar.' 10 'Segoe UI' 10 205
    if ($falta.Count) { Texto "Não voltou: $($falta -join ', '). O resto foi ligado." 6 'Segoe UI' 10 205 }
    Ajustar
    $tempo.Interval = $(if ($falta.Count) { 8000 } else { 5000 })
    $tempo.Start()
}
$b1.Add_Click({ Escolher 1 })
$b2.Add_Click({ Escolher 2 })
$f.Add_KeyDown({
    if ('D1', 'NumPad1' -contains "$($_.KeyCode)") { Escolher 1 }
    elseif ('D2', 'NumPad2' -contains "$($_.KeyCode)") { Escolher 2 }
})
# opened by a hidden process, the window can start hidden too: shows it again and brings it to the front. Nothing starts
# selected (the link would get a dotted box, and Enter would open it)
$f.Add_Shown({ $f.ActiveControl = $null; [void][FiveMOS.Escolha]::ShowWindow($f.Handle, 5); $f.Activate(); [void][FiveMOS.Escolha]::SetForegroundWindow($f.Handle) })
[void]$f.ShowDialog()
if (-not $script:escolha) { Log 'Fechada sem escolher: pergunta de novo no proximo login'; exit }
if ($script:escolha -eq 2) { Log 'Escolha 2: os servicos ficam desligados, como a ISO vem' }
Unregister-ScheduledTask -TaskName 'FiveM OS Escolha' -Confirm:$false
if ($script:escolha -eq 1) { shutdown.exe /r /t 0 }
