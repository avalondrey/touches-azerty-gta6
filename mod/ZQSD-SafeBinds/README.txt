# ZQSD VI | SafeBinds — Mod (VISE / Jaxe / Tequila)

Ce dossier est un **pack mod** à déposer dans un fork compatible VISE (Jaxe, Tequila, etc.).

## Contenu
- `zqsd-safebinds.luau` : script VISE qui confirme au lancement que le pack AZERTY est chargé.

## Installation (recommandé, fork VISE comme Jaxe/Tequila)
1. Ferme le jeu/launcher.
2. Copie `zqsd-safebinds.luau` dans le dossier scripts du fork :
   - Jaxe : `<Jaxe>\bin\scripts\zqsd-safebinds.luau` (ou `<Jaxe>\vise-scripts\`)
   - Tequila : `<Tequila>\scripts\zqsd-safebinds.luau` (selon la version)
3. Lance le jeu. Le script se charge automatiquement (VISE) et écrit un message dans le log.

## Important (comment le remap AZERTY fonctionne réellement)
Les forks GTA 6 PC (Darner/Jaxe/Vodka/Tequila/VictoryX/MiniXS…) lisent les touches depuis
leurs fichiers de config (`bindings.ini` / `controls.ini`) **avant** le jeu. Le remap AZERTY
fiable = patcher ces fichiers. C’est ce que fait `Touches-AZERTY.cmd` (choix 1) à la racine
du projet.

👉 Donc : lance d’abord `Touches-AZERTY.cmd` (choix 1) pour appliquer les bindings AZERTY,
puis (optionnel) installe ce script VISE pour la confirmation en jeu.

## Pourquoi pas un .asi universel ?
Un `.asi` de remap clavier devrait hooker les entrées du fork (API différente selon Jaxe/Tequila/Vodka/VictoryX…).
Il n’existe pas d’API mod unique sur ces forks. Le patch de `bindings.ini`/`controls.ini` est la méthode
compatible avec tous les forks listés. Pour les forks basés VISE, ce script `.luau` est le format de mod natif supporté.

Source / mises à jour : https://github.com/avalondrey/touches-azerty-gta6
