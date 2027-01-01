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
# Dossiers systeme ou trop volumineux : on ne perd pas de temps dedans.
$SkipTop = @(
    'Packages', 'Microsoft', 'Programs', 'Temp', 'CrashDumps', 'D3DSCache',
    'NVIDIA', 'AMD', 'Intel', 'ConnectedDevicesPlatform', 'Comms',
    'ElevatedDiagnostics', 'Publishers', 'VirtualStore', '.cache',
    'Google', 'Mozilla', 'MicrosoftEdge', 'Steam', 'Battle.net',
    'Riot Games', 'Ubisoft', 'Ubisoft Game Launcher', 'Epic Games'
)
# Morceaux de chemin a ne jamais fouiller (sources, caches, backups).
$SkipPart = @('node_modules', 'target', '.git', 'cache', 'temp', 'auto-backups', 'saves-backup')

function Test-SkipPath([string]$full) {
    foreach ($part in $SkipPart) {
        if ($full -match "(^|[\\/])$([regex]::Escape($part))([\\/]|$)") { return $true }
    }
    return $false
}

function Get-ForkLabel([string]$dir) {
    $full = $dir.TrimEnd('\')
    $leaf = Split-Path $full -Leaf            # 7952987A
    $parent = Split-Path (Split-Path $full -Parent) -Leaf
    $grand = Split-Path (Split-Path (Split-Path $full -Parent) -Parent) -Leaf

    switch -Regex ($full) {
        '\\game\\jaxe\\data\\'            { return 'jaxe' }
        '\\app\.vglalala\.vodka-rdna\\'   { return 'vodka-rdna' }
        '\\app\.skuza\.vodka\\'           { return 'vodka (skuza)' }
        '\\Vodka Rebuild\\\\'              { return 'Vodka Rebuild' }
        '\\vodka-continued\\\\'            { return 'vodka-continued' }
        '\\com\.nexaverse\.rose\\\\'        { return 'ROSE' }
        '\\Suspect\\\\'                    { return 'Suspect' }
        '\\WingVIn\\\\'                    { return 'WingVIn' }
        '\\VictoryX\\userdata\\'          { return 'VictoryX' }
        '\\larp-larpcity\\'               { return 'larp-larpcity' }
        '\\larp-amd\\'                    { return 'larp-amd' }
        '\\victory-amd\\'                 { return 'victory-amd' }
        '\\revictory\\'                   { return 'revictory' }
        '\\darner\\'                      { return 'Darner' }
        '\\VIctoryBogdy\\'                { return 'victory-bogdy' }
        '\\JustCity\\'                    { return 'JustCity' }
        '\\darner\\data\\'                { return 'Darner' }
        '\\revictory\\data\\'             { return 'ReVIctory' }
        '\\Revictory-RDNA3\\'             { return 'ReVictory-RDNA3' }
        '\\kestrel-next\\'                { return 'kestrel-next' }
        '\\Leila\\'                       { return 'Leila' }
        '\\VictoryX\\'                    { return 'VictoryX / ReVive' }
        '\\DarlingLucia\\'                { return 'DarlingLucia' }
        '\\Kelvaroq\\'                    { return 'Kelvaroq' }
        '\\yotikz\\'                      { return 'yotikz' }
        '\\clancy-larp\\'                 { return 'clancy-larp' }
        '\\PengVIn\\'                     { return 'PengVIn' }
        '\\larp-more-better\\'            { return 'larp-more-better' }
        '\\palmline\\'                    { return 'Palmline' }
        '\\TEQUILA\\'                     { return 'TEQUILA' }
        '\\tequila\\'                     { return 'tequila' }
        '\\Leonida\\'                     { return 'Mandy (Leonida)' }
        '\\victory\\data\\'               { return 'victory (MiniXS/larp)' }
        '\\minivi-launcher\\'             { return 'MiniXS launcher' }
        '\\MiniXS Launcher\\'             { return 'MiniXS launcher' }
        '\\app\.tequila\.launcher\\'      { return 'tequila (launcher)' }
        '\\VIctoryBogdy\\'                { return 'VIctoryBogdy' }
    }
    if ($parent -eq 'data') { return $grand }
    return "$grand\$parent"
}

function Get-MaxVersion($folders) {
    $max = 0
    foreach ($f in $folders) {
        foreach ($v in @(Get-ChildItem -LiteralPath $f.FullName -Directory -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -match '^v(\d+)$' })) {
            if ([int]$v.Name.Substring(1) -gt $max) { $max = [int]$v.Name.Substring(1) }
        }
    }
    return $max
}

