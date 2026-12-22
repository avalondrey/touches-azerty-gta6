@echo off
rem Application directe, sans menu : applique la disposition AZERTY a tous
rem les forks detectes (jaxe, vodka, VictoryX, Darner, larp-amd,
rem VIctory-Hydra, et les nouveaux).
rem Le menu complet (touches + sauvegardes) est : Touches-AZERTY.cmd
rem Options : -Quoi jaxe|vodka|tequila|victoryx|lesdeux  -Simuler
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Appliquer-Touches.ps1" %*
echo.
pause
