#!/bin/sh
# 02_apply_fix_carplay_sound.sh — Patch Siri & Guidage CarPlay dans libprodControllerCfg.so.1.0.0 (44.07.33.32_NAC-r0)
set -eu

BACKUP_DIR=/Data/mnt-wt/fix_carplay_sound_backup
LIB_CFG=/usr/lib/libprodControllerCfg.so.1.0.0
EXPECTED_ORIG_SHA=80274c19bb57453d2e9b091df926f8ccb01ab22dcefc6be7fc41dbf63bec0923
EXPECTED_PATCH_SHA=8e460d9d4db5e6d133f4dd05b51bac80f63b1853aae64fdeef7ee7699352c6d3

if [ ! -f "$BACKUP_DIR/libprodControllerCfg.so.1.0.0" ]; then
    echo "[ERREUR] Sauvegarde manquante : exécutez 01_backup.sh d'abord !"
    exit 1
fi

ACTUAL_SHA=$(sha256sum "$LIB_CFG" | awk '{print $1}')
if [ "$ACTUAL_SHA" = "$EXPECTED_PATCH_SHA" ]; then
    echo "[OK] Patch déjà appliqué ($ACTUAL_SHA)."
    exit 0
fi

if [ "$ACTUAL_SHA" != "$EXPECTED_ORIG_SHA" ]; then
    echo "[ERREUR] SHA-256 inattendu : $ACTUAL_SHA"
    exit 1
fi

patch_bytes() {
    file="$1"
    offset="$2"
    nbytes="$3"
    hex_payload="$4"
    tmp="${file}.tmp.$$"
    head -c "$offset" "$file" > "$tmp"
    printf "$hex_payload" >> "$tmp"
    tail -c +"$((offset + nbytes + 1))" "$file" >> "$tmp"
    cat "$tmp" > "$file"
    rm -f "$tmp"
}

mount -o remount,rw /
chmod u+w "$LIB_CFG" 2>/dev/null || true

# 1. Siri : TTS2PhoneVolumeMapper (0x0a) -> PhoneVolumeMapper (0x02)
patch_bytes "$LIB_CFG" $((0x0450b4)) 1 '\x02'
patch_bytes "$LIB_CFG" $((0x0450cc)) 1 '\x02'

# 2. Guidage CarPlay (SINK_ALT_MIX) : NavVolumeMapper (0x03) -> PhoneVolumeMapper (0x02)
patch_bytes "$LIB_CFG" $((0x0462e4)) 1 '\x02'

chmod 755 "$LIB_CFG" 2>/dev/null || true
sync
mount -o remount,ro / 2>/dev/null || true

FINAL_SHA=$(sha256sum "$LIB_CFG" | awk '{print $1}')
if [ "$FINAL_SHA" = "$EXPECTED_PATCH_SHA" ]; then
    echo "[OK] Patch appliqué avec succès ($FINAL_SHA). Exécutez 'reboot' pour activer."
else
    echo "[ERREUR] SHA-256 post-patch inattendu : $FINAL_SHA"
    exit 1
fi
