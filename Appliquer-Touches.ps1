<#
  ZQSD VI | SafeBinds
  Applique la disposition AZERTY a tous les forks connus, a partir d'un
  seul fichier : touches.ini.

    [commun]   touches partagees par les forks au format Darner
               (jaxe, vodka, Darner, larp-amd, VIctory-Hydra, ...)
    [section]  un fork : dossier, fichier cible et lignes propres
    [auto]     tout nouveau bindings.ini detecte recoit [commun]

  Le fichier cible est fusionne : les lignes connues sont remplacees, les
  autres (sensibilite, reglages du fork) sont conservees. Une sauvegarde
  .bak-<date> est creee avant chaque ecriture.

  Un fork peut indiquer "config = ..." (son launcher-config.json) et
  "config_fichier"/"config_dossier" pour retrouver son vrai bindings.ini.
  La section [auto] balaie "dossiers" (C:\game, %LOCALAPPDATA%,
  %APPDATA%...) et ne touche qu'aux fichiers contenant MoveUp/MoveLeft.

  Exemples :
    .\Appliquer-Touches.ps1
    .\Appliquer-Touches.ps1 -Quoi jaxe
    .\Appliquer-Touches.ps1 -Quoi vodka
    .\Appliquer-Touches.ps1 -Quoi victoryx
    .\Appliquer-Touches.ps1 -Simuler
#>
[CmdletBinding()]
param(
    [ValidateSet('tous', 'jaxe', 'victoryx', 'vodka', 'tequila', 'lesdeux', 'rose', 'suspect', 'vodka-rebuild', 'vodka-continued', 'wingvin')]
    [string]$Quoi = 'tous',
    [switch]$Simuler,
    [switch]$SansAuto
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$configPath = Join-Path $here 'touches.ini'
if (-not (Test-Path -LiteralPath $configPath)) {
    throw "Configuration introuvable : $configPath"
}

$Directives = @('type', 'dossier', 'fichier', 'fichier2', 'fichier3', 'fichier4', 'config', 'config_fichier', 'config_dossier', 'actif', 'reparer_lanceur', 'profondeur', 'dossiers')

function Read-Touches([string]$path) {
    $result = New-Object System.Collections.Specialized.OrderedDictionary
    $current = $null
    foreach ($raw in [IO.File]::ReadAllLines($path, [Text.Encoding]::UTF8)) {
        $line = $raw.Trim()
        if (-not $line) { continue }
        if ($line.StartsWith('#') -or $line.StartsWith(';')) { continue }
        if ($line -match '^\[(.+)\]$') {
            $name = $matches[1].Trim()
            if (-not $result.Contains($name)) {
                $result[$name] = New-Object System.Collections.ArrayList
            }
            $current = $name
            continue
        }
        if (-not $current) { continue }
        $i = $line.IndexOf('=')
        if ($i -lt 1) { continue }
        $k = $line.Substring(0, $i).Trim()
        $v = $line.Substring($i + 1).Trim()
        [void]$result[$current].Add([pscustomobject]@{ Name = $k; Value = $v })
    }
    return , $result
}

function Get-Entry($list, [string]$name) {
    foreach ($e in $list) {
        if ($e.Name -ieq $name) { return $e }
    }
    return $null
}

function Set-Entry($list, [string]$name, [string]$value) {
    $e = Get-Entry $list $name
    if ($e) { $e.Value = $value }
    else { [void]$list.Add([pscustomobject]@{ Name = $name; Value = $value }) }
}

function Expand-Path([string]$p) {
    return [Environment]::ExpandEnvironmentVariables($p)
}

function Read-ConfigValue($json, [string]$path) {
    $node = $json
    foreach ($part in $path.Split('.')) {
        if ($null -eq $node) { return $null }
        $prop = $node.PSObject.Properties[$part]
        if (-not $prop) { return $null }
        $node = $prop.Value
    }
    if ($null -eq $node) { return $null }
    return ([string]$node).Trim()
}

function Resolve-Dossier([string]$pattern) {
    if (-not $pattern) { return @() }
    $patterns = @($pattern -split ';')
    $all = New-Object System.Collections.ArrayList
    foreach ($pat in $patterns) {
        $p = Expand-Path $pat.Trim()
        if (-not $p) { continue }
        if ($p -match '[\*\?]') {
            foreach ($item in @(Get-Item -Path $p -ErrorAction SilentlyContinue |
                Where-Object { $_.PSIsContainer } |
                Sort-Object LastWriteTime -Descending)) { [void]$all.Add($item) }
        }
        elseif (Test-Path -LiteralPath $p -PathType Container) {
            [void]$all.Add((Get-Item -LiteralPath $p))
        }
    }
    return @($all)
}

function Build-Map($section, [bool]$withCommon) {
    $map = New-Object System.Collections.ArrayList
    if ($withCommon) {
        foreach ($e in $common) {
            [void]$map.Add([pscustomobject]@{ Name = $e.Name; Value = $e.Value })
        }
    }
    foreach ($e in $section) {
        if ($Directives -notcontains $e.Name.ToLower()) {
            Set-Entry $map $e.Name $e.Value
        }
    }
    return , $map
}

function Merge-Lines([string[]]$lines, $map) {
    $out = New-Object System.Collections.Generic.List[string]
    $remaining = New-Object System.Collections.ArrayList
    foreach ($e in $map) { [void]$remaining.Add($e) }

    foreach ($raw in $lines) {
        $trim = $raw.Trim()
        $key = $null
        $isSection = ($trim.StartsWith('[') -and $trim.EndsWith(']'))
        if ($trim -and -not $trim.StartsWith('#') -and -not $trim.StartsWith(';') -and -not $isSection) {
            $i = $trim.IndexOf('=')
            if ($i -gt 0) { $key = $trim.Substring(0, $i).Trim() }
        }
        if ($key) {
            $hit = $null
            foreach ($r in $remaining) {
                if ($r.Name -ieq $key) { $hit = $r; break }
            }
            if ($hit) {
                $out.Add("$($hit.Name) = $($hit.Value)")
                [void]$remaining.Remove($hit)
                continue
            }
        }
        $out.Add($raw)
    }

    $missing = @($remaining | Where-Object { $_.Value -ne '' })
    if ($missing.Count -gt 0) {
        if ($out.Count -gt 0 -and $out[$out.Count - 1].Trim() -ne '') { $out.Add('') }
        foreach ($m in $missing) { $out.Add("$($m.Name) = $($m.Value)") }
    }
    return ($out -join "`r`n") + "`r`n"
}

function Write-Target([string]$path, [string]$text, [string]$label) {
    $parent = Split-Path -Parent $path
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        if (-not $Simuler) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    }
    $old = $null
    if (Test-Path -LiteralPath $path) {
        $old = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8)
    }
    if ($old -eq $text) {
        Write-Host "  =   $label deja a jour : $path" -ForegroundColor DarkGray
        return $false
    }
    if ($Simuler) {
        Write-Host "  ~   $label serait ecrit : $path" -ForegroundColor Yellow
        return $true
    }
    if (Test-Path -LiteralPath $path) {
        $bak = "$path.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
        Copy-Item -LiteralPath $path -Destination $bak -Force
        Write-Host "  bak $bak" -ForegroundColor DarkGray
    }
    $utf8 = New-Object System.Text.UTF8Encoding -ArgumentList $false
    [IO.File]::WriteAllText($path, $text, $utf8)
    Write-Host "  OK  $label -> $path" -ForegroundColor Green
    return $true
}

