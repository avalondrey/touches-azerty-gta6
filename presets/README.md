# ZQSD VI | SafeBinds — Presets AZERTY (prêts à déposer)

Ces fichiers sont des **presets prêts à l'emploi** : copie le `bindings.ini` du dossier correspondant à ton fork **à la place** du tien (ferme le jeu/launcher d'abord). Fais une copie de ton fichier d'origine si tu veux pouvoir revenir en arrière.

> Recommandé : utilise plutôt l'outil à la racine (`Touches-AZERTY.cmd`) qui fusionne les touches sans écraser tes autres réglages (sensibilité, etc.). Les presets ci-dessous servent si tu veux installer les touches "comme un mod" manuellement.

## Où copier

| Dossier preset | Fork | Fichier cible |
|---|---|---|
| `presets/jaxe/` | Jaxe (`jaxe.exe` / `jaxe-v*`) | `<dossier-jaxe>\bin\bindings.ini` (ou celui ouvert par F10 → Controls) |
| `presets/vodka-rdna/` | VODKA-RDNA (VGLALALA, AMD) | `%APPDATA%\app.vglalala.vodka-rdna\data\bindings.ini` (ou le chemin `paths.bindings` du launcher) |
| `presets/vodka-skuza/` | VODKA (skuza, NVIDIA) | le `bindings.ini` de ton `gameDir` (voir `paths.gameDir` dans `%APPDATA%\app.skuza.vodka\launcher-config.json`), sinon `%APPDATA%\app.skuza.vodka\data\bindings.ini` |
| `presets/tequila/` | Tequila | le `bindings.ini` de ton `gameDir` (voir `%APPDATA%\app.tequila.launcher\launcher-config.json`) |

- `%APPDATA%` = `C:\Users\<toi>\AppData\Roaming` (tape-le dans la barre d'adresse de l'Explorateur).
- Après copie, relance le jeu. Certains forks rechargent aussi via le menu touches (F10).

## Ce que change le preset (AZERTY FR)
- Déplacement : **Z Q S D** (au lieu de WASD)
- Tirer / viser : clic gauche / clic droit (`RT=Mouse1, X`, `LT=Mouse2`)
- Interagir/entrer : `Y = F, E` ; saut/valider : `A = Entrée, Molette, B` ; etc.
- Jaxe : inclut les contrôles avion/hélico AZERTY (PR #432) — `Z/S` gaz/frein, `Q/D` lacet, pavé num tangage/roulis, `G` train, `Mouse1/Espace` tir.

Ces presets ne contiennent que les touches (pas de fichiers du jeu, pas d'exécutable).
