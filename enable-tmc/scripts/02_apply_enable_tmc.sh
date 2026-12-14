#!/bin/sh
# 02_apply_enable_tmc.sh — Active définitivement le Pay-TMC (NAC Wave4 44.07.33.32_NAC-r0)
set -eu

BACKUP_DIR=/Data/mnt-wt/enable_tmc_backup
NAV=/usr/bin/NavKitApp
MCTX_SRC=/usr/share/navkit/data/home/mctx.dat
MCTX_DIR=/media/datastore_rw/nav/navengine/home
EXPECTED_POST_SHA=be3c8422867ff426f89d013e5e3c393ba12ac8050c76610c37d9f0efe5fedaab

# 1. Vérifier que la sauvegarde existe
if [ ! -f "$BACKUP_DIR/NavKitApp" ]; then
    echo "[ERREUR] Sauvegarde manquante : $BACKUP_DIR/NavKitApp — exécutez 01_backup.sh d'abord !"
    exit 1
fi

# 2. Vérifier les octets avant patch
[ "$(dd if="$NAV" bs=1 skip=$((0x0379c4)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"')" = "c78900eb" ] || {
    echo "[ERREUR] Offset 0x0379c4 inattendu dans $NAV (déjà patché ou firmware différent)"
    exit 1
}

# 3. Arrêter proprement GenKit et NavKit (évite Text file busy sur /usr/bin/NavKitApp)
echo "=== Arrêt de genkit.service et navkit.service ==="
systemctl stop genkit.service navkit.service 2>/dev/null || true
sleep 1

# 4. Remontage RW de /
mount -o remount,rw /

# Helper atomique compatible BusyBox v1.21.1 (où dd ne supporte pas conv=notrunc)
patch_bytes_exec() {
    file="$1"
    offset="$2"
    nbytes="$3"
    hex_payload="$4"
    tmp="${file}.tmp.$$"
    head -c "$offset" "$file" > "$tmp"
    printf "$hex_payload" >> "$tmp"
    tail -c +"$((offset + nbytes + 1))" "$file" >> "$tmp"
    chmod 755 "$tmp"
    mv "$tmp" "$file"
}

# 5. Patch /usr/bin/NavKitApp (0x0379c4 : bl #0x620e8 -> nop)
patch_bytes_exec "$NAV" $((0x0379c4)) 4 '\x00\xf0\x20\xe3'

# 6. Vérification du SHA-256 après patch
ACTUAL_SHA=$(sha256sum "$NAV" | awk '{print $1}')
if [ "$ACTUAL_SHA" != "$EXPECTED_POST_SHA" ]; then
    echo "[ERREUR] SHA-256 post-patch inattendu : $ACTUAL_SHA (attendu $EXPECTED_POST_SHA)"
    echo "         Restauration automatique depuis $BACKUP_DIR/NavKitApp..."
    cp -a "$BACKUP_DIR/NavKitApp" "$NAV"
    sync
    mount -o remount,ro / 2>/dev/null || true
    exit 1
fi

# 7. Restauration de mctx.dat dans /media/datastore_rw/nav/navengine/home/
if [ -e "$MCTX_DIR/disabled_mctx.dat" ] && [ ! -e "$MCTX_DIR/mctx.dat" ]; then
    mv "$MCTX_DIR/disabled_mctx.dat" "$MCTX_DIR/mctx.dat"
    echo "[OK]   Renommé : disabled_mctx.dat -> mctx.dat"
elif [ ! -e "$MCTX_DIR/mctx.dat" ]; then
    ln -sf "$MCTX_SRC" "$MCTX_DIR/mctx.dat"
    echo "[OK]   Lien créé : $MCTX_DIR/mctx.dat -> $MCTX_SRC"
else
    echo "[OK]   $MCTX_DIR/mctx.dat déjà présent"
fi
rm -f "$MCTX_DIR/disabled_mctx.dat"

# 8. Sync & remontage RO
sync
mount -o remount,ro / 2>/dev/null || true

echo ""
echo "=== Patch Pay-TMC appliqué avec succès ==="
sha256sum "$NAV"
ls -la "$MCTX_DIR"/*mctx*
echo "Exécutez 'reboot' pour redémarrer NavKit avec le Pay-TMC activé."
