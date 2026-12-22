# PortWatch listing (brouillon)

**Nom :** Touches AZERTY (ZQSD) - GTA 6 forks (Jaxe / Vodka / Tequila)

**Résumé court :**
Preset AZERTY (ZQSD) pour les forks GTA 6 sur PC. Remappe les touches clavier/souris en français (ZQSD, etc.) pour Jaxe, VODKA (skuza/RDNA) et Tequila — sans casser les autres réglages.

**Description :**
Outil Windows (PowerShell, local, aucune connexion réseau) qui applique une disposition AZERTY (ZQSD) aux fichiers de bindings des forks GTA 6. Il fusionne uniquement les touches (déplacement, tir, menus, avion/hélico) et conserve vos autres réglages (sensibilité, etc.), avec sauvegarde `.bak` avant chaque écriture. Détection automatique des forks (jaxe versionné, vodka/rdna/tequila, VictoryX…).

- Jaxe : compatible v2026.12.21.1+ (contrôles avion/hélico PR #432 remappés en AZERTY).
- VODKA (skuza) / VODKA-RDNA / Tequila : bindings.ini (format Darner).

Contenu : script `Touches-AZERTY.cmd` (menu) + `touches.ini` (source unique) + presets `bindings.ini` prêts à copier par fork. Aucune donnée de jeu, aucune sauvegarde, aucun exécutable.

**Catégorie suggérée :** Tool / Utility / Controls
**Lien repo :** https://github.com/avalondrey/touches-azerty-gta6
**Installation :** télécharger la Release, extraire, lancer `Touches-AZERTY.cmd` (ou copier le preset du dossier `presets/` correspondant à son fork). Fermer le jeu avant d'appliquer.
