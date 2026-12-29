@echo off
:: Para quando o Fortnite abre e fecha: DirectX e Visual C++ que o jogo pede, anticheat instalado de novo, e CFG, SEHOP,
:: ASLR, DEP e arquivo de paginacao no padrao do Windows
title Fivem OS - Corrigir Fortnite
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  Precisa clicar em Sim quando o Windows pedir permissao.& pause)
    exit /b
)
set "erro="
echo.
echo  Corrigindo o Fortnite. Leva alguns minutos: deixe esta janela aberta...
echo.
:: a pasta do jogo, como o Epic Games Launcher anotou
set "GAME=%ProgramFiles%\Epic Games\Fortnite"
for /f "usebackq delims=" %%p in (`powershell -NoProfile -Command "Get-ChildItem ($env:ProgramData+'\Epic\EpicGamesLauncher\Data\Manifests\*.item') -ErrorAction SilentlyContinue | ForEach-Object {try {[IO.File]::ReadAllText($_.FullName) | ConvertFrom-Json} catch {}} | Where-Object {$_.AppName -eq 'Fortnite' -and (Test-Path -LiteralPath $_.InstallLocation)} | Select-Object -First 1 -ExpandProperty InstallLocation"`) do set "GAME=%%p"
set "EAC=%GAME%\FortniteGame\Binaries\Win64\EasyAntiCheat"
:: jogo ou anticheat preso em segundo plano atrapalha
for %%x in (FortniteLauncher FortniteClient-Win64-Shipping_EAC_EOS FortniteClient-Win64-Shipping) do taskkill /f /im %%x.exe >nul 2>&1

echo  1/4 Requisitos do jogo...
for %%f in ("%GAME%\Engine\Extras\Redist\en-us\UE*PrereqSetup_x64.exe") do call :instalar "requisitos do jogo" "%%~f" /quiet /norestart
:: um arquivo antigo do DirectX que os jogos da Unreal pedem: o Fivem OS vem sem ele, e o instalador de cima traz
if not exist "%SystemRoot%\System32\XINPUT1_3.dll" call :baixar "DirectX" https://download.microsoft.com/download/1/7/1/1718ccc4-6315-4d8e-9543-8e28a4e18c4c/dxwebsetup.exe /Q

echo  2/4 Visual C++, baixado da Microsoft...
call :baixar "Visual C++ x64" https://aka.ms/vc14/vc_redist.x64.exe /install /quiet /norestart
call :baixar "Visual C++ x86" https://aka.ms/vc14/vc_redist.x86.exe /install /quiet /norestart

echo  3/4 Anticheat...
if exist "%EAC%\EasyAntiCheat_EOS_Setup.exe" (call :anticheat) else (
    echo  O Fortnite nao foi encontrado. Instale o jogo, ou verifique os arquivos dele na Epic, e rode este arquivo de novo.
    set "erro=1"
)

echo  4/4 Protecoes do Windows e arquivo de paginacao...
set "MM=HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
call :apagar "%MM%" EnableCfg
call :apagar "%MM%" MoveImages
call :apagar "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" KernelSEHOPEnabled
:: DEP e arquivo de paginacao: so mexe se estiverem desligados
bcdedit /enum {current} 2>nul | findstr /i "AlwaysOff" >nul && (bcdedit /set {current} nx OptIn >nul 2>&1 || (echo  Nao deu: DEP& set "erro=1"))
call :paginacao

echo.
if defined erro (echo  Uma parte nao deu certo. Reinicie o PC e rode este arquivo de novo.) else echo  Pronto. Reinicie o PC e abra o Fortnite.
echo.
echo  Aperte qualquer tecla para fechar.
pause >nul
exit /b

:: roda o instalador %2 com o resto da linha. Tambem valem: 1638 = ja existe uma versao mais nova, 3010 = falta
:: reiniciar, -1442840576 = o DirectX ja estava instalado
:instalar
start "" /wait %2 %3 %4 %5
set "codigo=%errorlevel%"
for %%c in (0 1638 3010 -1442840576) do if "%codigo%"=="%%c" exit /b
echo  Nao deu: %~1 (codigo %codigo%)
set "erro=1"
exit /b

:: baixa o %2 e instala com o resto da linha, so se o arquivo tiver a assinatura da Microsoft
:baixar
set "FILE=%TEMP%\%~nx2"
del "%FILE%" >nul 2>&1
curl -fsSL --retry 3 -o "%FILE%" %2 >nul 2>&1
powershell -NoProfile -Command "$s=Get-AuthenticodeSignature -LiteralPath $env:FILE; if ($s.Status -ne 'Valid' -or $s.SignerCertificate.Subject -notlike '*O=Microsoft Corporation,*') {exit 1}" >nul 2>&1
if errorlevel 1 (echo  Nao deu: %~1 nao foi baixado. Confira a internet.& set "erro=1") else call :instalar %1 "%FILE%" %3 %4 %5
del "%FILE%" >nul 2>&1
exit /b

:: tira o anticheat e instala de novo, com o instalador dele, que pede o id do jogo (Settings.json).
:: A pasta em AppData so tem os logs e downloads dele: ela volta quando o jogo abre
:anticheat
set "ID=prod-fn"
for /f "usebackq delims=" %%i in (`powershell -NoProfile -Command "try {([IO.File]::ReadAllText($env:EAC+'\Settings.json') | ConvertFrom-Json).productid} catch {}"`) do set "ID=%%i"
start "" /wait "%EAC%\EasyAntiCheat_EOS_Setup.exe" uninstall "%ID%"
rd /s /q "%APPDATA%\EasyAntiCheat" >nul 2>&1
start "" /wait "%EAC%\EasyAntiCheat_EOS_Setup.exe" install "%ID%"
if "%errorlevel%"=="0" exit /b
:: nao aceitou: limpa tudo do anticheat antes de tentar de novo
start "" /wait "%EAC%\EasyAntiCheat_EOS_Setup.exe" qa-factory-reset
call :instalar "anticheat" "%EAC%\EasyAntiCheat_EOS_Setup.exe" install "%ID%"
exit /b

:: liga o arquivo de paginacao, com o tamanho no automatico
:paginacao
reg query "%MM%" /v PagingFiles 2>nul | findstr /i "pagefile" >nul && exit /b
reg add "%MM%" /v PagingFiles /t REG_MULTI_SZ /d "?:\pagefile.sys" /f >nul 2>&1 && exit /b
echo  Nao deu: arquivo de paginacao
set "erro=1"
exit /b

:: apaga o valor %2 da chave %1: sem ele o Windows usa o padrao
:apagar
reg query %1 /v %2 >nul 2>&1 || exit /b
reg delete %1 /v %2 /f >nul 2>&1 && exit /b
echo  Nao deu: %2
set "erro=1"
exit /b
