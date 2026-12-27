@echo off
:: Arquivo de paginacao desligado. So para PC com 32 GB de RAM ou mais
title Fivem OS - Desativar arquivo de paginacao
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  Precisa clicar em Yes quando o Windows pedir permissao.& pause)
    exit /b
)
set "erro="
echo.
echo  Desativando o arquivo de paginacao...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v PagingFiles /t REG_MULTI_SZ /d "" /f >nul 2>&1 || (
    echo  Nao deu: PagingFiles
    set "erro=1"
)

echo.
if defined erro (echo  Uma parte nao deu certo. Reinicie o PC e rode este arquivo de novo.) else echo  Pronto. Reinicie o PC para valer.
echo.
echo  Aperte qualquer tecla para fechar.
pause >nul
exit /b
