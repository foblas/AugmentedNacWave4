#!/bin/sh
# 99_rollback.sh — Restaure /usr/bin/NavKitApp original depuis /Data/mnt-wt/enable_tmc_backup
set -eu

BACKUP_DIR=/Data/mnt-wt/enable_tmc_backup
NAV=/usr/bin/NavKitApp

if [ ! -f "$BACKUP_DIR/NavKitApp" ]; then
    echo "[ERREUR] Sauvegarde introuvable : $BACKUP_DIR/NavKitApp"
    exit 1
fi

systemctl stop genkit.service navkit.service 2>/dev/null || true
sleep 1

mount -o remount,rw /
cp -a "$BACKUP_DIR/NavKitApp" "$NAV"
sync
mount -o remount,ro / 2>/dev/null || true

echo "=== Restauration terminée ==="
sha256sum "$NAV"
echo "Exécutez 'reboot' pour redémarrer sur la configuration d'origine."
