# Enable Pay-TMC — Permanently re-enable Pay-TMC on NAC Wave4

> **English** · [Français](#français)

## English

### Executive summary

**Enable Pay-TMC** makes **Pay-TMC traffic information** available again on a **Continental NAC Wave 4** after every startup. At stock, the system deliberately disables the traffic data file on boot, so traffic information stays unavailable. This module removes that forced disabling and restores the data so the navigation system can use it normally.

- **Stability:** the change is small and targeted. The module checks compatibility before installation, keeps a backup, and can be fully undone with a rollback.
- **Performance:** nothing extra runs in the background. The traffic service simply loads its normal data as originally intended.
- **No side effects:** navigation, radio, phone, cameras, and other functions are untouched. Only the automatic disabling of traffic data is removed.

### Latest changes

- **2026-12-14 — First release:** adds the module with compatibility check, backup, installation, and rollback procedures, plus installation and technical documentation. Traffic information is now restored at every startup.

### What changes in the car

- **Traffic information is re-enabled** after each start instead of being disabled automatically.
- **Traffic events appear where available:** actual traffic display depends on active FM Pay-TMC transmitters in your country/region and on the priority of the traffic service you use (for example when TomTom HD Traffic is connected).
- **No change to menus or other features:** navigation guidance, radio, phone, cameras, and climate controls behave as usual.
- **Fully reversible:** restoring the backup returns the system to its original behaviour.

### Screenshot

- Dedicated screenshot: none yet — see the shared [screenshots gallery](../screenshots/).

### Good to know

- **Target firmware:** verified for **`44.07.33.32_NAC-r0`**. Run the compatibility check before installation.
- **Reversibility:** all changes can be undone at any time from the backup created during installation.

### Documentation

- [SSH_COMMANDS.md](SSH_COMMANDS.md) — step-by-step installation, testing, and rollback commands (French).
- [ARCHITECTURE.md](ARCHITECTURE.md) — technical analysis for advanced users (French).

---

## Français

### Résumé exécutif

**Enable Pay-TMC** rend de nouveau disponible l'**information trafic Pay-TMC** sur un **Continental NAC Wave 4** après chaque démarrage. En configuration d'origine, le système désactive volontairement le fichier de données trafic au démarrage, ce qui empêche l'information trafic de fonctionner. Ce module supprime cette désactivation forcée et restaure les données pour que le système de navigation les utilise normalement.

- **Stabilité :** la modification est ciblée et de faible ampleur. Le module vérifie la compatibilité avant l'installation, conserve une sauvegarde et peut être entièrement annulé par un rollback.
- **Performance :** rien de supplémentaire ne tourne en arrière-plan. Le service trafic charge simplement ses données normales comme prévu à l'origine.
- **Absence d'effets de bord :** la navigation, la radio, le téléphone, les caméras et les autres fonctions ne sont pas touchés. Seule la désactivation automatique des données trafic est supprimée.

### Derniers changements

- **14/12/2026 — Première version :** ajout du module avec vérification de compatibilité, sauvegarde, installation et rollback, ainsi que la documentation d'installation et technique. L'information trafic est désormais restaurée à chaque démarrage.

### Ce qui change dans la voiture

- **L'information trafic est réactivée** après chaque démarrage au lieu d'être désactivée automatiquement.
- **Les événements trafic s'affichent là où ils sont disponibles :** l'affichage effectif dépend de la présence d'émetteurs Pay-TMC FM actifs dans votre pays/région et de la priorité du service trafic utilisé (par exemple quand TomTom HD Traffic est connecté).
- **Aucun changement de menu ni d'autre fonction :** le guidage, la radio, le téléphone, les caméras et la climatisation fonctionnent comme d'habitude.
- **Entièrement réversible :** restaurer la sauvegarde remet le système dans son comportement d'origine.

### Capture d'écran

- Capture dédiée : aucune pour l'instant — voir la [galerie de captures](../screenshots/) partagée.

### Bon à savoir

- **Firmware cible :** vérifié pour **`44.07.33.32_NAC-r0`**. Lancez la vérification de compatibilité avant l'installation.
- **Réversibilité :** toutes les modifications peuvent être annulées à tout moment depuis la sauvegarde créée à l'installation.

### Documentation

- [SSH_COMMANDS.md](SSH_COMMANDS.md) — commandes pas-à-pas d'installation, de test et de rollback (en français).
- [ARCHITECTURE.md](ARCHITECTURE.md) — analyse technique pour utilisateurs avancés (en français).
