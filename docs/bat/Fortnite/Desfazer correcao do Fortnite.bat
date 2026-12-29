@echo off
:: CFG, SEHOP e ASLR desligados, e sem arquivo de paginacao com 32 GB de RAM ou mais, como o Fivem OS vem. O resto fica
title Fivem OS - Desfazer correcao do Fortnite
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  Precisa clicar em Sim quando o Windows pedir permissao.& pause)
    exit /b
)
set "erro="
echo.
echo  Desfazendo a correcao do Fortnite: protecoes e arquivo de paginacao como o Fivem OS vem...
echo  O Visual C++ e o anticheat do jogo continuam instalados.
set "MM=HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
call :gravar "%MM%" EnableCfg 0
call :gravar "%MM%" MoveImages 0
call :gravar "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\kernel" KernelSEHOPEnabled 0
:: 31 e nao 32: o video embutido no processador pega um pouco da RAM
powershell -NoProfile -Command "if ([math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB) -ge 31) {exit 32}" >nul 2>&1
if "%errorlevel%"=="32" call :sempaginacao

echo.
if defined erro (echo  Uma parte nao deu certo. Reinicie o PC e rode este arquivo de novo.) else echo  Pronto. Reinicie o PC para valer.
echo.
echo  Aperte qualquer tecla para fechar.
pause >nul
exit /b

:: grava o numero %3 no valor %2 da chave %1
:gravar
reg add %1 /v %2 /t REG_DWORD /d %3 /f >nul 2>&1 && exit /b
echo  Nao deu: %2
set "erro=1"
exit /b

:: desliga o arquivo de paginacao, so se for o automatico do Windows
:sempaginacao
reg query "%MM%" /v PagingFiles 2>nul | findstr /l "?:" >nul || exit /b
reg add "%MM%" /v PagingFiles /t REG_MULTI_SZ /d "" /f >nul 2>&1 && exit /b
echo  Nao deu: arquivo de paginacao
set "erro=1"
exit /b
