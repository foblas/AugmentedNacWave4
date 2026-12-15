# Guide Utilisateur — Better Camera (`/etc/better_camera.conf`)

Ce guide détaille les paramètres de `/etc/better_camera.conf`, indique clairement **ce qui agit sur VisioPark 1, sur VisioPark 2 ou sur les deux**, et explique les différents filtres (`easu`, `sharp`, `rcas`).

---

## 1. Matrice d'impact des paramètres (VP1 vs VP2)

| Paramètre | Valeurs | Défaut | VisioPark 1 (`libVP1`) | VisioPark 2 (`libVP2`) | Rôle |
|---|---|---|---|---|---|
| **`shader`** | `stock` \| `sharp` \| `easu` | `easu` | **Actif** (passe `s4_lut`) | **Actif** (shader `libVP2`) | Algorithme principal d'échantillonnage / netteté (voir §2). |
| **`rcas`** | `0` .. `100` | `70` | **Actif** (passe `fade_factor`) | **Actif** (shader `libVP2`) | Intensité du **Luma CAS / RCAS** (contraste adaptatif sur la luminance). Cumulable avec `shader`. |
| **`contrast`** | `-50` .. `100` | `50` | **Actif** | **Actif** | Courbe S douce de contraste (supprime l'aspect plat du signal analogique). |
| **`vibrance`** | `-50` .. `100` | `55` | **Actif** | **Actif** | Rehausse les couleurs ternes sans sur-saturer les couleurs déjà vives. |
| **`black`** | `0` .. `30` | `12` | **Actif** | **Actif** | Ajuste le point noir (`12` = retire le voile laiteux sans boucher les zones sombres la nuit). |
| **`split`** | `0` ou `1` | `0` | **Actif** | **Actif** | Mode comparaison en direct : barre jaune centrée sur la vue principale (`x = 450 px`), gauche = stock, droite = traité. |
| **`hires`** | `0` ou `1` | `1` | **Actif** (`512×390` → `819×624`) | *Sans effet* (pas de FBO `512×390` sur VP2) | Supprime la perte de résolution du FBO intermédiaire sur VP1. |
| **`scale`** | `1.0` .. `3.0` | `1.6` | **Actif** (`×1.6` = écran 10" WHD) | *Sans effet* | Facteur multiplicateur du FBO `hires` sur VP1. |
| **`keep_360`** | `0` ou `1` | `1` | **Actif** (`eng_VPSM_Step`) | **Impossible depuis le NAC** | Empêche la disparition par timeout de la vue 360° à l'arrêt. Sur VP2, ce timeout est géré dans le **boîtier externe VisioPark 2**, pas dans le NAC. |
| **`trace`** | `0` ou `1` | `1` | **Actif** | **Actif** | Écrit les logs dans `/tmp/better_camera.log` (`0` pour désactiver en usage quotidien). |

---

## 2. Différence entre `stock`, `sharp`, `easu` et `rcas`

- **`shader=stock`** : filtrage bilinéaire d'origine (doux, sans renforcement).
- **`shader=sharp`** : filtre **Unsharp Mask borné** (*clamped unsharp* sur 5 pixels voisins). Renforce directement les micro-détails et les textures (bitume, lignes, trottoirs) tout en bloquant les halos blancs/noirs artificiels.
- **`shader=easu`** : **Edge-Adaptive Spatial Upsampling** (inspiré d'AMD FSR 1.0, sur 12 pixels voisins). Analyse localement la direction des contours (horizontaux / verticaux) pour agrandir l'image en gardant des bords lisses et propres, avec moins d'effet d'escalier que `sharp`.
- **`rcas=0..100`** : **Robust Contrast-Adaptive Sharpening** (Luma CAS). Agit uniquement sur la luminance en adaptant automatiquement la force selon le contraste local (renforce les zones molles sans saturer les zones déjà très contrastées).
  - `rcas=0` : désactivé
  - `rcas=35..50` : renforcement modéré
  - `rcas=75..100` : renforcement marqué (recommandé pour tester sur VisioPark 2)

---

## 3. Profils recommandés

### Pour VisioPark 2 (caméra avant + arrière, `libVP2.so`)
- **Test netteté + contours propres (recommandé)** :
  ```ini
  shader=easu
  rcas=80
  trace=1
  ```
- **Test netteté maximale** :
  ```ini
  shader=sharp
  rcas=90
  trace=1
  ```
- **Comparaison rapide avec l'origine** : `shader=stock` et `rcas=0`.

### Pour VisioPark 1 (caméra arrière seule, `libVP1.so`)
- **Équilibré** : `hires=1`, `scale=1.6`, `shader=sharp`, `rcas=40`, `keep_360=1`
- **Piqué maximal** : `hires=1`, `scale=1.6`, `shader=sharp`, `rcas=75`, `keep_360=1`

---

## 4. Appliquer un nouveau réglage à chaud (sans reboot)

```sh
mount -o remount,rw /
cat > /etc/better_camera.conf <<'EOF'
hires=1
scale=1.6
shader=easu
rcas=80
keep_360=1
trace=1
EOF
sync
mount -o remount,ro /
rm -f /tmp/better_camera.log
systemctl restart ovip-parking-aid.service
```

Activez ensuite la caméra puis vérifiez dans le log :
```sh
cat /tmp/better_camera.log
```
Sur VisioPark 2, vous devez voir `viv_map: tex 1 720x480 fmt=0x8fc3` (flux NTSC UYVY confirmé) et `vp2 program ... replaced (shader=2 rcas=80 ...)` (ou `vp2 binary frag shader ...`).

Des planches comparatives visuelles sont disponibles dans [examples/vp2_comparison_grid.png](examples/vp2_comparison_grid.png) et [examples/vp1_comparison_grid.png](examples/vp1_comparison_grid.png).
