# ZQSD VI | SafeBinds

![ZQSD VI | SafeBinds](docs/banner.png)

**ZQSD VI | SafeBinds** est une petite boîte à outils Windows qui garde **une seule disposition AZERTY (ZQSD)** pour tous tes forks GTA 6, présents et futurs — avec **sauvegarde automatique `.bak` avant chaque écriture** et **synchronisation des sauvegardes** entre forks.

Pas de fichier par fork à recopier à la main : tout part de [`touches.ini`](touches.ini). Le script détecte les forks, fusionne les touches connues dans leurs fichiers de configuration, et **sauvegarde l'ancien fichier avant chaque écriture**.

---

## Sommaire

- [Pourquoi](#pourquoi)
- [Démarrage rapide](#démarrage-rapide)
- [Le menu](#le-menu)
- [Disposition AZERTY](#disposition-azerty)
- [Fonctionnement](#fonctionnement)
- [Configurer `touches.ini`](#configurer-touchesini)
- [Ajouter un nouveau fork](#ajouter-un-nouveau-fork)
- [Synchronisation des sauvegardes](#synchronisation-des-sauvegardes)
- [Sécurité et confidentialité](#sécurité-et-confidentialité)
- [Ligne de commande](#ligne-de-commande)
- [Dépannage](#dépannage)

---

## Pourquoi

Les forks GTA 6 utilisent plusieurs formats de fichiers (`bindings.ini`, `controls.ini`) et
des chemins différents (dossier du jeu, `%APPDATA%` = Roaming, `%LOCALAPPDATA%` = Local). Quand un nouveau fork sort, il suffit
de le lancer : s'il ressemble à un fork connu, il est mis à jour automatiquement. Sinon, une petite
section dans `touches.ini` suffit — **aucun script à modifier**.

---

## Démarrage rapide

1. Place le dossier où tu veux (par exemple à côté de tes forks).
2. Double-clique sur **`Touches-AZERTY.cmd`**.
3. Choisis `1` pour appliquer les touches, `2` pour les sauvegardes, `3` pour quitter.

Windows PowerShell est utilisé automatiquement ; aucune installation supplémentaire n'est nécessaire.

Pour prévisualiser sans rien écrire :

```powershell
.\Appliquer-Touches.ps1 -Simuler
```

### Installation manuelle (mode "mod" / preset)

Le dossier [`presets/`](presets/) contient un `bindings.ini` AZERTY prêt à copier pour chaque fork (Jaxe, VODKA-RDNA, VODKA-skuza, Tequila). Utile si tu veux déposer le fichier à la main comme un mod : voir [`presets/README.md`](presets/README.md) pour l'emplacement exact. L'outil (`Touches-AZERTY.cmd`) reste recommandé car il fusionne les touches sans écraser tes autres réglages.

---

## Le menu

```
  ===============================================
     ZQSD VI | SafeBinds  -  GTA 6 forks
  ===============================================

  [1]  Appliquer les touches AZERTY (tous les forks)
  [2]  Synchroniser les sauvegardes (choisir source / cibles)
  [3]  Quitter
```

- **Choix 1** — applique la disposition à tous les forks détectés.
- **Choix 2** — liste les sauvegardes trouvées, du profil joueur le plus avancé au plus ancien, puis propose de copier le profil choisi vers les autres forks.
- **Choix 3** — quitte.

Si tu préfères un fork précis sans passer par le menu :

```powershell
.\Appliquer-Touches.cmd -Quoi jaxe
.\Appliquer-Touches.cmd -Quoi vodka
.\Appliquer-Touches.cmd -Quoi tequila
.\Appliquer-Touches.cmd -Quoi victoryx
.\Appliquer-Touches.cmd -Quoi lesdeux   # jaxe + VictoryX
```

---

## Disposition AZERTY

| Action | Touches |
| --- | --- |
| Déplacement (à pied) | **Z Q S D** |
| Voiture | Z/S = gaz/frein, Q/D = direction, Espace = frein à main, Maj/Ctrl = se pencher |
| Avion / hélicoptère | Z/S = tangage, Q/D = roulis, **A/E = lacet** (direction) |
| Tirer / accélérer | Clic gauche, `X` |
| Viser / freiner | Clic droit |
| Sauter / valider | `Entrée`, clic molette, `B` |
| Accroupi | `Ctrl` (jaxe, vodka) / `Maj` (VictoryX) |
| Recharger | `Mouse4` / `X` (jaxe, vodka) / `Ctrl` (VictoryX) |
| Sprint | `Espace` (et `Maj` sur jaxe/vodka) |
| Entrer en véhicule | `F`, `E` |
| Roue des armes | `Tab` |
| Regarder derrière | `C` |
| Focus | `Verr. Maj` |
| Pause / menu | `Échap`, `P` |
| Caméra | `V`, `M` |
| D-pad | Flèches (haut aussi `T` : téléphone) |
| Souris → stick | `Alt` |

> **Note** : VictoryX garde volontairement son profil « Classic PC » (`Maj` = accroupi, `Ctrl` = recharger, `Espace` = sprint). C'est un écart assumé, documenté par son moteur.

---

## Fonctionnement

- **`touches.ini` est la source unique.** `[commun]` contient les touches partagées par les forks au format Darner ; chaque `[fork]` contient ses éventuelles lignes propres.
- **Fusion, pas écrasement** : seules les lignes connues sont remplacées. Sensibilité, réglages, commentaires et lignes ajoutées par une mise à jour du jeu sont conservés.
- **Backup systématique** : avant chaque écriture, l'ancien fichier est copié en `bindings.ini.bak-AAAAMMJJ-HHMMSS`.
- **Idempotent** : relancer le script plusieurs fois ne change rien une fois les fichiers à jour.
- **Détection large** : recherche dans le dossier d'installation des forks (par défaut `C:\game`), `%APPDATA%` (**Roaming**) et `%LOCALAPPDATA%` (**Local**), avec profondeur limitée. Les dossiers `cache`, `Temp`, `target`, `saves`, `node_modules`, etc. sont ignorés.
- **Garde-fou** : le mode automatique ne touche qu'aux fichiers contenant réellement `MoveUp` / `MoveLeft` (ou `move_up` / `move_left`). Un `bindings.ini` étranger est laissé tranquille.

---

## Configurer `touches.ini`

```ini
[commun]
MoveUp = Z
MoveLeft = Q
; ... autres touches partagées ...

[votre-fork]
dossier = C:\game\VotreFork
fichier = {dossier}\bindings.ini
; lignes propres au fork, si besoin
```

Directives disponibles :

| Directive | Rôle |
| --- | --- |
| `type` | `verbatim` pour un format à lignes telles quelles (`controls.ini`), sinon fusion standard. |
| `dossier` | Dossier du fork. Accepte un joker, ex. `C:\game\VictoryX*`. |
| `fichier`, `fichier2`, `fichier3`, `fichier4` | Chemins cibles, dans l'ordre de priorité. Le premier existant est utilisé. |
| `config` | Chemin vers un `launcher-config.json` du lanceur. |
| `config_fichier`, `config_dossier` | Clé JSON à lire dans ce fichier (ex. `paths.bindings`, `paths.dataDir`). |
| `reparer_lanceur` | `oui` pour reappliquer le correctif du lanceur jaxe (défaut). |
| `dossiers` | Racines du balayage automatique dans `[auto]`. |
| `profondeur` | Profondeur maximale du balayage. |

Les chemins peuvent utiliser les variables d'environnement (`%APPDATA%`, `%LOCALAPPDATA%`, …) et les jokers (`*`). Les espaces réservés vides sont ignorés.

---

## Ajouter un nouveau fork

- **Format `bindings.ini` famille Darner/larp/vodka** (`MoveUp = W`, etc.) : rien à faire. Il est détecté automatiquement sous les racines connues et reçoit `[commun]`.
- **Lanceur qui connaît le chemin exact** : indique sa section avec `config`, `config_fichier` / `config_dossier`, puis `fichier = {config_fichier}`.
- **Autre format** : ajoute une section dans `touches.ini` avec `type = verbatim`, `dossier`, `fichier` et ses lignes. Le script n'a pas besoin d'être modifié.

Un joker dans `fichier` (ex. `%LOCALAPPDATA%\mon-launcher\builds\*\controls.ini`) suit automatiquement le build le plus récent.

---

## Synchronisation des sauvegardes

Le menu (choix 2) recherche les profils de titre `7952987A` sous les mêmes racines, puis les classe :

1. par **version du profil joueur** (`vN`, la plus haute est la plus avancée),
2. puis par date en cas d'égalité.

Le fork en tête est proposé par défaut. Tu peux choisir un autre numéro, puis indiquer les destinations (nombres séparés par des virgules, ou `Entrée` pour toutes).

Avant chaque copie :

- les dossiers `saves` et `storage` de la cible sont **déplacés** dans `save-backup-<date>` (rien n'est supprimé) ;
- `storage` n'est remplacé que si la source en contient réellement, pour ne pas écraser les fichiers du fork cible avec un dossier vide ;
- le script refuse de copier si un jeu est encore ouvert.

> **Important** : ferme les forks avant de synchroniser.

---

## Sécurité et confidentialité

- Aucune donnée personnelle, sauvegarde, log, jeton ou identifiant n'est inclus dans ce dépôt.
- Les chemins sont exprimés avec des variables d'environnement ou des valeurs génériques ; aucun chemin propre à une machine n'est codé en dur dans la documentation.
- Les scripts ne font **aucun appel réseau** : ils lisent et écrivent uniquement des fichiers locaux.
- Les sauvegardes sont **déplacées**, jamais supprimées, et restent sur ton PC.
- Les fichiers `.bak-*`, journaux et exports éventuels sont exclus via [`.gitignore`](.gitignore).
- Esprit de l'outil : tout se passe localement, tu gardes la main sur chaque écriture (`-Simuler` permet de vérifier avant).

---

## Ligne de commande

```powershell
# Appliquer les touches
.\Appliquer-Touches.ps1                 # tous les forks
.\Appliquer-Touches.ps1 -Simuler        # simulation, rien n'est écrit
.\Appliquer-Touches.cmd -Quoi lesdeux   # forks sélectionnés

# Sauvegardes
.\Sauvegardes.ps1 -Lister               # lister sans copier
.\Sauvegardes.ps1 -Simuler              # montrer ce qui serait copié
.\Sauvegardes.ps1 -Source 1 -Vers 3     # du fork 1 vers le fork 3
.\Sauvegardes.ps1 -Titre 7952987A       # autre titre de jeu

# Menu interactif
.\Touches-AZERTY.cmd
```

---

## Dépannage

**« déjà à jour » mais le jeu ne réagit pas** — relance le jeu : les fichiers de touches sont lus au démarrage (certains forks permettent aussi F10 → Contrôles).

**Un fork n'est pas détecté** — vérifie qu'il se trouve sous une racine balayée et que son fichier contient bien `MoveUp` / `MoveLeft`. Sinon, ajoute sa section dans `touches.ini`.

**Une modification faite dans le jeu disparaît** — le jeu a réécrit son fichier. Refais la modification directement dans `touches.ini`, puis relance l'application : c'est la source unique.

**Erreur de lanceur jaxe** — le script réapplique automatiquement le correctif. Pour le désactiver : `reparer_lanceur = non` dans `[jaxe]`.

**Besoin d'annuler une écriture** — supprime le `.bak-AAAAMMJJ-HHMMSS` correspondant, renomme-le en nom d'origine et relance le jeu.

---

---

## PortWatch

La fiche du mod est préparée dans [`PORTWATCH.md`](PORTWATCH.md) (nom **ZQSD VI | SafeBinds**, résumé, description, bannière et icône dans `docs/`), avec un pas-à-pas dans [`TUTO-PORTWATCH.md`](TUTO-PORTWATCH.md), pour le catalogue [PortWatch Mods](https://portwatch-vi.xyz/mods/).

---

Fait pour rester simple : un dossier, un fichier de configuration, un menu.
