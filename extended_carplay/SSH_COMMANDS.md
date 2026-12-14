# Guide SSH — Activation CarPlay Plein Écran (`1920×720`) sur NAC Wave4

Toutes les commandes ci-dessous sont **100 % autonomes** : elles s'exécutent par simple copier-coller dans votre terminal SSH web, **sans aucun transfert de fichier (`scp`/`sftp`) requis**, et n'utilisent que des utilitaires présents dans le firmware (`dd`, `hexdump`, `sha256sum`, `sed`, `awk`, `printf`, `mount`, `systemctl`).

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
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/LWHDScreenUILogicZ5.qml \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/RWHDScreenUILogicZ5.qml

echo "=== 4. Vérification des octets ARM avant patch ==="
printf "HMILib 0x03f52c (attendu 0120a01308109ce50220a0030500a0e1cce18de58158ffeb): "
dd if=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 bs=1 skip=$((0x03f52c)) count=24 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
printf "HMILib 0x043868 (attendu f04f2de981df4de2ec6b9fe5137e8de2e83b9fe560808de2): "
dd if=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 bs=1 skip=$((0x043868)) count=24 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
printf "CarPlayAL 0x0958b0 (attendu b780a0e3): "
dd if=/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 bs=1 skip=$((0x0958b0)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
```

**Valeurs attendues :**
- `ScreenAreas.ini` : `921bcf5eb653b0c239ccefa9ca2998487bea262ecb106c15538fbfd9ba9247d1` (non modifié)
- `libCarPlayHMILib.so.1.0.0` : `6841e16cdba3536285cbc9f2ebaaed29dffe1567aa2b7b9b72217464b6288245`
- `libCarPlayAL.so.1.0.0` : `d413022b0a324ac14c890c90892cc3ba246786a1d2e7e36a366f03d4d7c18377`
- `LWHDScreenUILogicZ5.qml` : `669a764529f436b50df3781cd0d5c16f4039f51d4c22abddea5b4ad735815983`
- `RWHDScreenUILogicZ5.qml` : `f9a928324eb9e3fc6789368c9d5a00f0ff67a7f855d06fe6a82ba6431ddb52e5`
- Octets ARM : `0120a013...`, `f04f2de9...`, `b780a0e3`.

---

## Phase 1 — Remontage en écriture & Sauvegarde persistante

```sh
mount -o remount,rw /
mount -o remount,rw /mnt/mmc_ovip

BACKUP_DIR=/Data/mnt-wt/extended_carplay_backup
mkdir -p "$BACKUP_DIR"

# Ne pas écraser une sauvegarde déjà existante
for f in \
  /usr/share/ovip/ScreenManager/ScreenAreas.ini \
  /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 \
  /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/LWHDScreenUILogicZ5.qml \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/RWHDScreenUILogicZ5.qml
do
  base=$(basename "$f")
  [ -f "$BACKUP_DIR/$base" ] || cp -a "$f" "$BACKUP_DIR/$base"
done

sync
ls -la "$BACKUP_DIR"
```

---

## Phase 2 — Patcher `libCarPlayHMILib.so.1.0.0` (`1920×720` sans toucher à `ScreenAreas.ini`)

> `ScreenAreas.ini` reste intact afin d'éviter tout effet de bord sur la Navigation HD, les caméras/Visiopark, Android Auto et le navigateur web.

```sh
LIB_HMI=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0

printf '\xcc\xe1\x8d\xe5\x00\x00\xa0\xe3\x00\x10\xa0\xe3\x7f\x27\x00\xe3\xcf\x32\x00\xe3\x0f\x00\x85\xe8' | \
  dd of="$LIB_HMI" bs=1 seek=$((0x03f52c)) conv=notrunc

printf '\x00\x10\xa0\xe3\x00\x20\xa0\xe3\x7f\x37\x00\xe3\xcf\xc2\x00\xe3\x0e\x10\x80\xe8\x1e\xff\x2f\xe1' | \
  dd of="$LIB_HMI" bs=1 seek=$((0x043868)) conv=notrunc

# Vérification SHA-256 post-patch (attendu: f6600d9f79879908c832379dc675058501f1dca0ba4dfd8893bbeae39acab66f)
sha256sum "$LIB_HMI"
```

---

## Phase 3 — Patcher `libCarPlayAL.so.1.0.0` (largeur physique `288 mm` pour WHD)

```sh
LIB_AL=/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0

printf '\x12\x8e\xa0\xe3' | dd of="$LIB_AL" bs=1 seek=$((0x0958b0)) conv=notrunc

# Vérification des octets (attendu: 128ea0e3) et SHA-256 (attendu: fda5531c483f7af4883337d0cd482370531a734d3d7c94b8450a6cfc4aabd1c1)
dd if="$LIB_AL" bs=1 skip=$((0x0958b0)) count=4 2>/dev/null | hexdump -ve '1/1 "%02x"'; echo
sha256sum "$LIB_AL"
```

---

## Phase 4 — Masquer les bandeaux latéraux `Z5` quand CarPlay est actif

Ajoute un bloc `Connections` sur `screenManager` dans `LWHDScreenUILogicZ5.qml` et `RWHDScreenUILogicZ5.qml`, filtré sur CarPlay (`carouselHandler.isCarPlayConnected && carouselHandler.getCurrentApp() === EnumQML.CA_INTERNET`) :

```sh
Z5_DIR=/mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar

if ! grep -q "onSgnFocusLost" "$Z5_DIR/LWHDScreenUILogicZ5.qml"; then
  awk '/id: idLWHDScreenUILogicZ5/ {
    print;
    print "    Connections {";
    print "        target: screenManager";
    print "        onSgnFocusGained: idLWHDScreenUILogicZ5.visible = true";
    print "        onSgnFocusLost: {";
    print "            if (carouselHandler.isCarPlayConnected && carouselHandler.getCurrentApp() === EnumQML.CA_INTERNET) {";
    print "                idLWHDScreenUILogicZ5.visible = false";
    print "            }";
    print "        }";
    print "    }";
    next
  } { print }' "$Z5_DIR/LWHDScreenUILogicZ5.qml" > /tmp/LWHD.qml && \
  cp /tmp/LWHD.qml "$Z5_DIR/LWHDScreenUILogicZ5.qml" && rm -f /tmp/LWHD.qml
