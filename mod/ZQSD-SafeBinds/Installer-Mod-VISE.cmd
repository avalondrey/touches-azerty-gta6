@echo off
setlocal
chcp 65001 >nul 2>nul
echo.
echo  ZQSD VI ^| SafeBinds - install mod VISE
echo  --------------------------------------
echo.
echo  Ce script copie le mod VISE dans le dossier scripts du fork.
echo  (Le remap AZERTY reel se fait avec Touches-AZERTY.cmd choix 1 a la racine.)
echo.
set /p FORKDIR=Chemin du dossier du fork (ex: C:\game\jaxe-v2026.12.20.1) : 
if "%FORKDIR%"=="" goto :end
set TARGET=%FORKDIR%\bin\scripts
if not exist "%FORKDIR%\bin" set TARGET=%FORKDIR%\scripts
if not exist "%TARGET%" mkdir "%TARGET%" >nul 2>nul
copy /Y "%~dp0zqsd-safebinds.luau" "%TARGET%\zqsd-safebinds.luau" >nul
if errorlevel 1 (
  echo  [ERREUR] Copie impossible. Verifie le chemin.
) else (
  echo  [OK] Mod installe dans : %TARGET%\zqsd-safebinds.luau
  echo  Lance le jeu normalement (VISE charge le script automatiquement).
)
echo.
:end
pause
