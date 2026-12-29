# BUILD THE ISO IN BRAZILIAN PORTUGUESE - the part that only Build-ISO-Portuguese.bat uses (build-iso.ps1 -Portugues).
#
# The Fivem OS in English started from an ISO that was already slimmed. To have the whole Windows in Portuguese, the
# start is the original ISO of Microsoft in Portuguese (the one its Media Creation Tool makes, build 19045.3803, the same
# as the English one), so that first slimming has to be done here. The lists below were taken from the difference between
# the original English ISO and Fivem OS v4 (files, packages, services and registry), so the result is v4 in Portuguese.
# After it, build-iso.ps1 does the same as always.
# From Fivem OS v4 come only the loose files of the ISO: the answers of the installation (autounattend.xml) and the
# scripts of the first login (sources\$OEM$).

$buildCerta = '3803'   # the image says 19041 and 3803 for 19045.3803

# 1) Parts of Windows that go out ("optional features" of Settings). Language.* in any language of the image.
#    Language.TextToSpeech stays, by request: it is the voice Maria, in Portuguese (v4 has only Zira, in English).
$capacidadesSaem = 'App.StepsRecorder', 'App.Support.QuickAssist', 'Browser.InternetExplorer', 'Hello.Face.18967', 'Hello.Face.Migration.18967',
    'Language.Handwriting', 'Language.OCR', 'Language.Speech', 'MathRecognizer', 'Media.WindowsMediaPlayer',
    'Microsoft.Windows.MSPaint', 'Microsoft.Windows.PowerShell.ISE', 'Microsoft.Windows.WordPad', 'OneCoreUAP.OneSync', 'OpenSSH.Client',
    'Print.Fax.Scan', 'Print.Management.Console'
# 2) Features turned off. Only these 9, which v4 has off: turning off others (Hyper-V, WSL...) left pending removals, and
#    the installation stopped with "corrupted installation file".
$recursosSaem = 'MicrosoftWindowsPowerShellV2', 'MicrosoftWindowsPowerShellV2Root', 'MSRDC-Infrastructure', 'Printing-Foundation-Features',
    'Printing-Foundation-InternetPrinting-Client', 'Printing-PrintToPDFServices-Features', 'Printing-XPSServices-Features', 'SmbDirect', 'WorkFolders-Client'
# 3) WinSxS: the only component folders that v4 has (the servicing of Windows, the common controls, GDI+ and the old
#    Visual C++). The other ones hold the copies that updates and optional features use. Windows itself runs from System32.
$sxsPortugues = '^(amd64|x86)_(microsoft-windows-(servicingstack|s\.\.(cingstack|gstack|ingstack|ngstack|stack))[-._]|microsoft\.(vc80|vc90)\.crt_|microsoft\.windows\.(common-controls|c\.\.-controls\.resources|gdiplus|isolationautomation|i\.\.utomation\.proxystub)_)'

# 4) Loose files that v4 does not have and that no package takes with it: the virus definitions of Defender and the image
#    of Application Guard (about 175 MB that do not compress), and the OneDrive shortcut of Start. Remote Desktop
#    Connection goes out here too (by request): its uninstaller, at the first login, did not take it out in Portuguese.
$cortesPortugues = [ordered]@{
    'virus definitions of Defender' = @('Default', 'Backup', 'NisBackup', 'Updates' | ForEach-Object { "ProgramData\Microsoft\Windows Defender\Definition Updates\$_" })
    'Application Guard' = @('Windows\Containers\WindowsDefenderApplicationGuard.wim', 'Windows\Containers\serviced')
    'OneDrive shortcut' = @('Users\Default\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\OneDrive.lnk')
    'Remote Desktop Connection' = @('Windows\System32\mstsc.exe', 'Windows\SysWOW64\mstsc.exe',
        'ProgramData\Microsoft\Windows\Start Menu\Programs\Accessories\Remote Desktop Connection.lnk')
}

