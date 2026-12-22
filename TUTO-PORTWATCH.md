# Tuto : publier **ZQSD VI | SafeBinds** sur PortWatch

Tout est déjà prêt dans ce dépôt (`PORTWATCH.md`, `docs/banner.png`, `docs/icon.png`, release `v1.0.0`). Il ne reste que le formulaire du site.

## 1) Se connecter
1. Ouvre https://portwatch-vi.xyz/mods/#submit
2. Clique sur **Log in with Fluxer** (compte Fluxer obligatoire, pas de compte GitHub requis).
3. Reviens sur la page **Submit a mod** (`#submit`).

## 2) Récupérer le code de vérification (validation immédiate)
1. Sur le formulaire, la bloc **Prove the repository is yours** affiche un code unique.
2. Copie ce code.
3. Dans le dépôt `avalondrey/touches-azerty-gta6`, crée un fichier `.portwatch` à la racine contenant **uniquement** ce code, puis commite et pousse (en PowerShell, sépare les commandes par `;` ou lance-les une par une) :
   ```powershell
   git add .portwatch; git commit -m "PortWatch verify"; git push
   ```
   - Alternative : ajoute la ligne dans le `README.md`.
   - Sans ce code, la fiche passe en revue manuelle (quelques heures/jours). Avec lui, **tous les contrôles passent et la fiche est publiée tout de suite**.

## 3) Remplir le formulaire
| Champ | Valeur |
|---|---|
| **Mod name** | `ZQSD VI \| SafeBinds` |
| **Category** | `Other` |
| **Public Git repository URL** | `https://github.com/avalondrey/touches-azerty-gta6` |
| **Short summary** | `AZERTY/ZQSD keybindings for GTA VI PC launchers (Jaxe, VODKA, Tequila), with automatic .bak backups before every write. Ready-to-drop presets included.` |
| **Full description** | Copie la section **Description** de [`PORTWATCH.md`](PORTWATCH.md) (Markdown accepté) |
| **Offsite banner / cover URL** | `https://raw.githubusercontent.com/avalondrey/touches-azerty-gta6/main/docs/banner.png` |
| **Offsite icon URL** | `https://raw.githubusercontent.com/avalondrey/touches-azerty-gta6/main/docs/icon.png` |
| **Initial version tag** | `v1.0.0` |
| **Offsite release URL** | `https://github.com/avalondrey/touches-azerty-gta6/releases/tag/v1.0.0` |
| **Licence** | à laisser vide ou à compléter si tu ajoutes un `LICENSE` |
| **Tested / supported ports** | coche `jaxe`, `vodka`, `vodka-rdna`, `tequila` (et `victoryx`/`victory-bogdy` si tu l'as testé) |

Clique sur **Submit** → « Listed! Your mod is live on PortWatch now. »

## 4) Vérifier et soigner la fiche
- Ouvre https://portwatch-vi.xyz/mods/ et cherche **ZQSD VI | SafeBinds**.
- Si la bannière ou l'icône ne s'affiche pas : vérifie que `docs/banner.png` et `docs/icon.png` sont bien sur la branche `main` du repo (liens `raw.githubusercontent.com`).
- Depuis **My Mods**, tu peux modifier la description, ajouter des captures dans **Gallery** ou déclarer une nouvelle release.
- Sur la fiche, clique sur **Works?** pour indiquer sur quels ports ça a fonctionné (tes retours aident à la mise en avant).

## Astuces
- PortWatch **n'héberge aucun fichier** : tous les liens pointent vers ton repo GitHub / tes releases, c'est normal.
- Les liens d'images acceptés : `raw.githubusercontent.com`, `github.com/user-attachments/assets/...`, `codeberg.org`, `gitlab.com`, `i.imgur.com`.
- Le nom est limité à 60 caractères, le résumé à 220.
