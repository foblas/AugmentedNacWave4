#!/bin/sh
# 01_backup.sh — Sauvegarde persistante avant installation Better Camera
set -eu

BACKUP_DIR=/Data/mnt-wt/better_camera_backup
mkdir -p "$BACKUP_DIR"

if [ -f "$BACKUP_DIR/ovip-parking-aid.service" ]; then
    echo "[SKIP] Sauvegarde déjà présente : $BACKUP_DIR/ovip-parking-aid.service"
else
    cp -a /etc/systemd/system/ovip-parking-aid.service "$BACKUP_DIR/ovip-parking-aid.service"
    echo "[OK]   Sauvegardé : $BACKUP_DIR/ovip-parking-aid.service"
fi

sha256sum /usr/bin/ovip/Vehicle/parkaid /usr/lib/ovip/Vehicle/libVP1.so /usr/lib/ovip/Vehicle/libvpcore_g*.so > "$BACKUP_DIR/stock.sha256" 2>/dev/null || true
sync

echo ""
echo "=== Contenu de $BACKUP_DIR ==="
ls -la "$BACKUP_DIR"