function Repair-Launcher([string]$dir) {
    if (-not $dir) { return }
    $patcher = Join-Path $here 'jaxe-fork-patch.ps1'
    if (-not (Test-Path -LiteralPath $patcher)) {
        Write-Host '  correctif du lanceur introuvable (jaxe-fork-patch.ps1)' -ForegroundColor Yellow
        return
    }
    foreach ($rel in @('jaxe.ps1', 'release\jaxe.ps1')) {
        $target = Join-Path $dir $rel
        if (-not (Test-Path -LiteralPath $target)) { continue }
        if ($Simuler) {
            Write-Host "  ~   lanceur serait corrige : $target" -ForegroundColor Yellow
            continue
        }
        try { & $patcher -Path $target | Out-Host }
        catch { Write-Host "  ERREUR lanceur : $target ($($_.Exception.Message))" -ForegroundColor Red }
    }
}

# ---------------------------------------------------------------------
#  Lecture de la source unique
# ---------------------------------------------------------------------
$cfg = Read-Touches $configPath

$common = New-Object System.Collections.ArrayList
if ($cfg.Contains('commun')) {
    foreach ($e in $cfg['commun']) {
        if ($Directives -notcontains $e.Name.ToLower()) {
            [void]$common.Add([pscustomobject]@{ Name = $e.Name; Value = $e.Value })
        }
    }
}

