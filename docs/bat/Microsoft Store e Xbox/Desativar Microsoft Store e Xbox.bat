@echo off
:: Microsoft Store e os servicos do app Xbox desligados, como a Fivem OS vem
title Fivem OS - Desativar Microsoft Store e Xbox
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  Precisa clicar em Sim quando o Windows pedir permissao.& pause)
    exit /b
)
set "erro="
echo.
echo  Desativando a Microsoft Store e os servicos do Xbox...
powershell -NoProfile -Command "Get-AppxPackage Microsoft.WindowsStore | Remove-AppxPackage" >nul 2>&1
call :grava "HKLM\SOFTWARE\Policies\Microsoft\WindowsStore" RemoveWindowsStore 1
call :grava "HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" DoNotConnectToWindowsUpdateInternetLocations 1
sc stop InstallService >nul 2>&1
sc stop wuauserv >nul 2>&1
call :servico wuauserv disabled
call :servico UsoSvc disabled
call :servico DoSvc disabled
call :servico InstallService disabled
call :servico XblAuthManager disabled
call :servico XblGameSave disabled
call :servico XboxNetApiSvc disabled
:: A limpeza da Fivem OS volta a desativar o wuauserv e o InstallService a cada boot
set "CLEANUP=%SystemRoot%\FiveMApps\cleanup.cmd"
if exist "%CLEANUP%" powershell -NoProfile -Command "$e=[Text.Encoding]::GetEncoding(28591); $t=[IO.File]::ReadAllText($env:CLEANUP,$e); [IO.File]::WriteAllText($env:CLEANUP,[regex]::Replace($t,'(?m)^:: Store: ',''),$e)" >nul 2>&1 || (echo  Nao deu: cleanup.cmd& set "erro=1")
echo.
echo  Os jogos e aplicativos instalados continuam no PC. Para remover, use Configuracoes, Aplicativos.

echo.
if defined erro (echo  Uma parte nao deu certo. Reinicie o PC e rode este arquivo de novo.) else echo  Pronto. Reinicie o PC para valer.
echo.
echo  Aperte qualquer tecla para fechar.
pause >nul
exit /b

:: grava o numero %3 no valor %2 da chave %1
:grava
reg add %1 /v %2 /t REG_DWORD /d %3 /f >nul 2>&1 && exit /b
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
