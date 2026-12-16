#!/bin/sh
# 01_backup.sh — Sauvegarde persistante des fichiers originaux avant patch Extended CarPlay
set -eu

BACKUP_DIR=/Data/mnt-wt/extended_carplay_backup

mkdir -p "$BACKUP_DIR"

for f in \
    /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 \
    /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 \
    /usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0 \
    /usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0
do
    base=$(basename "$f")
    if [ -f "$BACKUP_DIR/$base" ]; then
        echo "[SKIP] Sauvegarde déjà présente : $BACKUP_DIR/$base"
    else
        cp -a "$f" "$BACKUP_DIR/$base"
        echo "[OK]   Sauvegardé : $BACKUP_DIR/$base"
    fi
done

sync
echo ""
echo "=== Contenu de $BACKUP_DIR ==="
sha256sum "$BACKUP_DIR"/*