function Get-ProfileInfo([string]$dir) {
    $saves = Join-Path $dir 'saves'
    $files = @(Get-ChildItem -LiteralPath $saves -Recurse -File -ErrorAction SilentlyContinue)
    $slots = @()
    foreach ($guid in @(Get-ChildItem -LiteralPath $saves -Directory -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -match '^[0-9a-fA-F]{8}-' })) {
        $slots += @(Get-ChildItem -LiteralPath $guid.FullName -Directory -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -match '^(SARC\d+|Player)~' })
    }
    $newest = $null
    foreach ($f in $files) {
        if (-not $newest -or $f.LastWriteTime -gt $newest) { $newest = $f.LastWriteTime }
    }
    $player = @($slots | Where-Object { $_.Name -match '^Player~' })
    $storage = Join-Path $dir 'storage'
    $storageNew = $null
    if (Test-Path -LiteralPath $storage) {
        foreach ($f in @(Get-ChildItem -LiteralPath $storage -Recurse -File -ErrorAction SilentlyContinue)) {
            if (-not $storageNew -or $f.LastWriteTime -gt $storageNew) { $storageNew = $f.LastWriteTime }
        }
    }
    [pscustomobject]@{
        Nom        = Get-ForkLabel $dir
        Chemin     = $dir
        Derniere   = $newest
        Slots      = @($slots | ForEach-Object { $_.Name }).Count
        Joueur     = Get-MaxVersion $player
        Version    = Get-MaxVersion $slots
        Taille     = ($files | Measure-Object Length -Sum).Sum
        Storage    = $storageNew
        ADesSaves  = ($files.Count -gt 0)
    }
}

function Find-Profiles {
    $found = New-Object System.Collections.Generic.List[object]
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    foreach ($root in $Roots) {
        # Les jonctions de premier niveau (ex: %LOCALAPPDATA%\VictoryX ->
        # C:\game\VictoryX\userdata) sont sautees : leur cible est deja
        # balayee sous C:\game, sinon le meme profil apparaitrait deux fois.
        $top = @(Get-ChildItem -LiteralPath $root -Directory -Force -ErrorAction SilentlyContinue |
                Where-Object {
                    $SkipTop -notcontains $_.Name -and
                    -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)
                })
        foreach ($app in $top) {
            # Au plus 3 niveaux sous chaque dossier de premier niveau :
            #   app\data\<titre>, app\game\data\<titre>, app\d3d12\data\<titre>
            $dataDirs = @(Get-ChildItem -LiteralPath $app.FullName -Directory -Recurse -Depth 2 -Filter 'data' -ErrorAction SilentlyContinue |
                    Where-Object { -not (Test-SkipPath $_.FullName) })
            foreach ($dd in $dataDirs) {
                $title = Join-Path $dd.FullName $Titre
                if (-not (Test-Path -LiteralPath (Join-Path $title 'saves') -PathType Container)) { continue }
                if ($seen.Add($title)) {
                    [void]$found.Add((Get-ProfileInfo $title))
                }
            }
        }
    }
    # Le plus avance = la version du profil joueur la plus haute (elle
    # augmente a chaque sauvegarde). A version egale, la date departage.
    return @($found | Sort-Object `
            @{ Expression = { [int]$_.Joueur }; Descending = $true }, `
            @{ Expression = { $_.Derniere }; Descending = $true })
}

function Format-Date($d) {
    if ($d) { return ([datetime]$d).ToString('dd/MM/yyyy HH:mm') }
    return '(aucune)'
}

