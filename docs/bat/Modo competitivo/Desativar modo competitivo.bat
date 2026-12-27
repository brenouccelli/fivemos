@echo off
:: Os mesmos servicos desligados, como o Fivem OS vem. O SysMain e o Prefetch ficam como estao (veja o modo HD)
title Fivem OS - Desativar modo competitivo
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  Precisa clicar em Yes quando o Windows pedir permissao.& pause)
    exit /b
)
set "erro="
echo.
echo  Desativando os servicos que os servidores conferem na telagem...
:: o registro de eventos (EventLog) continua ligado: o Fivem OS nunca desliga ele
call :servico PcaSvc disabled
call :servico DPS disabled
call :servico DusmSvc disabled
call :servico DiagTrack disabled
call :servico WdiServiceHost disabled
call :servico WdiSystemHost disabled
call :servico bam disabled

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
