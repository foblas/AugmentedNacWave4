# Extended CarPlay — Plein écran `1920×720` sur NAC Wave4 (Peugeot 10" WHD)

Ce dossier documente l'architecture du rendu Apple CarPlay sur **Continental NAC Wave4** (firmware **`44.07.33.32_NAC-r0`**, écran 10" Wide-HD `1920×720` Peugeot) et fournit l'ensemble des commandes SSH (sans transfert de fichiers requis) ainsi que les scripts réversibles pour activer CarPlay en **plein écran `1920×720`** en supprimant les deux bandes latérales de climatisation (`320 px` à gauche et `320 px` à droite) pendant l'affichage de CarPlay.

## Contenu du dossier

| Fichier | Rôle |
|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Analyse technique complète du firmware (`ScreenAreas.ini`, `libCarPlayHMILib.so`, `libCarPlayAL.so`, `HMIInternalApplication`, Wayland/IVI, offsets ARM et SHA-256). |
| [SSH_COMMANDS.md](SSH_COMMANDS.md) | **Guide pas-à-pas copier-coller** pour terminal SSH web (aucun `scp`/`sftp` nécessaire) : vérification, sauvegarde, patch, test et rollback. |
| [scripts/00_preflight_check.sh](scripts/00_preflight_check.sh) | Script lecture seule vérifiant les montages, SHA-256 et octets exacts avant toute modification. |
| [scripts/01_backup.sh](scripts/01_backup.sh) | Sauvegarde des 5 fichiers originaux dans `/Data/mnt-wt/extended_carplay_backup/`. |
| [scripts/02_apply_extended_carplay.sh](scripts/02_apply_extended_carplay.sh) | Applique les 4 modifications (config, patchs binaires, QML) avec vérifications avant/après. |
| [scripts/99_rollback.sh](scripts/99_rollback.sh) | Restauration complète à l'état d'origine depuis la sauvegarde. |

## Résumé des modifications appliquées sur le NAC

1. **`/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0`** :
   - patch de **4 octets** dans `CarPlayHMIBLAdaptor::isOffsetNeeded()` (`0x032170`) pour supprimer les marges latérales de `40 px` à gauche et `40 px` à droite (`width - 80`, `startX = 40`) ajoutées sur WHD dans `HMIAdaptor::initialize()` ;
   - patch de **2×24 octets** dans `CarPlayHMIScreenManagerAdaptor::getVisibleArea(bool)` et `CarPlayHMIScreenManagerAdaptor::getScreenSize(ScreenStatus)` pour retourner directement `QRect(0, 0, 1919, 719)` (`1920×720`) sans modifier `ScreenAreas.ini` (zéro effet de bord sur la Navigation HD, les caméras/Visiopark, Android Auto ou le navigateur).
2. **`/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0`** : patch de **2×4 octets** dans `CCarPlayScreenType::setScreenType` pour passer la largeur physique annoncée à l'iPhone de `153 mm` à `243 mm` (`0xf3`, écran **10,25" WHD**, hauteur `91 mm`) et de `183 mm` à `288 mm` (`0x120`, écran **12,3" WHD**, hauteur `109 mm`) afin de conserver des pixels carrés en `1920×720`.
3. **`/usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0`** : patch de **48 octets** dans `CStatusLineManager::isStatusLineAllowed()` (`0x01de70`) pour retourner `false` sur WHD uniquement lorsque CarPlay est actif (`state == OFFBOARD (6)` et `offboardType == CARPLAY (1)`). `CStatusLineManager::showWHDStatusBar()` appelle alors nativement `ScreenManager::requestHide` sur `LWHDStatusBar` et `RWHDStatusBar` (aucune modification QML requise, zéro surimpression et zéro interception tactile sur les zones latérales).

## Avertissements importants

- **Firmware cible** : les offsets binaires sont vérifiés exclusivement pour **`44.07.33.32_NAC-r0`**. Exécutez toujours la **Phase 0 (preflight)** avant d'écrire quoi que ce soit.
- **Accès à la climatisation** : lorsque CarPlay est affiché en plein écran, les bandeaux latéraux sont masqués ; utilisez la touche physique *Clim* (touches piano) ou l'icône Peugeot dans CarPlay pour revenir à l'interface NAC.
- **Réversibilité** : toutes les modifications sont 100 % réversibles via la sauvegarde persistante dans `/Data/mnt-wt/extended_carplay_backup/`.