function Format-Size($n) {
    if ($n -ge 1GB) { return '{0:N2} Go' -f ($n / 1GB) }
    if ($n -ge 1MB) { return '{0:N1} Mo' -f ($n / 1MB) }
    if ($n -ge 1KB) { return '{0:N0} Ko' -f ($n / 1KB) }
    return "$n o"
}

function Show-Profiles($profiles, [int]$SourceIndex = 1) {
    Write-Host ('  {0,2}  {1,-18}  {2,-16}  {3,-8}  {4,-6}  {5,6}  {6}' -f '#', 'Fork', 'Derniere sauvegarde', 'Joueur', 'Slots', 'Taille', 'Chemin')
    Write-Host ('  {0,2}  {1,-18}  {2,-16}  {3,-8}  {4,-6}  {5,6}  {6}' -f '--', '------------------', '----------------', '--------', '------', '------', '----')
    $i = 0
    foreach ($p in $profiles) {
        $i++
        $mark = if ($i -eq $SourceIndex) { '*' } else { ' ' }
        $color = if ($i -eq $SourceIndex) { 'Green' } else { 'Gray' }
        Write-Host ('{0} {1,2}  {2,-18}  {3,-16}  {4,-8}  {5,-6}  {6,6}  {7}' -f $mark, $i, $p.Nom, (Format-Date $p.Derniere), ("v$($p.Joueur)"), $p.Slots, (Format-Size $p.Taille), $p.Chemin) -ForegroundColor $color
    }
}

function Resolve-Profile($profiles, [string]$value) {
    if (-not $value) { return $null }
    $v = $value.Trim()
    if ($v -match '^\d+$') {
        $n = [int]$v
        if ($n -ge 1 -and $n -le $profiles.Count) { return $profiles[$n - 1] }
        return $null
    }
    foreach ($p in $profiles) {
        if ($p.Nom -ieq $v) { return $p }
    }
    foreach ($p in $profiles) {
        if ($p.Chemin -ieq $v) { return $p }
    }
    return $null
}

function Read-OuiNon([string]$question, [bool]$defautOui = $true) {
    $suffix = if ($defautOui) { '[O/n]' } else { '[o/N]' }
    while ($true) {
        $r = Read-Host "$question $suffix"
        if (-not $r) { return $defautOui }
        if ($r -match '^(o|oui|y|yes)$') { return $true }
        if ($r -match '^(n|non|no)$') { return $false }
    }
}

function Test-JeuOuvert {
    return @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
            $_.ProcessName -match '^(game_scarlett_master|jaxe|vodka|vodka-rdna|larp|larpcity|victory|victoryx|mandy|revictory|darner)$'
        })
}

function Copy-Save($src, $dst, [bool]$simuler) {
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backup = Join-Path $dst.Chemin "save-backup-$stamp"
    $parts = @('saves')
    # On ne remplace "storage" que si la source en a vraiment un : un
    # storage vide (frequent sur vodka) ne doit pas effacer les fichiers
    # GA... du fork cible.
    $srcStorage = Join-Path $src.Chemin 'storage'
    if ((Test-Path -LiteralPath $srcStorage) -and
        @(Get-ChildItem -LiteralPath $srcStorage -Recurse -File -ErrorAction SilentlyContinue).Count -gt 0) {
        $parts += 'storage'
    }

    if (-not $simuler) { New-Item -ItemType Directory -Force -Path $backup | Out-Null }
    foreach ($part in $parts) {
        $from = Join-Path $src.Chemin $part
        $to = Join-Path $dst.Chemin $part
        if (-not (Test-Path -LiteralPath $from)) { continue }
        if ($simuler) {
            Write-Host ("  ~   {0} : {1} serait remplace par {2}" -f $dst.Nom, $part, $src.Nom) -ForegroundColor Yellow
            continue
        }
        if (Test-Path -LiteralPath $to) {
            Move-Item -LiteralPath $to -Destination (Join-Path $backup $part) -Force
        }
        Copy-Item -LiteralPath $from -Destination $to -Recurse -Force
    }
    if (-not $simuler) {
        Write-Host ("  OK  {0} <- {1}   (ancienne sauvegarde : {2})" -f $dst.Nom, $src.Nom, $backup) -ForegroundColor Green
    }
}

