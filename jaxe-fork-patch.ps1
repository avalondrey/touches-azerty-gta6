# Applique au lanceur jaxe+ les corrections propres au fork qui ne viennent pas d'upstream.
# Aujourd'hui : les donnees du jeu (sauvegardes, reglages, storage, journaux) vont dans
# %LOCALAPPDATA%\jaxe quand le lanceur tourne depuis un checkout (marqueur .jaxe-root),
# parce que le runtime refuse d'ecrire dans l'arborescence source
# (crates/jaxe-core/src/policy.rs). Une installation de release garde ses fichiers a cote.
#
# Idempotent : relancable sans risque sur un lanceur deja corrige.
[CmdletBinding()]
param([Parameter(Mandatory = $true)][string]$Path)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Path)) { throw "Lanceur introuvable : $Path" }

$bytes = [IO.File]::ReadAllBytes($Path)
$hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
$text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)

$marker = 'fork: data outside the source tree'
if ($text.IndexOf($marker) -lt 0) {
    $anchor = '$Repo = ''MrEikka/jaxe'''
    if ($text.IndexOf($anchor) -lt 0) {
        throw "Ancre introuvable dans $Path : l'upstream a change le debut du lanceur. Corrige a la main."
    }
    $block = @'
# fork: data outside the source tree
# The runtime refuses to keep game-derived data inside a jaxe source tree
# (crates/jaxe-core/src/policy.rs). Started from a checkout (a .jaxe-root marker above the
# launcher), saves, settings, storage and logs go to %LOCALAPPDATA%\jaxe; a release folder
# keeps them beside the launcher.
function Test-SourceTree($dir) {
    $d = [IO.Path]::GetFullPath($dir)
    while ($d) {
        if (Test-Path -LiteralPath (Join-Path $d '.jaxe-root')) { return $true }
        $parent = Split-Path $d -Parent
        if (-not $parent -or $parent -eq $d) { return $false }
        $d = $parent
    }
    $false
}
$SourceTree = Test-SourceTree $Root
if ($SourceTree) {
    $UserRoot = if ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA 'jaxe' } else { Join-Path $env:USERPROFILE '.jaxe' }
    $DataRoot = Join-Path $UserRoot 'data'
    $LogsRoot = Join-Path $UserRoot 'logs'
    # data\ of this checkout (git-ignored) is merged once, newest copy of each save wins,
    # so the save made by a run before this correction is not lost.
    $LegacyData = Join-Path $Root 'data'
    $merged = Join-Path $DataRoot '.merged-from-repo'
    if ((Test-Path -LiteralPath $LegacyData) -and -not (Test-Path -LiteralPath $merged)) {
        New-Item -ItemType Directory -Force $DataRoot | Out-Null
        foreach ($titleDir in @(Get-ChildItem -LiteralPath $LegacyData -Directory -Force -ErrorAction SilentlyContinue)) {
            $titleSrc = $titleDir.FullName
            $titleDst = Join-Path $DataRoot $titleDir.Name
            New-Item -ItemType Directory -Force $titleDst | Out-Null
            # Saves: a save slot (SARC...~, Player~, ...) is replaced as a whole, never mixed.
            $srcSaves = Join-Path $titleSrc 'saves'
            if (Test-Path -LiteralPath $srcSaves) {
                $dstSaves = Join-Path $titleDst 'saves'
                New-Item -ItemType Directory -Force $dstSaves | Out-Null
                foreach ($slot in @(Get-ChildItem -LiteralPath $srcSaves -Force -ErrorAction SilentlyContinue)) {
                    $dst = Join-Path $dstSaves $slot.Name
                    if (-not (Test-Path -LiteralPath $dst) -or $slot.LastWriteTimeUtc -gt (Get-Item -LiteralPath $dst).LastWriteTimeUtc) {
                        if (Test-Path -LiteralPath $dst) { Remove-Item -LiteralPath $dst -Recurse -Force }
                        Copy-Item -LiteralPath $slot.FullName -Destination $dst -Recurse -Force
                    }
                }
            }
            # Everything else (settings, storage, temp, backups): newest copy of each file wins.
            foreach ($file in @(Get-ChildItem -LiteralPath $titleSrc -Recurse -File -Force -ErrorAction SilentlyContinue)) {
                if ($file.FullName.StartsWith($srcSaves, [StringComparison]::OrdinalIgnoreCase)) { continue }
                $rel = $file.FullName.Substring($titleSrc.Length).TrimStart('\')
                $to = Join-Path $titleDst $rel
                if (-not (Test-Path -LiteralPath $to) -or $file.LastWriteTimeUtc -gt (Get-Item -LiteralPath $to).LastWriteTimeUtc) {
                    New-Item -ItemType Directory -Force (Split-Path $to -Parent) | Out-Null
                    Copy-Item -LiteralPath $file.FullName -Destination $to -Force
                }
            }
        }
        foreach ($file in @(Get-ChildItem -LiteralPath $LegacyData -File -Force -ErrorAction SilentlyContinue)) {
            $to = Join-Path $DataRoot $file.Name
            if (-not (Test-Path -LiteralPath $to) -or $file.LastWriteTimeUtc -gt (Get-Item -LiteralPath $to).LastWriteTimeUtc) {
                Copy-Item -LiteralPath $file.FullName -Destination $to -Force
            }
        }
        Set-Content -LiteralPath $merged -Value (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    }
} else {
    $DataRoot = Join-Path $Root 'data'
    $LogsRoot = Join-Path $Root 'logs'
}

'@
    $text = $text.Replace($anchor, $anchor + [Environment]::NewLine + $block)
}

# A copy of the launcher in a source subfolder (release\ beside bin\jaxe.exe) hands off to the
# install launcher, so a shortcut pointing at it still starts the real game.
$handoffMarker = 'fork: a copy of this launcher in a source subfolder'
if ($text.IndexOf($handoffMarker) -lt 0) {
    $anchor = '$Ini = Join-Path $Root ''jaxe.ini'''
    if ($text.IndexOf($anchor) -lt 0) {
        throw "Ancre introuvable dans $Path : la ligne `$Ini du lanceur a change. Corrige a la main."
    }
    $block = @'
# fork: a copy of this launcher in a source subfolder (release\ beside bin\jaxe.exe) is not
# an install: hand off to the install launcher so an old shortcut still starts the real game.
if ($Root -and -not (Test-Path -LiteralPath $Exe)) {
    $ParentRoot = Split-Path -Parent $Root
    $ParentLauncher = Join-Path $ParentRoot 'jaxe.ps1'
    if ($ParentRoot -and (Test-Path -LiteralPath (Join-Path $ParentRoot 'bin\jaxe.exe')) -and (Test-Path -LiteralPath $ParentLauncher)) {
        $ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $argv = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$ParentLauncher`"")
        if ($NoGui) { $argv += '-NoGui' }
        Start-Process -FilePath $ps -ArgumentList $argv -WorkingDirectory $ParentRoot
        [Environment]::Exit(0)
    }
}
'@
    $text = $text.Replace($anchor, $anchor + [Environment]::NewLine + $block)
}

# PowerShell names are case-blind and scoping is dynamic: a local $text (the game's settings.ini
# that Set-GameSettings reads and rewrites) stood in for the theme colour $Text when Show-Tier ran
# synchronously from a drop-down's SelectedIndexChanged (Set-Val, called by Set-GameSettings).
# Setting ForeColor to the whole file threw the error seen at Play. A local $line did the same to
# the colour $Line. Rename the content locals (case-sensitive: the theme colours are $Text/$Line).
$shadowMarker = 'fork: content-file locals do not shadow the theme colours'
if ($text.IndexOf($shadowMarker) -lt 0) {
    $text = [regex]::Replace($text, '\$text\b', '$$fileText')
    $text = [regex]::Replace($text, '\$line\b', '$$rawLine')
    $anchor = '$Repo = ''MrEikka/jaxe'''
    if ($text.IndexOf($anchor) -lt 0) {
        throw "Ancre introuvable dans $Path : `$Repo a change. Corrige a la main."
    }
    $text = $text.Replace($anchor, $anchor + [Environment]::NewLine + "# $shadowMarker")
}

# Upstream hard-codes "<racine>\data" and "<racine>\logs"; point them at the variables above.
$pairs = @(
    @('$env:JAXE_DATA_DIR = "$Root\data"', '$env:JAXE_DATA_DIR = $DataRoot'),
    @('New-Item -ItemType Directory -Force "$Root\logs", "$Root\data" | Out-Null', 'New-Item -ItemType Directory -Force $LogsRoot, $DataRoot | Out-Null'),
    @('$log = "$Root\logs\run-$stamp.log"', '$log = "$LogsRoot\run-$stamp.log"'),
    @('Set-Content "$Root\logs\settings-$stamp.txt"', 'Set-Content "$LogsRoot\settings-$stamp.txt"'),
    @('$saveDir = Join-Path $Root "data\$TitleId\saves"', '$saveDir = Join-Path $DataRoot "$TitleId\saves"'),
    @('$bkRoot = Join-Path $Root "data\$TitleId\auto-backups"', '$bkRoot = Join-Path $DataRoot "$TitleId\auto-backups"'),
    @('$saves = Join-Path $Root "data\$TitleId\saves"', '$saves = Join-Path $DataRoot "$TitleId\saves"'),
    @('$data = Join-Path $Root ''data''; $id = $TitleId', '$data = $DataRoot; $id = $TitleId'),
    @('$file = Join-Path $Root "data\$TitleId\settings.ini"', '$file = Join-Path $DataRoot "$TitleId\settings.ini"'),
    @('$logs = Join-Path $Root ''logs''', '$logs = $LogsRoot'),
    @('$data = Join-Path $Root "data\$TitleId"', '$data = Join-Path $DataRoot $TitleId'),
    @('$dir = Join-Path $Root "data\$TitleId"', '$dir = Join-Path $DataRoot $TitleId'),
    @('"$Root\logs\run-*.log.err"', '"$LogsRoot\run-*.log.err"'),
    @('"$Root\logs\tune-$(Get-Date -Format ''yyyyMMdd-HHmmss'').txt"', '"$LogsRoot\tune-$(Get-Date -Format ''yyyyMMdd-HHmmss'').txt"'),
    @('Start-Process "$Root\logs"', 'Start-Process $LogsRoot'),
    @('New-Item -ItemType Directory -Force "$Root\logs" | Out-Null', 'New-Item -ItemType Directory -Force $LogsRoot | Out-Null'),
    @('(Join-Path $Root ''logs'')', '($LogsRoot)')
)
foreach ($pair in $pairs) {
    $text = $text.Replace($pair[0], $pair[1])
}

# A la fin, plus aucune donnee ne doit pointer dans la racine du depot.
$leftovers = @(
    '$env:JAXE_DATA_DIR = "$Root\data"',
    'Join-Path $Root "data\$TitleId"',
    '$data = Join-Path $Root ''data''',
    '$logs = Join-Path $Root ''logs''',
    '(Join-Path $Root ''logs'')',
    'New-Item -ItemType Directory -Force "$Root\logs" | Out-Null'
)
foreach ($left in $leftovers) {
    if ($text.IndexOf($left) -ge 0) {
        throw "Correction incomplete dans $Path : il reste '$left'. L'upstream a change ces lignes ; corrige a la main."
    }
}
if ($text.IndexOf('$DataRoot') -lt 0 -or $text.IndexOf('$LogsRoot') -lt 0) {
    throw "Correction incomplete dans $Path : les variables `$DataRoot/`$LogsRoot sont absentes."
}

[IO.File]::WriteAllText($Path, $text, [Text.UTF8Encoding]::new($hasBom))
Write-Host "  OK  lanceur adapte (donnees hors de l'arborescence source) : $Path"
