#!/bin/sh
# 99_rollback.sh — Supprime Better Camera et restaure le comportement d'origine
set -eu

DROPIN=/etc/systemd/system/ovip-parking-aid.service.d/10-better-camera.conf
LIB_BC=/usr/lib/ovip/Vehicle/libbetter_camera.so
CONF=/etc/better_camera.conf

mount -o remount,rw /

rm -f "$DROPIN" "$LIB_BC" "$CONF"
rmdir /etc/systemd/system/ovip-parking-aid.service.d 2>/dev/null || true

sync
mount -o remount,ro / 2>/dev/null || true

systemctl daemon-reload
systemctl restart ovip-parking-aid.service
rm -f /tmp/better_camera.log

echo "=== Restauration terminée ==="
echo "ovip-parking-aid.service redémarré en mode stock (aucun reboot requis)."