# ---------------------------------------------------------------------
#  Programme principal
# ---------------------------------------------------------------------
Write-Host ''
Write-Host '=== Sauvegardes GTA6 : recherche des forks ===' -ForegroundColor Cyan
Write-Host "Titre : $Titre    (recherche dans C:\game, %LOCALAPPDATA%, %APPDATA%/Roaming)" -ForegroundColor DarkGray
Write-Host ''

$profiles = @(Find-Profiles)
if ($profiles.Count -eq 0) {
    Write-Host "Aucune sauvegarde trouvee pour le titre $Titre." -ForegroundColor Yellow
    Write-Host "Les forks n'ont peut-etre pas encore lance le jeu." -ForegroundColor DarkGray
    return
}

# On ne propose que les profils qui contiennent vraiment une sauvegarde.
$profiles = @($profiles | Where-Object { $_.ADesSaves })
if ($profiles.Count -eq 0) {
    Write-Host 'Les dossiers trouves ne contiennent aucune sauvegarde.' -ForegroundColor Yellow
    return
}

$index = 1
foreach ($p in $profiles) { $p | Add-Member -NotePropertyName Index -NotePropertyValue $index -Force; $index++ }

$parDefaut = $profiles[0]
Write-Host 'Sauvegardes trouvees (de la plus avancee a la plus ancienne) :' -ForegroundColor Cyan
Show-Profiles $profiles 1
Write-Host ''
Write-Host ("  >> Source recommandee (la plus avancee) : {0}  ({1})" -f $parDefaut.Nom, (Format-Date $parDefaut.Derniere)) -ForegroundColor Green
Write-Host ("     Profil joueur v{0}   -   version de sauvegarde la plus haute : v{1}" -f $parDefaut.Joueur, $parDefaut.Version) -ForegroundColor DarkGray
Write-Host '     Le classement utilise la version du profil joueur (elle augmente a chaque sauvegarde), puis la date.' -ForegroundColor DarkGray
Write-Host ''

if ($Lister) { return }

$src = $parDefaut
if ($Source) {
    $src = Resolve-Profile $profiles $Source
    if (-not $src) {
        Write-Host "Source introuvable : $Source" -ForegroundColor Red
        return
    }
} else {
    Write-Host "Source choisie par defaut : $($src.Nom)." -ForegroundColor Green
    Write-Host '  Entree = garder celle-ci   |   numero = choisir une autre source   |   q = annuler' -ForegroundColor DarkGray
    $r = Read-Host 'Source'
    if ($r -match '^(q|quitter|annuler)$') { Write-Host 'Annule : rien n a ete copie.' -ForegroundColor Yellow; return }
    if ($r) {
        $choix = Resolve-Profile $profiles $r
        if (-not $choix) { Write-Host "Choix invalide : $r" -ForegroundColor Red; return }
        $src = $choix
    }
}

# La source ne doit pas etre sa propre cible.
$cibles = @($profiles | Where-Object { $_.Chemin -ne $src.Chemin })

if ($Vers -and $Vers.Count -gt 0) {
    $choisies = New-Object System.Collections.Generic.List[object]
    foreach ($v in $Vers) {
        $c = Resolve-Profile $profiles $v
        if (-not $c) { Write-Host "Cible introuvable : $v" -ForegroundColor Red; return }
        if ($c.Chemin -ne $src.Chemin) { [void]$choisies.Add($c) }
    }
    $cibles = $choisies.ToArray()
} elseif (-not $SansConfirmation -and -not $Lister) {
    Write-Host ''
    Write-Host ("Copier {0} vers tous les autres forks ({1}) ?" -f $src.Nom, $cibles.Count)
    Write-Host '  Entree = tous les autres   -   ou numeros separes par des virgules (ex: 2,3)   -   q = annuler' -ForegroundColor DarkGray
    $r = Read-Host 'Cibles'
    if ($r -match '^(q|quitter|non|n)$') { Write-Host 'Annule : rien n a ete copie.' -ForegroundColor Yellow; return }
    if ($r -match '^(q|quitter|annuler)$') { Write-Host 'Annule : rien n a ete copie.' -ForegroundColor Yellow; return }
    if ($r) {
        $choisies = New-Object System.Collections.Generic.List[object]
        foreach ($v in ($r -split '[,; ]+' | Where-Object { $_ })) {
            $c = Resolve-Profile $profiles $v
            if (-not $c) { Write-Host "Cible invalide : $v (rien n a ete copie)" -ForegroundColor Red; return }
            if ($c.Chemin -ne $src.Chemin -and -not ($choisies | Where-Object { $_.Chemin -eq $c.Chemin })) {
                [void]$choisies.Add($c)
            }
        }
        $cibles = $choisies.ToArray()
    }
}