# ---------------------------------------------------------------------
#  Preparation de chaque fork (meme ceux non selectionnes : ils reservent
#  leur fichier pour que la detection automatique ne les ecrase pas)
# ---------------------------------------------------------------------
$jobs = New-Object System.Collections.ArrayList
foreach ($name in $cfg.Keys) {
    if ($name -in @('commun', 'auto')) { continue }
    $section = $cfg[$name]

    $actif = Get-Entry $section 'actif'
    if ($actif -and $actif.Value -match '^(non|0|off|false|no)$') { continue }

    $typeEntry = Get-Entry $section 'type'
    $type = if ($typeEntry) { $typeEntry.Value.Trim().ToLower() } else { 'darner' }

    $dossierPat = Get-Entry $section 'dossier'
    $dossiers = if ($dossierPat) { Resolve-Dossier $dossierPat.Value } else { @() }
    if ($dossierPat -and $dossiers.Count -eq 0) {
        [void]$jobs.Add([pscustomobject]@{
                Name = $name; Type = $type; Section = $section
                Dossier = $null; Targets = @(); Target = $null
                Skip = "dossier introuvable ($($dossierPat.Value))"
                Launcher = $false
            })
        continue
    }
    $dossier = if ($dossiers.Count -gt 0) { $dossiers[0].FullName } else { $null }

    # Le lanceur du fork peut connaitre le vrai chemin du bindings.ini.
    $cfgValues = @{}
    $cfgEntry = Get-Entry $section 'config'
    if ($cfgEntry) {
        $cfgFile = Expand-Path $cfgEntry.Value
        $json = $null
        if (Test-Path -LiteralPath $cfgFile -PathType Leaf) {
            try { $json = Get-Content -LiteralPath $cfgFile -Raw -Encoding UTF8 | ConvertFrom-Json }
            catch { Write-Host "  !   ${name} : config illisible : $cfgFile" -ForegroundColor DarkYellow }
        }
        if ($json) {
            foreach ($key in @('config_fichier', 'config_dossier')) {
                $de = Get-Entry $section $key
                if (-not $de) { continue }
                $val = Read-ConfigValue $json $de.Value
                if ($val) { $cfgValues[$key] = $val }
            }
        }
    }

    $candidates = New-Object System.Collections.ArrayList
    foreach ($field in @('fichier', 'fichier2', 'fichier3', 'fichier4')) {
        $e = Get-Entry $section $field
        if (-not $e) { continue }
        $p = Expand-Path $e.Value
        if ($p -like '*{dossier}*') {
            if (-not $dossier) { continue }
            $p = $p.Replace('{dossier}', $dossier)
        }
        foreach ($key in @('config_fichier', 'config_dossier')) {
            if ($p -notlike "*{$key}*") { continue }
            if (-not $cfgValues.ContainsKey($key)) { $p = $null; break }
            $p = $p.Replace("{$key}", $cfgValues[$key])
        }
        if (-not $p -or $p.Trim() -eq '') { continue }
        # Un joker dans le chemin (ex. builds\*\controls.ini) permet de suivre
        # la version active sans reecrire touches.ini a chaque mise a jour.
        if ($p -match '[\*\?\[\]]') {
            $matches = @(Get-ChildItem -Path $p -File -ErrorAction SilentlyContinue |
                         Sort-Object { Split-Path -Leaf (Split-Path -Parent $_.FullName) } -Descending)
            foreach ($m in $matches) { [void]$candidates.Add($m.FullName) }
        }
        else {
            [void]$candidates.Add($p)
        }
    }
    if ($candidates.Count -eq 0 -and $dossier) {
        [void]$candidates.Add((Join-Path $dossier 'bindings.ini'))
    }
    if ($candidates.Count -eq 0) {
        [void]$jobs.Add([pscustomobject]@{
                Name = $name; Type = $type; Section = $section
                Dossier = $dossier; Targets = @(); Target = $null
                Skip = 'aucun fichier cible (fichier = ...)'
                Launcher = $false
            })
        continue
    }

    $target = $null
    foreach ($c in $candidates) {
        if (Test-Path -LiteralPath $c -PathType Leaf) { $target = $c; break }
    }
    if (-not $target) { $target = $candidates[0] }

    $repair = Get-Entry $section 'reparer_lanceur'
    $launcher = ($repair -and $repair.Value -match '^(oui|1|on|true|yes)$')

    [void]$jobs.Add([pscustomobject]@{
            Name = $name; Type = $type; Section = $section
            Dossier = $dossier; Targets = @($candidates); Target = $target
            Skip = $null; Launcher = $launcher
        })
}

$claimed = New-Object System.Collections.Generic.List[string]
foreach ($job in $jobs) {
    foreach ($t in $job.Targets) { [void]$claimed.Add($t) }
}

