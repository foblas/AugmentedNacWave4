# New Radio Icons — French radio station logos for NAC Wave 4

> **English** · [Français](#français)

## English

### Executive summary

**New Radio Icons** gives your **Continental NAC Wave 4** **587 French radio station logos** for the radio screen. They cover the **94 stock French stations** plus many additional **DAB+ and FM stations**, including Lovely, Voltage, Antinéa Radio, France Maghreb 2, Radio Pitchoun, Radio Bonheur, FG Chic, Maxximum, Radio Monaco, Radio J, and more. Each station has a PNG and a TGA version in the exact size the radio screen already uses.

- **Stability:** logos are static image files copied to the radio logo folder. The original logos are backed up persistently, and rollback is a simple copy-back followed by a restart.
- **Performance:** no code runs on the NAC. Images use the exact size and format the radio interface already expects, so there is no extra decoding cost or slowdown.
- **No side effects:** only the station logo images for France are replaced. Radio reception, sound, navigation, phone, and cameras are untouched.

![New radio icons screenshot](../screenshots/new_radio_icons.jpeg)

### Latest changes

- **2026-12-18 — DAB+ corrections:** adds MTI (`F83A`) and Radio Mega (`F8A8`) for Valence/Montélimar, updates Virgin Radio and Tsugi Radio logos, and fixes several incorrect station logo mappings.
- **2026-12-14 — First release:** adds 587 French radio logo pairs (94 stock stations plus many additional DAB+/FM stations), a browser preview, and a step-by-step installation guide.

### What you get

- **Final logos** ready to copy to the NAC, in PNG and TGA formats.
- **Browser preview** to check the logos before installing.
- **Step-by-step deployment guide** for transferring the files and installing them safely.
- **Verification tools** to check that every logo is present and valid.

### Screenshot

- [screenshots/new_radio_icons.jpeg](../screenshots/new_radio_icons.jpeg) — new radio logos displayed on the NAC radio screen (example: DAB Voltage).

### What changes in the car

- **More stations show their real logo** on the radio screen instead of a generic placeholder or missing image, in both FM and DAB+.
- **No menu changes:** the radio interface, presets, station list, and sound stay exactly as before.
- **Fully reversible:** restoring the backup and restarting the NAC brings back the original logos.

### Good to know

- **Target:** NAC Wave 4. The radio logo storage is read-only by default, so the guide uses a simple two-step procedure: transfer the logos to a temporary folder, then install them from the system terminal.
- **Reversibility:** original logos are saved during installation and can be restored at any time.

### Documentation

- [GUIDE_SFTP.md](GUIDE_SFTP.md) — complete deployment and rollback guide (French).
- [preview.html](preview.html) — browser preview of all logos.

---

## Français

### Résumé exécutif

**New Radio Icons** fournit à votre **Continental NAC Wave 4** **587 logos de radios françaises** pour l'écran radio. Ils couvrent les **94 stations françaises d'origine** ainsi que de nombreuses **stations DAB+ et FM supplémentaires**, dont Lovely, Voltage, Antinéa Radio, France Maghreb 2, Radio Pitchoun, Radio Bonheur, FG Chic, Maxximum, Radio Monaco, Radio J, etc. Chaque station dispose d'une version PNG et d'une version TGA exactement au format déjà utilisé par l'écran radio.

- **Stabilité :** les logos sont des fichiers image statiques copiés dans le dossier des logos radio. Les logos d'origine sont sauvegardés de façon persistante, et le rollback consiste simplement à les recopier puis à redémarrer.
- **Performance :** aucun code ne s'exécute sur le NAC. Les images ont exactement la taille et le format déjà attendus par l'interface radio, donc aucun coût de décodage supplémentaire ni ralentissement.
- **Absence d'effets de bord :** seules les images des logos des stations françaises sont remplacées. La réception radio, le son, la navigation, le téléphone et les caméras ne sont pas touchés.

![Capture nouveaux logos radio](../screenshots/new_radio_icons.jpeg)

### Derniers changements

- **18/12/2026 — Corrections DAB+ :** ajout de MTI (`F83A`) et Radio Mega (`F8A8`) pour Valence/Montélimar, mise à jour des logos Virgin Radio et Tsugi Radio, et correction de plusieurs associations de logos erronées.
- **14/12/2026 — Première version :** ajout de 587 paires de logos radio françaises (94 stations d'origine et de nombreuses stations DAB+/FM supplémentaires), d'un aperçu dans le navigateur et d'un guide d'installation pas-à-pas.

### Ce que vous obtenez

- **Les logos finaux** prêts à copier sur le NAC, aux formats PNG et TGA.
- **Un aperçu navigateur** pour vérifier les logos avant l'installation.
- **Un guide de déploiement pas-à-pas** pour transférer les fichiers et les installer en toute sécurité.
- **Des outils de vérification** pour contrôler que chaque logo est présent et valide.

### Capture d'écran

- [screenshots/new_radio_icons.jpeg](../screenshots/new_radio_icons.jpeg) — nouveaux logos radio affichés sur l'écran radio du NAC (exemple : DAB Voltage).

### Ce qui change dans la voiture

- **Davantage de stations affichent leur vrai logo** sur l'écran radio au lieu d'une image générique ou manquante, en FM comme en DAB+.
- **Aucun changement de menu :** l'interface radio, les préréglages, la liste des stations et le son restent exactement comme avant.
- **Entièrement réversible :** restaurer la sauvegarde puis redémarrer le NAC remet les logos d'origine.

### Bon à savoir

- **Cible :** NAC Wave 4. Le stockage des logos radio est en lecture seule par défaut, c'est pourquoi le guide utilise une procédure simple en deux étapes : transférer les logos dans un dossier temporaire, puis les installer depuis le terminal du système.
- **Réversibilité :** les logos d'origine sont sauvegardés à l'installation et peuvent être restaurés à tout moment.

### Documentation

- [GUIDE_SFTP.md](GUIDE_SFTP.md) — guide complet de déploiement et de rollback (en français).
- [preview.html](preview.html) — aperçu navigateur de tous les logos.
