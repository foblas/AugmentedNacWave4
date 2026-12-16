# Guide SSH — Activation CarPlay Plein Écran (`1920×720`) sur NAC Wave4

Toutes les commandes ci-dessous sont **100 % autonomes** : elles s'exécutent par simple copier-coller dans votre terminal SSH web, **sans aucun transfert de fichier (`scp`/`sftp`) requis**, et n'utilisent que des utilitaires présents dans BusyBox / le firmware (`dd`, `hexdump`, `sha256sum`, `head`, `tail`, `printf`, `mount`, `systemctl`).

> **Cible validée** : Peugeot NAC Wave4, écran 10" Wide-HD (`1920×720`), firmware `44.07.33.32_NAC-r0`.

---

## Phase 0 — Vérification préalable (lecture seule, sans risque)

Copiez-collez ce bloc dans le terminal SSH. **Ne passez à la Phase 1 que si toutes les valeurs correspondent.**

```sh
echo "=== 1. Points de montage ==="
mount | grep -E ' / |mmc_ovip|datastore|mnt-wt'

echo "=== 2. ScreenAreas.ini actuel ==="
cat /usr/share/ovip/ScreenManager/ScreenAreas.ini

echo "=== 3. Empreintes SHA-256 ==="
sha256sum \
  /usr/share/ovip/ScreenManager/ScreenAreas.ini \
  /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 \
  /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 \
  /usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0 \
  /usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0

echo "=== 4. Vérification des octets ARM avant patch ==="
printf "HMILib 0x032170 (attendu 0170a093): "
dd if=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 bs=1 skip=$((0x032170)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
printf "HMILib 0x03f52c (attendu 0120a01308109ce50220a0030500a0e1cce18de58158ffeb): "
dd if=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 bs=1 skip=$((0x03f52c)) count=24 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
printf "HMILib 0x043868 (attendu f04f2de981df4de2ec6b9fe5137e8de2e83b9fe560808de2): "
dd if=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 bs=1 skip=$((0x043868)) count=24 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
printf "CarPlayAL 0x0958b0 (attendu b780a0e3): "
dd if=/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 bs=1 skip=$((0x0958b0)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
printf "CarPlayAL 0x096548 (attendu 9980a0e3): "
dd if=/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 bs=1 skip=$((0x096548)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
printf "HMIInternal 0x01de70 (attendu 000052e3000098e524008de50600001a244095e5060054e37100000a070054e3040054137040d5050000000a0140a0e3): "
dd if=/usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0 bs=1 skip=$((0x01de70)) count=48 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
printf "PhoneHMI 0x057b20 (attendu 34609605): "
dd if=/usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0 bs=1 skip=$((0x057b20)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
```

**Valeurs attendues :**
- `ScreenAreas.ini` : `921bcf5eb653b0c239ccefa9ca2998487bea262ecb106c15538fbfd9ba9247d1` (non modifié)
- `libCarPlayHMILib.so.1.0.0` : `6841e16cdba3536285cbc9f2ebaaed29dffe1567aa2b7b9b72217464b6288245`
- `libCarPlayAL.so.1.0.0` : `d413022b0a324ac14c890c90892cc3ba246786a1d2e7e36a366f03d4d7c18377`
- `libHMIInternalApplication.so.1.0.0` : `aa2364a06f826f4562da9aa063e6909fadd9ac30287f1a8337671b18101483b6`
- `libPhoneHMILib.so.1.0.0` : `414cd00aae1e177f056e219dcc5126bf91e9754926c4bbaacb1c85a927c066eb`
- Octets ARM : `0170a093`, `0120a013...`, `f04f2de9...`, `b780a0e3`, `9980a0e3`, `000052e3...`, `34609605`.

---

## Phase 1 — Sauvegarde persistante & Remontage en écriture

```sh
BACKUP_DIR=/Data/mnt-wt/extended_carplay_backup
mkdir -p "$BACKUP_DIR"

# Ne pas écraser une sauvegarde déjà existante
for f in \
  /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 \
  /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 \
  /usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0 \
  /usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0
do
  base=$(basename "$f")
  [ -f "$BACKUP_DIR/$base" ] || cp -a "$f" "$BACKUP_DIR/$base"
done

sync
sha256sum "$BACKUP_DIR"/*

# Remontage de / en écriture + définition du helper atomique compatible BusyBox v1.21.1
# (où dd ne supporte pas conv=notrunc)
mount -o remount,rw /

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
```

