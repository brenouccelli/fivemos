@echo off
fltmc >nul 2>&1 || (powershell -NoProfile -Command "Start-Process '%~f0' -Verb RunAs" & exit /b)
echo Turning on the search indexer (Windows Search)...
sc config WSearch start= delayed-auto >nul 2>&1
sc start WSearch >nul 2>&1
echo Done. Restart the PC.
pause
