# Better Camera — VisioPark HD (`819×624` d'origine, FBO haute définition & shaders améliorés)

Ce dossier documente l'architecture du rendu caméra VisioPark (`parkaid`) sur **Continental NAC Wave4** (firmware **`44.07.33.32_NAC-r0`**, écran 10" Wide-HD `1920×720`) et fournit les scripts réversibles pour améliorer nettement le piqué de l'image **tout en conservant la taille d'affichage d'origine (`819×624` px)** :

1. **Support unifié VisioPark 1 (`libVP1.so`) & VisioPark 2 (`libVP2.so`)** :
   - **VisioPark 1** : passage du FBO intermédiaire de `512×390` à `819×624` (`hires=1`), shaders `s4_lut` (nettoyage/netteté bornée NTSC/PAL) + `fade_factor` (Luma CAS / RCAS), et maintien de la vue 360° à l'arrêt (`keep_360=1` via `eng_VPSM_Step`).
   - **VisioPark 2** : interception des shaders binaires (`glProgramBinaryOES` et `glShaderBinary` dans `libVP2.so`/`libxsg.so`) et remplacement à la volée par un shader **Luma CAS / RCAS** exploitant nativement `u_textureSize`.
2. **Zéro modification QML / Z5 / binaires stock** : `DRIVE_0158SkinLogic.qml` et les bandeaux latéraux Z5 restent 100 % intacts (zéro conflit avec `extended_carplay` ou `extended_androidauto`).

## Contenu du dossier

| Fichier | Rôle |
|---|---|
| [ARCHITECTURE.md](ARCHITECTURE.md) | Analyse technique issue du firmware (`parkaid`, `libVP1.so`, `libvpcore_*.so`, FBO `512×390`, shaders, SHA-256). |
| [USER_GUIDE.md](USER_GUIDE.md) | **Guide utilisateur** : explication détaillée de `/etc/better_camera.conf` (VP1 vs VP2), profils et réglages à chaud. |
| [examples/](examples/) | Planches comparatives visuelles (`vp1_comparison_grid.png`, `vp2_comparison_grid.png`) pour `stock`, `sharp`, `easu` et `rcas`. |
| [SSH_COMMANDS.md](SSH_COMMANDS.md) | **Guide pas-à-pas copier-coller** pour terminal SSH web (aucun `scp`/`sftp` requis) : preflight, sauvegarde, déploiement, réglage à chaud et rollback. |
| [src/better_camera_hook.c](src/better_camera_hook.c) | Source C de l'interposeur OpenGL ES 2.0 (`LD_PRELOAD`) compilé en `src/libbetter_camera.so`. |
| [scripts/00_preflight_check.sh](scripts/00_preflight_check.sh) | Vérification lecture seule des SHA-256 et des outils sur le NAC. |
| [scripts/01_backup.sh](scripts/01_backup.sh) | Sauvegarde persistante dans `/Data/mnt-wt/better_camera_backup/`. |
| [scripts/02_apply_better_camera.sh](scripts/02_apply_better_camera.sh) | Déploie `libbetter_camera.so` (embarqué en base64), `/etc/better_camera.conf` et le drop-in systemd sur `ovip-parking-aid.service`, puis redémarre `parkaid` à chaud. |
| [scripts/99_rollback.sh](scripts/99_rollback.sh) | Supprime l'interposeur et redémarre `ovip-parking-aid.service` à l'état d'origine (sans reboot). |

## Avertissements importants

- **Firmware cible** : vérifié pour **`44.07.33.32_NAC-r0`**. Exécutez toujours `00_preflight_check.sh` avant installation.
- **Compatibilité `better_visiopark`** : `better_visiopark` cible `v4lcapture_shared` (`rvc.service`, caméra simple), tandis que `better_camera` cible `parkaid` (`ovip-parking-aid.service`, VisioPark 1/2). Les deux sont indépendants.
- **Réversibilité** : aucun fichier binaire d'origine n'est modifié. `99_rollback.sh` remet le NAC en configuration stock instantanément.