# ---------- Choosing the two ISOs ----------
# Reads sources\lang.ini of an ISO, without extracting the rest: '' if it could not
function IdiomaDaIso($arq) {
    $t = ''
    try {
        $v = Mount-DiskImage -ImagePath $arq -PassThru | Get-Volume
        $t = [IO.File]::ReadAllText("$($v.DriveLetter):\sources\lang.ini")
    } catch { }
    try { Dismount-DiskImage -ImagePath $arq | Out-Null } catch { }
    if (-not $t) {
        $z = Achar7Zip
        if ($z) { try { $t = (& $z e -so -tudf $arq 'sources\lang.ini') -join "`n" } catch { } }
    }
    return $t
}
function Achar7Zip {
    @("$env:ProgramFiles\7-Zip\7z.exe", "${env:ProgramFiles(x86)}\7-Zip\7z.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
}
# The folder of this script first, then Downloads (and the folders inside it)
function TodasAsIsos {
    $todas = @(@(Get-ChildItem -LiteralPath $PSScriptRoot, "$env:USERPROFILE\Downloads" -Filter '*.iso' -File -ErrorAction SilentlyContinue) +
               @(Get-ChildItem -LiteralPath "$env:USERPROFILE\Downloads" -Recurse -Depth 3 -Filter '*.iso' -File -ErrorAction SilentlyContinue))
    $vistas = @{}
    foreach ($f in $todas) { if (-not $vistas[$f.FullName]) { $vistas[$f.FullName] = $true; $f } }
}
# The highest "Fivem OS vN.iso" (from v4 on): its scripts are the ones that go into the Portuguese ISO
function AcharFivemOs($isos) {
    $maior = $null; $achada = $null
    foreach ($f in $isos) {
        if ($f.Name -match '^fivem\s*os\s*v(\d+)(?:\.(\d+))?\.iso$') {
            $v = [version]::new([int]$Matches[1], [int]('0' + $Matches[2]))
            if ($v.Major -ge 4 -and ($null -eq $maior -or $v -gt $maior)) { $maior = $v; $achada = $f.FullName }
        }
    }
    return $achada
}
# The original ISO of Microsoft, with any name: over 3 GB and in Portuguese
function AcharOriginal($isos) {
    foreach ($f in $isos) {
        if ($f.Length -lt 3GB -or $f.Name -match '^fivem') { continue }
        if ((IdiomaDaIso $f.FullName) -match '(?im)^\s*pt-br\s*=') { return $f.FullName }
        Write-Host "  (not this one, it is not in Portuguese: $($f.Name))" -ForegroundColor DarkGray
    }
}

# ---------- The loose files of Fivem OS (answers of the installation and scripts) ----------
function CopiarDoFivemOs($iso, $destino) {
    try {
        $v = Mount-DiskImage -ImagePath $iso -PassThru | Get-Volume
        $r = "$($v.DriveLetter):"
        Copy-Item -LiteralPath "$r\autounattend.xml" -Destination $destino -Force -ErrorAction Stop
        robocopy "$r\sources\`$OEM`$" "$destino\sources\`$OEM`$" /E /NFL /NDL /NJH /NJS | Out-Null
    } catch { Write-Host "  Windows did not mount $(Split-Path $iso -Leaf). Trying with 7-Zip..." -ForegroundColor Yellow }
    try { Dismount-DiskImage -ImagePath $iso | Out-Null } catch { }
    $feito = { (Test-Path -LiteralPath "$destino\autounattend.xml") -and (Test-Path -LiteralPath "$destino\sources\`$OEM`$\`$`$\Setup\Scripts\setup.ps1") }
    if (-not (& $feito)) {
        $z = Achar7Zip
        if ($z) { & $z x -tudf $iso "-o$destino" -y 'autounattend.xml' 'sources\$OEM$' | Out-Null }
    }
    if (-not (& $feito)) { throw "Could not take the scripts out of $iso" }
    attrib -r "$destino\autounattend.xml" | Out-Null
    attrib -r "$destino\sources\`$OEM`$\*.*" /s /d | Out-Null
    # The language of the installer and of Windows. The keyboard (ABNT2), the region and the time zone were already the
    # ones of Brazil. The group "Administrators" stays in English on purpose: the installation knows that name in every
    # language (Microsoft's documentation of LocalAccount\Group).
    $xml = "$destino\autounattend.xml"
    $t = [IO.File]::ReadAllText($xml)
    $n = [regex]::Replace($t, '(?i)(<UILanguage>\s*)en-US(\s*</UILanguage>)', '${1}pt-BR${2}')
    [IO.File]::WriteAllText($xml, $n, (New-Object Text.UTF8Encoding($false)))
    if ([regex]::Matches($n, '<UILanguage>\s*pt-BR\s*</UILanguage>').Count -lt 2 -or $n -match '(?i)en-US') { throw 'autounattend.xml did not stay in Portuguese' }
}

# ---------- The Pro edition of the original ISO ----------
# Returns the number of the Pro edition. Stops if the build is another one: the fixes of the ISO are for 19045.3803
function AcharPro($imagem) {
    foreach ($i in (Get-WindowsImage -ImagePath $imagem).ImageIndex) {
        $d = Get-WindowsImage -ImagePath $imagem -Index $i
        if ("$($d.EditionId)" -ne 'Professional') { continue }
        if ("$($d.Version)" -notlike '10.0.1904*' -or ("$($d.SPBuild)" -ne $buildCerta -and "$($d.Version)" -notlike "*.$buildCerta")) { throw "The original ISO is another build ($($d.Version), $($d.SPBuild)). It has to be 19045.3803: make it with Microsoft's Media Creation Tool." }
        if (-not (@($d.Languages) -match 'pt-BR')) { throw "The original ISO is not in Portuguese ($(@($d.Languages) -join ', '))" }
        return $i
    }
    throw 'Did not find the Pro edition in the original ISO'
}

# ---------- The first slimming ----------
function Capacidades($raiz) { @(Get-WindowsCapability -Path $raiz -LimitAccess -ErrorAction Stop | Where-Object { "$($_.State)" -eq 'Installed' } | ForEach-Object { $_.Name }) }
# A name of a capability is like Language.OCR~~~pt-BR~0.0.1.0
function CapacidadesQueSaem($raiz) { @(Capacidades $raiz | Where-Object { $capacidadesSaem -contains ($_ -split '~')[0] }) }
function PrimeiroCorte($raiz) {
    Write-Host '  First slimming: parts of Windows out (Media Player, Paint, WordPad, Internet Explorer, fax...). It takes a while...' -ForegroundColor Cyan
    $saem = CapacidadesQueSaem $raiz
    if (-not $saem.Count) { throw 'Could not read the list of parts of the Portuguese image' }
    foreach ($c in $saem) {
        Write-Host "    $(($c -split '~')[0])" -ForegroundColor DarkGray
        dism /English /Image:$raiz /Remove-Capability "/CapabilityName:$c" /NoRestart | Out-Null
        if ($LASTEXITCODE -notin 0, 3010) { Write-Host "    did not go out (code $LASTEXITCODE)" -ForegroundColor Yellow }
    }
    foreach ($f in $recursosSaem) {
        Write-Host "    $f" -ForegroundColor DarkGray
        dism /English /Image:$raiz /Disable-Feature "/FeatureName:$f" /NoRestart | Out-Null
        if ($LASTEXITCODE -notin 0, 3010) { Write-Host "    did not go out (code $LASTEXITCODE)" -ForegroundColor Yellow }
    }
}
# Removals left for the next start of Windows are what broke an old ISO ("Setup cannot continue due to a corrupted
# installation file"): better to stop here than to make an ISO that does not install.
function PararSePendente($raiz) {
    $ruins = @()
    if (Test-Path -LiteralPath "$raiz\Windows\WinSxS\pending.xml") { $ruins += 'pending.xml' }
    # The state of each package. v4 only has 0x40 (staged) and 0x70 (installed); 5, 0x60 and 0x65 are the pending ones
    reg load HKLM\ISO_SW "$raiz\Windows\System32\config\SOFTWARE" | Out-Null
    try {
        $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('ISO_SW\Microsoft\Windows\CurrentVersion\Component Based Servicing\Packages')
        if ($k) {
            foreach ($n in $k.GetSubKeyNames()) {
                $s = $k.OpenSubKey($n)
                if ($s) { if ($s.GetValue('CurrentState') -in 5, 0x60, 0x65) { $ruins += ($n -split '~')[0] }; $s.Close() }
            }
            $k.Close()
        }
    } finally { [gc]::Collect(); [gc]::WaitForPendingFinalizers(); Start-Sleep 1; reg unload HKLM\ISO_SW | Out-Null }
    $ruins = @($ruins | Select-Object -Unique)
    if ($ruins.Count) { throw "the image was left with $($ruins.Count) pending removals, and an ISO made from it would not install. Nothing was made. Send me this message: $(@($ruins | Select-Object -First 8) -join ', ')" }
}

# ---------- WinSxS ----------
# Most files of WinSxS are the SAME file as the one in System32 (a hard link). Changing the owner or the permissions there,
# as the other cuts do, would change them in System32 too. This deletes only the name in WinSxS, with the restore
# privilege of the administrator, and does not touch the file.
$codigoApagar = @'
using System;
using System.Runtime.InteropServices;
public static class ApagarSxs {
    [StructLayout(LayoutKind.Sequential)] struct LUID { public uint Low; public int High; }
    [StructLayout(LayoutKind.Sequential)] struct TP { public uint Count; public LUID Luid; public uint Attr; }
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct FD {
        public uint Attr; public uint C1, C2, A1, A2, W1, W2; public uint SizeHigh, SizeLow, Tag, R1;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 260)] public string Name;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 14)] public string Alt;
    }
    [DllImport("kernel32.dll")] static extern IntPtr GetCurrentProcess();
    [DllImport("advapi32.dll", SetLastError = true)] static extern bool OpenProcessToken(IntPtr p, uint a, out IntPtr t);
    [DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool LookupPrivilegeValueW(string s, string n, out LUID l);
    [DllImport("advapi32.dll", SetLastError = true)] static extern bool AdjustTokenPrivileges(IntPtr t, bool d, ref TP n, uint l, IntPtr p, IntPtr r);
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern IntPtr FindFirstFileW(string p, out FD d);
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern bool FindNextFileW(IntPtr h, out FD d);
    [DllImport("kernel32.dll")] static extern bool FindClose(IntPtr h);
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)] static extern IntPtr CreateFileW(string p, uint a, uint s, IntPtr sec, uint c, uint f, IntPtr t);
    [DllImport("kernel32.dll", SetLastError = true)] static extern bool SetFileInformationByHandle(IntPtr h, int c, ref uint v, uint n);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
    static readonly IntPtr Ruim = new IntPtr(-1);
    public static int Foi, Ficou, Erro;
    static void Privilegio(string nome) {
        IntPtr t;
        if (!OpenProcessToken(GetCurrentProcess(), 0x28, out t)) return;
        TP tp = new TP(); tp.Count = 1; tp.Attr = 2;
        if (LookupPrivilegeValueW(null, nome, out tp.Luid)) AdjustTokenPrivileges(t, false, ref tp, 0, IntPtr.Zero, IntPtr.Zero);
        CloseHandle(t);
    }
    static void Um(string p) {
        // DELETE, sharing everything, with backup semantics, and never following a link
        IntPtr h = CreateFileW(p, 0x10000, 7, IntPtr.Zero, 3, 0x02200000, IntPtr.Zero);
        if (h == Ruim) { Erro = Marshal.GetLastWin32Error(); Ficou++; return; }
        uint v = 0x13;                                              // delete now, even if read-only
        bool ok = SetFileInformationByHandle(h, 21, ref v, 4);
        if (!ok) { v = 1; ok = SetFileInformationByHandle(h, 4, ref v, 1); }
        if (ok) Foi++; else { Erro = Marshal.GetLastWin32Error(); Ficou++; }
        CloseHandle(h);
    }
    public static void Pasta(string p) {
        FD d; IntPtr h = FindFirstFileW(p + "\\*", out d);
        if (h != Ruim) {
            do {
                if (d.Name == "." || d.Name == "..") continue;
                string f = p + "\\" + d.Name;
                bool link = (d.Attr & 0x400) != 0 && (d.Tag == 0xA0000003 || d.Tag == 0xA000000C);
                if ((d.Attr & 0x10) != 0 && !link) Pasta(f); else Um(f);
            } while (FindNextFileW(h, out d));
            FindClose(h);
        }
        Um(p);
    }
    public static void Comecar() { Foi = 0; Ficou = 0; Erro = 0; Privilegio("SeBackupPrivilege"); Privilegio("SeRestorePrivilege"); }
}
'@
# Returns '' if it went well, or what to tell the user
function EsvaziarWinSxS($raiz) {
    Write-Host '  WinSxS: only what v4 has (the copies for updates and optional features go out)...' -ForegroundColor Cyan
    try {
        if (-not ('ApagarSxs' -as [type])) { Add-Type -TypeDefinition $codigoApagar }
        $sxs = "$raiz\Windows\WinSxS"
        # without the servicing folders in the list, the names are not what is expected: nothing is deleted
        $pastas = @([IO.Directory]::GetDirectories($sxs) | ForEach-Object { Split-Path $_ -Leaf } | Where-Object { $_ -match '^(amd64|x86|wow64|msil)_' })
        $ficam = @($pastas | Where-Object { $_ -match $sxsPortugues })
        if ($ficam.Count -lt 100) { return "WinSxS stayed whole (only $($ficam.Count) folders to keep were found). The ISO works the same, it is just bigger." }
        [ApagarSxs]::Comecar()
        foreach ($p in @($pastas | Where-Object { $_ -notmatch $sxsPortugues }) + 'Backup') {
            if (Test-Path -LiteralPath "$sxs\$p") { [ApagarSxs]::Pasta("\\?\$sxs\$p") }
        }
        Write-Host "  WinSxS: $([ApagarSxs]::Foi) items out, $($ficam.Count) component folders stayed" -ForegroundColor Green
        if ([ApagarSxs]::Ficou) { return "$([ApagarSxs]::Ficou) items of WinSxS did not go out (code $([ApagarSxs]::Erro)). The ISO works the same, it is just bigger." }
        return ''
    } catch { return "WinSxS stayed whole ($($_.Exception.Message)). The ISO works the same, it is just bigger." }
}

