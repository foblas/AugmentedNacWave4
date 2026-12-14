# Commandes SSH pas-à-pas — Enable Pay-TMC (`44.07.33.32_NAC-r0`)

Guide **100 % copier-coller** conçu pour un terminal SSH web (aucun `scp`/`sftp` requis) et compatible **BusyBox v1.21.1** (`dd` sans `conv=notrunc`).

---

## Phase 0 — Vérification lecture seule (preflight)

Vérifie les montages, les empreintes SHA-256, les 4 octets ARM à patcher et l'état actuel de `mctx.dat` :

```sh
mount | grep -E ' / |datastore_rw|mnt-wt'
ls -la /media/datastore_rw/nav/navengine/home/*mctx* /usr/share/navkit/data/home/mctx.dat
sha256sum /usr/bin/NavKitApp /usr/share/navkit/data/home/mctx.dat
dd if=/usr/bin/NavKitApp bs=1 skip=$((0x0379c4)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo ""
```

**Valeurs attendues (obligatoires avant de continuer) :**
* `/usr/bin/NavKitApp` SHA-256 : `aed78b5b212e0f084f2bd6cfdc63bb46a0bfff378cedc2c225e1ac32887573df`
* `/usr/share/navkit/data/home/mctx.dat` SHA-256 : `706c5634a80d042819974d22eb43ec9cd3bdaecf47e47b87a306bd5905c4afef`
* Octets à `0x0379c4` : **`c78900eb`**

---

## Phase 1 — Sauvegarde persistante

Sauvegarde `/usr/bin/NavKitApp` dans `/Data/mnt-wt/enable_tmc_backup/` (persistant après reboot) :

```sh
BACKUP_DIR=/Data/mnt-wt/enable_tmc_backup
mkdir -p "$BACKUP_DIR"
[ -f "$BACKUP_DIR/NavKitApp" ] || cp -a /usr/bin/NavKitApp "$BACKUP_DIR/NavKitApp"
ls -la /media/datastore_rw/nav/navengine/home/*mctx* > "$BACKUP_DIR/mctx_state_before.txt" 2>&1 || true
sync
sha256sum "$BACKUP_DIR/NavKitApp"
```

---

## Phase 2 — Application du patch (`NavKitApp` + restauration `mctx.dat`)

Arrête proprement `genkit.service` et `navkit.service` (évite `Text file busy` lors de l'écriture de `/usr/bin/NavKitApp`), applique le `nop` (`00 f0 20 e3`) à `0x0379c4`, vérifie le SHA-256 final et restaure `mctx.dat` :

```sh
set -eu
NAV=/usr/bin/NavKitApp
MCTX_DIR=/media/datastore_rw/nav/navengine/home

# 1. Vérifier backup et octets avant patch
[ -f /Data/mnt-wt/enable_tmc_backup/NavKitApp ] || { echo "BACKUP MANQUANT"; exit 1; }
[ "$(dd if="$NAV" bs=1 skip=$((0x0379c4)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"')" = "c78900eb" ] || { echo "OCTETS INATTENDUS"; exit 1; }

# 2. Arrêter GenKit et NavKit
systemctl stop genkit.service navkit.service 2>/dev/null || true
sleep 1

# 3. Remonter / en RW et patcher 4 octets (0x0379c4: c78900eb -> 00f020e3)
mount -o remount,rw /
TMP="${NAV}.tmp.$$"
head -c $((0x0379c4)) "$NAV" > "$TMP"
printf '\x00\xf0\x20\xe3' >> "$TMP"
tail -c +$((0x0379c4 + 4 + 1)) "$NAV" >> "$TMP"
chmod 755 "$TMP"
mv "$TMP" "$NAV"

# 4. Vérifier SHA-256 post-patch
ACTUAL=$(sha256sum "$NAV" | awk '{print $1}')
[ "$ACTUAL" = "be3c8422867ff426f89d013e5e3c393ba12ac8050c76610c37d9f0efe5fedaab" ] || { echo "SHA256 INVALIDE: $ACTUAL"; exit 1; }

# 5. Restaurer mctx.dat et supprimer disabled_mctx.dat
if [ -e "$MCTX_DIR/disabled_mctx.dat" ] && [ ! -e "$MCTX_DIR/mctx.dat" ]; then
    mv "$MCTX_DIR/disabled_mctx.dat" "$MCTX_DIR/mctx.dat"
elif [ ! -e "$MCTX_DIR/mctx.dat" ]; then
    ln -sf /usr/share/navkit/data/home/mctx.dat "$MCTX_DIR/mctx.dat"
fi
rm -f "$MCTX_DIR/disabled_mctx.dat"

# 6. Sync et remontage RO
sync
mount -o remount,ro / 2>/dev/null || true
echo "PATCH OK : $ACTUAL"
ls -la "$MCTX_DIR"/*mctx*
```

Puis redémarrez le NAC :

```sh
reboot
```

---

## Phase 3 — Vérification après redémarrage

```sh
sha256sum /usr/bin/NavKitApp
ls -la /media/datastore_rw/nav/navengine/home/*mctx*
ps | grep -E 'NavKitApp|tmcserver' | grep -v grep
```

**Résultats attendus :**
* `sha256sum /usr/bin/NavKitApp` = `be3c8422867ff426f89d013e5e3c393ba12ac8050c76610c37d9f0efe5fedaab`
* `/media/datastore_rw/nav/navengine/home/mctx.dat` est présent (et **aucun** `disabled_mctx.dat`)
* `NavKitApp` et `tmcserver` sont actifs.

---

## Phase 4 — Rollback (retour complet à l'origine)

```sh
set -eu
systemctl stop genkit.service navkit.service 2>/dev/null || true
sleep 1
mount -o remount,rw /
cp -a /Data/mnt-wt/enable_tmc_backup/NavKitApp /usr/bin/NavKitApp
sync
mount -o remount,ro / 2>/dev/null || true
sha256sum /usr/bin/NavKitApp
reboot
```

*(Au redémarrage suivant, `NavKitApp` d'origine renommera de nouveau `mctx.dat` en `disabled_mctx.dat`.)*