# ---------------------------------------------------------------------
#  Selection
# ---------------------------------------------------------------------
$want = @()
switch ($Quoi) {
    'jaxe' { $want = @('jaxe') }
    'victoryx' { $want = @('victoryx') }
    'vodka' { $want = @('vodka', 'vodka-rdna', 'vodka-rebuild', 'vodka-continued', 'rose') }
    'tequila' { $want = @('tequila') }
    'lesdeux' { $want = @('jaxe', 'victoryx') }
    'rose' { $want = @('rose') }
    'suspect' { $want = @('suspect') }
    'vodka-rebuild' { $want = @('vodka-rebuild') }
    'vodka-continued' { $want = @('vodka-continued') }
    'wingvin' { $want = @('wingvin') }
}

Write-Host ''
Write-Host '=== ZQSD VI | SafeBinds : application ===' -ForegroundColor Cyan
if ($Simuler) { Write-Host '(simulation : rien n est ecrit)' -ForegroundColor Yellow }

foreach ($job in $jobs) {
    if ($job.Skip) {
        if ($want.Count -eq 0 -or $want -contains $job.Name) {
            Write-Host "  !   $($job.Name) : $($job.Skip)" -ForegroundColor DarkYellow
        }
        continue
    }
    if ($want.Count -gt 0 -and $want -notcontains $job.Name) { continue }

    Write-Host $job.Name -ForegroundColor Yellow
    $map = Build-Map $job.Section ($job.Type -eq 'darner')
    $lines = @()
    if (Test-Path -LiteralPath $job.Target) {
        $lines = [IO.File]::ReadAllLines($job.Target, [Text.Encoding]::UTF8)
    }
    $text = Merge-Lines $lines $map
    [void](Write-Target $job.Target $text $job.Name)
    if ($job.Launcher) { Repair-Launcher $job.Dossier }
}

# ---------------------------------------------------------------------
#  Nouveaux forks : tout bindings.ini non reserve recoit [commun]
# ---------------------------------------------------------------------
if (-not $SansAuto -and $Quoi -eq 'tous' -and $cfg.Contains('auto')) {
    $auto = $cfg['auto']
    $actif = Get-Entry $auto 'actif'
    $autoOn = (-not $actif) -or ($actif.Value -match '^(oui|1|on|true|yes)$')
    if ($autoOn -and $common.Count -gt 0) {
        $rootsEntry = Get-Entry $auto 'dossiers'
        if (-not $rootsEntry) { $rootsEntry = Get-Entry $auto 'dossier' }
        $roots = if ($rootsEntry) { @($rootsEntry.Value -split ';') } else { @('C:\game') }
        $depthEntry = Get-Entry $auto 'profondeur'
        $depth = if ($depthEntry) { [int]$depthEntry.Value } else { 2 }
        $seen = New-Object System.Collections.Generic.HashSet[string]

        foreach ($rootPat in $roots) {
            $root = Expand-Path $rootPat.Trim()
            if (-not $root -or -not (Test-Path -LiteralPath $root -PathType Container)) { continue }
            $found = @(Get-ChildItem -LiteralPath $root -Recurse -Depth $depth -File -Filter 'bindings.ini' -ErrorAction SilentlyContinue |
                Where-Object {
                    $_.FullName -notmatch '\\cache\\|\\Temp\\|\\target\\|\\saves\\|\\node_modules\\|\\third-party\\|\\_toolchains\\|\\.bak-|\\Touches-AZERTY' -and
                    ($claimed -notcontains $_.FullName)
                })
            foreach ($file in $found) {
                $full = $file.FullName
                if (-not $seen.Add($full)) { continue }
                # Garde-fou : uniquement un vrai fichier de touches, pas un
                # bindings.ini d'un autre programme.
                $probe = [IO.File]::ReadAllText($full, [Text.Encoding]::UTF8)
                if ($probe -notmatch '(?im)^\s*(MoveUp|MoveLeft|move_up|move_left)\s*=') { continue }
                $rel = $full
                if ($root.Length -lt $rel.Length) { $rel = $rel.Substring($root.Length).TrimStart('\') }
                Write-Host "fork automatique : $rel" -ForegroundColor Magenta
                $lines = [IO.File]::ReadAllLines($full, [Text.Encoding]::UTF8)
                $text = Merge-Lines $lines $common
                [void](Write-Target $full $text 'auto')
            }
        }
    }
}

Write-Host ''
Write-Host 'Termine. Relance le jeu pour que les touches soient prises en compte.' -ForegroundColor Cyan
Write-Host 'Pour ajouter un fork : une section dans' (Join-Path $here 'touches.ini') -ForegroundColor DarkGray
Write-Host ''
