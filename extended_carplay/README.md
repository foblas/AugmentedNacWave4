# Extended CarPlay — Full-screen CarPlay on NAC Wave4 (Peugeot 10" WHD)

> **English** · [Français](#français)

## English

### Executive summary

**Extended CarPlay** lets **Apple CarPlay fill the whole 10" Wide-HD screen** on a **Continental NAC Wave 4** instead of leaving the two climate sidebars visible on the left and right. You get a wider, more comfortable map and app view while CarPlay is displayed. The physical *Phone* button also opens the **CarPlay main page/dashboard** instead of forcing the phone app.

- **Stability:** the module checks compatibility before installation, keeps a persistent backup of the original state, and includes a complete rollback that restores the original display.
- **Performance:** CarPlay rendering stays native and fluid. No extra software or background service is added.
- **No side effects:** the sidebars are hidden only while CarPlay is active. HD navigation, parking cameras, Android Auto, the browser, and the rest of the system keep their normal behaviour.

![Extended CarPlay screenshot](../screenshots/extended_carplay.jpeg)

### Latest changes

> **Last updated:** 2026-12-16
>
> **Latest changes:** the physical *Phone* button now opens the **CarPlay main page/dashboard** (now playing, map and directions, or the current app) when a CarPlay session is active, instead of forcing the phone app. Installation and rollback now handle all affected parts of the system together.

### What changes in the car

- **Full-screen CarPlay:** the two climate sidebars disappear while CarPlay is shown, so CarPlay uses the entire 1920×720 display. The image keeps correct proportions.
- **Phone button:** with CarPlay active, pressing the physical *Phone* key takes you to the CarPlay home/dashboard instead of the phone app. You can still reach the phone app from CarPlay as usual.
- **Climate controls:** the physical *Climate* button on the piano keys or the Peugeot icon in CarPlay brings you back to the NAC interface whenever you need the climate screen.
- **Everything else unchanged:** HD navigation, parking cameras, Android Auto, the browser, and other functions continue to work normally.
- **Fully reversible:** rollback restores the original screen layout and button behaviour.

### Screenshot

- [screenshots/extended_carplay.jpeg](../screenshots/extended_carplay.jpeg) — full-screen CarPlay on the 10" Wide-HD display.

### Good to know

- **Target firmware:** verified for **`44.07.33.32_NAC-r0`**. Run the compatibility check before installation.
- **10" Wide-HD display:** this module is designed for Peugeot 10" Wide-HD screens where CarPlay normally leaves climate sidebars visible.
- **Reversibility:** all changes can be undone at any time from the backup created during installation.

### Documentation

- [SSH_COMMANDS.md](SSH_COMMANDS.md) — step-by-step installation, testing, and rollback commands (French).
- [ARCHITECTURE.md](ARCHITECTURE.md) — technical analysis for advanced users (French).
- [ICOCKPIT_CLUSTER_VIDEO.md](ICOCKPIT_CLUSTER_VIDEO.md) — notes on the i-Cockpit cluster video behaviour (French).

---

## Français

### Résumé exécutif

**Extended CarPlay** permet à **Apple CarPlay d'occuper tout l'écran 10" Wide-HD** sur un **Continental NAC Wave 4**, au lieu de laisser visibles les deux bandeaux de climatisation à gauche et à droite. Vous gagnez une carte et des applications plus larges et plus confortables pendant l'affichage de CarPlay. Le bouton physique *Téléphone* ouvre également la **page principale / le tableau de bord CarPlay** au lieu de forcer l'application téléphone.

- **Stabilité :** le module vérifie la compatibilité avant l'installation, conserve une sauvegarde persistante de l'état d'origine et inclut un rollback complet qui restaure l'affichage d'origine.
- **Performance :** l'affichage CarPlay reste natif et fluide. Aucun logiciel supplémentaire ni service en arrière-plan n'est ajouté.
- **Absence d'effets de bord :** les bandeaux ne sont masqués que pendant que CarPlay est actif. La navigation HD, les caméras de stationnement, Android Auto, le navigateur et le reste du système conservent leur comportement normal.

![Capture Extended CarPlay](../screenshots/extended_carplay.jpeg)

### Derniers changements

> **Dernière mise à jour :** 16/12/2026
>
> **Derniers changements :** le bouton physique *Téléphone* ouvre désormais la **page principale / le tableau de bord CarPlay** (lecture en cours, carte et directions, ou l'application en cours) lorsqu'une session CarPlay est active, au lieu de forcer l'application téléphone. L'installation et le rollback prennent maintenant en charge ensemble toutes les parties concernées du système.

### Ce qui change dans la voiture

- **CarPlay plein écran :** les deux bandeaux de climatisation disparaissent pendant l'affichage de CarPlay, qui utilise donc tout l'écran 1920×720. L'image conserve des proportions correctes.
- **Bouton Téléphone :** avec CarPlay actif, l'appui sur la touche physique *Téléphone* amène à l'accueil / au tableau de bord CarPlay au lieu de l'application téléphone. L'application téléphone reste accessible depuis CarPlay comme d'habitude.
- **Commandes de climatisation :** la touche physique *Clim* sur les touches piano ou l'icône Peugeot dans CarPlay ramène à l'interface NAC dès que vous avez besoin de l'écran de climatisation.
- **Tout le reste inchangé :** la navigation HD, les caméras de stationnement, Android Auto, le navigateur et les autres fonctions continuent de fonctionner normalement.
- **Entièrement réversible :** le rollback restaure la disposition d'écran et le comportement des boutons d'origine.

### Capture d'écran

- [screenshots/extended_carplay.jpeg](../screenshots/extended_carplay.jpeg) — CarPlay plein écran sur l'écran 10" Wide-HD.

### Bon à savoir

- **Firmware cible :** vérifié pour **`44.07.33.32_NAC-r0`**. Lancez la vérification de compatibilité avant l'installation.
- **Écran 10" Wide-HD :** ce module est prévu pour les écrans Peugeot 10" Wide-HD sur lesquels CarPlay laisse normalement visibles les bandeaux de climatisation.
- **Réversibilité :** toutes les modifications peuvent être annulées à tout moment depuis la sauvegarde créée à l'installation.

### Documentation

- [SSH_COMMANDS.md](SSH_COMMANDS.md) — commandes pas-à-pas d'installation, de test et de rollback (en français).
- [ARCHITECTURE.md](ARCHITECTURE.md) — analyse technique pour utilisateurs avancés (en français).
- [ICOCKPIT_CLUSTER_VIDEO.md](ICOCKPIT_CLUSTER_VIDEO.md) — notes sur le comportement vidéo du combiné i-Cockpit (en français).
