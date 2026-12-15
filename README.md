# AugmentedNacWave4

A collection of independent scripts, binary patches, and assets to enhance **PSA Continental NAC Wave 4** infotainment units rooted with [ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac).

> [!WARNING]
> **Read before proceeding:**
> - **Root access required:** Your NAC Wave 4 unit must already be rooted via `open-my-nac` with SSH/SFTP access.
> - **Firmware version:** The binary patches and hooks in `better_camera`, `enable-tmc`, `extended_carplay`, and `fix_carplay_sound` are verified **exclusively** on firmware **`44.07.33.32_NAC-r0`**. Always run the provided `00_preflight_check.sh` script before modifying any system files.
> - **Reversibility:** Every module includes persistent backup and rollback procedures under `/Data/mnt-wt/`.
> - **Documentation language:** Detailed module guides (`README.md`, `ARCHITECTURE.md`, `SSH_COMMANDS.md`, `GUIDE_SFTP.md`) are written in French.

---

## Modules

| Module | Description | Target Firmware | Docs & Guides |
|---|---|---|---|
| [`better_camera/`](better_camera/README.md) | Enhances **VisioPark 1 & 2** (`parkaid`) camera sharpness via an `LD_PRELOAD` OpenGL ES 2.0 hook (`819×624` FBO upgrade for VP1, Luma CAS / RCAS shaders for VP1 & VP2, and `keep_360` at standstill) without modifying stock binaries or QML. | `44.07.33.32_NAC-r0` | [README](better_camera/README.md) · [User Guide](better_camera/USER_GUIDE.md) · [SSH Commands](better_camera/SSH_COMMANDS.md) · [Architecture](better_camera/ARCHITECTURE.md) |
| [`enable-tmc/`](enable-tmc/README.md) | Permanently re-enables **Pay-TMC** by patching `/usr/bin/NavKitApp` (4-byte ARM `nop` patch) so `mctx.dat` is no longer renamed to `disabled_mctx.dat` on boot, and restores `mctx.dat`. | `44.07.33.32_NAC-r0` | [README](enable-tmc/README.md) · [SSH Commands](enable-tmc/SSH_COMMANDS.md) · [Architecture](enable-tmc/ARCHITECTURE.md) |
| [`extended_carplay/`](extended_carplay/README.md) | Enables **full-screen `1920×720` Apple CarPlay** on 10" Wide-HD (`WHD`) Peugeot displays by hiding the left/right climate sidebars (`320 px` each) during CarPlay and adjusting physical screen dimensions. | `44.07.33.32_NAC-r0` | [README](extended_carplay/README.md) · [SSH Commands](extended_carplay/SSH_COMMANDS.md) · [Architecture](extended_carplay/ARCHITECTURE.md) · [i-Cockpit Cluster Video](extended_carplay/ICOCKPIT_CLUSTER_VIDEO.md) |
| [`fix_carplay_sound/`](fix_carplay_sound/README.md) | Boosts low **Apple CarPlay Siri and navigation guidance** volume by patching `/usr/lib/libprodControllerCfg.so.1.0.0` (3 bytes) to use `PhoneVolumeMapper`, without affecting CarPlay music or internal Nuance TTS. | `44.07.33.32_NAC-r0` | [README](fix_carplay_sound/README.md) · [SSH Commands](fix_carplay_sound/SSH_COMMANDS.md) |
| [`new_radio_icons/`](new_radio_icons/GUIDE_SFTP.md) | **581 French radio station logo pairs** (`.png` `256×256` RGBA + `.tga` `256×256` 24-bit) covering 94 stock stations plus 487 additional DAB+ SId and FM PI codes, with Python generation/verification scripts and an SFTP deployment guide. | NAC Wave 4 | [SFTP Guide](new_radio_icons/GUIDE_SFTP.md) · [Preview](new_radio_icons/preview.html) |

---

## Repository Structure

```text
AugmentedNacWave4/
├── better_camera/
│   ├── README.md
│   ├── ARCHITECTURE.md
│   ├── USER_GUIDE.md
│   ├── SSH_COMMANDS.md
│   ├── examples/
│   ├── scripts/
│   │   ├── 00_preflight_check.sh
│   │   ├── 01_backup.sh
│   │   ├── 02_apply_better_camera.sh
│   │   └── 99_rollback.sh
│   └── src/
│       └── better_camera_hook.c
├── enable-tmc/
│   ├── README.md
│   ├── ARCHITECTURE.md
│   ├── SSH_COMMANDS.md
│   └── scripts/
│       ├── 00_preflight_check.sh
│       ├── 01_backup.sh
│       ├── 02_apply_enable_tmc.sh
│       └── 99_rollback.sh
├── extended_carplay/
│   ├── README.md
│   ├── ARCHITECTURE.md
│   ├── ICOCKPIT_CLUSTER_VIDEO.md
│   ├── SSH_COMMANDS.md
│   └── scripts/
│       ├── 00_preflight_check.sh
│       ├── 01_backup.sh
│       ├── 02_apply_extended_carplay.sh
│       └── 99_rollback.sh
├── fix_carplay_sound/
│   ├── README.md
│   ├── SSH_COMMANDS.md
│   └── scripts/
│       ├── 00_preflight_check.sh
│       ├── 01_backup.sh
│       ├── 02_apply_fix_carplay_sound.sh
│       └── 99_rollback.sh
└── new_radio_icons/
    ├── GUIDE_SFTP.md
    ├── extra_dab_sids.json
    ├── preview.html
    ├── scripts/
    │   ├── build_logos.py
    │   ├── fetch_logos.py
    │   ├── fetch_missing_dab.py
    │   ├── generate_preview.py
    │   └── verify_logos.py
    ├── sources_raw/
    └── stationLogos/FRA/
```

---

## General Workflow

Each enhancement is standalone and can be applied independently:

1. **Preflight check** (for binary-patch modules): Run `00_preflight_check.sh` over SSH to verify partition mounts, exact SHA-256 hashes, and target ARM instruction bytes.
2. **Backup**: Run `01_backup.sh` (or follow the SFTP backup step for `new_radio_icons`) to store original files in `/Data/mnt-wt/`.
3. **Apply**: Run `02_apply_*.sh` (or follow `SSH_COMMANDS.md` / `GUIDE_SFTP.md` to copy-paste commands without `scp` when using a web SSH terminal).
4. **Rollback**: If anything behaves unexpectedly, run `99_rollback.sh` (or restore from `/Data/mnt-wt/`).

---

## Credits & Disclaimer

- Root access and tooling: [ludwig-v/open-my-nac](https://github.com/ludwig-v/open-my-nac)
- Provided as-is for educational and personal customization purposes. Modifying system partitions on your vehicle's head unit carries inherent risk—always verify firmware compatibility and keep backups.
