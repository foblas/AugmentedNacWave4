#!/bin/sh
# 02_apply_extended_carplay.sh — Applique les patchs CarPlay Fullscreen 1920x720 (NAC Wave4 44.07.33.32_NAC-r0)
set -eu

BACKUP_DIR=/Data/mnt-wt/extended_carplay_backup
LIB_HMI=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0
LIB_AL=/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0
LIB_IA=/usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0
LIB_PHONE=/usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0

# 1. Vérifier que les sauvegardes existent
for base in libCarPlayHMILib.so.1.0.0 libCarPlayAL.so.1.0.0 libHMIInternalApplication.so.1.0.0 libPhoneHMILib.so.1.0.0; do
    if [ ! -f "$BACKUP_DIR/$base" ]; then
        echo "[ERREUR] Sauvegarde manquante : $BACKUP_DIR/$base — exécutez 01_backup.sh d'abord !"
        exit 1
    fi
done

# 2. Vérifier les octets originaux avant patch
[ "$(dd if="$LIB_HMI" bs=1 skip=$((0x032170)) count=4  2>/dev/null | hexdump -ve '1/1 "%02x"')" = "0170a093" ] || { echo "[ERREUR] LIB_HMI 0x032170 inattendu (faites 99_rollback.sh d'abord)"; exit 1; }
[ "$(dd if="$LIB_HMI" bs=1 skip=$((0x03f52c)) count=24 2>/dev/null | hexdump -ve '1/1 "%02x"')" = "0120a01308109ce50220a0030500a0e1cce18de58158ffeb" ] || { echo "[ERREUR] LIB_HMI 0x03f52c inattendu (faites 99_rollback.sh d'abord)"; exit 1; }
[ "$(dd if="$LIB_HMI" bs=1 skip=$((0x043868)) count=24 2>/dev/null | hexdump -ve '1/1 "%02x"')" = "f04f2de981df4de2ec6b9fe5137e8de2e83b9fe560808de2" ] || { echo "[ERREUR] LIB_HMI 0x043868 inattendu (faites 99_rollback.sh d'abord)"; exit 1; }
[ "$(dd if="$LIB_AL"  bs=1 skip=$((0x0958b0)) count=4  2>/dev/null | hexdump -ve '1/1 "%02x"')" = "b780a0e3" ] || { echo "[ERREUR] LIB_AL 0x0958b0 inattendu (faites 99_rollback.sh d'abord)"; exit 1; }
[ "$(dd if="$LIB_AL"  bs=1 skip=$((0x096548)) count=4  2>/dev/null | hexdump -ve '1/1 "%02x"')" = "9980a0e3" ] || { echo "[ERREUR] LIB_AL 0x096548 inattendu (faites 99_rollback.sh d'abord)"; exit 1; }
[ "$(dd if="$LIB_IA"  bs=1 skip=$((0x01de70)) count=48 2>/dev/null | hexdump -ve '1/1 "%02x"')" = "000052e3000098e524008de50600001a244095e5060054e37100000a070054e3040054137040d5050000000a0140a0e3" ] || { echo "[ERREUR] LIB_IA 0x01de70 inattendu (faites 99_rollback.sh d'abord)"; exit 1; }
[ "$(dd if="$LIB_PHONE" bs=1 skip=$((0x057b20)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"')" = "34609605" ] || { echo "[ERREUR] LIB_PHONE 0x057b20 inattendu (faites 99_rollback.sh d'abord)"; exit 1; }

# 3. Remontage RW de /
mount -o remount,rw /

# Helper atomique compatible BusyBox v1.21.1 (où dd ne supporte pas conv=notrunc)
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

