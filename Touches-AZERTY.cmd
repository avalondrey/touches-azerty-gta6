@echo off
rem Menu principal : 1 = touches AZERTY, 2 = sauvegardes, 3 = quitter.
rem Double-clique ce fichier.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Menu-Touches.ps1"
echo.
pause
