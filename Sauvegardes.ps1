<#
  Sauvegardes GTA6 (titre 7952987A) : trouve la sauvegarde la plus
  avancee parmi tous les forks, puis la copie vers les autres.

  Un "fork" = un dossier de donnees du jeu, par exemple :
    C:\game\jaxe\data\7952987A
    %APPDATA%\app.vglalala.vodka-rdna\data\7952987A
    C:\game\VictoryX\userdata\game\data\7952987A

  La recherche regarde C:\game, %LOCALAPPDATA% et %APPDATA% (Roaming).
  La comparaison se fait sur la date du fichier de sauvegarde le plus
  recent (et la version du profil joueur est affichee pour info).

  Avant chaque copie, les "saves" et "storage" du fork cible sont
  deplaces dans save-backup-<date> (comme le fait le lanceur jaxe).

  Exemples :
    .\Sauvegardes.ps1 -Lister
    .\Sauvegardes.ps1 -Simuler
    .\Sauvegardes.ps1                       (interactif)
    .\Sauvegardes.ps1 -Source 1 -Vers 2,3
#>
[CmdletBinding()]
param(
    [string]$Titre = '7952987A',
    [string]$Source,
    [string[]]$Vers,
    [switch]$Lister,
    [switch]$Simuler,
    [switch]$Force,
    [switch]$SansConfirmation
)

$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------
#  Recherche des profils de sauvegarde
# ---------------------------------------------------------------------
# Racines de recherche : comme gta6-save-to-anything (C:\game/C:\Games/Desktop/Downloads/Documents/Games + AppData).
# Couvre les forks installes partout (jeux, AppData Local/Roaming).
$Roots = @(
    'C:\game', 'C:\Games', 'D:\Games', 'E:\Games',
    (Join-Path $env:USERPROFILE 'Desktop'),
    (Join-Path $env:USERPROFILE 'Downloads'),
    (Join-Path $env:USERPROFILE 'Documents'),
    (Join-Path $env:USERPROFILE 'Games'),
    $env:LOCALAPPDATA, $env:APPDATA
) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique
