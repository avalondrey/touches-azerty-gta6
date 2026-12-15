<#
  Menu principal du dossier Touches-AZERTY.

    1. Applique la disposition AZERTY a tous les forks (Appliquer-Touches.ps1).
    2. Cherche la sauvegarde GTA6 la plus avancee et la copie vers les
       autres forks, avec sauvegarde de l'ancienne (Sauvegardes.ps1).
    3. Quitte.

  Double-clique sur Touches-AZERTY.cmd pour lancer ce menu.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

function Show-Menu {
    Clear-Host
    Write-Host ''
    Write-Host '  ==============================================' -ForegroundColor Cyan
    Write-Host '        TOUCHES AZERTY  -  GTA6 / FORKS' -ForegroundColor Cyan
    Write-Host '  ==============================================' -ForegroundColor Cyan
    Write-Host ''
    Write-Host '   1. Appliquer les touches AZERTY (tous les forks)'
    Write-Host '   2. Aller chercher les sauvegardes (synchroniser les forks)'
    Write-Host '   3. Quitter'
    Write-Host ''
}

:menu while ($true) {
    Show-Menu
    $choix = Read-Host '  Ton choix'
    switch ($choix.Trim()) {
        '1' {
            Clear-Host
            & (Join-Path $here 'Appliquer-Touches.ps1')
            Write-Host ''
            Read-Host '  Entree pour revenir au menu' | Out-Null
        }
        '2' {
            Clear-Host
            & (Join-Path $here 'Sauvegardes.ps1')
            Write-Host ''
            Read-Host '  Entree pour revenir au menu' | Out-Null
        }
        '3' { break menu }
        default { }
    }
}

Write-Host ''
Write-Host '  A bientot.' -ForegroundColor Cyan
