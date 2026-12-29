# FIVEM OS - first login (comes from Build-ISO and takes the place of the setup.ps1 of the ISO)
# There is only ONE window now, with a 0 to 100% bar. The window only shows the progress: the work runs hidden (this
# same file, with -Trabalho), one thing after the other:
#   1) the tweaks of the ISO, the same as before: telemetry tasks, black background, visual effects, dark mode,
#      notifications, power, keyboard and mouse, boot, FPS, Spotify Lite, FiveM, RAM and tweaks;
#   2) FiveMExtras (it used to be the second window): 7-Zip, K-Lite, Chrome, Steam, Discord, Rockstar, registry and
#      cleanup;
#   3) Remote Desktop Connection out (Windows' own uninstaller, off the screen).
# While all of this runs, a watcher closes the "Restrictions" notice and minimizes Chrome if it opens by itself (and, if
# Spotify Lite needs the window of its installer, puts that window in front of everything).
# To be faster, the downloads (Spotify Lite, FiveM, Chrome, Steam, Discord and Rockstar) start right at the beginning,
# while Windows is still preparing the desktop. During the installation the Windows sound is stopped (no notice sounds);
# it comes back at 99%.
# At the end, the final screen shows up in place of the "You're about to be signed out" notice and the PC restarts by
# itself (full restart).
# If the PC turns off halfway, the task WindowsUltraLite-Retomar runs everything again on the next login.
# Logs: C:\Windows\Setup\Scripts\setup-log.txt (this part) and C:\Windows\FiveMExtras-log.txt (FiveMExtras).
param([switch]$Trabalho, [int]$Janela = 0)
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
$pasta = 'C:\Windows\Setup\Scripts'
$marca = "$pasta\concluido.txt"
$prog = "$env:SystemRoot\FiveMOS-progresso.txt"   # "NN text": the one doing the work writes it, the window with the bar reads it
$frase = 'Aproveite Seu ABUTRE By Claude Brenkz Ousado & QTA'

# Final screen (in place of Windows' "You're about to be signed out" notice). 5 seconds and it restarts (it used to be
# 15).
# The Close button only closes the window, as in the Windows notice: the restart comes anyway.
function TelaFinal {
    $fim = (Get-Date).AddSeconds(5)
    $mostrou = $false
    try {
        Add-Type -AssemblyName System.Windows.Forms, System.Drawing -ErrorAction Stop
        try { Add-Type -Namespace FiveMOS -Name Frente -ErrorAction Stop -MemberDefinition '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);' } catch { }
        $azul = [Drawing.Color]::FromArgb(0, 99, 177)
        $f = New-Object Windows.Forms.Form
        $f.Text = 'FiveM OS'
        $f.FormBorderStyle = [Windows.Forms.FormBorderStyle]::None
        $f.StartPosition = [Windows.Forms.FormStartPosition]::CenterScreen
        $f.TopMost = $true
        $f.BackColor = $azul
        $f.ForeColor = [Drawing.Color]::White
        $titulo = New-Object Windows.Forms.Label
        $titulo.UseMnemonic = $false   # without this the "&" of the sentence disappeared
        $titulo.AutoSize = $true
        $titulo.Font = New-Object Drawing.Font('Segoe UI Light', 20)
        $titulo.Text = $frase
        $titulo.Location = New-Object Drawing.Point(26, 22)
        $texto = New-Object Windows.Forms.Label
        $texto.UseMnemonic = $false
        $texto.AutoSize = $true
        $texto.Font = New-Object Drawing.Font('Segoe UI', 10)
        $texto.Text = 'FiveM OS: instalacao finalizada. O PC vai reiniciar.'
        $texto.Location = New-Object Drawing.Point(29, 84)
        $botao = New-Object Windows.Forms.Button
        $botao.Text = 'Close'
        $botao.FlatStyle = [Windows.Forms.FlatStyle]::Flat
        $botao.FlatAppearance.BorderColor = [Drawing.Color]::White
        $botao.BackColor = $azul
        $botao.ForeColor = [Drawing.Color]::White
        $botao.Font = New-Object Drawing.Font('Segoe UI', 10)
        $botao.Size = New-Object Drawing.Size(120, 34)
        $f.Controls.AddRange(@($titulo, $texto, $botao))
        $larg = [Math]::Max(640, $titulo.PreferredWidth + 56)
        $f.ClientSize = New-Object Drawing.Size($larg, 190)
        $botao.Location = New-Object Drawing.Point(($larg - 144), 134)
        $f.AcceptButton = $botao
        $botao.Add_Click({ $f.Close() })
        $tempo = New-Object Windows.Forms.Timer
        $tempo.Interval = 5000
        $tempo.Add_Tick({ $tempo.Stop(); $f.Close() })
        # opened by the hidden work, the window can inherit "hidden" the first time: shows it again
        $f.Add_Shown({ $tempo.Start(); try { [void][FiveMOS.Frente]::ShowWindow($f.Handle, 5) } catch { }; $f.Activate() })
        [void]$f.ShowDialog()
        $tempo.Dispose(); $f.Dispose()
        $mostrou = $true
    } catch { }
    Remove-Item $prog -Force -ErrorAction SilentlyContinue
    if (-not $mostrou) {
        # without the window: Windows' own notice, with the sentence as its text
        shutdown.exe /r /t 5 /c $frase
        if ($LASTEXITCODE -eq 0) { Start-Sleep 120; return }
    }
    $resta = ($fim - (Get-Date)).TotalMilliseconds
    if ($resta -gt 0) { Start-Sleep -Milliseconds ([int]$resta) }
    shutdown.exe /r /f /t 0
    if ($LASTEXITCODE -ne 0) { Restart-Computer -Force }
    Start-Sleep 120   # the restart closes this window
}

function LerProgresso {
    try {
        $fs = New-Object IO.FileStream($prog, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]'ReadWrite, Delete')
        try { $t = (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Dispose() }
        if ($t -match '^\s*(\d{1,3})\s+([^\r\n]*)') { return @([Math]::Min(100, [int]$Matches[1]), $Matches[2].Trim()) }
    } catch { }
    return $null
}

function Barra([int]$p, [string]$txt, [TimeSpan]$dt) {
    try {
        $w = [Console]::WindowWidth
        if ($w -lt 30) { $w = 80 }
        $n = [Math]::Max(10, [Math]::Min(50, $w - 14))
        $c = [int][Math]::Floor($n * $p / 100)
        [Console]::SetCursorPosition(0, 6)
        Write-Host '   ' -NoNewline
        Write-Host ([string][char]0x2588 * $c) -NoNewline -ForegroundColor Green
        Write-Host ([string][char]0x2591 * ($n - $c)) -NoNewline -ForegroundColor DarkGray
        Write-Host (' {0,3}%  ' -f $p) -ForegroundColor White
        [Console]::SetCursorPosition(0, 8)
        $l = ('   ' + $txt).PadRight($w - 1)
        Write-Host $l.Substring(0, $w - 1)
        Write-Host (('   Tempo: {0:00}:{1:00}' -f [Math]::Floor($dt.TotalMinutes), $dt.Seconds).PadRight($w - 1)) -ForegroundColor DarkGray
        $Host.UI.RawUI.WindowTitle = "FiveM OS - $p%"
    } catch { }
}