fi

if ! grep -q "onSgnFocusLost" "$Z5_DIR/RWHDScreenUILogicZ5.qml"; then
  awk '/id: idRWHDScreenUILogicZ5/ {
    print;
    print "    Connections {";
    print "        target: screenManager";
    print "        onSgnFocusGained: idRWHDScreenUILogicZ5.visible = true";
    print "        onSgnFocusLost: {";
    print "            if (carouselHandler.isCarPlayConnected && carouselHandler.getCurrentApp() === EnumQML.CA_INTERNET) {";
    print "                idRWHDScreenUILogicZ5.visible = false";
    print "            }";
    print "        }";
    print "    }";
    next
  } { print }' "$Z5_DIR/RWHDScreenUILogicZ5.qml" > /tmp/RWHD.qml && \
  cp /tmp/RWHD.qml "$Z5_DIR/RWHDScreenUILogicZ5.qml" && rm -f /tmp/RWHD.qml
fi

# Vérification rapide des 25 premières lignes
head -n 25 "$Z5_DIR/LWHDScreenUILogicZ5.qml"
head -n 25 "$Z5_DIR/RWHDScreenUILogicZ5.qml"
```

> **Note** : Si après test les bandeaux latéraux restent visibles en mode CarPlay (cas où `HMIInternalApplication` ne perd pas le focus `screenManager` sur les surfaces WHD), vérifiez les logs (`journalctl`) et utilisez l'alternative dans la section Dépannage ci-dessous.

---

## Phase 5 — Synchronisation, remontage `ro` et redémarrage

```sh
sync
mount -o remount,ro /mnt/mmc_ovip
mount -o remount,ro /

# Redémarrage complet recommandé pour recharger ScreenAreas.ini,
# libCarPlayHMILib.so, libCarPlayAL.so et les QML Z5 en mémoire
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
- [ ] En quittant CarPlay (icône Peugeot), les deux bandeaux latéraux réapparaissent normalement.

---

## Rollback immédiat (retour à l'état d'origine)

À exécuter en SSH en cas de problème ou pour restaurer le comportement usine :

```sh
mount -o remount,rw /
mount -o remount,rw /mnt/mmc_ovip

BACKUP_DIR=/Data/mnt-wt/extended_carplay_backup
cp -a "$BACKUP_DIR/ScreenAreas.ini" /usr/share/ovip/ScreenManager/ScreenAreas.ini
cp -a "$BACKUP_DIR/libCarPlayHMILib.so.1.0.0" /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0
cp -a "$BACKUP_DIR/libCarPlayAL.so.1.0.0" /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0
cp -a "$BACKUP_DIR/LWHDScreenUILogicZ5.qml" /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/LWHDScreenUILogicZ5.qml
cp -a "$BACKUP_DIR/RWHDScreenUILogicZ5.qml" /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/RWHDScreenUILogicZ5.qml

sync
mount -o remount,ro /mnt/mmc_ovip
mount -o remount,ro /
reboot
```

---

## Dépannage

- **`mount -o remount,rw /` échoue (read-only / squashfs)** : si votre unité monte `/` en `squashfs`, les modifications de `/usr/...` ne peuvent pas être écrites en place — utilisez un `mount --bind` temporaire depuis `/Data/mnt-wt/extended_carplay_overlay/` pour tester en session avant toute persistance.
- **CarPlay est bien en `1920×720` mais les bandeaux latéraux restent visibles par-dessus** : cela signifie que `LWHDScreenUILogicZ5` / `RWHDScreenUILogicZ5` ne reçoivent pas `onSgnFocusLost` sur WHD. Dans ce cas, vérifiez sur quel signal `HMIInternalApplication` masque les bandeaux (ex. lors de la caméra de recul `ZoneBlack` ou `CStatusLineManager::isStatusLineAllowed()`) via les traces DLT, ou masquez temporairement les 2 items pour confirmer le rendu plein écran.
