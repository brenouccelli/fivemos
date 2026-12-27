@echo off
:: Arquivo de paginacao ligado, com o tamanho definido pelo Windows (o padrao do Windows). Recomendado para PC com
:: menos de 32 GB de RAM: sem ele, o FiveM pode fechar sozinho em servidor pesado
title Fivem OS - Ativar arquivo de paginacao
set "BAT=%~f0"
fltmc >nul 2>&1 || (
    powershell -NoProfile -Command "$q=[char]34; Start-Process cmd.exe ('/c '+$q+$q+$env:BAT+$q+$q) -Verb RunAs" || (echo  Precisa clicar em Yes quando o Windows pedir permissao.& pause)
    exit /b
)
set "erro="
echo.
echo  Ativando o arquivo de paginacao, com o tamanho definido pelo Windows...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" /v PagingFiles /t REG_MULTI_SZ /d "?:\pagefile.sys" /f >nul 2>&1 || (
    echo  Nao deu: PagingFiles
    set "erro=1"
)

echo.
if defined erro (echo  Uma parte nao deu certo. Reinicie o PC e rode este arquivo de novo.) else echo  Pronto. Reinicie o PC para valer.
echo.
echo  Aperte qualquer tecla para fechar.
pause >nul
exit /b