# ---------- Registry ----------
# What the English base already had before build-iso.ps1, taken from the registry of v4. What build-iso.ps1 writes by
# itself is not here. The last two are not from v4: Maria as the default voice. Format: hive, key, value, type (D = number, S = text, B = binary), data
$registroPortugues = @'
SYS|ControlSet001\Control\GraphicsDrivers|HwSchMode|D|2
SYS|ControlSet001\Services\diagsvc|Start|D|4
SW|Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}|System.IsPinnedToNameSpaceTree|D|0
SW|Classes\WOW6432Node\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}|System.IsPinnedToNameSpaceTree|D|0
SW|Microsoft\EdgeUpdate|DoNotUpdateToEdgeWithChromium|D|1
SW|Microsoft\PolicyManager\current\device\Start|ConfigureStartPins|S|{"pinnedList": [{}]}
SW|Microsoft\Windows\CurrentVersion\Communications|ConfigureChatAutoInstall|D|0
SW|Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run|SecurityHealth|B|030000000000000000000000
SW|Microsoft\Windows\CurrentVersion\OOBE|BypassNRO|D|1
SW|Microsoft\Windows\CurrentVersion\ReserveManager|ShippedWithReserves|D|0
SW|Policies\Microsoft\Windows\AdvertisingInfo|DisabledByGroupPolicy|D|1
SW|Policies\Microsoft\Windows\AppCompat|DisableInventory|D|1
SW|Policies\Microsoft\Windows\CloudContent|DisableWindowsConsumerFeatures|D|1
SW|Policies\Microsoft\Windows\CloudContent|DisableConsumerAccountStateContent|D|1
SW|Policies\Microsoft\Windows\CloudContent|DisableCloudOptimizedContent|D|1
SW|Policies\Microsoft\Windows\DataCollection|AllowTelemetry|D|0
SW|Policies\Microsoft\Windows\DataCollection|DoNotShowFeedbackNotifications|D|1
SW|Policies\Microsoft\Windows\DeliveryOptimization|DODownloadMode|D|0
SW|Policies\Microsoft\Windows\GameDVR|AllowGameDVR|D|0
SW|Policies\Microsoft\Windows\OneDrive|DisableFileSyncNGSC|D|1
SW|Policies\Microsoft\Windows\System|PublishUserActivities|D|0
SW|Policies\Microsoft\Windows\System|UploadUserActivities|D|0
SW|Policies\Microsoft\Windows\System|EnableActivityFeed|D|0
SW|Policies\Microsoft\Windows\Windows Chat|ChatIcon|D|3
SW|Policies\Microsoft\Windows\Windows Error Reporting|Disabled|D|1
SW|Policies\Microsoft\Windows\Windows Search|AllowCortana|D|0
SW|Policies\Microsoft\Windows\Windows Search|DisableWebSearch|D|1
SW|Policies\Microsoft\Windows\Windows Search|ConnectedSearchUseWeb|D|0
SW|Policies\Microsoft\Windows\WindowsAI|DisableAIDataAnalysis|D|1
SW|Policies\Microsoft\Windows\WindowsAI|AllowRecallEnablement|D|0
SW|Policies\Microsoft\Windows\WindowsCopilot|TurnOffWindowsCopilot|D|1
SW|Policies\Microsoft\Windows\WindowsUpdate|DeferFeatureUpdates|D|1
SW|Policies\Microsoft\Windows\WindowsUpdate|DeferFeatureUpdatesPeriodInDays|D|365
SW|Policies\Microsoft\Windows\WindowsUpdate\AU|NoAutoRebootWithLoggedOnUsers|D|1
SW|Policies\Microsoft\Windows\WindowsUpdate\AU|AUOptions|D|2
DEF|Control Panel\Desktop|MenuShowDelay|S|0
DEF|Control Panel\Desktop|WallPaper|S|
DEF|Control Panel\Desktop|UserPreferencesMask|B|9012038010000000
DEF|Control Panel\Desktop\WindowMetrics|MinAnimate|S|0
DEF|Control Panel\Mouse|MouseSpeed|S|0
DEF|Control Panel\Mouse|MouseThreshold1|S|0
DEF|Control Panel\Mouse|MouseThreshold2|S|0
DEF|Software\Microsoft\GameBar|AutoGameModeEnabled|D|1
DEF|Software\Microsoft\GameBar|AllowAutoGameMode|D|1
DEF|Software\Microsoft\GameBar|UseNexusForGameBarEnabled|D|0
DEF|Software\Microsoft\GameBar|ShowStartupPanel|D|0
DEF|Software\Microsoft\InputPersonalization|RestrictImplicitInkCollection|D|1
DEF|Software\Microsoft\InputPersonalization|RestrictImplicitTextCollection|D|1
DEF|Software\Microsoft\Siuf\Rules|NumberOfSIUFInPeriod|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo|Enabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|OemPreInstalledAppsEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|PreInstalledAppsEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|PreInstalledAppsEverEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|RotatingLockScreenEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|RotatingLockScreenOverlayEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SilentInstalledAppsEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SoftLandingEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SystemPaneSuggestionsEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|ContentDeliveryAllowed|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SubscribedContentEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SubscribedContent-338388Enabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SubscribedContent-338389Enabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SubscribedContent-353694Enabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SubscribedContent-353696Enabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager|SubscribedContent-310093Enabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|TaskbarMn|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|ShowCopilotButton|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|Start_TrackProgs|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|Start_IrisRecommendations|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|Start_AccountNotifications|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|TaskbarAnimations|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|ListviewAlphaSelect|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|ListviewShadow|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|LaunchTo|D|1
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced|HideFileExt|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects|VisualFXSetting|D|3
DEF|Software\Microsoft\Windows\CurrentVersion\GameDVR|AppCaptureEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Privacy|TailoredExperiencesWithDiagnosticDataEnabled|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\Search|SearchboxTaskbarMode|D|1
DEF|Software\Microsoft\Windows\CurrentVersion\Themes\Personalize|EnableTransparency|D|0
DEF|Software\Microsoft\Windows\CurrentVersion\UserProfileEngagement|ScoobeSystemSettingEnabled|D|0
DEF|Software\Policies\Microsoft\Windows\WindowsCopilot|TurnOffWindowsCopilot|D|1
DEF|System\GameConfigStore|GameDVR_Enabled|D|0
DEF|Software\Microsoft\Speech\Voices|DefaultTokenId|S|HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Speech\Voices\Tokens\TTS_MS_PT-BR_MARIA_11.0
DEF|Software\Microsoft\Speech_OneCore\Voices|DefaultTokenId|S|HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Speech_OneCore\Voices\Tokens\MSTTS_V110_ptBR_MariaM
'@
function ItensRegistro {
    foreach ($l in ($registroPortugues -split "`r?`n")) {
        if (-not $l.Trim()) { continue }
        $p = $l.Split([char[]]'|', 5)
        [pscustomobject]@{ Hive = "ISO_$($p[0])"; Chave = $p[1]; Nome = $p[2]; Tipo = @{ D = 'REG_DWORD'; S = 'REG_SZ'; B = 'REG_BINARY' }[$p[3]]; Dado = $p[4] }
    }
}
function ValorCerto($i) {
    $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("$($i.Hive)\$($i.Chave)")
    if ($null -eq $k) { return $false }
    try { $v = $k.GetValue($i.Nome) } finally { $k.Close() }
    if ($null -eq $v) { return $false }
    if ($v -is [byte[]]) { return (-join ($v | ForEach-Object { $_.ToString('X2') })) -eq $i.Dado }
    return "$v" -eq $i.Dado
}
# The hives of the image are already loaded (ISO_SYS, ISO_SW, ISO_DEF). Written straight by .NET, without reg.exe (the
# quotes of one of the values get lost in it); a key that refuses the administrator is written as SYSTEM, through reg.exe.
# Returns the names of what was not saved.
function RegistroDaBase {
    $tipos = @{ REG_DWORD = 'DWord'; REG_SZ = 'String'; REG_BINARY = 'Binary' }
    foreach ($i in ItensRegistro) {
        try {
            $k = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey("$($i.Hive)\$($i.Chave)")
            $v = switch ($i.Tipo) {
                'REG_DWORD'  { [int]$i.Dado }
                'REG_BINARY' { ,[byte[]]@(for ($n = 0; $n -lt $i.Dado.Length; $n += 2) { [Convert]::ToByte($i.Dado.Substring($n, 2), 16) }) }
                default      { "$($i.Dado)" }
            }
            $k.SetValue($i.Nome, $v, [Microsoft.Win32.RegistryValueKind]$tipos[$i.Tipo])
            $k.Close()
        } catch { }
    }
    # OneDrive does not install itself for a new user (its installer goes out as well)
    try {
        $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey('ISO_DEF\Software\Microsoft\Windows\CurrentVersion\Run', $true)
        if ($k) { $k.DeleteValue('OneDriveSetup', $false); $k.Close() }
    } catch { }
    # Remote Desktop Connection out of the list of programs (its files go out in $cortesPortugues)
    $un = 'ISO_SW\Microsoft\Windows\CurrentVersion\Uninstall'
    $naLista = {
        $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($un)
        if ($k) { $k.GetSubKeyNames() | Where-Object { $_ -like 'mstsc-*' }; $k.Close() }
    }
    foreach ($n in @(& $naLista)) {
        try { [Microsoft.Win32.Registry]::LocalMachine.DeleteSubKeyTree("$un\$n") } catch { RegComoSistema @("delete `"HKLM\$un\$n`" /f") }
    }
    if (@(& $naLista).Count) { 'Remote Desktop Connection in the list of programs' }
    $faltam = @(ItensRegistro | Where-Object { -not (ValorCerto $_) })
    if ($faltam.Count) {
        RegComoSistema @($faltam | ForEach-Object { "add `"HKLM\$($_.Hive)\$($_.Chave)`" /v `"$($_.Nome)`" /t $($_.Tipo) /d `"$($_.Dado.Replace('"', '\"'))`" /f" })
        $faltam = @($faltam | Where-Object { -not (ValorCerto $_) })
    }
    return @($faltam | ForEach-Object { $_.Nome })
}

# ---------- Check at the end, against v4 ----------
# Returns what is different from v4, in words (empty list = the same)
function ConferirPortugues($raiz) {
    try {
        $c = @(CapacidadesQueSaem $raiz | ForEach-Object { ($_ -split '~')[0] })
        if ($c.Count) { "parts that should have gone out: $($c -join ', ')" }
    } catch { "could not check the parts of Windows ($($_.Exception.Message))" }
    try {
        $f = @(Get-WindowsOptionalFeature -Path $raiz -ErrorAction Stop | Where-Object { $recursosSaem -contains $_.FeatureName -and "$($_.State)" -notlike 'Disabled*' } | ForEach-Object { $_.FeatureName })
        if ($f.Count) { "features still on: $($f -join ', ')" }
    } catch { "could not check the features ($($_.Exception.Message))" }
    try {
        $todos = @(Get-AppxProvisionedPackage -Path $raiz -ErrorAction Stop | ForEach-Object { $_.DisplayName })
        $a = @($todos | Where-Object { $_ -notmatch 'VCLibs|WindowsCalculator' })
        if ($a.Count) { "Store apps still there: $($a -join ', ')" }
        # the Calculator stays (by request), with the library it uses
        if (-not ($todos -match 'WindowsCalculator') -or -not (Test-Path "$raiz\Program Files\WindowsApps\Microsoft.UI.Xaml.2.0_*_x64__*")) { 'the Calculator is missing' }
    } catch { "could not check the Store apps ($($_.Exception.Message))" }
    if (-not (Test-Path -LiteralPath "$raiz\Windows\Speech_OneCore\Engines\TTS\pt-BR\M1046Maria.APM")) { 'the voice Maria is missing (the voice of Windows would be the English one)' }
}
