# Guide de déploiement SFTP — Logos Radio France (`FRA`) pour NAC Wave 4

Ce dossier contient les **587 paires de logos** (`.png` `256×256` RGBA + `.tga` `256×256` 24-bit) pour les **94 stations françaises d'origine** (`PI_Code_List.csv`) ainsi que **493 codes SId DAB+ et PI FM supplémentaires** issus de *Wohnort DAB France* (tous multiplexes M1/M2, étendus et locaux) et de la liste officielle de l'*Arcom* (`Liste-des-codes-RDS-autorises-2026-02.xlsx`), dont **Lovely** (DAB+ `FEE9` + FM `FE82`), **Voltage** (`FE45`), **Antinéa Radio** (`FED0`), **France Maghreb 2**, **Radio Pitchoun**, **Radio Bonheur**, **FG Chic**, **Maxximum**, **Radio Monaco**, **Radio J**, etc.

---

## Chemins exacts (référence rapide)

| Rôle | Chemin |
|---|---|
| **Dossier local à transférer** | `new_radio_icons/stationLogos/FRA/` (1174 fichiers : `*.png` et `*.tga`) |
| **Zone de dépôt SFTP sur le NAC** | `/tmp/new_radio_icons/FRA/` |
| **Destination finale sur le NAC** | `/mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/` |
| **Chemin logique lu par l'HMI** | `/media/datastore/radio/stationLogos/FRA/` (pointe vers `/mnt/mmc_ovip/...`) |
| **Sauvegarde persistante sur le NAC** | `/Data/mnt-wt/radio_logos_backup/FRA/` |

> [!IMPORTANT]
> Sur le NAC Wave 4, `/mnt/mmc_ovip` est monté en **lecture seule (`ro`)** par défaut.
> Un client SFTP (FileZilla, WinSCP, `sftp`) ne peut donc pas écrire directement dans `/mnt/mmc_ovip/...`.
> **Transférez d'abord vers `/tmp/new_radio_icons/FRA/` en SFTP**, puis finalisez l'installation en SSH.

---

## Étape 1 — Préparer le dossier temporaire (SSH)

Connectez-vous en SSH sur le NAC et créez le répertoire de dépôt :

```sh
mkdir -p /tmp/new_radio_icons/FRA
```

---

## Étape 2 — Transférer les logos en SFTP

Depuis votre PC (WinSCP, FileZilla, ou ligne de commande `sftp`) :

- **Source locale** : `C:\dev\nac\new_radio_icons\stationLogos\FRA\`
- **Destination SFTP sur le NAC** : `/tmp/new_radio_icons/FRA/`
- **Mode de transfert** : Binaire (`Binary`) — 1174 fichiers attendus (587 `.png` + 587 `.tga`).

Exemple en ligne de commande `sftp` depuis PowerShell :

```powershell
sftp root@<IP_DU_NAC>
# Dans le prompt sftp> :
put C:\dev\nac\new_radio_icons\stationLogos\FRA\* /tmp/new_radio_icons/FRA/
bye
```

---

## Étape 3 — Sauvegarder l'origine et installer (SSH)

Exécutez ces commandes dans votre session SSH sur le NAC :

```sh
# 1. Vérifier que les 1174 fichiers sont bien arrivés
ls -1 /tmp/new_radio_icons/FRA | wc -l
# Attendu : 1174

# 2. Sauvegarde persistante des logos d'origine (une seule fois)
if [ ! -d /Data/mnt-wt/radio_logos_backup/FRA ]; then
    mkdir -p /Data/mnt-wt/radio_logos_backup/FRA
    cp -a /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/* /Data/mnt-wt/radio_logos_backup/FRA/
fi

# 3. Remonter /mnt/mmc_ovip en écriture
mount -o remount,rw /mnt/mmc_ovip

# 4. Copier les nouveaux logos et appliquer les droits
cp -f /tmp/new_radio_icons/FRA/* /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/
chmod 0644 /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/*

# 5. Synchroniser et repasser la partition en lecture seule
sync
mount -o remount,ro /mnt/mmc_ovip

# 6. Nettoyer /tmp
rm -rf /tmp/new_radio_icons
```

---

## Étape 4 — Redémarrer l'interface (HMI)

Pour que Qt / `RadioApi` recharge les nouveaux fichiers depuis le disque :

```sh
# Option 1 : redémarrage complet propre du NAC (recommandé)
reboot

# Option 2 : redémarrage rapide du service HMI uniquement (si disponible)
# systemctl restart hmi
```

---

## Rollback (restaurer les logos d'origine)

En cas de besoin, restaurez la sauvegarde en une séquence SSH :

```sh
mount -o remount,rw /mnt/mmc_ovip
cp -f /Data/mnt-wt/radio_logos_backup/FRA/* /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/
chmod 0644 /mnt/mmc_ovip/media/datastore/radio/stationLogos/FRA/*
sync
mount -o remount,ro /mnt/mmc_ovip
reboot
```