---

## Phase 2 — Patcher `libCarPlayHMILib.so.1.0.0` (`1920×720` sans toucher à `ScreenAreas.ini`)

> `ScreenAreas.ini` reste intact afin d'éviter tout effet de bord sur la Navigation HD, les caméras/Visiopark, Android Auto et le navigateur web.
> - `0x032170` : `isOffsetNeeded()` → `false` (supprime les marges latérales de `40 px` sur WHD)
> - `0x03f52c` et `0x043868` : `getVisibleArea(bool)` et `getScreenSize(ScreenStatus)` → `QRect(0, 0, 1919, 719)` (`1920×720`)

```sh
LIB_HMI=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0
chmod u+w "$LIB_HMI" 2>/dev/null || true

patch_bytes "$LIB_HMI" $((0x032170)) 4  '\x00\x70\xa0\x93'
patch_bytes "$LIB_HMI" $((0x03f52c)) 24 '\xcc\xe1\x8d\xe5\x00\x00\xa0\xe3\x00\x10\xa0\xe3\x7f\x27\x00\xe3\xcf\x32\x00\xe3\x0f\x00\x85\xe8'
patch_bytes "$LIB_HMI" $((0x043868)) 24 '\x00\x10\xa0\xe3\x00\x20\xa0\xe3\x7f\x37\x00\xe3\xcf\xc2\x00\xe3\x0e\x10\x80\xe8\x1e\xff\x2f\xe1'

# Vérification SHA-256 post-patch (attendu: e1457407cbdb8200f987b898ac314498b74711547e57c95024409b6186393024)
sha256sum "$LIB_HMI"
```

---

## Phase 3 — Patcher `libCarPlayAL.so.1.0.0` (largeur physique pour WHD)

