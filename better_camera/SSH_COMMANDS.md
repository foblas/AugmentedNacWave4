# Guide SSH pas-à-pas — Better Camera (`44.07.33.32_NAC-r0`)

Toutes les étapes se font directement en copier-coller dans le terminal SSH du NAC (aucun `scp`/`sftp` requis).

---

## Phase 0 — Vérification (lecture seule)

Copiez-collez le contenu de `scripts/00_preflight_check.sh` dans `/tmp/00_preflight_check.sh` puis exécutez :

```sh
sh /tmp/00_preflight_check.sh
```

Vérifiez que le script affiche `PREFLIGHT OK`.

---

## Phase 1 — Sauvegarde

Copiez-collez `scripts/01_backup.sh` dans `/tmp/01_backup.sh` puis exécutez :

```sh
sh /tmp/01_backup.sh
```

---

## Phase 2 — Installation et test à chaud (sans reboot)

Copiez-collez `scripts/02_apply_better_camera.sh` dans `/tmp/02_apply_better_camera.sh` puis exécutez :

```sh
sh /tmp/02_apply_better_camera.sh
```

`ovip-parking-aid.service` redémarre immédiatement. Enclenchez la marche arrière puis vérifiez le journal :

```sh
cat /tmp/better_camera.log
```

Vous devez voir :
- Au démarrage : `better_camera loaded (VP1+VP2): ...`
- Sur **VisioPark 1** : `hires: tex ... 512x390 -> 819x624`, `shader ...: s4_lut ... -> sharp`, `shader ...: fade_factor -> Luma CAS`
- Sur **VisioPark 2** : `viv_map: tex ...`, `vp2 program ... replaced with Luma CAS` (ou `vp2 binary frag shader ...`)

---

## Réglage à chaud (optionnel)

Modifiez `/etc/better_camera.conf` (après `mount -o remount,rw /`) puis redémarrez uniquement `parkaid` :

```sh
systemctl restart ovip-parking-aid.service
```

Paramètres disponibles :
- `hires=1` (`0` pour revenir au FBO `512×390` sur VP1)
- `shader=sharp` (`stock` pour désactiver le sharpen dans `s4_lut` sur VP1)
- `rcas=35` (`0` à `100` pour ajuster l'intensité du Luma CAS sur VP1 et VP2)
- `keep_360=1` (`0` pour restaurer l'effacement à l'arrêt de la vue 360° sur VP1)

---

## Phase 3 — Rollback complet (retour à l'origine)

Copiez-collez `scripts/99_rollback.sh` dans `/tmp/99_rollback.sh` puis exécutez :

```sh
sh /tmp/99_rollback.sh
```

Le service `ovip-parking-aid.service` redémarre immédiatement en configuration d'origine, sans reboot nécessaire.
