# Guide SSH pas-à-pas — Better Camera (`44.07.33.32_NAC-r0`)

Toutes les étapes se font directement en copier-coller dans le terminal SSH du NAC (aucun `scp`/`sftp` requis).

---

## Phase 0 — Vérification (lecture seule)

Copiez-collez `scripts/00_preflight_check.sh` dans `/tmp/00_preflight_check.sh` puis exécutez :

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

`ovip-parking-aid.service` redémarre immédiatement avec les réglages par défaut (`shader=bicubic`, `rcas=70`, `contrast=50`, `vibrance=55`, `black=12`, `split=0`, `deinterlace=stock`). Enclenchez la caméra puis vérifiez le journal :

```sh
cat /tmp/better_camera.log
```

Vous devez voir :
- Au démarrage : `better_camera loaded (VP1+VP2): ...`
- Sur **VisioPark 1** : `hires: tex ... 512x390 -> 819x624`, `shader ...: s4_lut ... -> sharp`, `shader ...: fade_factor -> Luma CAS+Grade`
- Sur **VisioPark 2** : `viv_map: tex 1 720x480 fmt=0x8fc3`, `vp2 program ... replaced (shader=3 rcas=70 c=50 v=55 b=12 split=0)`
- Désentrelacement IPU : `ipu_init: deinterlace stock=2 (0=off 1=medium 2=low 3=high)` (ou `deinterlace 2 -> <val>` si modifié)

---

## Réglage à chaud (optionnel)

Modifiez `/etc/better_camera.conf` (après `mount -o remount,rw /`) puis redémarrez uniquement `parkaid` :

```sh
systemctl restart ovip-parking-aid.service
```

Paramètres disponibles (détails complets dans [USER_GUIDE.md](USER_GUIDE.md)) :
- `shader=bicubic` (`stock` | `sharp` | `bicubic` / `fast` | `easu`) — **VP1 & VP2**
- `rcas=70` (`0..100`, netteté Luma CAS) — **VP1 & VP2**
- `contrast=50` (`-50..100`, courbe S de contraste) — **VP1 & VP2**
- `vibrance=55` (`-50..100`, saturation intelligente) — **VP1 & VP2**
- `black=12` (`0..30`, point noir / suppression voile laiteux) — **VP1 & VP2**
- `split=0` (`0` ou `1`, comparaison gauche=stock / droite=traité à `x=450 px`) — **VP1 & VP2**
- `deinterlace=stock` (`stock` | `off` | `medium` | `low` | `high`, désentrelacement IPU i.MX6) — **VP1 & VP2**
- `hires=1` / `scale=1.6` (FBO `512×390` → `819×624`) — **VP1**
- `keep_360=1` (maintien vue 360° à l'arrêt) — **VP1**
- `trace=1` (`0` ou `1`, logs `/tmp/better_camera.log`) — **VP1 & VP2**

---

## Phase 3 — Rollback complet (retour à l'origine)

Copiez-collez `scripts/99_rollback.sh` dans `/tmp/99_rollback.sh` puis exécutez :

```sh
sh /tmp/99_rollback.sh
```

Le service `ovip-parking-aid.service` redémarre immédiatement en configuration d'origine, sans reboot nécessaire.