# 4. Patch libCarPlayHMILib.so.1.0.0 :
#    - isOffsetNeeded() -> false (supprime les marges de 40 px à gauche et 40 px à droite sur WHD)
#    - getVisibleArea(bool) et getScreenSize(ScreenStatus) -> QRect(0, 0, 1919, 719) (1920x720)
chmod u+w "$LIB_HMI" 2>/dev/null || true
patch_bytes "$LIB_HMI" $((0x032170)) 4  '\x00\x70\xa0\x93'
patch_bytes "$LIB_HMI" $((0x03f52c)) 24 '\xcc\xe1\x8d\xe5\x00\x00\xa0\xe3\x00\x10\xa0\xe3\x7f\x27\x00\xe3\xcf\x32\x00\xe3\x0f\x00\x85\xe8'
patch_bytes "$LIB_HMI" $((0x043868)) 24 '\x00\x10\xa0\xe3\x00\x20\xa0\xe3\x7f\x37\x00\xe3\xcf\xc2\x00\xe3\x0e\x10\x80\xe8\x1e\xff\x2f\xe1'

# 5. Patch libCarPlayAL.so.1.0.0 :
#    - 12.3" HD (0x0958b0) : widthPhysical 183 mm -> 288 mm (0x120) pour hauteur 109 mm
#    - 10.25" HD (0x096548) : widthPhysical 153 mm -> 243 mm (0xf3) pour hauteur 91 mm (ratio 2.670 = pixels carrés)
chmod u+w "$LIB_AL" 2>/dev/null || true
patch_bytes "$LIB_AL" $((0x0958b0)) 4 '\x12\x8e\xa0\xe3'
patch_bytes "$LIB_AL" $((0x096548)) 4 '\xf3\x80\xa0\xe3'
chmod 555 "$LIB_AL" 2>/dev/null || true

# 6. Patch libHMIInternalApplication.so.1.0.0 :
#    - CStatusLineManager::isStatusLineAllowed() : retourne false sur WHD lorsque state==OFFBOARD (6) && offboardType==CARPLAY (1),
#      ce qui fait appeler nativement ScreenManager::requestHide(LWHDStatusBar) et requestHide(RWHDStatusBar) dans showWHDStatusBar().
chmod u+w "$LIB_IA" 2>/dev/null || true
patch_bytes "$LIB_IA" $((0x01de70)) 48 '\x24\x40\x95\xe5\x00\x00\x98\xe5\x24\x00\x8d\xe5\x07\x00\x54\xe3\x04\x00\x54\x13\x70\x40\xd5\x05\x04\x00\x00\x0a\x06\x00\x54\xe3\x74\x40\x95\x05\x01\x00\x54\x03\x00\x40\xa0\x03\x01\x40\xa0\x13'

# 7. Patch libPhoneHMILib.so.1.0.0 :
#    - HMIAdaptor::sltShowCarPlayMainScreen(bool) (0x057b20) : ldreq r6, [r6, #0x34] -> ldreq r6, [r6, #0x30]
#      La touche physique Téléphone appelle requestShowCPMainScreen() au lieu de requestShowCPPhoneScreen().
chmod u+w "$LIB_PHONE" 2>/dev/null || true
patch_bytes "$LIB_PHONE" $((0x057b20)) 4 '\x30\x60\x96\x05'

# 8. Sync & remontage RO
sync
mount -o remount,ro / 2>/dev/null || true

echo "=== Patchs appliqués avec succès ==="
sha256sum "$LIB_HMI" "$LIB_AL" "$LIB_IA" "$LIB_PHONE"
echo "Attendus :"
echo "  e1457407cbdb8200f987b898ac314498b74711547e57c95024409b6186393024  $LIB_HMI"
echo "  d043f2bdc1bfefccae3e43dc945e4a5ea5e451e003ec62e03b14bb66f22b5e21  $LIB_AL"
echo "  f3a63b44bc4aad5bdaa24e8a8f14030d4771e603c9b251e7a3ff69606fbb0a87  $LIB_IA"
echo "  97d9ab1669c5a998755b7da526dedebc3f0ad0b3e55718bd0b4874b9e4ad9bc7  $LIB_PHONE"
echo "Exécutez 'reboot' pour activer Extended CarPlay."
