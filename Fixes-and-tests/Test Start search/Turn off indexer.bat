@echo off
fltmc >nul 2>&1 || (powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs" & exit /b)
echo Turning off the search indexer (Windows Search)...
sc stop WSearch >nul 2>&1
sc config WSearch start= disabled >nul 2>&1
echo.
echo Done. Now RESTART the PC and test:
echo   1) Open Start and type "chrome", "discord", "steam": it has to find the apps.
echo   2) Type "sound" or "mouse": it has to find the settings.
echo If the search stops working, run Turn on indexer.bat.
pause
