# Enable Pay-TMC — Activation définitive du Pay-TMC sur NAC Wave4 (`44.07.33.32_NAC-r0`)

Ce dossier documente le mécanisme de désactivation forcée du **Pay-TMC** dans **Continental NAC Wave4** (firmware **`44.07.33.32_NAC-r0`**, `rootfs-emmc` et `rootfs-nand` identiques) et fournit l'ensemble des commandes SSH (sans transfert de fichiers requis) ainsi que les scripts réversibles pour **réactiver définitivement le Pay-TMC**.

## Contenu du dossier

| Fichier | Rôle |
|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Analyse technique complète (`NavKitApp` / `CRDSTMCServiceLinux::DoOnAcquire`, `tmcserver`, format `TX01` de `mctx.dat`, désassemblage ARM, offsets et SHA-256). |
| [SSH_COMMANDS.md](SSH_COMMANDS.md) | **Guide pas-à-pas copier-coller** pour terminal SSH web (aucun `scp`/`sftp` nécessaire) : vérification, sauvegarde, patch, test et rollback. |
| [scripts/00_preflight_check.sh](scripts/00_preflight_check.sh) | Script lecture seule vérifiant les montages, l'état de `mctx.dat`, les SHA-256 et les octets ARM avant toute modification. |
| [scripts/01_backup.sh](scripts/01_backup.sh) | Sauvegarde persistante de `/usr/bin/NavKitApp` (et état de `mctx.dat`) dans `/Data/mnt-wt/enable_tmc_backup/`. |
| [scripts/02_apply_enable_tmc.sh](scripts/02_apply_enable_tmc.sh) | Applique le patch de 4 octets dans `/usr/bin/NavKitApp` et restaure `/media/datastore_rw/nav/navengine/home/mctx.dat` avec vérifications avant/après. |
| [scripts/99_rollback.sh](scripts/99_rollback.sh) | Restauration complète de `/usr/bin/NavKitApp` depuis `/Data/mnt-wt/enable_tmc_backup/`. |

## Résumé des modifications appliquées sur le NAC

1. **`/usr/bin/NavKitApp`** : patch d'**1 instruction ARM (4 octets)** à l'offset fichier `0x0379c4` (`va = 0x03f9c4`) remplaçant `bl #0x620e8` (`boost::filesystem::rename("mctx.dat", "disabled_mctx.dat")`) par **`nop`** (`00 f0 20 e3`). `NavKitApp` ne désactive plus jamais `mctx.dat` au démarrage.
2. **`/media/datastore_rw/nav/navengine/home/mctx.dat`** : restauration du lien/fichier `mctx.dat` (renommé en `disabled_mctx.dat` lors du premier démarrage du NAC) vers `/usr/share/navkit/data/home/mctx.dat` et suppression de `disabled_mctx.dat`.

## Avertissements importants

- **Firmware cible** : l'offset binaire (`0x0379c4`) est vérifié exclusivement pour **`44.07.33.32_NAC-r0`** (identique sur eMMC et NAND). Exécutez toujours la **Phase 0 (preflight)** avant d'écrire quoi que ce soit.
- **Couverture FM Pay-TMC** : ce patch permet à `tmcserver` de charger la table chiffrée `mctx.dat` (`TX01`) à chaque démarrage ; la réception effective d'événements Pay-TMC dépend ensuite de la présence d'émetteurs FM Pay-TMC actifs dans le pays/région et de la priorité de `TomTom HD Traffic` (si connecté).
- **Réversibilité** : toutes les modifications sont 100 % réversibles via la sauvegarde persistante dans `/Data/mnt-wt/enable_tmc_backup/`.
