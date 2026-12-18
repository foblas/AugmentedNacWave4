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

### Installation

The module is installed from a computer connected to the same network as the NAC. You only need to copy the module folder to the NAC with a file-transfer client, then run the provided scripts in order.

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. The first script checks that the firmware is `44.07.33.32_NAC-r0` before changing anything.

#### 1. Copy the `fix_carplay_sound` folder to the NAC (SCP/SFTP)

1. Get the project on your computer: either **download the ZIP** from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone it with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Keep the `fix_carplay_sound` folder and its `scripts` subfolder together.
2. Install and open [WinSCP](https://winscp.net/) (free, Windows). On macOS or Linux, use FileZilla or the `scp` command.
3. Create a session with:
   - **File protocol:** `SCP` (or `SFTP`)
   - **Host name:** the IP address of your NAC (normally `192.168.4.2`)
   - **Port number:** `22`
   - **User name:** `root`
   - **Password:** your NAC root password
4. Click **Login** and accept the host key if prompted.
5. On the right side (the NAC), open `/tmp`. On the left side (your computer), open the project folder, then drag and drop the `fix_carplay_sound` folder into `/tmp`. You should see `/tmp/fix_carplay_sound/scripts/` on the NAC.
   - Command-line equivalent: `scp -r fix_carplay_sound root@192.168.4.2:/tmp/`

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands → Open Terminal** (or `Ctrl+T` and accept PuTTY), or connect with any SSH client to `root@192.168.4.2`.

#### 3. Run the installation steps in order

```sh
cd /tmp/fix_carplay_sound/scripts
chmod +x *
```

Then run the scripts one by one:

1. **Compatibility check (read-only):**
   ```sh
   ./00_preflight_check.sh
   ```
   Continue only if the last line is `PREFLIGHT OK`.
2. **Backup:** saves the original audio configuration file in `/Data/mnt-wt/fix_carplay_sound_backup`.
   ```sh
   ./01_backup.sh
   ```
3. **Installation:** applies the change:
   ```sh
   ./02_apply_fix_carplay_sound.sh
   ```
   Wait for `[OK] Patch appliqué avec succès` and the expected SHA-256 value.
4. **Restart the NAC:**
   ```sh
   reboot
   ```
   The SSH connection closes; this is normal. After the restart, start Siri or CarPlay navigation guidance: the voice should be clearly louder at the same volume setting, while CarPlay music stays unchanged.

> [!NOTE]
> `/tmp` is cleared when the NAC restarts. If you need to roll back later, copy the module folder to `/tmp` again with WinSCP first; the backup itself stays in `/Data/mnt-wt/fix_carplay_sound_backup`.

#### Rollback (undo everything)

Copy the module folder to `/tmp` again if needed (see step 1), then run:

```sh
cd /tmp/fix_carplay_sound/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Documentation

The installation, testing, and rollback procedures are described in the Installation section above.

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

### Installation

Le module s'installe depuis un ordinateur connecté au même réseau que le NAC. Il suffit de copier le dossier du module sur le NAC avec un client de transfert de fichiers, puis d'exécuter les scripts fournis dans l'ordre.

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Le premier script vérifie que le firmware est bien `44.07.33.32_NAC-r0` avant toute modification.

#### 1. Copier le dossier `fix_carplay_sound` sur le NAC (SCP/SFTP)

1. Récupérez le projet sur votre ordinateur : soit **téléchargez le ZIP** depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) puis décompressez-le, soit clonez-le avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Gardez le dossier `fix_carplay_sound` et son sous-dossier `scripts` ensemble.
2. Installez et ouvrez [WinSCP](https://winscp.net/) (gratuit, Windows). Sous macOS ou Linux, utilisez FileZilla ou la commande `scp`.
3. Créez une session avec :
   - **Protocole de fichier :** `SCP` (ou `SFTP`)
   - **Nom d'hôte :** l'adresse IP de votre NAC (normalement `192.168.4.2`)
   - **Numéro de port :** `22`
   - **Nom d'utilisateur :** `root`
   - **Mot de passe :** le mot de passe root de votre NAC
4. Cliquez sur **Connexion** et acceptez la clé d'hôte si demandé.
5. À droite (le NAC), ouvrez `/tmp`. À gauche (votre ordinateur), ouvrez le dossier du projet, puis faites glisser le dossier `fix_carplay_sound` dans `/tmp`. Vous devez voir `/tmp/fix_carplay_sound/scripts/` sur le NAC.
   - Équivalent en ligne de commande : `scp -r fix_carplay_sound root@192.168.4.2:/tmp/`

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes → Ouvrir un terminal** (ou `Ctrl+T` puis acceptez PuTTY), ou connectez-vous avec n'importe quel client SSH sur `root@192.168.4.2`.

#### 3. Exécuter les étapes d'installation dans l'ordre

```sh
cd /tmp/fix_carplay_sound/scripts
chmod +x *
```

Puis exécutez les scripts un par un :

1. **Vérification de compatibilité (lecture seule) :**
   ```sh
   ./00_preflight_check.sh
   ```
   Ne continuez que si la dernière ligne affiche `PREFLIGHT OK`.
2. **Sauvegarde :** enregistre le fichier de configuration audio d'origine dans `/Data/mnt-wt/fix_carplay_sound_backup`.
   ```sh
   ./01_backup.sh
   ```
3. **Installation :** applique la modification :
   ```sh
   ./02_apply_fix_carplay_sound.sh
   ```
   Attendez le message `[OK] Patch appliqué avec succès` et la valeur SHA-256 attendue.
4. **Redémarrer le NAC :**
   ```sh
   reboot
   ```
   La connexion SSH se ferme, c'est normal. Après le redémarrage, déclenchez Siri ou le guidage CarPlay : la voix doit être nettement plus forte au même réglage de volume, tandis que la musique CarPlay reste inchangée.

> [!NOTE]
> `/tmp` est vidé lorsque le NAC redémarre. Si vous devez faire un rollback plus tard, copiez d'abord de nouveau le dossier du module dans `/tmp` avec WinSCP ; la sauvegarde, elle, reste dans `/Data/mnt-wt/fix_carplay_sound_backup`.

#### Rollback (annuler toute l'installation)

Copiez de nouveau le dossier du module dans `/tmp` si nécessaire (voir étape 1), puis exécutez :

```sh
cd /tmp/fix_carplay_sound/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Documentation

Les procédures d'installation, de test et de rollback sont décrites dans la section Installation ci-dessus.