> - `0x0958b0` (12,3" HD) : `widthPhysical` `183 mm` → `288 mm` (`0x120`) pour hauteur `109 mm`
> - `0x096548` (10,25" HD) : `widthPhysical` `153 mm` → `243 mm` (`0xf3`) pour hauteur `91 mm` (pixels carrés en `1920×720`)

```sh
LIB_AL=/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0
chmod u+w "$LIB_AL" 2>/dev/null || true

patch_bytes "$LIB_AL" $((0x0958b0)) 4 '\x12\x8e\xa0\xe3'
patch_bytes "$LIB_AL" $((0x096548)) 4 '\xf3\x80\xa0\xe3'

chmod 555 "$LIB_AL" 2>/dev/null || true

# Vérification SHA-256 post-patch (attendu: d043f2bdc1bfefccae3e43dc945e4a5ea5e451e003ec62e03b14bb66f22b5e21)
sha256sum "$LIB_AL"
```

---

## Phase 4 — Patcher `libHMIInternalApplication.so.1.0.0` (masquer les bandeaux latéraux pendant CarPlay)

> Patch de `CStatusLineManager::isStatusLineAllowed()` (`0x01de70`, 48 octets) pour retourner `false` sur WHD lorsque `state == OFFBOARD (6)` et `offboardType == CARPLAY (1)`. `showWHDStatusBar()` appelle alors nativement `ScreenManager::requestHide` sur `LWHDStatusBar` et `RWHDStatusBar` (aucune modification QML requise).

```sh
LIB_IA=/usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0
chmod u+w "$LIB_IA" 2>/dev/null || true

patch_bytes "$LIB_IA" $((0x01de70)) 48 '\x24\x40\x95\xe5\x00\x00\x98\xe5\x24\x00\x8d\xe5\x07\x00\x54\xe3\x04\x00\x54\x13\x70\x40\xd5\x05\x04\x00\x00\x0a\x06\x00\x54\xe3\x74\x40\x95\x05\x01\x00\x54\x03\x00\x40\xa0\x03\x01\x40\xa0\x13'

# Vérification SHA-256 post-patch (attendu: f3a63b44bc4aad5bdaa24e8a8f14030d4771e603c9b251e7a3ff69606fbb0a87)
sha256sum "$LIB_IA"
```

---

## Phase 5 — Patcher `libPhoneHMILib.so.1.0.0` (touche physique Téléphone → page principale CarPlay)

> Patch de `HMIAdaptor::sltShowCarPlayMainScreen(bool)` (`0x057b20`, 4 octets : `34609605` → `30609605`) pour appeler `ICarPlayQtService::requestShowCPMainScreen()` au lieu de `requestShowCPPhoneScreen()` lors de l'appui sur la touche physique *Téléphone*.

```sh
LIB_PHONE=/usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0
chmod u+w "$LIB_PHONE" 2>/dev/null || true

patch_bytes "$LIB_PHONE" $((0x057b20)) 4 '\x30\x60\x96\x05'

# Vérification SHA-256 post-patch (attendu: 97d9ab1669c5a998755b7da526dedebc3f0ad0b3e55718bd0b4874b9e4ad9bc7)
sha256sum "$LIB_PHONE"
```

---

## Phase 6 — Synchronisation, remontage `ro` et redémarrage

```sh
sync
mount -o remount,ro / 2>/dev/null || true

# Redémarrage complet recommandé pour recharger les 4 bibliothèques en mémoire
reboot
```

---

## Vérification après redémarrage

Une fois le NAC redémarré et l'iPhone branché :

```sh
# Vérifier que CarPlayApplication et DIPO tournent sans erreur
systemctl status ovip-sys-conn-carplayapplication.service oip-pi-dipo.service

# Vérifier les logs (taille négociée / erreurs éventuelles)
journalctl -u ovip-sys-conn-carplayapplication.service -u oip-pi-dipo.service -n 50 --no-pager
```

Checklist visuelle & tactile :
- [ ] L'interface CarPlay occupe toute la largeur `1920×720` (de bord à bord).
- [ ] Les icônes sont rondes (ratio non déformé).
- [ ] Le tactile répond sur la barre de dock à gauche (`x < 320`) et sur le bord droit (`x > 1600`).
- [ ] L'appui sur la touche physique *Clim* affiche bien l'écran climatisation.
- [ ] L'appui sur la touche physique *Téléphone* (depuis un autre écran NAC) bascule sur la page principale / Dashboard CarPlay au lieu de la page Téléphone.
- [ ] En quittant CarPlay (icône Peugeot), les deux bandeaux latéraux réapparaissent normalement.

---

## Rollback immédiat (retour à l'état d'origine)

À exécuter en SSH en cas de problème ou pour restaurer le comportement usine :

```sh
BACKUP_DIR=/Data/mnt-wt/extended_carplay_backup
LIB_HMI=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0
LIB_AL=/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0
LIB_IA=/usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0
LIB_PHONE=/usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0

mount -o remount,rw /

[ -f "$BACKUP_DIR/libCarPlayHMILib.so.1.0.0" ] && cp -a "$BACKUP_DIR/libCarPlayHMILib.so.1.0.0" "$LIB_HMI"
[ -f "$BACKUP_DIR/libCarPlayAL.so.1.0.0" ] && { chmod u+w "$LIB_AL" 2>/dev/null || true; cp -a "$BACKUP_DIR/libCarPlayAL.so.1.0.0" "$LIB_AL"; }
[ -f "$BACKUP_DIR/libHMIInternalApplication.so.1.0.0" ] && cp -a "$BACKUP_DIR/libHMIInternalApplication.so.1.0.0" "$LIB_IA"
[ -f "$BACKUP_DIR/libPhoneHMILib.so.1.0.0" ] && cp -a "$BACKUP_DIR/libPhoneHMILib.so.1.0.0" "$LIB_PHONE"

sync
mount -o remount,ro / 2>/dev/null || true
sha256sum "$LIB_HMI" "$LIB_AL" "$LIB_IA" "$LIB_PHONE"
reboot
```

---

## Dépannage

- **`mount -o remount,rw /` échoue (read-only / squashfs)** : si votre unité monte `/` en `squashfs`, les modifications de `/usr/...` ne peuvent pas être écrites en place — utilisez un `mount --bind` temporaire depuis `/Data/mnt-wt/extended_carplay_overlay/` pour tester en session avant toute persistance.
- **`patch_bytes` ou octets inattendus en Phase 0** : un ancien patch est peut-être déjà appliqué — exécutez le **Rollback immédiat** (ou `scripts/99_rollback.sh`) avant de réappliquer.
