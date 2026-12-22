# ZQSD VI | SafeBinds - menu simple pour appliquer les touches AZERTY
# ou synchroniser les sauvegardes. Lance par Touches-AZERTY.cmd (double-clic).

$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot

function Show-Menu {
    Clear-Host
    Write-Host ''
    Write-Host '  ===============================================' -ForegroundColor Cyan
    Write-Host '     ZQSD VI | SafeBinds  -  GTA 6 forks' -ForegroundColor White
    Write-Host '  ===============================================' -ForegroundColor Cyan
    Write-Host ''
    Write-Host '  [1]' -ForegroundColor Green -NoNewline; Write-Host '  Appliquer les touches AZERTY (tous les forks)' -ForegroundColor White
    Write-Host '       Detection auto : C:\game, %LOCALAPPDATA%, %APPDATA% (Roaming)' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  [2]' -ForegroundColor Yellow -NoNewline; Write-Host '  Synchroniser les sauvegardes (choisir source / cibles)' -ForegroundColor White
    Write-Host '       Affiche la plus avancee, demande confirmation avant copie' -ForegroundColor DarkGray
    Write-Host ''
    Write-Host '  [3]' -ForegroundColor DarkGray -NoNewline; Write-Host '  Quitter' -ForegroundColor Gray
    Write-Host ''
}

:menu while ($true) {
    Show-Menu
    $choix = Read-Host '  Ton choix (1/2/3)'
    switch ($choix.Trim()) {
        '1' {
            Write-Host ''
            & (Join-Path $dir 'Appliquer-Touches.ps1')
            Write-Host ''
            Read-Host '  Appuie sur Entree pour revenir au menu'
        }
        '2' {
            Write-Host ''
            & (Join-Path $dir 'Sauvegardes.ps1')
            Write-Host ''
            Read-Host '  Appuie sur Entree pour revenir au menu'
        }
        '3' { break menu }
        default {
            Write-Host '  Choix invalide : tape 1, 2 ou 3.' -ForegroundColor Red
            Start-Sleep -Milliseconds 900
        }
    }
}