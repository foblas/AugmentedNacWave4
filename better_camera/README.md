# Better Camera — VisioPark 1 & VisioPark 2 amélioré (taille d'origine `819×624`)

> **Dernière modification :** 2026-12-16

Ce dossier documente l'architecture du rendu caméra VisioPark (`parkaid`) sur **Continental NAC Wave4** (firmware **`44.07.33.32_NAC-r0`**, écran 10" Wide-HD `1920×720`) et fournit un interposeur OpenGL ES 2.0 réversible qui améliore nettement le rendu **sans modifier aucun binaire stock ni l'interface QML/Z5** :

1. **Support unifié VisioPark 1 (`libVP1.so`) & VisioPark 2 (`libVP2.so`)** :
   - **Traitement vidéo commun (VP1 & VP2)** : upscaling rapide **`shader=bicubic`** (ou `sharp` / `easu` / `stock`), netteté adaptative **`rcas`** (Luma CAS), courbe de **`contrast`** en S, **`vibrance`**, ajustement du point noir (**`black`**), désentrelacement IPU (**`deinterlace`**) et mode comparaison en direct (**`split=1`**).
   - **Spécifique VisioPark 1 (`libVP1.so`)** : passage des FBO de `512×390` à `819×624` (`hires=1`, `scale=1.6`) et maintien de la vue 360° à l'arrêt (`keep_360=1`).
   - **Spécifique VisioPark 2 (`libVP2.so`)** : interception à la volée des shaders précompilés (`glProgramBinaryOES` / `glShaderBinary`) sur le flux `720×480` UYVY envoyé par le boîtier externe VisioPark 2.
2. **Zéro modification QML / Z5 / binaires stock** : `DRIVE_0158SkinLogic.qml` et les bandeaux latéraux de climatisation Z5 restent 100 % intacts (zéro conflit avec `extended_carplay` ou `extended_androidauto`).

## Contenu du dossier

| Fichier | Rôle |
|---|---|
| [USER_GUIDE.md](USER_GUIDE.md) | **Guide utilisateur complet** : explication détaillée de chaque paramètre (`bicubic`, `easu`, `sharp`, `rcas`, `contrast`, `vibrance`, `black`, `split`, `deinterlace`, `hires`, `keep_360`), matrice VP1/VP2 et profils à chaud. |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Analyse technique détaillée **VP1 vs VP2** (surfaces, FBO, flux `720×480` UYVY, boîtier externe VP2, SHA-256). |
| [SSH_COMMANDS.md](SSH_COMMANDS.md) | **Guide pas-à-pas copier-coller** pour terminal SSH web (aucun `scp`/`sftp` requis) : preflight, sauvegarde, déploiement, réglage à chaud et rollback. |
| [examples/](examples/) | **Planches comparatives visuelles** : [vp2_grading_comparison.png](examples/vp2_grading_comparison.png), [vp2_split_preview.png](examples/vp2_split_preview.png), [vp2_comparison_grid.png](examples/vp2_comparison_grid.png), [vp1_comparison_grid.png](examples/vp1_comparison_grid.png). |
| [src/better_camera_hook.c](src/better_camera_hook.c) | Source C de l'interposeur OpenGL ES 2.0 (`LD_PRELOAD`) compilé en `src/libbetter_camera.so`. |
| [scripts/00_preflight_check.sh](scripts/00_preflight_check.sh) | Vérification lecture seule des SHA-256 (`parkaid`, `libVP1.so`, `libVP2.so`, `libxsg.so`, `libvpcore_g*.so`) et des outils. |
| [scripts/01_backup.sh](scripts/01_backup.sh) | Sauvegarde persistante dans `/Data/mnt-wt/better_camera_backup/`. |
| [scripts/02_apply_better_camera.sh](scripts/02_apply_better_camera.sh) | Déploie `libbetter_camera.so` (embarqué en base64), `/etc/better_camera.conf` et le drop-in systemd sur `ovip-parking-aid.service`, puis redémarre `parkaid` à chaud. |
| [scripts/99_rollback.sh](scripts/99_rollback.sh) | Supprime l'interposeur et redémarre `ovip-parking-aid.service` à l'état d'origine (sans reboot). |

## Dernières mises à jour

- **2026-12-16** :
  - Ajout du mode **`shader=bicubic`** (alias **`fast`**, `shader=3`) : interpolation Catmull-Rom 5-taps exploitant le filtrage `GL_LINEAR` matériel du GPU Vivante, offrant des courbes et lignes de direction lisses tout en réduisant de **2× à 3×** les lectures texture par rapport à `easu`.
  - **`shader=bicubic`** devient le shader par défaut (`libbetter_camera.so` et `02_apply_better_camera.sh`).
  - Optimisation de `GLSL_VP2_FRAG` : branchements `if / else if` et suppression des 4 lectures texture superflues en mode `stock` ou lorsque `rcas=0`.
  - Documentation complète des modes de shaders et du paramètre **`deinterlace=`** (`stock`, `off`/`0`, `medium`/`1`, `low`/`2`, `high`/`3`) avec journalisation dans `/tmp/better_camera.log`.

## Avertissements importants

- **Firmware cible** : vérifié pour **`44.07.33.32_NAC-r0`**. Exécutez toujours `00_preflight_check.sh` avant installation.
- **Compatibilité `better_visiopark`** : `better_visiopark` cible `v4lcapture_shared` (`rvc.service`, caméra simple), tandis que `better_camera` cible `parkaid` (`ovip-parking-aid.service`, VisioPark 1/2). Les deux sont indépendants.
- **Réversibilité** : aucun fichier binaire d'origine n'est modifié. `99_rollback.sh` remet le NAC en configuration stock instantanément.
