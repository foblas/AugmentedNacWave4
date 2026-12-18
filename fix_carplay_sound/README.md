# Fix CarPlay Sound — Siri & CarPlay guidance volume on NAC Wave4

> **English** · [Français](#français)

## English

### Executive summary

**Fix CarPlay Sound** fixes the **overly quiet Siri and CarPlay navigation guidance** on **Continental NAC Wave4** (`44.07.33.32_NAC-r0`). At the same volume setting, Siri and guidance voices become clearly audible, **without making CarPlay music louder** and **without changing the car's built-in voice volume**.

- **Stability:** the change is tiny and targeted. The module checks compatibility before installation, keeps a backup, and can be fully undone with a rollback.
- **Performance:** no extra process or background service — the audio system simply uses an existing, more suitable volume level. Zero impact on responsiveness.
- **No side effects:** CarPlay music and the car's internal voice prompts stay at their original volume. Only Siri and CarPlay guidance are boosted.

### Latest changes

- **2026-12-14 — First release:** adds the module with compatibility check, backup, installation, and rollback procedures. Siri and CarPlay guidance are now loud enough at normal volume settings.

### What changes in the car

| Voice / sound | Before | After |
|---|---|---|
| **Siri** | Very quiet at mid volume | **About 14.5 dB louder** at the same volume setting |
| **CarPlay navigation guidance** | Quiet at mid volume | **About 10 dB louder** at the same volume setting |
| **CarPlay music** | Normal | **Unchanged** |
| **Car's built-in voice** | Normal | **Unchanged** |

- **Same volume controls:** use the car's normal volume buttons as before; only the balance between voices and music is corrected.
- **Takes effect after a restart:** reboot the NAC after installation so the audio system reloads the new setting.
- **Fully reversible:** rollback restores the original volume behaviour.

### Screenshot

- Dedicated screenshot: none yet — see the shared [screenshots gallery](../screenshots/).

### Good to know

- **Target firmware:** verified for **`44.07.33.32_NAC-r0`**. Run the compatibility check before installation.
- **Reversibility:** all changes can be undone at any time from the backup created during installation.

### Documentation

- [SSH_COMMANDS.md](SSH_COMMANDS.md) — step-by-step installation, testing, and rollback commands (French).

---

## Français

### Résumé exécutif

**Fix CarPlay Sound** corrige le niveau **trop faible de Siri et du guidage CarPlay** sur **Continental NAC Wave4** (`44.07.33.32_NAC-r0`). Au même réglage de volume, Siri et le guidage deviennent nettement audibles, **sans rendre la musique CarPlay plus forte** et **sans changer le volume de la voix interne de la voiture**.

- **Stabilité :** la modification est minime et ciblée. Le module vérifie la compatibilité avant l'installation, conserve une sauvegarde et peut être entièrement annulé par un rollback.
- **Performance :** aucun processus ni service supplémentaire en arrière-plan — le système audio utilise simplement un niveau de volume existant plus adapté. Aucun impact sur la réactivité.
- **Absence d'effets de bord :** la musique CarPlay et les messages vocaux internes de la voiture gardent leur volume d'origine. Seuls Siri et le guidage CarPlay sont renforcés.

### Derniers changements

- **14/12/2026 — Première version :** ajout du module avec vérification de compatibilité, sauvegarde, installation et rollback. Siri et le guidage CarPlay sont désormais assez forts aux réglages de volume habituels.

### Ce qui change dans la voiture

| Voix / son | Avant | Après |
|---|---|---|
| **Siri** | Très faible à volume moyen | **Environ 14,5 dB plus fort** au même réglage de volume |
| **Guidage CarPlay** | Faible à volume moyen | **Environ 10 dB plus fort** au même réglage de volume |
| **Musique CarPlay** | Normal | **Inchangée** |
| **Voix interne de la voiture** | Normale | **Inchangée** |

- **Mêmes commandes de volume :** utilisez les boutons de volume habituels de la voiture ; seul l'équilibre entre voix et musique est corrigé.
- **Prise en compte après redémarrage :** redémarrez le NAC après l'installation pour que le système audio recharge le nouveau réglage.
- **Entièrement réversible :** le rollback restaure le comportement de volume d'origine.

### Capture d'écran

- Capture dédiée : aucune pour l'instant — voir la [galerie de captures](../screenshots/) partagée.

### Bon à savoir

- **Firmware cible :** vérifié pour **`44.07.33.32_NAC-r0`**. Lancez la vérification de compatibilité avant l'installation.
- **Réversibilité :** toutes les modifications peuvent être annulées à tout moment depuis la sauvegarde créée à l'installation.

### Documentation

- [SSH_COMMANDS.md](SSH_COMMANDS.md) — commandes pas-à-pas d'installation, de test et de rollback (en français).
