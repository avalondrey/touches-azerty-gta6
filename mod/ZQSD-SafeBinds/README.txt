# ZQSD VI | SafeBinds — Mod (Jaxe / Tequila / forks VISE)

Pack mod à déposer dans un fork GTA 6 PC (Jaxe, Tequila, etc.).

## Contenu
- `ZQSD-SafeBinds.asi` : mod ASI (DLL) à copier dans le dossier `mods\` du fork. Il se charge au démarrage du jeu (comme les autres mods .asi/.dll du launcher Jaxe/Tequila). Marqueur sûr : confirme le chargement dans `zqsd-safebinds.log` (à côté de l'exe du jeu).
- `zqsd-safebinds.luau` : script VISE (optionnel) à copier dans `<fork>\bin\scripts\` (ou `scripts\`). Confirmation dans le log VISE.
- `Installer-Mod-VISE.cmd` : installe le script VISE dans le fork de ton choix.
- `zqsd_safebinds_asi.c` : source du .asi (recompilable MinGW/MSVC).

## Téléchargement
⚠️ Télécharge le fichier RAW (pas la page GitHub) :
https://raw.githubusercontent.com/avalondrey/touches-azerty-gta6/main/mod/ZQSD-SafeBinds/ZQSD-SafeBinds.asi
(clic droit → Enregistrer le lien sous…). Taille attendue ~1 Ko, commence par "MZ".
Si tu as un gros fichier HTML = mauvaise téléchargement (page web).

## Installation (mod launcher .asi) — le plus simple
1. Ferme le jeu/launcher.
2. Copie `ZQSD-SafeBinds.asi` dans le dossier `mods\` du fork :
   - Jaxe : `C:\game\jaxe-v...\mods\ZQSD-SafeBinds.asi`
   - Tequila : `C:\game\tequila-win64\mods\ZQSD-SafeBinds.asi`
3. Lance le jeu normalement (le launcher charge les .asi/.dll de `mods\`).

## Important (comment le remap AZERTY fonctionne réellement)
Les forks GTA 6 PC (Darner/Jaxe/Vodka/Tequila/VictoryX/MiniXS…) lisent les touches depuis
leurs fichiers de config (`bindings.ini` / `controls.ini`) AVANT le jeu. Le remap AZERTY fiable
= patcher ces fichiers. C’est ce que fait `Touches-AZERTY.cmd` (choix 1) à la racine du projet.

👉 Recommandé : lance `Touches-AZERTY.cmd` (choix 1) pour appliquer les bindings AZERTY,
puis (optionnel) installe ce .asi/script comme mod de confirmation chargeable par le launcher.

Pourquoi pas un remap runtime universel ? Chaque fork a un moteur/API d’input différent ;
le patch de `bindings.ini`/`controls.ini` est la seule méthode compatible avec tous les forks.

Source / mises à jour : https://github.com/avalondrey/touches-azerty-gta6
