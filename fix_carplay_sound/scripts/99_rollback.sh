#!/bin/sh
# 99_rollback.sh — Restauration de libprodControllerCfg.so.1.0.0 depuis la sauvegarde
set -eu

BACKUP_DIR=/Data/mnt-wt/fix_carplay_sound_backup
LIB_CFG=/usr/lib/libprodControllerCfg.so.1.0.0

if [ ! -f "$BACKUP_DIR/libprodControllerCfg.so.1.0.0" ]; then
    echo "[ERREUR] Sauvegarde introuvable dans $BACKUP_DIR"
    exit 1
fi

mount -o remount,rw /
chmod u+w "$LIB_CFG" 2>/dev/null || true
cat "$BACKUP_DIR/libprodControllerCfg.so.1.0.0" > "$LIB_CFG"
chmod 755 "$LIB_CFG" 2>/dev/null || true
sync
mount -o remount,ro / 2>/dev/null || true

echo "[OK] Restauration terminée :"
sha256sum "$LIB_CFG"
echo "Exécutez 'reboot' pour redémarrer AudioManager."
