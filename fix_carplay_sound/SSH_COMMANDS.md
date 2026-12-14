# Commandes SSH — Fix CarPlay Sound (`44.07.33.32_NAC-r0`)

Guide pas-à-pas à copier-coller directement dans le terminal SSH du NAC (sans `scp`/`sftp`).

---

## Phase 0 — Vérification (lecture seule)

```sh
LIB_CFG=/usr/lib/libprodControllerCfg.so.1.0.0
sha256sum "$LIB_CFG"
dd if="$LIB_CFG" bs=1 skip=$((0x0450b4)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
dd if="$LIB_CFG" bs=1 skip=$((0x0450cc)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
dd if="$LIB_CFG" bs=1 skip=$((0x0462e4)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
```

Valeurs attendues :
- SHA-256 : `80274c19bb57453d2e9b091df926f8ccb01ab22dcefc6be7fc41dbf63bec0923`
- `0x0450b4` : `0a000000`
- `0x0450cc` : `0a000000`
- `0x0462e4` : `03000000`

---

## Phase 1 — Sauvegarde persistante

```sh
BACKUP_DIR=/Data/mnt-wt/fix_carplay_sound_backup
mkdir -p "$BACKUP_DIR"
cp -p /usr/lib/libprodControllerCfg.so.1.0.0 "$BACKUP_DIR/"
sha256sum "$BACKUP_DIR/libprodControllerCfg.so.1.0.0"
```

---

## Phase 2 — Application du patch

```sh
LIB_CFG=/usr/lib/libprodControllerCfg.so.1.0.0

mount -o remount,rw /
chmod u+w "$LIB_CFG" 2>/dev/null || true

patch_bytes() {
    file="$1"; offset="$2"; nbytes="$3"; hex_payload="$4"
    tmp="${file}.tmp.$$"
    head -c "$offset" "$file" > "$tmp"
    printf "$hex_payload" >> "$tmp"
    tail -c +"$((offset + nbytes + 1))" "$file" >> "$tmp"
    cat "$tmp" > "$file"
    rm -f "$tmp"
}

patch_bytes "$LIB_CFG" $((0x0450b4)) 1 '\x02'
patch_bytes "$LIB_CFG" $((0x0450cc)) 1 '\x02'
patch_bytes "$LIB_CFG" $((0x0462e4)) 1 '\x02'

chmod 755 "$LIB_CFG" 2>/dev/null || true
sync
mount -o remount,ro / 2>/dev/null || true

sha256sum "$LIB_CFG"
```

SHA-256 attendu après patch :
`8e460d9d4db5e6d133f4dd05b51bac80f63b1853aae64fdeef7ee7699352c6d3`

---

## Phase 3 — Redémarrage

```sh
reboot
```

---

## Phase 4 — Rollback (retour à l'origine)

```sh
BACKUP_DIR=/Data/mnt-wt/fix_carplay_sound_backup
LIB_CFG=/usr/lib/libprodControllerCfg.so.1.0.0

mount -o remount,rw /
chmod u+w "$LIB_CFG" 2>/dev/null || true
cat "$BACKUP_DIR/libprodControllerCfg.so.1.0.0" > "$LIB_CFG"
chmod 755 "$LIB_CFG" 2>/dev/null || true
sync
mount -o remount,ro / 2>/dev/null || true
sha256sum "$LIB_CFG"
reboot
```