if ($cibles.Count -eq 0) {
    Write-Host 'Aucune cible : rien n a ete copie.' -ForegroundColor Yellow
    return
}

$running = @(Test-JeuOuvert)
if ($running.Count -gt 0 -and -not $Simuler) {
    Write-Host ''
    Write-Host 'ATTENTION : le jeu ou un fork semble encore ouvert :' -ForegroundColor Red
    $running | ForEach-Object { Write-Host ("  - {0} (PID {1})" -f $_.ProcessName, $_.Id) -ForegroundColor Red }
    Write-Host 'Ferme le jeu avant de copier, sinon la sauvegarde peut etre corrompue.' -ForegroundColor Yellow
    if (-not $Force) {
        if (-not (Read-OuiNon 'Continuer quand meme (risque de corruption) ?' $false)) { Write-Host 'Annule.' -ForegroundColor Yellow; return }
    }
}

Write-Host ''
Write-Host '================ RECAPITULATIF ================' -ForegroundColor Yellow
Write-Host ("  SOURCE (sera copiee) : {0}" -f $src.Nom) -ForegroundColor Green
Write-Host ("    {0}" -f $src.Chemin) -ForegroundColor DarkGreen
Write-Host '  CIBLES (seront remplacees) :' -ForegroundColor Red
foreach ($c in $cibles) {
    $action = if ($Simuler) { 'SERAIT mis a jour (simulation)' } else { 'SERA REMPLACE' }
    Write-Host ("    -> {0,-18} {1}" -f $c.Nom, $action) -ForegroundColor Yellow
    Write-Host ("       {0}" -f $c.Chemin) -ForegroundColor DarkGray
}
Write-Host '===============================================' -ForegroundColor Yellow
Write-Host ''
Write-Host 'Les saves/storage actuels de chaque cible seront deplaces dans save-backup-<date> (rien n est supprime).' -ForegroundColor DarkGray
Write-Host 'Conseil : ferme le jeu avant de copier.' -ForegroundColor DarkGray

if ($Simuler) {
    Write-Host ''
    Write-Host '(simulation : rien n est ecrit)' -ForegroundColor Yellow
} elseif (-not $SansConfirmation) {
    Write-Host 'ATTENTION : cette action va remplacer les sauvegardes des cibles par la source.' -ForegroundColor Red
    if (-not (Read-OuiNon 'Confirmer la copie ?' $false)) { Write-Host 'Annule : rien n a ete copie.' -ForegroundColor Yellow; return }
}

Write-Host ''
foreach ($c in $cibles) {
    try {
        Copy-Save $src $c $Simuler.IsPresent
    } catch {
        Write-Host ("  ERREUR {0} : {1}" -f $c.Nom, $_.Exception.Message) -ForegroundColor Red
    }
}

Write-Host ''
if ($Simuler) {
    Write-Host ("Simulation terminee : {0} fork(s) seraient mis a jour." -f $cibles.Count) -ForegroundColor Yellow
} else {
    Write-Host ("Termine : {0} fork(s) mis a jour depuis {1}." -f $cibles.Count, $src.Nom) -ForegroundColor Green
    Write-Host 'Relance le jeu pour voir la sauvegarde.' -ForegroundColor DarkGray
}
