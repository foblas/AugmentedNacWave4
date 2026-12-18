# Better Camera — Enhanced VisioPark 1 & VisioPark 2

> **English** · [Français](#français)

## English

### Executive summary

**Better Camera** makes the **VisioPark 1 and VisioPark 2** reversing/parking cameras on a **Continental NAC Wave 4** look sharper, cleaner, and smoother. The improvement is visible directly on the camera screen: clearer outlines, smoother curves and guide lines, better contrast and colours, cleaner motion, and a higher-resolution view on VisioPark 1 while keeping the 360° view at standstill.

- **Stability:** the factory system is left in place. The module checks compatibility before installation, keeps a backup, and can be removed cleanly to restore the original camera image — without restarting the whole system.
- **Performance:** the default mode is the new fast high-quality mode. It gives smooth lines while using **much less graphics power** than the previous enhanced mode, so the camera stays fluid. Turning sharpening off also avoids unnecessary work on VisioPark 2.
- **No side effects:** the factory menus, climate sidebars, parking sensors, and other driving functions stay untouched. You can use Better Camera alongside the CarPlay improvements without conflict.

![Better Camera examples](examples/vp2_split_preview.png)

### Latest changes

- **2026-12-16:**
  - New **fast high-quality camera mode** becomes the default: smoother curves and guide lines with **2× to 3× less graphics work** than the previous enhanced mode, for better fluidity.
  - VisioPark 2 image processing is optimised when sharpening is off.
  - All image modes and the **deinterlacing** option are now clearly documented so you can adjust the picture to your taste.
- **2026-12-15:** first release of the module and addition of deinterlacing control.

### What you can adjust in the car

- **Picture mode:** fast high-quality, sharp, detail-focused, or original factory rendering.
- **Sharpness:** adaptive sharpening, or off if you prefer a softer image.
- **Contrast, vibrance, and black level:** fine-tune the image to your taste.
- **Deinterlacing:** several levels to clean up moving lines and comb artifacts.
- **Side-by-side comparison:** display the original and enhanced images together to see the difference live.
- **VisioPark 1:** higher-resolution view and 360° view kept active at standstill.
- **VisioPark 2:** improved rendering of the external camera feed.

### Screenshot

- Dedicated screenshot: none in the shared folder yet — see the [screenshots gallery](../screenshots/) and the visual comparison boards in [`examples/`](examples/):
  - [vp1_comparison_grid.png](examples/vp1_comparison_grid.png)
  - [vp2_comparison_grid.png](examples/vp2_comparison_grid.png)
  - [vp2_grading_comparison.png](examples/vp2_grading_comparison.png)
  - [vp2_split_preview.png](examples/vp2_split_preview.png)

### Good to know

- **Target firmware:** verified for **`44.07.33.32_NAC-r0`**. Run the compatibility check before installation.
- **Compatibility with other camera tools:** this module is designed for VisioPark 1/2 parking camera systems. It is independent of single-camera tools.
- **Reversibility:** no original system file is overwritten. The rollback restores the original camera rendering immediately, without a full restart.

### Documentation

- [USER_GUIDE.md](USER_GUIDE.md) — full guide to every picture setting and recommended profiles (French).
- [SSH_COMMANDS.md](SSH_COMMANDS.md) — step-by-step installation, live tuning, and rollback commands (French).
- [ARCHITECTURE.md](ARCHITECTURE.md) — technical analysis for advanced users (French).

---

## Français

### Résumé exécutif

**Better Camera** rend les caméras de recul/stationnement **VisioPark 1 et VisioPark 2** d'un **Continental NAC Wave 4** plus nettes, plus propres et plus fluides. L'amélioration se voit directement sur l'écran caméra : contours plus nets, courbes et lignes de guidage plus lisses, meilleur contraste et meilleures couleurs, mouvement plus propre, et une image en meilleure résolution sur VisioPark 1 tout en conservant la vue 360° à l'arrêt.

- **Stabilité :** le système d'origine est conservé. Le module vérifie la compatibilité avant l'installation, garde une sauvegarde et peut être retiré proprement pour restaurer l'image caméra d'origine — sans redémarrer tout le système.
- **Performance :** le mode par défaut est le nouveau mode rapide de haute qualité. Il offre des lignes lisses tout en consommant **bien moins de ressources graphiques** que le mode amélioré précédent, ce qui garde la caméra fluide. Désactiver la netteté évite aussi un travail inutile sur VisioPark 2.
- **Absence d'effets de bord :** les menus d'origine, les bandeaux de climatisation, les radars de stationnement et les autres fonctions de conduite restent intacts. Better Camera peut être utilisé avec les améliorations CarPlay sans conflit.

![Exemples Better Camera](examples/vp2_split_preview.png)

### Derniers changements

- **16/12/2026 :**
  - Le nouveau **mode caméra rapide de haute qualité** devient le mode par défaut : courbes et lignes de guidage plus lisses avec **2× à 3× moins de travail graphique** que le mode amélioré précédent, pour une meilleure fluidité.
  - Le traitement d'image VisioPark 2 est optimisé lorsque la netteté est désactivée.
  - Tous les modes d'image et l'option de **désentrelacement** sont désormais clairement documentés pour ajuster l'image à votre goût.
- **15/12/2026 :** première version du module et ajout du contrôle du désentrelacement.

### Ce que vous pouvez régler dans la voiture

- **Mode d'image :** rapide haute qualité, net, orienté détails, ou rendu d'origine.
- **Netteté :** netteté adaptative, ou désactivée si vous préférez une image plus douce.
- **Contraste, vibrance et niveau de noir :** réglage fin de l'image selon vos préférences.
- **Désentrelacement :** plusieurs niveaux pour nettoyer les lignes en mouvement et les artefacts de peigne.
- **Comparaison côte à côte :** affiche l'image d'origine et l'image améliorée ensemble pour voir la différence en direct.
- **VisioPark 1 :** vue en meilleure résolution et vue 360° maintenue active à l'arrêt.
- **VisioPark 2 :** meilleur rendu du flux de la caméra externe.

### Capture d'écran

- Capture dédiée : aucune dans le dossier partagé pour l'instant — voir la [galerie de captures](../screenshots/) et les planches comparatives dans [`examples/`](examples/) :
  - [vp1_comparison_grid.png](examples/vp1_comparison_grid.png)
  - [vp2_comparison_grid.png](examples/vp2_comparison_grid.png)
  - [vp2_grading_comparison.png](examples/vp2_grading_comparison.png)
  - [vp2_split_preview.png](examples/vp2_split_preview.png)

### Bon à savoir

- **Firmware cible :** vérifié pour **`44.07.33.32_NAC-r0`**. Lancez la vérification de compatibilité avant l'installation.
- **Compatibilité avec les autres outils caméra :** ce module est prévu pour les systèmes de caméra de stationnement VisioPark 1/2. Il est indépendant des outils pour caméra simple.
- **Réversibilité :** aucun fichier système d'origine n'est écrasé. Le rollback restaure immédiatement le rendu caméra d'origine, sans redémarrage complet.

### Documentation

- [USER_GUIDE.md](USER_GUIDE.md) — guide complet de chaque réglage d'image et des profils recommandés (en français).
- [SSH_COMMANDS.md](SSH_COMMANDS.md) — commandes pas-à-pas d'installation, de réglage à chaud et de rollback (en français).
- [ARCHITECTURE.md](ARCHITECTURE.md) — analyse technique pour utilisateurs avancés (en français).
