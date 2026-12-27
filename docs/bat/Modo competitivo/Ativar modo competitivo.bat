@echo off
:: Os servicos do Windows e o Prefetch que os servidores de FiveM conferem na telagem, como em um Windows comum.
:: Eles ligam junto com o Windows, no proximo reinicio
title Fivem OS - Ativar modo competitivo
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  Precisa clicar em Yes quando o Windows pedir permissao.& pause)
    exit /b
)
set "erro="
echo.
echo  Ativando os servicos que os servidores conferem na telagem...
call :servico PcaSvc auto
call :servico DPS auto
call :servico SysMain auto
call :servico DusmSvc auto
call :servico EventLog auto
call :servico WdiServiceHost demand
call :servico WdiSystemHost demand
call :servico bam system
:: a ISO ate a v2 vem sem o arquivo do DiagTrack: nela, esse servico continua desligado
if exist "%SystemRoot%\System32\diagtrack.dll" (call :servico DiagTrack auto) else echo  O DiagTrack continua desligado: esta versao do Fivem OS nao tem o arquivo dele.
call :gravar "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" EnablePrefetcher 3
call :gravar "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" EnableSuperfetch 3
call :apagar "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" EnableBootTrace
call :apagar "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management\PrefetchParameters" SfTracingState
reg query "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot" >nul 2>&1 && reg add "HKLM\SYSTEM\CurrentControlSet\Control\WMI\Autologger\ReadyBoot" /v Start /t REG_DWORD /d 1 /f >nul 2>&1

echo.
if defined erro (echo  Uma parte nao deu certo. Reinicie o PC e rode este arquivo de novo.) else echo  Pronto. Reinicie o PC para valer.
echo.
echo  Aperte qualquer tecla para fechar.
pause >nul
exit /b

:: servico ou driver (%1) no tipo de inicio %2; o que nao existe neste PC fica de fora
:servico
sc query %1 >nul 2>&1
if errorlevel 1060 if not errorlevel 1061 exit /b
sc config %1 start= %2 >nul 2>&1 && exit /b
echo  Nao deu: %1
set "erro=1"
exit /b

:: grava o numero %3 no valor %2 da chave %1
:gravar
reg add %1 /v %2 /t REG_DWORD /d %3 /f >nul 2>&1 && exit /b
echo  Nao deu: %2
set "erro=1"
exit /b

:: apaga o valor %2 da chave %1: sem ele o Windows usa o padrao
:apagar
reg query %1 /v %2 >nul 2>&1 || exit /b
reg delete %1 /v %2 /f >nul 2>&1 && exit /b
echo  Nao deu: %2
set "erro=1"
exit /b
