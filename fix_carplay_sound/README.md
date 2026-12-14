# Fix CarPlay Sound — Volume Siri & Guidage CarPlay sur NAC Wave4 (`44.07.33.32_NAC-r0`)

Ce dossier corrige le niveau sonore trop faible des voix issues d'Apple CarPlay (**Siri** et **guidage Apple Plans / Google Maps / Waze**) sur **Continental NAC Wave4** (`44.07.33.32_NAC-r0`), **sans augmenter** le volume de la musique CarPlay ni celui du TTS interne Nuance.

## Diagnostic & principe du correctif

Dans `/usr/lib/libprodControllerCfg.so.1.0.0` (configuration d'`AudioManager`), les trois canaux concernés utilisent des courbes de volume (`m_steps2ValueTable_*`, en `0,1 dB` sur les crans `0..30`) très déséquilibrées :

| Canal | Sink AudioManager | Courbe d'origine | Gain cran 15 / cran 30 | Courbe après patch | Gain cran 15 / cran 30 |
|---|---|---|---|---|---|
| **Siri** (`SRC_DIPO_SIRI`) | `SINK_DIRANA_PHONE` | `TTS2PhoneVolumeMapper` (`10`) | `-31,5 dB` / `-6,5 dB` | `PhoneVolumeMapper` (`2`) | **`-17,0 dB`** / **`0,0 dB`** (+14,5 dB) |
| **Guidage CarPlay** (`SRC_DIPO_ALT`) | `SINK_ALT_MIX` | `NavVolumeMapper` (`3`) | `-27,0 dB` / `0,0 dB` | `PhoneVolumeMapper` (`2`) | **`-17,0 dB`** / **`0,0 dB`** (+10,0 dB) |
| **TTS Nuance** (`SRC_NAV` / `SRC_VOICE_RECOGN_TTS`) | `SINK_TTS_MIX` | `NavVolumeMapper` (`3`) | `-27,0 dB` / `0,0 dB` | *Inchangé* | `-27,0 dB` / `0,0 dB` |
| **Musique CarPlay** (`SRC_DIPO_MEDIA`) | `SINK_MAIN_INTERN` | `DiranaVolumeMapper` (`1`) | `+1,0 dB` / `+26,0 dB` (-26 dB Arkamys) | *Inchangé* | *Inchangé* |

## Détail des patchs binaires (`/usr/lib/libprodControllerCfg.so.1.0.0`)

3 octets modifiés dans `CControllerConfig::m_actorActionList` :

| Acteur | Offset fichier | Original | Patché | Effet |
|---|---|---|---|---|
| `VAL_PHONE_STEPSFORPHONE2TTSVOLUME_TTS2PHONEVOLUMEMAPPER` (`act=10`) | `0x0450b4` | `0x0a` (10) | `0x02` (2) | Siri → `PhoneVolumeMapper` |
| `VAL_PHONE_STEPSFORPHONE2TTSVOLUME_TTS2PHONEVOLUMEMAPPER` (`act=4`) | `0x0450cc` | `0x0a` (10) | `0x02` (2) | Siri → `PhoneVolumeMapper` |
| `VAL_ALT_MIX_STEPSFORALTMIX_NAVVOLUMEMAPPER` (`act=10`) | `0x0462e4` | `0x03` (3) | `0x02` (2) | `SINK_ALT_MIX` → `PhoneVolumeMapper` |

- **SHA-256 original** : `80274c19bb57453d2e9b091df926f8ccb01ab22dcefc6be7fc41dbf63bec0923`
- **SHA-256 patché** : `8e460d9d4db5e6d133f4dd05b51bac80f63b1853aae64fdeef7ee7699352c6d3`

## Contenu du dossier

| Fichier | Rôle |
|---|---|
| [SSH_COMMANDS.md](SSH_COMMANDS.md) | Commandes copier-coller pour terminal SSH (sans transfert de fichier requis). |
| [scripts/00_preflight_check.sh](scripts/00_preflight_check.sh) | Vérification lecture seule du SHA-256 et des octets d'origine. |
| [scripts/01_backup.sh](scripts/01_backup.sh) | Sauvegarde de `libprodControllerCfg.so.1.0.0` dans `/Data/mnt-wt/fix_carplay_sound_backup/`. |
| [scripts/02_apply_fix_carplay_sound.sh](scripts/02_apply_fix_carplay_sound.sh) | Application atomique du patch (compatible BusyBox) + vérification SHA-256. |
| [scripts/99_rollback.sh](scripts/99_rollback.sh) | Restauration complète du fichier original depuis la sauvegarde. |

## Avertissement

- **Firmware cible** : vérifié exclusivement pour **`44.07.33.32_NAC-r0`**. Exécutez toujours `00_preflight_check.sh` avant toute modification.
- **Prise en compte** : `libprodControllerCfg.so.1.0.0` est chargé au démarrage par `AudioManager` (`media-audiomanager.service`) ; un redémarrage du NAC (`reboot`) est recommandé après le patch.
