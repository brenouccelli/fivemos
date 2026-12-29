@echo off
:: Microsoft Store e os servicos do app Xbox. As atualizacoes automaticas do Windows continuam desligadas (nao mexe no NoAutoUpdate)
title Fivem OS - Ativar Microsoft Store e Xbox
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  Precisa clicar em Sim quando o Windows pedir permissao.& pause)
    exit /b
)
set "erro="
echo.
echo  Ativando a Microsoft Store e os servicos do Xbox...
call :apaga "HKLM\SOFTWARE\Policies\Microsoft\WindowsStore" RemoveWindowsStore
call :apaga "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" DoNotConnectToWindowsUpdateInternetLocations
call :servico wuauserv demand
call :servico UsoSvc demand
call :servico DoSvc demand
call :servico InstallService demand
call :servico XblAuthManager demand
call :servico XblGameSave demand
call :servico XboxNetApiSvc demand
:: so os que estiverem desativados: a Store e a conta Microsoft precisam deles
for %%s in (ClipSVC LicenseManager wlidsvc TokenBroker BITS) do call :desligado %%s && call :servico %%s demand
:: A limpeza da Fivem OS desativa o wuauserv e o InstallService de novo a cada boot: essas linhas dela viram comentario
set "CLEANUP=%SystemRoot%\FiveMApps\cleanup.cmd"
if exist "%CLEANUP%" powershell -NoProfile -Command "$e=[Text.Encoding]::GetEncoding(28591); $t=[IO.File]::ReadAllText($env:CLEANUP,$e); [IO.File]::WriteAllText($env:CLEANUP,[regex]::Replace($t,'(?m)^(?=sc (stop|config) (wuauserv|InstallService) )',':: Store: '),$e)" >nul 2>&1 || (echo  Nao deu: cleanup.cmd& set "erro=1")
sc start wuauserv >nul 2>&1
sc start InstallService >nul 2>&1
echo.
echo  Instalando a Microsoft Store. Pode levar ate 10 minutos: deixe esta janela aberta...
powershell -NoProfile -Command "$n='Microsoft.WindowsStore'; if (Get-AppxPackage $n) {exit 0}; $w=$env:SystemRoot+'\System32\wsreset.exe'; if (-not (Test-Path $w)) {exit 2}; Start-Process $w '-i'; for ($i=0; $i -lt 60; $i++) {Start-Sleep 10; if (Get-AppxPackage $n) {exit 0}}; exit 1"
if errorlevel 2 (echo  Este Windows nao tem o wsreset.exe, que instala a Microsoft Store.& set "erro=1") else if errorlevel 1 (echo  A Microsoft Store ainda nao apareceu. Confira a internet, reinicie o PC e rode este arquivo de novo.& set "erro=1") else echo  A Microsoft Store esta instalada.

echo.
if defined erro (echo  Uma parte nao deu certo. Reinicie o PC e rode este arquivo de novo.) else echo  Pronto. Reinicie o PC para valer.
echo.
echo  Aperte qualquer tecla para fechar.
pause >nul
exit /b

:: apaga o valor %2 da chave %1: sem ele o Windows usa o padrao
:apaga
reg query %1 /v %2 >nul 2>&1 || exit /b
reg delete %1 /v %2 /f >nul 2>&1 && exit /b
echo  Nao deu: %2
set "erro=1"
exit /b

:: servico %1 no tipo de inicio %2; o que nao existe neste PC fica de fora. Alguns servicos so obedecem ao SYSTEM:
:: quando o sc nao funciona aqui, uma tarefa faz o mesmo como SYSTEM
:servico
reg query "HKLM\SYSTEM\CurrentControlSet\Services\%1" >nul 2>&1 || exit /b
sc config %1 start= %2 >nul 2>&1
call :desligado %1
if %2==disabled (if not errorlevel 1 exit /b) else (if errorlevel 1 exit /b)
schtasks /create /tn "Fivem OS Store" /sc once /st 00:00 /ru SYSTEM /rl highest /tr "sc.exe config %1 start= %2" /f >nul 2>&1
schtasks /run /tn "Fivem OS Store" >nul 2>&1
ping -n 4 127.0.0.1 >nul
schtasks /delete /tn "Fivem OS Store" /f >nul 2>&1
call :desligado %1
if %2==disabled (if not errorlevel 1 exit /b) else (if errorlevel 1 exit /b)
echo  Nao deu: %1
set "erro=1"
exit /b

:: errorlevel 0 = o servico %1 esta desativado
:desligado
reg query "HKLM\SYSTEM\CurrentControlSet\Services\%1" /v Start 2>nul | findstr /e /c:"0x4" >nul
exit /b %errorlevel%
