@echo off
:: Para quando o Valorant nao abre ou mostra um erro VAN: DirectX e Visual C++ que o jogo pede, as protecoes do Windows que
:: o Vanguard confere no padrao, e o Vanguard tirado, se nao estiver funcionando, para o Riot Client instalar de novo
title Fivem OS - Corrigir Valorant
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  Precisa clicar em Sim quando o Windows pedir permissao.& pause)
    exit /b
)
set "erro="
set "novo="
echo.
echo  Corrigindo o Valorant. Leva alguns minutos: deixe esta janela aberta...
echo.
:: o jogo e o Riot Client abertos atrapalham
for %%x in (VALORANT-Win64-Shipping VALORANT "Riot Client" RiotClientServices) do taskkill /f /im "%%~x.exe" >nul 2>&1

echo  1/4 DirectX e Visual C++, baixados da Microsoft...
:: DirectX: um arquivo antigo que os jogos da Unreal pedem, e o Fivem OS vem sem ele
if not exist "%SystemRoot%\System32\XINPUT1_3.dll" call :baixar "DirectX" https://download.microsoft.com/download/1/7/1/1718ccc4-6315-4d8e-9543-8e28a4e18c4c/dxwebsetup.exe /Q
call :baixar "Visual C++ x64" https://aka.ms/vc14/vc_redist.x64.exe /install /quiet /norestart
call :baixar "Visual C++ x86" https://aka.ms/vc14/vc_redist.x86.exe /install /quiet /norestart

echo  2/4 Protecoes do Windows que o Vanguard exige...
:: CFG, SEHOP e ASLR no padrao do Windows, como a Riot pede no erro VAN 9002. O Fivem OS nao usa as duas ultimas, mas e
:: nelas que a tela de protecao contra exploits do Windows e outros otimizadores gravam
set "SM=HKLM\SYSTEM\CurrentControlSet\Control\Session Manager"
for %%v in (EnableCfg MoveImages) do call :apagar "%SM%\Memory Management" %%v
for %%v in (KernelSEHOPEnabled MitigationOptions MitigationAuditOptions) do call :apagar "%SM%\kernel" %%v
:: DEP: so mexe se estiver desligado
bcdedit /enum {current} 2>nul | findstr /i "AlwaysOff" >nul && (bcdedit /set {current} nx OptIn >nul 2>&1 || (echo  Nao deu: DEP& set "erro=1"))
:: modo de teste do Windows, que o Vanguard recusa: se ja estiver desligado, nao ha o que apagar
for %%v in (testsigning nointegritychecks) do bcdedit /deletevalue {current} %%v >nul 2>&1

echo  3/4 Vanguard...
set "VG=%ProgramFiles%\Riot Vanguard"
call :vanguard

echo  4/4 TPM 2.0 e Secure Boot...
call :bios

echo.
if defined erro (echo  Uma parte nao deu certo. Reinicie o PC e rode este arquivo de novo.) else echo  Pronto. Reinicie o PC e abra o Valorant.
if defined novo echo  O Riot Client vai instalar o Vanguard e pedir mais um reinicio.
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

:: apaga o valor %2 da chave %1: sem ele o Windows usa o padrao
:apagar
reg query %1 /v %2 >nul 2>&1 || exit /b
reg delete %1 /v %2 /f >nul 2>&1 && exit /b
echo  Nao deu: %2
set "erro=1"
exit /b

:: o Vanguard e um driver (vgk) e um servico (vgc). Driver rodando, ou so desativado: os dois iniciam com o Windows, como
:: a Riot pede. Driver que nao iniciou, ou restos de uma instalacao: tira tudo, com os passos da propria Riot
:vanguard
sc query vgk >nul 2>&1
if errorlevel 1 (
    if exist "%VG%\" goto tirar
    echo  O Vanguard ainda nao esta instalado.
    set "novo=1"
    exit /b
)
sc query vgc >nul 2>&1 || goto tirar
sc query vgk | findstr "RUNNING" >nul || (sc qc vgk | findstr "SYSTEM_START" >nul && goto tirar)
sc config vgk start= system >nul 2>&1 && sc config vgc start= auto >nul 2>&1 && exit /b
echo  Nao deu: servicos do Vanguard
set "erro=1"
exit /b

:tirar
net stop vgc /y >nul 2>&1
for %%x in (vgtray vgc) do taskkill /f /im %%x.exe >nul 2>&1
for %%s in (vgc vgk) do sc delete %%s >nul 2>&1
rd /s /q "%VG%" >nul 2>&1
if exist "%VG%\" (echo  Nao deu: tirar o Vanguard& set "erro=1"& exit /b)
echo  O Vanguard nao estava funcionando e foi tirado.
set "novo=1"
exit /b

:: so mostra: TPM e Secure Boot sao ativados na BIOS, nao aqui
:bios
set "TPM=nao encontrado"
set "SB=desativado"
powershell -NoProfile -Command "$t=Get-CimInstance -Namespace root/cimv2/Security/MicrosoftTpm -ClassName Win32_Tpm; if ($t.IsEnabled_InitialValue -and $t.SpecVersion -like '2.0*') {exit 20}" >nul 2>&1
if "%errorlevel%"=="20" set "TPM=ativado"
reg query "HKLM\SYSTEM\CurrentControlSet\Control\SecureBoot\State" /v UEFISecureBootEnabled 2>nul | findstr "0x1" >nul && set "SB=ativado"
echo  TPM 2.0: %TPM%. Secure Boot: %SB%.
if "%TPM% %SB%"=="ativado ativado" exit /b
echo  No Windows 10, a Riot exige os dois a partir do elo Ascendente (erros VAN 9001 e VAN 9003). Ative os dois na BIOS.
bcdedit /enum {current} 2>nul | findstr /i "winload.exe" >nul && echo  Este Windows esta no modo Legacy: siga o guia da Riot antes de ativar o Secure Boot, ou o PC pode nao iniciar.
exit /b