# ==================== WINDOW (only the bar) ====================
if (-not $Trabalho) {
    if (Test-Path $marca) { Write-Host 'FiveM OS: configuracao ja concluida antes.'; exit }
    try {
        Add-Type -Namespace FiveMOS -Name Tela -ErrorAction Stop -MemberDefinition @'
[DllImport("kernel32.dll")] public static extern IntPtr GetStdHandle(int h);
[DllImport("kernel32.dll")] public static extern bool GetConsoleMode(IntPtr h, out uint m);
[DllImport("kernel32.dll")] public static extern bool SetConsoleMode(IntPtr h, uint m);
[DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();
[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
'@
        # no "quick edit": a click inside the window does not pause anything
        $h = [FiveMOS.Tela]::GetStdHandle(-10); [uint32]$m = 0
        if ([FiveMOS.Tela]::GetConsoleMode($h, [ref]$m)) { [void][FiveMOS.Tela]::SetConsoleMode($h, [uint32](([int64]$m -band (-bnot [int64]0x40)) -bor 0x80)) }
        [void][FiveMOS.Tela]::ShowWindow([FiveMOS.Tela]::GetConsoleWindow(), 9)   # if it opened minimized, it shows up
    } catch { }
    try { [Console]::CursorVisible = $false } catch { }
    Clear-Host
    Write-Host ''
    Write-Host '  ==============================================================' -ForegroundColor DarkCyan
    Write-Host '    FIVEM OS - deixando o Windows pronto' -ForegroundColor Cyan
    Write-Host '    NAO desligue o PC. Ele reinicia sozinho quando chegar em 100%.' -ForegroundColor Yellow
    Write-Host '  ==============================================================' -ForegroundColor DarkCyan
    Remove-Item $prog -Force -ErrorAction SilentlyContinue
    $eu = if ($PSCommandPath) { $PSCommandPath } else { "$pasta\setup.ps1" }
    $trab = $null
    try {
        $trab = Start-Process powershell.exe -WindowStyle Hidden -PassThru -ErrorAction Stop -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$eu`" -Trabalho -Janela $PID"
        $null = $trab.Handle
    } catch { $trab = $null }
    if ($trab) {
        $inicio = Get-Date; $pct = 0; $txt = 'Esperando a area de trabalho ficar pronta...'
        while ($true) {
            $l = LerProgresso
            if ($l -and $l[0] -ge $pct) { $pct = $l[0]; $txt = $l[1] }
            Barra $pct $txt ((Get-Date) - $inicio)
            if ($pct -ge 100 -or $trab.HasExited) { break }
            Start-Sleep -Milliseconds 500
        }
        $l = LerProgresso
        if ($l -and $l[0] -ge $pct) { $pct = $l[0]; $txt = $l[1] }
        Barra $pct $txt ((Get-Date) - $inicio)
        if ($pct -ge 100) { TelaFinal; exit }
        try { [Console]::SetCursorPosition(0, 11); [Console]::CursorVisible = $true } catch { }
        if (Test-Path $marca) { Write-Host '  FiveM OS: configuracao ja concluida antes.'; exit }
        Write-Host "  A configuracao parou antes do fim (codigo $($trab.ExitCode)). Veja C:\Windows\Setup\Scripts\setup-log.txt" -ForegroundColor Yellow
        Write-Host '  Ela recomeca sozinha no proximo login: reinicie o PC.' -ForegroundColor Yellow
        Read-Host '  Enter para fechar' | Out-Null
        exit 1
    }
    # the hidden work could not be opened: runs right here, in this window (without the bar)
    try { [Console]::CursorVisible = $true } catch { }
    Write-Host ''
}

# ==================== WORK (hidden) ====================
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Start-Transcript -Path "$pasta\setup-log.txt" -Append | Out-Null
function Chave($k) { if (-not (Test-Path $k)) { New-Item $k -Force | Out-Null } }  # creates the key only if it does not exist
function Progresso([int]$n, [string]$t) {
    Write-Host "[$n%] $t" -ForegroundColor Cyan
    for ($i = 0; $i -lt 10; $i++) { try { [IO.File]::WriteAllText($prog, "$n $t"); return } catch { Start-Sleep -Milliseconds 100 } }
}

Write-Host "===== FIVEM OS - CONFIGURACAO FINAL ($(Get-Date)) =====" -ForegroundColor Green
if (Test-Path $marca) { Write-Host 'Configuracao ja concluida antes.'; Stop-Transcript | Out-Null; exit }
Progresso 0 'Esperando a area de trabalho ficar pronta...'
# Faster (by request): what does not touch the desktop starts right now, while Windows is still preparing the first
# login (in the VM that part takes more than 1 minute): the sound stopped, the downloads, the task that resumes and the
# watcher.

# No error sounds (by request): the Windows sound (Windows Audio service) is stopped during the installation. The
# "Restrictions" notice and the administrator prompt that Discord asks for (which is declined by itself) used to make a
# sound. The service is NOT disabled: it comes back at 99% and, in any case, on the restart at the end.
$somParado = $false
try {
    if ((Get-Service Audiosrv -ErrorAction Stop).Status -eq 'Running') {
        Stop-Service Audiosrv -Force -NoWait -ErrorAction Stop
        $somParado = $true
        Write-Host 'Som: parado durante a instalacao (volta em 99%)'
    }
} catch { Write-Host "  (nao deu para parar o som: $($_.Exception.Message))" -ForegroundColor DarkYellow }

# Early downloads: Spotify Lite, FiveM, Chrome, Steam, Discord and Rockstar Games Launcher start downloading now, hidden
# (FiveMExtras\download.ps1, 2 at a time), while the rest goes on. Each one used to be downloaded only when it was time
# to install it. Whoever uses a file waits for it to arrive; if a download fails, the file is downloaded the old way.
$preDir = Join-Path $env:TEMP 'FiveMApps'
$prePid = Join-Path $preDir 'baixando.pid'
$pre = $null
try {
    New-Item -ItemType Directory -Force -Path $preDir -ErrorAction Stop | Out-Null
    Remove-Item $prePid -Force -ErrorAction SilentlyContinue
    $preScript = 'C:\Windows\FiveMExtras\download.ps1'
    if (Test-Path $preScript) {
        $pre = Start-Process powershell.exe -WindowStyle Hidden -PassThru -ErrorAction Stop -ArgumentList "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$preScript`" -Pasta `"$preDir`""
        $null = $pre.Handle   # (holds the process: its number does not go to another program while the installation runs)
        [IO.File]::WriteAllText($prePid, "$($pre.Id)")
        Write-Host "Downloads adiantados: comecaram ($preDir)"
    }
} catch { Write-Host "  (os downloads adiantados nao comecaram: $($_.Exception.Message))" -ForegroundColor DarkYellow }
# A file from the early download: waits for it to arrive (while download.ps1 runs) and returns its path, or nothing. The
# bar shows how many MB have arrived.
function Adiantado([string]$nome, [int]$n, [string]$txt, [int]$totalMB = 0) {
    $f = Join-Path $preDir $nome
    while (-not (Test-Path $f) -and -not (Test-Path "$f.falhou")) {
        if (-not $pre -or $pre.HasExited) { break }
        $mb = [Math]::Floor([double](Get-Item "$f.part" -ErrorAction SilentlyContinue).Length / 1MB)
        $de = if ($totalMB) { " de $totalMB" } else { '' }
        try { [IO.File]::WriteAllText($prog, "$n $txt $mb$de MB") } catch { }
        Start-Sleep -Milliseconds 500
    }
    if ((Test-Path $f) -and (Get-Item $f).Length -gt 100KB) { return $f }
    return $null
}

# If the PC restarts halfway, this task runs the script again on the next login (removed at the end)
try {
    $acao = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File C:\Windows\Setup\Scripts\setup.ps1"
    $gat  = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
    $pri  = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest
    Register-ScheduledTask -TaskName "WindowsUltraLite-Retomar" -Action $acao -Trigger $gat -Principal $pri -Force | Out-Null
} catch { }

# Watcher of the installation (by request, after build -10): while the installation runs, the "Restrictions" notice
# ("This operation has been cancelled due to restrictions in effect on this computer") is closed as soon as it shows up,
# and each new Google Chrome window is minimized (only once: if you open it again after 10 seconds, it stays open). In
# build -10 both showed up in the first run of Discord (63%); in build -8, at 97%. It runs in the background, along with
# the rest, and ends on the restart. Frente(): used by plan B of Spotify Lite (the window of its installer in front of
# everything).
try {
    Add-Type -ErrorAction Stop -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

public static class FiveMOSVigia {
    delegate bool Cada(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(Cada f, IntPtr l);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, uint c);
    [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int i);
    [DllImport("user32.dll")] static extern int GetWindowTextLength(IntPtr h);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, uint m, IntPtr w, IntPtr l);
    [DllImport("user32.dll")] static extern bool ShowWindowAsync(IntPtr h, int c);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr h, IntPtr depois, int x, int y, int cx, int cy, uint f);
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);

    static readonly object trava = new object();
    static readonly HashSet<IntPtr> avisosFechados = new HashSet<IntPtr>();
    static readonly Dictionary<IntPtr, DateTime> chromeMinimizado = new Dictionary<IntPtr, DateTime>();
    static readonly Dictionary<uint, string> nomes = new Dictionary<uint, string>();
    static readonly List<string> registro = new List<string>();
    static Thread fio;

    public static int Avisos() { lock (trava) { return avisosFechados.Count; } }
    public static int Chrome() { lock (trava) { return chromeMinimizado.Count; } }
    // the time of each notice closed (and which program it came from) and of each Chrome minimized, for the log
    public static string[] Registro() { lock (trava) { return registro.ToArray(); } }

    static string Nome(uint pid) {
        string n;
        if (nomes.TryGetValue(pid, out n)) return n;
        try { using (Process p = Process.GetProcessById((int)pid)) { n = p.ProcessName.ToLowerInvariant(); } } catch { n = ""; }
        nomes[pid] = n;
        return n;
    }

    static void Rodada() {
        DateTime agora = DateTime.UtcNow;
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            if (!IsWindowVisible(h)) return true;
            StringBuilder c = new StringBuilder(64);
            GetClassName(h, c, 64);
            if (c.ToString() == "#32770") {
                // "Restrictions" notice: closes it (WM_CLOSE, the same as clicking OK)
                StringBuilder t = new StringBuilder(64);
                GetWindowText(h, t, 64);
                if (t.ToString().StartsWith("Restri")) {
                    PostMessage(h, 0x0010, IntPtr.Zero, IntPtr.Zero);
                    bool novo;
                    lock (trava) { novo = avisosFechados.Add(h); }
                    if (novo) {
                        uint dono;
                        GetWindowThreadProcessId(h, out dono);
                        string quem = Nome(dono);
                        lock (trava) { registro.Add(DateTime.Now.ToString("HH:mm:ss") + " aviso Restrictions fechado (janela do " + quem + ")"); }
                    }
                }
                return true;
            }
            // Chrome: only the main window (without an owner, with a title, and not a tool window)
            if (IsIconic(h) || GetWindow(h, 4) != IntPtr.Zero) return true;
            if ((GetWindowLong(h, -20) & 0x80) != 0 || GetWindowTextLength(h) == 0) return true;
            DateTime quando = DateTime.MinValue;
            bool conhecida;
            lock (trava) { conhecida = chromeMinimizado.TryGetValue(h, out quando); }
            if (conhecida && (agora - quando).TotalSeconds > 10) return true;   // you opened it again: it stays open
            uint pid;
            GetWindowThreadProcessId(h, out pid);
            if (Nome(pid) != "chrome") return true;
            ShowWindowAsync(h, 6);   // SW_MINIMIZE
            if (!conhecida) { lock (trava) { chromeMinimizado[h] = agora; registro.Add(DateTime.Now.ToString("HH:mm:ss") + " Chrome minimizado"); } }
            return true;
        }, IntPtr.Zero);
    }

    // Windows of a program that needs a click (the Spotify Lite installer in plan B): if one is minimized, it comes
    // back; and it stays on top of all the others (HWND_TOPMOST), without changing its place or its size.
    public static int Frente(int pid) {
        int n = 0;
        EnumWindows(delegate (IntPtr h, IntPtr l) {
            if (!IsWindowVisible(h)) return true;
            uint dono;
            GetWindowThreadProcessId(h, out dono);
            if (dono != (uint)pid) return true;
            if (IsIconic(h)) ShowWindowAsync(h, 9);   // SW_RESTORE
            SetWindowPos(h, new IntPtr(-1), 0, 0, 0, 0, 0x0001 | 0x0002 | 0x0040);   // NOSIZE | NOMOVE | SHOWWINDOW
            if (n == 0) SetForegroundWindow(h);
            n++;
            return true;
        }, IntPtr.Zero);
        return n;
    }

    public static void Iniciar() {
        if (fio != null) return;
        fio = new Thread(delegate () {
            int n = 0;
            while (true) {
                try { if (++n % 50 == 0) nomes.Clear(); Rodada(); } catch { }
                Thread.Sleep(100);
            }
        });
        fio.IsBackground = true;
        fio.Start();
    }
}
'@
    [FiveMOSVigia]::Iniciar()
    Write-Host 'Vigia: aviso "Restrictions" fechado e Chrome minimizado durante a instalacao'
} catch { Write-Host "  (o vigia do aviso Restrictions e do Chrome nao carregou: $($_.Exception.Message))" -ForegroundColor DarkYellow }

# Waits for the desktop to be ready (nothing is touched during the welcome screen of the first login). Checks every 1
# second (it used to be every 5) and, after the screen goes away, waits 5 seconds (it used to be 20) for Windows to
# finish opening the desktop.
$t = 0
while (-not (Get-Process explorer -ErrorAction SilentlyContinue) -and $t -lt 600) { Start-Sleep 1; $t++ }
Progresso 1 'Esperando a tela de boas-vindas do Windows terminar...'
while ((Get-Process LogonUI, FirstLogonAnim -ErrorAction SilentlyContinue) -and $t -lt 900) { Start-Sleep 1; $t++ }
Progresso 2 'Area de trabalho pronta. Comecando...'
Start-Sleep 5

# 1) Scheduled telemetry/diagnostics tasks (Defrag/TRIM are KEPT)
Progresso 3 'Desligando tarefas agendadas de telemetria...'
$tarefas = @(
 '\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser',
 '\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser Exp',
 '\Microsoft\Windows\Application Experience\ProgramDataUpdater',
 '\Microsoft\Windows\Application Experience\StartupAppTask',
 '\Microsoft\Windows\Application Experience\MareBackup',
 '\Microsoft\Windows\Application Experience\PcaPatchDbTask',
 '\Microsoft\Windows\Autochk\Proxy',
 '\Microsoft\Windows\Customer Experience Improvement Program\Consolidator',
 '\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip',
 '\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector',
 '\Microsoft\Windows\DiskFootprint\Diagnostics',
 '\Microsoft\Windows\Feedback\Siuf\DmClient',
 '\Microsoft\Windows\Feedback\Siuf\DmClientOnScenarioDownload',
 '\Microsoft\Windows\Windows Error Reporting\QueueReporting',
 '\Microsoft\Windows\Maps\MapsUpdateTask',
 '\Microsoft\Windows\Maps\MapsToastTask',
 '\Microsoft\Windows\CloudExperienceHost\CreateObjectTask',
 '\Microsoft\Windows\Flighting\FeatureConfig\UsageDataReporting',
 '\Microsoft\Windows\Flighting\OneSettings\RefreshCache',
 '\Microsoft\Windows\PI\Sqm-Tasks',
 '\Microsoft\Windows\Power Efficiency Diagnostics\AnalyzeSystem',
 '\Microsoft\Windows\Maintenance\WinSAT',
 '\Microsoft\Windows\Location\Notifications',
 '\Microsoft\Windows\Location\WindowsActionDialog',
 '\Microsoft\XblGameSave\XblGameSaveTask',
 '\Microsoft\Windows\Shell\FamilySafetyMonitor',
 '\Microsoft\Windows\Shell\FamilySafetyRefreshTask',
 '\Microsoft\Windows\Windows Media Sharing\UpdateLibrary',
 # updates of the Store apps: the service that does them is off, and the Calculator stayed with an update stuck in Start.
 # Some of these only let SYSTEM turn them off: cleanup.cmd does it again at every boot
 '\Microsoft\Windows\InstallService\ScanForUpdates',
 '\Microsoft\Windows\InstallService\ScanForUpdatesAsUser',
 '\Microsoft\Windows\InstallService\SmartRetry',
 '\Microsoft\Windows\InstallService\WakeUpAndContinueUpdates',
 '\Microsoft\Windows\InstallService\WakeUpAndScanForUpdates',
 '\Microsoft\Windows\WindowsUpdate\Automatic App Update'
)
foreach ($tf in $tarefas) {
    $i = $tf.LastIndexOf('\')
    Disable-ScheduledTask -TaskPath ($tf.Substring(0, $i + 1)) -TaskName ($tf.Substring($i + 1)) -ErrorAction SilentlyContinue | Out-Null
}

# 1b) Black background, without a picture
Progresso 5 'Fundo de tela preto...'
Set-ItemProperty "HKCU:\Control Panel\Desktop" WallPaper ""
Set-ItemProperty "HKCU:\Control Panel\Colors" Background "0 0 0"
Add-Type 'using System.Runtime.InteropServices; public class W { [DllImport("user32.dll")] public static extern int SystemParametersInfo(int a, int b, string c, int d); [DllImport("user32.dll")] public static extern bool SetSysColors(int n, int[] e, int[] v); }'
[W]::SystemParametersInfo(20, 0, "", 3) | Out-Null
[W]::SetSysColors(1, @(1), @(0)) | Out-Null

# 1b2) Custom visual effects
Progresso 6 'Efeitos visuais...'
& "$pasta\visual.ps1"

# 1c) Dark mode and notifications off
Progresso 7 'Modo escuro e notificacoes desligadas...'
$tp = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize"
Chave $tp
Set-ItemProperty $tp AppsUseLightTheme 0 -Type DWord
Set-ItemProperty $tp SystemUsesLightTheme 0 -Type DWord
# Notifications OFF and no action center icon (machine + user policy)
foreach ($r in "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Explorer","HKCU:\Software\Policies\Microsoft\Windows\Explorer") { Chave $r; Set-ItemProperty $r DisableNotificationCenter 1 -Type DWord }
foreach ($r in "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\PushNotifications","HKCU:\Software\Policies\Microsoft\Windows\CurrentVersion\PushNotifications") { Chave $r; Set-ItemProperty $r NoToastApplicationNotification 1 -Type DWord; Set-ItemProperty $r NoToastApplicationNotificationOnLockScreen 1 -Type DWord }
$pn = "HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications"; Chave $pn
Set-ItemProperty $pn ToastEnabled 0 -Type DWord; Set-ItemProperty $pn LockScreenToastEnabled 0 -Type DWord
$ns = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Notifications\Settings"; Chave $ns
Set-ItemProperty $ns NOC_GLOBAL_SETTING_ALLOW_TOASTS_ABOVE_LOCK 0 -Type DWord
Set-ItemProperty $ns NOC_GLOBAL_SETTING_ALLOW_CRITICAL_TOASTS_ABOVE_LOCK 0 -Type DWord
Set-ItemProperty $ns NOC_GLOBAL_SETTING_ALLOW_NOTIFICATION_SOUND 0 -Type DWord
# Search and Task View hidden, fast keyboard, Focus Assist rules off
Progresso 8 'Pesquisa, teclado e Assistente de Foco...'
& "$pasta\preferencias.ps1"
# Text cursor without blinking (by request): "None" in Keyboard Properties. -1 = does not blink
Set-ItemProperty 'HKCU:\Control Panel\Desktop' CursorBlinkRate '-1' -Type String
# File Explorer with "Hidden items" checked (by request). The protected files of Windows stay hidden
$adv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Chave $adv
Set-ItemProperty $adv Hidden 1 -Type DWord
# Apply now (the desktop is ready, so it is safe to restart Explorer)
Progresso 9 'Aplicando (o Explorador reinicia)...'
Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
# Windows opens Explorer again by itself: waits for it to come back (at most 5 seconds; it always used to be 5)
Start-Sleep 1
for ($i = 0; $i -lt 16 -and -not (Get-Process explorer -ErrorAction SilentlyContinue); $i++) { Start-Sleep -Milliseconds 250 }

# 2) Power: promax plan (installed by SetupComplete; applied again on every boot/login by the task
#    WindowsUltraLite-PlanoEnergia). If something failed there, installs it now.
Progresso 10 'Plano de energia promax...'
$pe = "$env:windir\WindowsUltraLite\plano-energia.ps1"
if (-not (Get-ScheduledTask 'WindowsUltraLite-PlanoEnergia' -ErrorAction SilentlyContinue)) { $pe = "$pasta\plano-energia.ps1"; & $pe -Instalar }
else { & $pe }
# Less delay and fewer interruptions on the keyboard and mouse
Progresso 11 'Teclado e mouse com menos atraso...'
& "$pasta\entrada.ps1"
# American keyboard (ENG) added beside the Brazilian one (by request), for the 60% keyboards without the cedilla. The
# Brazilian one stays first, so nothing changes for whoever has an ABNT2; Win+Space or the POR/ENG button next to the
# clock switches. Windows stays in Portuguese. If the module of Windows fails, the registry does it.
try {
    $idiomas = Get-WinUserLanguageList -ErrorAction Stop
    if (@($idiomas | ForEach-Object { $_.LanguageTag }) -notcontains 'en-US') {
        $idiomas.Add('en-US')
        Set-WinUserLanguageList $idiomas -Force -ErrorAction Stop -WarningAction SilentlyContinue
    }
    if (@(Get-WinUserLanguageList | ForEach-Object { $_.LanguageTag }) -notcontains 'en-US') { throw 'o Windows nao guardou' }
    Write-Host 'Teclado americano (ENG): adicionado'
} catch {
    $pre = 'HKCU:\Keyboard Layout\Preload'; Chave $pre
    $jaTem = (Get-Item $pre).Property | Where-Object { $_ -match '^\d+$' }
    if (@($jaTem | ForEach-Object { (Get-ItemProperty $pre).$_ }) -notcontains '00000409') {
        $proximo = 1 + [int](@($jaTem | ForEach-Object { [int]$_ }) | Measure-Object -Maximum).Maximum
        Set-ItemProperty $pre "$proximo" '00000409' -Type String
    }
    Write-Host "Teclado americano (ENG): adicionado pelo registro ($($_.Exception.Message))"
}
# Boot without the logo and without texts (keeps the spinning dots)
Progresso 12 'Boot sem logo...'
foreach ($c in 'custom:16000067', 'custom:16000068') { bcdedit /set "{globalsettings}" $c true 2>$null | Out-Null }

# 3) Tweaks for FiveM + the task that applies the NVIDIA part when the driver is installed
Progresso 13 'Ajustes de FPS...'
& "$pasta\ajustes-fps.ps1" -Instalar

# 4) Spotify Lite: it does not come in the ISO. Downloads it from its creators' GitHub (TeamAntiLag), checks that it is
#    the same file and installs it BY ITSELF, without a window (by request). Its installer (InstallForge) has no silent
#    mode: the /S used before was ignored and the window asked for Next. Now the script does the same as clicking Next
#    all the way: it copies the files to the installer's default folder (%APPDATA%\Spotify), creates the shortcuts on
#    the Desktop and in Start (Team AntiLag\Spotify Lite) and the entry in Apps & features. The installer is a program
#    with a 7z package attached at the end; 7-Zip opens that package.
# In builds -10 and -11 this failed on Windows (and opened the installer with a window): 5 files of the package have "\"
# in the name, and the Windows 7-Zip replaces that "\" with another character. Now those 5 are left out (see
# ExtrairSpotifyLite). If it still fails, the installer opens IN FRONT of everything so that you can click Next (plan B,
# further below).
$spot = "$pasta\Apps\Spotify-Lite.exe"
$slHash = '5D65D6D83611BD8881472A880BD3960A66F252D54BA32D1B135212F4262E7EB2'
if (-not (Test-Path $spot)) {
    # normally it already came in the early download: checks that it is the same file and puts it in place
    Progresso 14 'Baixando o Spotify Lite (github.com/TeamAntiLag)...'
    $slPre = Adiantado 'Spotify-Lite.exe' 14 'Baixando o Spotify Lite (github.com/TeamAntiLag)...' 85
    if ($slPre) {
        try {
            if ((Get-FileHash $slPre -Algorithm SHA256 -ErrorAction Stop).Hash -eq $slHash) {
                New-Item -ItemType Directory -Path (Split-Path $spot) -Force | Out-Null
                Move-Item $slPre $spot -Force -ErrorAction Stop
                Write-Host '  Spotify Lite: veio no download adiantado (conferido)'
            } else {
                Write-Host '  download adiantado do Spotify Lite: nao e o mesmo arquivo que vinha na ISO; baixando de novo' -ForegroundColor Yellow
                Remove-Item $slPre -Force -ErrorAction SilentlyContinue
            }
        } catch { Write-Host "  (download adiantado do Spotify Lite: $($_.Exception.Message))" -ForegroundColor DarkYellow }
    }
}
if (-not (Test-Path $spot)) {
    Progresso 14 'Baixando o Spotify Lite (github.com/TeamAntiLag)...'
    $slUrl = 'https://github.com/TeamAntiLag/SpotifyLite/releases/download/v1.0.0/Spotify-Lite.exe'
    $slMB = 85   # size of the file: 89,453,998 bytes
    New-Item -ItemType Directory -Path (Split-Path $spot) -Force | Out-Null
    # internet: waits for github.com to answer (at most 2 minutes). No ping: some networks block it.
    for ($slI = 0; $slI -lt 24; $slI++) { try { [void][Net.Dns]::GetHostAddresses('github.com'); break } catch { Start-Sleep 5 } }
    $curl = "$env:SystemRoot\System32\curl.exe"
    $cerr = Join-Path $env:TEMP 'FiveMOS-curl.txt'
    for ($slI = 1; $slI -le 3 -and -not (Test-Path $spot); $slI++) {
        Remove-Item "$spot.part" -Force -ErrorAction SilentlyContinue
        try {
            if ((Test-Path $curl) -and $slI -lt 3) {
                # Windows' curl.exe: gives up if it stays below 50 KB/s for 1 minute (a stuck try used to go 10 minutes
                # without any sign) and the bar shows how many MB have arrived. --ssl-no-revoke: does not stop if
                # Windows cannot check whether the certificate was revoked (the file is checked by its SHA-256 anyway)
                Remove-Item $cerr -Force -ErrorAction SilentlyContinue
                $c = Start-Process $curl -WindowStyle Hidden -PassThru -ArgumentList "-L -f -s -S --ssl-no-revoke --connect-timeout 30 --speed-limit 51200 --speed-time 60 --max-time 1800 --stderr `"$cerr`" -o `"$spot.part`" $slUrl"
                $null = $c.Handle
                while (-not $c.WaitForExit(2000)) {
                    $mb = [Math]::Floor([double](Get-Item "$spot.part" -ErrorAction SilentlyContinue).Length / 1MB)
                    try { [IO.File]::WriteAllText($prog, "14 Baixando o Spotify Lite (github.com/TeamAntiLag)... $mb de $slMB MB") } catch { }
                }
                if ($c.ExitCode -ne 0) { throw "curl parou com o codigo $($c.ExitCode) $((Get-Content $cerr -ErrorAction SilentlyContinue) -join ' ')" }
            } else {
                # last try (or a Windows without curl.exe): PowerShell's own download
                Progresso 14 'Baixando o Spotify Lite (github.com/TeamAntiLag), outra tentativa...'
                Invoke-WebRequest -Uri $slUrl -OutFile "$spot.part" -UseBasicParsing -TimeoutSec 120 -ErrorAction Stop
            }
            if ((Get-FileHash "$spot.part" -Algorithm SHA256 -ErrorAction Stop).Hash -eq $slHash) { Move-Item "$spot.part" $spot -Force }
            else { Write-Host "  tentativa ${slI}: o arquivo baixado nao e o mesmo que vinha na ISO" -ForegroundColor Yellow }
        } catch { Write-Host "  tentativa ${slI} falhou: $($_.Exception.Message)" -ForegroundColor Yellow }
        Remove-Item "$spot.part", $cerr -Force -ErrorAction SilentlyContinue
        if (-not (Test-Path $spot) -and $slI -lt 3) { Start-Sleep 10 }
    }
    if (-not (Test-Path $spot)) { Write-Host "  Spotify Lite NAO baixou (sem internet?). Baixe em teamantilag.com/downloads" -ForegroundColor Yellow }
}
# Opens the installer's package and puts the files in $destino, with their real names (inside the package each part of
# the path is in Base64; "empty.empty" only marks an empty folder). Its uninstaller is left out: it needs a file that
# only the installer writes. Returns how many files it copied.
function ExtrairSpotifyLite([string]$instalador, [string]$destino, [string]$sz, [string]$tmp) {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    try {
        # the 7z package starts at this byte (the file was checked by its SHA-256, so it is always the same place)
        $ini = 1462293
        $fs = [IO.File]::OpenRead($instalador)
        try {
            $sig = New-Object byte[] 6; [void]$fs.Seek($ini, 'Begin'); [void]$fs.Read($sig, 0, 6)
            if (($sig -join ',') -ne '55,122,188,175,39,28') { throw 'o pacote 7z nao esta no lugar esperado' }
            [void]$fs.Seek($ini, 'Begin')
            $out = [IO.File]::Create((Join-Path $tmp 'pacote.7z'))
            try { $fs.CopyTo($out) } finally { $out.Dispose() }
        } finally { $fs.Dispose() }
        $raiz = Join-Path $tmp 'x'
        # The 5 empty folder marks ("empty.empty") are left out: in the package their names have "\" (the other files
        # use "/"), and the Windows 7-Zip (since version 22) replaces that "\" with the character U+F05C instead of
        # creating the folder. The name was no longer Base64 and the installation by itself failed. All the folders have
        # files: the marks are not missed.
        $saida7z = & $sz x -y "-o$raiz" '-xr!*empty.empty' (Join-Path $tmp 'pacote.7z') 2>&1 | Out-String
        if ($LASTEXITCODE -gt 1) {
            $fim7z = ($saida7z -replace '\s+', ' ').Trim(); if ($fim7z.Length -gt 300) { $fim7z = $fim7z.Substring($fim7z.Length - 300) }
            throw "o 7-Zip parou com o codigo $LASTEXITCODE ($fim7z)"
        }
        $base = (Get-Item -LiteralPath $raiz -ErrorAction Stop).FullName.TrimEnd('\', '/')
        $sep = [IO.Path]::DirectorySeparatorChar   # "\" on Windows
        $n = 0
        foreach ($a in @(Get-ChildItem -LiteralPath $base -Recurse -File -Force)) {
            if (-not $a.FullName.StartsWith($base, [StringComparison]::OrdinalIgnoreCase)) { throw "caminho estranho: $($a.FullName)" }
            # "\" and "/" separate the folders; U+F05C is the "\" that the Windows 7-Zip replaces (in case some mark
            # gets through)
            $partes = @(foreach ($p in ($a.FullName.Substring($base.Length).TrimStart('\', '/') -split '[\\/\uF05C]')) {
                if ($p -eq 'empty.empty') { $p; continue }
                $d = [Text.Encoding]::Unicode.GetString([Convert]::FromBase64String($p))
                if ($d -match '[\\/:*?"<>|]' -or $d -eq '.' -or $d -eq '..' -or -not $d) { throw "nome estranho no pacote: $d" }
                $d })
            if ($partes[-1] -eq 'empty.empty') {
                if ($partes.Count -gt 1) { New-Item -ItemType Directory -Force -Path (Join-Path $destino ($partes[0..($partes.Count - 2)] -join $sep)) | Out-Null }
                continue
            }
            if ($partes.Count -eq 1 -and $partes[0] -eq 'Uninstall.exe') { continue }
            $alvo = Join-Path $destino ($partes -join $sep)
            New-Item -ItemType Directory -Force -Path (Split-Path $alvo) | Out-Null
            Move-Item -LiteralPath $a.FullName -Destination $alvo -Force -ErrorAction Stop
            $n++
        }
        return $n
    } finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
if (Test-Path $spot) {
    Progresso 20 'Instalando o Spotify Lite (sozinho, sem janela)...'
    $slDir = Join-Path $env:APPDATA 'Spotify'   # the default folder of its installer (<ApplicationData>\Spotify)
    try {
        if ((Get-FileHash $spot -Algorithm SHA256).Hash -ne $slHash) { throw 'o instalador nao e o conferido' }
        # 7-Zip: FiveMExtras installs it later on; if it is not here yet, installs it now (the same installer)
        $sz = @("$env:ProgramW6432\7-Zip\7z.exe", "$env:ProgramFiles\7-Zip\7z.exe") | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
        $msi = 'C:\Windows\FiveMExtras\7z2301-x64.msi'
        # (up to 3 tries: if another installer is running at that moment, Windows refuses this one)
        for ($t7 = 1; -not $sz -and $t7 -le 3 -and (Test-Path $msi); $t7++) {
            if ($t7 -gt 1) { Start-Sleep 15 }
            Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /quiet /norestart" -Wait -WindowStyle Hidden
            $sz = @("$env:ProgramW6432\7-Zip\7z.exe", "$env:ProgramFiles\7-Zip\7z.exe") | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
        }
        if (-not $sz) { throw 'o 7-Zip nao esta instalado' }
        Get-Process SpotifyLite, Spotify -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        $slN = ExtrairSpotifyLite $spot $slDir $sz (Join-Path $env:TEMP 'FiveMOS-SpotifyLite')
        if (-not (Test-Path "$slDir\SpotifyLite.exe") -or -not (Test-Path "$slDir\Spotify.exe")) { throw 'faltou o SpotifyLite.exe ou o Spotify.exe' }
        # shortcuts equal to the installer's: Desktop and Start\Team AntiLag\Spotify Lite, icon Ico.ico
        $menu = Join-Path ([Environment]::GetFolderPath('Programs')) 'Team AntiLag\Spotify Lite'
        New-Item -ItemType Directory -Force -Path $menu | Out-Null
        $ws = New-Object -ComObject WScript.Shell
        foreach ($l in @((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Spotify Lite.lnk'), (Join-Path $menu 'Spotify Lite.lnk'))) {
            $s = $ws.CreateShortcut($l)
            $s.TargetPath = "$slDir\SpotifyLite.exe"; $s.WorkingDirectory = $slDir; $s.IconLocation = "$slDir\Ico.ico,0"
            $s.Description = 'Spotify Lite by Team AntiLag'
            $s.Save()
        }
        # Apps & features (its installer creates it too): "Uninstall" runs Desinstalar.ps1 from its folder
        Set-Content -LiteralPath "$slDir\Desinstalar.ps1" -Encoding ASCII -Value @(
            'Get-Process SpotifyLite, Spotify -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue',
            'Start-Sleep 2',
            'Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath(''Desktop'')) ''Spotify Lite.lnk'') -Force -ErrorAction SilentlyContinue',
            'Remove-Item -LiteralPath (Join-Path ([Environment]::GetFolderPath(''Programs'')) ''Team AntiLag\Spotify Lite'') -Recurse -Force -ErrorAction SilentlyContinue',
            '$t = Join-Path ([Environment]::GetFolderPath(''Programs'')) ''Team AntiLag''',
            'if (-not (Get-ChildItem -LiteralPath $t -Force -ErrorAction SilentlyContinue)) { Remove-Item -LiteralPath $t -Force -ErrorAction SilentlyContinue }',
            'Remove-Item -LiteralPath ''HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Spotify Lite'' -Recurse -Force -ErrorAction SilentlyContinue',
            'Remove-Item -LiteralPath (Join-Path $env:APPDATA ''Spotify'') -Recurse -Force -ErrorAction SilentlyContinue')
        $un = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Spotify Lite'
        New-Item $un -Force | Out-Null
        $kb = [int]((Get-ChildItem -LiteralPath $slDir -Recurse -File -Force | Measure-Object Length -Sum).Sum / 1KB)
        foreach ($v in @(@('DisplayName', 'Spotify Lite', 'String'), @('DisplayVersion', '3.0.0', 'String'), @('Publisher', 'Team AntiLag', 'String'),
                         @('DisplayIcon', "$slDir\Ico.ico", 'String'), @('InstallLocation', $slDir, 'String'), @('URLInfoAbout', 'https://teamantilag.com', 'String'),
                         @('UninstallString', "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$slDir\Desinstalar.ps1`"", 'String'),
                         @('NoModify', 1, 'DWord'), @('NoRepair', 1, 'DWord'), @('EstimatedSize', $kb, 'DWord'))) {
            New-ItemProperty $un -Name $v[0] -Value $v[1] -PropertyType $v[2] -Force | Out-Null
        }
        Write-Host "  Spotify Lite: instalado sozinho em $slDir ($slN arquivos, atalhos na Area de Trabalho e no Iniciar)"
    } catch {
        # Plan B (by request): if it did not work by itself, its installer opens IN FRONT of everything so that the
        # person can click Next. It used to open minimized (or behind the bar) and the bar stood still waiting without
        # anyone seeing it. Now, while it is open, the watcher restores the window and keeps it on top of the others (at
        # most 10 minutes).
        Write-Host "  AVISO: Spotify Lite nao instalou sozinho ($($_.Exception.Message)); abrindo o instalador dele na frente da tela" -ForegroundColor Yellow
        Progresso 20 'Spotify Lite: clique em Next ate o fim na janela dele (na frente)...'
        Unblock-File $spot -ErrorAction SilentlyContinue
        $p = Start-Process $spot -PassThru
        $null = $p.Handle
        $t0 = Get-Date
        while (-not $p.HasExited -and ((Get-Date) - $t0).TotalMinutes -lt 10) {
            try { [void][FiveMOSVigia]::Frente($p.Id) } catch { }
            Start-Sleep -Milliseconds 500
        }
        if (-not $p.HasExited) {
            Write-Host "  AVISO: ninguem terminou o instalador do Spotify Lite em 10 minutos; ele foi fechado e o resto continua" -ForegroundColor Yellow
            try { $p.Kill() } catch { }
        }
        Start-Sleep 5
        Get-Process SpotifyLite, Spotify -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    }
}

# 5) FiveM (if it came in the early download, it just goes to its folder; rockstar-fivem.ps1 creates the shortcuts)
Progresso 24 'Baixando o FiveM...'
$fmPre = $null
if (-not (Test-Path "$env:LOCALAPPDATA\FiveM\FiveM.exe")) { $fmPre = Adiantado 'FiveM.exe' 24 'Baixando o FiveM...' }
if ($fmPre) {
    try {
        New-Item -ItemType Directory -Force -Path "$env:LOCALAPPDATA\FiveM" -ErrorAction Stop | Out-Null
        Move-Item $fmPre "$env:LOCALAPPDATA\FiveM\FiveM.exe" -Force -ErrorAction Stop
        Write-Host '  FiveM: veio no download adiantado'
    } catch { Write-Host "  (download adiantado do FiveM: $($_.Exception.Message))" -ForegroundColor DarkYellow }
}
# The FiveM.exe of the download page is from 2023, with the old orange icon, and only changes itself for the current one when
# it is opened. Here the current one comes right away, from the same place where FiveM.exe looks for it: the header of the
# version in use gives its SHA-256, and the file (.xz) is next to the others. If anything fails, the one from 2023 stays.
function FiveMAtual([string]$destino) {
    $curl = "$env:SystemRoot\System32\curl.exe"
    $tmp = Join-Path $env:TEMP 'FiveMOS-fivem'
    try {
        if (-not (Test-Path -LiteralPath $curl)) { throw 'o Windows nao tem o curl.exe' }
        $sz = @("$env:ProgramW6432\7-Zip\7z.exe", "$env:ProgramFiles\7-Zip\7z.exe") | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
        if (-not $sz) { throw 'o 7-Zip nao esta instalado' }
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        New-Item -ItemType Directory -Force -Path $tmp -ErrorAction Stop | Out-Null
        $base = 'https://content.cfx.re/updates'
        $opcoes = '-f', '-s', '--ssl-no-revoke', '--connect-timeout', '15', '--retry', '2'
        & $curl @opcoes --max-time 60 -D "$tmp\cab.txt" -o "$tmp\versao.txt" "$base/heads/fivereborn/production"
        $m = [regex]::Match([string](Get-Content -LiteralPath "$tmp\cab.txt" -Raw -ErrorAction SilentlyContinue), '(?im)^x-amz-meta-bootstrap-object:\s*([0-9a-f]{64})\s*$')
        if (-not $m.Success) { throw 'o servidor nao respondeu qual e a versao atual' }
        $h = $m.Groups[1].Value.ToLowerInvariant()
        & $curl @opcoes --max-time 300 -o "$tmp\FiveM.exe.xz" "$base/$($h.Substring(0, 2))/$($h.Substring(2, 2))/$h.xz"
        if ($LASTEXITCODE -ne 0) { throw "o curl parou com o codigo $LASTEXITCODE" }
        & $sz x -y "-o$tmp" "$tmp\FiveM.exe.xz" | Out-Null
        if (-not (Test-Path -LiteralPath "$tmp\FiveM.exe")) { throw 'o arquivo nao abriu' }
        if ((Get-FileHash -LiteralPath "$tmp\FiveM.exe" -Algorithm SHA256).Hash -ne $h) { throw 'o arquivo baixado nao confere' }
        New-Item -ItemType Directory -Force -Path (Split-Path $destino) -ErrorAction Stop | Out-Null
        Move-Item -LiteralPath "$tmp\FiveM.exe" -Destination $destino -Force -ErrorAction Stop
        Write-Host "  FiveM: versao atual ($((Get-Item -LiteralPath $destino).VersionInfo.FileVersion)), com o icone novo"
    } catch { Write-Host "  AVISO: FiveM: ficou o da pagina de download, que se atualiza ao abrir ($($_.Exception.Message))" -ForegroundColor Yellow }
    finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
# (never over a FiveM that was already opened: that one updates itself)
if (-not (Test-Path "$env:LOCALAPPDATA\FiveM\FiveM.app\CoreRT.dll")) { FiveMAtual "$env:LOCALAPPDATA\FiveM\FiveM.exe" }
if (Test-Path "$pasta\rockstar-fivem.ps1") { & "$pasta\rockstar-fivem.ps1" }

# 6) Less RAM in use when idle, and the tweaks from Memory, RenanFilg and GGOS that help (they take effect after a
#    restart)
Progresso 27 'Menos uso de RAM...'
& "$pasta\ram.ps1"
Progresso 30 'Tweaks (Memory, Renan Filg, GGOS)...'
& "$pasta\tweaks.ps1"

# 7) FiveMExtras (it used to run in a second window). It writes its own progress to the same file (34 to 96%).
# Update-Portuguese-ISO.bat does not open the image: the files that changed come loose here and replace the ones of the image
if (Test-Path "$pasta\FiveMExtras") { Copy-Item "$pasta\FiveMExtras\*" 'C:\Windows\FiveMExtras' -Recurse -Force }
Copy-Item 'C:\Windows\FiveMExtras\first-login.ps1' $pasta -Force -ErrorAction SilentlyContinue
$x = 'C:\Windows\FiveMExtras\extras.cmd'
if (Test-Path $x) {
    Progresso 33 'FiveMExtras: comecando...'
    & "$env:SystemRoot\System32\cmd.exe" /c $x
    Write-Host 'FiveMExtras: terminou (log em C:\Windows\FiveMExtras-log.txt)'
} else { Write-Host 'FiveMExtras: nao achei o extras.cmd (ja tinha rodado?)' -ForegroundColor Yellow }
# Thumbnails on: with them off (the extras of older ISOs do it), the Start search shows the icon of a picture file in place
# of the icon of the Store apps (Settings, NVIDIA Control Panel, Claude...)
Set-ItemProperty $adv IconsOnly 0 -Type DWord
# The same in the default profile, for an account created later (visual.ps1 leaves them off there). reg.exe, and not the
# registry of PowerShell, which could keep the file open
$pd = 'HKU\FIVEMOSDEF'
reg.exe load $pd "$env:SystemDrive\Users\Default\NTUSER.DAT" 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    reg.exe add "$pd\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v IconsOnly /t REG_DWORD /d 0 /f 2>&1 | Out-Null
    $okPd = $LASTEXITCODE -eq 0
    reg.exe unload $pd 2>&1 | Out-Null
    if ($okPd -and $LASTEXITCODE -eq 0) { Write-Host 'Contas novas: icones da pesquisa certos' } else { Write-Host 'AVISO: contas novas: o perfil padrao nao foi gravado ou nao fechou' -ForegroundColor Yellow }
} else { Write-Host 'AVISO: contas novas: o perfil padrao nao abriu' -ForegroundColor Yellow }

# Notebooks keep the dynamic tick of Windows (battery and heat). tweaks.ps1 already leaves them out, but the extras of older
# ISOs turned it off on every PC
if (Get-CimInstance Win32_Battery) {
    bcdedit /deletevalue "{current}" disabledynamictick 2>$null | Out-Null
    Write-Host 'Notebook: timer dinamico no padrao do Windows'
}

# IPv6 off for the whole Windows, also on a network card whose driver is installed later (the extras only turn it off on the
# cards that exist now). 0xFF is the value that Microsoft documents. Takes effect on the restart. To go back: delete it
$v6 = 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip6\Parameters'; Chave $v6
Set-ItemProperty $v6 DisabledComponents 255 -Type DWord
Write-Host "IPv6: desligado em todas as placas (DisabledComponents = $((Get-ItemProperty $v6).DisabledComponents))"

# "Fivem OS" where the other optimized ISOs put their name (by request): owner and organization (winver), manufacturer and
# model (Settings > System > About), the start menu of the PC and drive C:. The name of the PC (FIVEM-OS) comes from
# autounattend.xml. ProductName and the edition stay as they are: programs and the activation read them.
$nomeOs = 'Fivem OS'
foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion') {
    foreach ($v in 'RegisteredOwner', 'RegisteredOrganization') { Set-ItemProperty $k $v $nomeOs -Type String }
}
$oem = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\OEMInformation'; Chave $oem
foreach ($v in 'Manufacturer', 'Model') { Set-ItemProperty $oem $v $nomeOs -Type String }
bcdedit /set "{current}" description $nomeOs 2>$null | Out-Null
try { (New-Object IO.DriveInfo $env:SystemDrive).VolumeLabel = $nomeOs } catch { Write-Host "AVISO: o nome do disco nao mudou: $($_.Exception.Message)" -ForegroundColor Yellow }
Write-Host "Nome: $nomeOs (PC: $env:COMPUTERNAME; disco: $((New-Object IO.DriveInfo $env:SystemDrive).VolumeLabel))"

# "Network" out of the side panel of Explorer (by request). The key belongs to TrustedInstaller: it is opened with the
# restore privilege of the administrator, which changes neither its owner nor its permissions. The first path is for
# Explorer, the second one for the Open and Save windows of 32-bit programs. If it fails, the NonEnum policy hides it.
$idRede = '{F02C1A0D-BE21-4350-88B0-7367FC96EF3C}'
try {
    Add-Type -ErrorAction Stop -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class FivemOSRegistro {
    [DllImport("ntdll.dll")] static extern int RtlAdjustPrivilege(int privilege, bool enable, bool thread, out bool before);
    [DllImport("advapi32.dll", CharSet = CharSet.Unicode)] static extern int RegCreateKeyExW(IntPtr root, string path, int reserved, string cls, int options, int access, IntPtr security, out IntPtr key, out int disposition);
    [DllImport("advapi32.dll", CharSet = CharSet.Unicode)] static extern int RegSetValueExW(IntPtr key, string name, int reserved, int type, ref uint data, int size);
    [DllImport("advapi32.dll")] static extern int RegCloseKey(IntPtr key);
    // 0 = done; another number = error of Windows
    public static int Dword(string path, string name, uint data) {
        bool before; IntPtr key; int disposition;
        int r = RtlAdjustPrivilege(18, true, false, out before);          // SeRestorePrivilege
        if (r != 0) return r;
        r = RegCreateKeyExW(new IntPtr(unchecked((int)0x80000002)), path, 0, null, 4, 0x20006, IntPtr.Zero, out key, out disposition);   // HKLM, REG_OPTION_BACKUP_RESTORE
        if (r == 0) { r = RegSetValueExW(key, name, 0, 4, ref data, 4); RegCloseKey(key); }
        if (!before) RtlAdjustPrivilege(18, false, false, out before);
        return r;
    }
}
'@
    foreach ($c in 'SOFTWARE\Classes\CLSID', 'SOFTWARE\Classes\WOW6432Node\CLSID') {
        $r = [FivemOSRegistro]::Dword("$c\$idRede\ShellFolder", 'Attributes', [Convert]::ToUInt32('b0940064', 16))
        if ($r) { throw "erro $r em $c" }
    }
    Write-Host 'Explorador: Rede fora do painel lateral'
} catch {
    Write-Host "  (Rede: $($_.Exception.Message); indo pela politica)" -ForegroundColor DarkYellow
    $ne = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\NonEnum'; Chave $ne
    Set-ItemProperty $ne $idRede 1 -Type DWord
}

# 8) Remote Desktop Connection (mstsc, to control ANOTHER PC over the network; it is not for phones) out, by request.
#    Windows' own uninstaller (the same as the Uninstall button in Apps & features). It runs as SYSTEM, in a Windows
#    session that does not show on the screen: whatever it opens there, and the "restart to finish" notice, are closed
#    here (the PC already restarts at the end of this installation). If it does not work as SYSTEM, it runs in your
#    session, as in build -8.
# The "Restrictions" notice and Chrome on your screen are taken care of by the watcher (up above).
Progresso 97 'Tirando o Remote Desktop Connection...'
$rdc = "$env:SystemRoot\System32\mstsc.exe"
$naLista = { @(foreach ($u in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall') {
    Get-ChildItem $u -ErrorAction SilentlyContinue | Where-Object {
        # in Portuguese it has another name, but the same key (mstsc-...)
        $dn = (Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).DisplayName
        $dn -eq 'Remote Desktop Connection' -or $_.PSChildName -like 'mstsc-*' } }).Count }
if (-not (Test-Path $rdc)) { Write-Host 'Remote Desktop Connection: ja nao estava no Windows' }
elseif (-not (& $naLista)) { Write-Host 'Remote Desktop Connection: nao aparece em Apps & features (nada para tirar)' }
else {
    $como = 'desinstalador do Windows'
    $tarefa = 'FiveM OS - Remote Desktop'
    try {
        $acao = New-ScheduledTaskAction -Execute $rdc -Argument '/uninstall'
        $quem = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
        $cfg  = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
        Register-ScheduledTask -TaskName $tarefa -Action $acao -Principal $quem -Settings $cfg -Force -ErrorAction Stop | Out-Null
        Start-ScheduledTask -TaskName $tarefa -ErrorAction Stop
        # done when it leaves Apps & features (at most 2.5 minutes)
        for ($i = 0; $i -lt 150; $i++) {
            Start-Sleep 1
            if (-not (& $naLista)) { $como = 'como SYSTEM, fora da sua tela'; Start-Sleep 3; break }
            if ($i -ge 10 -and (Get-ScheduledTask -TaskName $tarefa -ErrorAction SilentlyContinue).State -ne 'Running') { break }
        }
    } catch { Write-Host "  (Remote Desktop Connection: como SYSTEM nao deu: $($_.Exception.Message))" -ForegroundColor DarkYellow }
    Stop-ScheduledTask -TaskName $tarefa -ErrorAction SilentlyContinue
    Unregister-ScheduledTask -TaskName $tarefa -Confirm:$false -ErrorAction SilentlyContinue
    # the uninstaller, and what it opened in the hidden session (session 0, where no program of yours runs), are closed
    # now
    taskkill.exe /f /t /im mstsc.exe 2>&1 | Out-Null
    foreach ($n in 'chrome.exe', 'explorer.exe', 'iexplore.exe', 'msedge.exe') { taskkill.exe /f /t /fi 'SESSION eq 0' /im $n 2>&1 | Out-Null }
    if (& $naLista) {
        # as SYSTEM it did not come out: the way build -8 did it (in your session)
        Write-Host '  (Remote Desktop Connection: como SYSTEM nao saiu da lista; tentando do jeito da -8)'
        try {
            $p = Start-Process $rdc -ArgumentList '/uninstall' -PassThru -ErrorAction Stop
            $janela = -1
            for ($i = 0; $i -lt 120 -and -not $p.HasExited; $i++) {
                Start-Sleep 1
                if (-not (& $naLista)) { $como = 'na sua sessao'; Start-Sleep 2; break }
                $p.Refresh()
                if ($janela -lt 0 -and $p.MainWindowHandle -ne [IntPtr]::Zero) { $janela = $i }
                if ($janela -ge 0 -and $i -ge $janela + 5) { break }   # its notice showed up and the list did not change
            }
        } catch { Write-Host "AVISO: o desinstalador do Remote Desktop Connection nao abriu: $($_.Exception.Message)" -ForegroundColor Yellow }
        taskkill.exe /f /t /im mstsc.exe 2>&1 | Out-Null
    }
    $exe = if (Test-Path $rdc) { 'o mstsc.exe sai no reinicio' } else { 'o mstsc.exe ja saiu' }
    if (-not (& $naLista)) { Write-Host "Remote Desktop Connection: desinstalado ($como; $exe)" }
    else { Write-Host 'AVISO: o Remote Desktop Connection continua em Apps & features' -ForegroundColor Yellow }
}

# Background apps: all blocked, by request, also the ones installed later. It is the Windows policy on "Force deny", which has
# a list of exceptions: only the search is on it (written first, so that it is never blocked). Here too, and not only in
# extras.cmd, because the extras of the ISOs made before delete the policy. Takes effect on the restart
$fundo = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy'; Chave $fundo
New-ItemProperty $fundo -PropertyType MultiString -Value @('Microsoft.Windows.Search_cw5n1h2txyewy') -Force -Name LetAppsRunInBackground_ForceAllowTheseApps | Out-Null
New-ItemProperty $fundo -PropertyType DWord -Value 2 -Force -Name LetAppsRunInBackground | Out-Null
$fv = Get-ItemProperty $fundo
if ($fv.LetAppsRunInBackground -eq 2 -and $fv.LetAppsRunInBackground_ForceAllowTheseApps) { Write-Host "Apps em segundo plano: bloqueados, menos $($fv.LetAppsRunInBackground_ForceAllowTheseApps)" }
else { Write-Host 'AVISO: os apps em segundo plano nao foram bloqueados' -ForegroundColor Yellow }

# Start search: its list of apps is updated by background tasks, so the main switch of the background apps is on (FiveMExtras
# of the ISOs made before turned it off, and the search did not find the apps installed later). At the next login the list
# made so far is deleted, once, and Windows makes a new one with everything.
$bg = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications'; Chave $bg
Set-ItemProperty $bg GlobalUserDisabled 0 -Type DWord
# first-login.ps1 does it, and also takes Documents and Videos out of Quick access (by request; optional).
if (Test-Path "$pasta\first-login.ps1") {
    $ro = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce'; Chave $ro
    # through quiet.vbs, without a window on the screen
    $qv = "$env:SystemRoot\FiveMApps\quiet.vbs"
    if ((Test-Path $qv) -and (Select-String -LiteralPath $qv -SimpleMatch 'Case "first"' -Quiet)) { Set-ItemProperty $ro 'FivemOSPrimeiroLogin' "$env:SystemRoot\System32\wscript.exe //B //Nologo $qv first" }
    else { Set-ItemProperty $ro 'FivemOSPrimeiroLogin' "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$pasta\first-login.ps1`"" }
} else { Write-Host 'AVISO: faltou o first-login.ps1' -ForegroundColor Yellow }
# preferencias.ps1 leaves one more check of Focus Assist for the next login: also without a window
$ro = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce'
$qv = "$env:SystemRoot\FiveMApps\quiet.vbs"
if ((Get-ItemProperty $ro -ErrorAction SilentlyContinue).WULFoco -and (Test-Path $qv) -and (Select-String -LiteralPath $qv -SimpleMatch 'Case "focus"' -Quiet)) {
    Set-ItemProperty $ro 'WULFoco' "$env:SystemRoot\System32\wscript.exe //B //Nologo $qv focus"
}
# The choice window opens faster when what it compiles is already done
if (Test-Path "$env:SystemRoot\FiveMApps\choice.ps1") { & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$env:SystemRoot\FiveMApps\choice.ps1" -Preparar }

# 9) Finish
Progresso 99 'Finalizando...'
try {
    Write-Host "Vigia: avisos `"Restrictions`" fechados: $([FiveMOSVigia]::Avisos()); janelas do Chrome minimizadas: $([FiveMOSVigia]::Chrome())"
    foreach ($r in [FiveMOSVigia]::Registro()) { Write-Host "  vigia: $r" }
    # if Chrome opened by itself: with which address and who opened it (to find the cause if it still happens)
    if ([FiveMOSVigia]::Chrome() -gt 0) {
        foreach ($c in @(Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" -ErrorAction Stop | Where-Object { $_.CommandLine -notmatch ' --type=' })) {
            $pai = (Get-Process -Id $c.ParentProcessId -ErrorAction SilentlyContinue).ProcessName
            Write-Host "  vigia: Chrome aberto por '$pai': $($c.CommandLine)"
        }
    }
} catch { }
# early downloads: none should still be running; if one is, closes it
if ($pre -and -not $pre.HasExited) { taskkill.exe /f /t /pid $pre.Id 2>&1 | Out-Null; Write-Host '  (downloads adiantados: um ainda rodava e foi fechado)' }
# the sound comes back
if ($somParado) {
    try { Start-Service Audiosrv -ErrorAction Stop; Write-Host 'Som: de volta' } catch { Write-Host "  (o som volta no reinicio: $($_.Exception.Message))" -ForegroundColor DarkYellow }
}
Unregister-ScheduledTask -TaskName "WindowsUltraLite-Retomar" -Confirm:$false -ErrorAction SilentlyContinue
Set-Content $marca (Get-Date)
Write-Host "`n===== PRONTO ($(Get-Date)) =====" -ForegroundColor Green
Write-Host "Instale o driver da sua placa (NVIDIA ou AMD) e reinicie. Os ajustes da placa entram sozinhos no login seguinte."
Progresso 100 'Pronto! O PC vai reiniciar.'
Stop-Transcript | Out-Null

# The window with the bar shows the final screen and restarts the PC. If it was closed (or froze), this one does it.
$t = 0
while ($Janela -and $t -lt 60 -and @(Get-Process -Id $Janela -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -eq 'powershell' }).Count) {
    # the window has already shown the final screen and asked for the restart (it deletes the progress file first): just
    # waits
    if (-not (Test-Path $prog)) { Start-Sleep 120; break }
    Start-Sleep 1; $t++
}
TelaFinal
