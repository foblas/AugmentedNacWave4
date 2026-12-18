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

### Installation

The module is installed from a computer connected to the same network as the NAC. You only need to copy the module folder to the NAC with a file-transfer client, then run the provided scripts in order.

> [!IMPORTANT]
> Your NAC Wave 4 must already be rooted with SSH/SFTP access. The first script checks that the firmware is `44.07.33.32_NAC-r0` before changing anything.

#### 1. Copy the `enable-tmc` folder to the NAC (SCP/SFTP)

1. Get the project on your computer: either **download the ZIP** from GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) and extract it, or clone it with `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Keep the `enable-tmc` folder and its `scripts` subfolder together.
2. Install and open [WinSCP](https://winscp.net/) (free, Windows). On macOS or Linux, use FileZilla or the `scp` command.
3. Create a session with:
   - **File protocol:** `SCP` (or `SFTP`)
   - **Host name:** the IP address of your NAC (normally `192.168.4.2`)
   - **Port number:** `22`
   - **User name:** `root`
   - **Password:** your NAC root password
4. Click **Login** and accept the host key if prompted.
5. On the right side (the NAC), open `/tmp`. On the left side (your computer), open the project folder, then drag and drop the `enable-tmc` folder into `/tmp`. You should see `/tmp/enable-tmc/scripts/` on the NAC.
   - Command-line equivalent: `scp -r enable-tmc root@192.168.4.2:/tmp/`

#### 2. Open a terminal on the NAC

In WinSCP, use **Commands → Open Terminal** (or `Ctrl+T` and accept PuTTY), or connect with any SSH client to `root@192.168.4.2`.

#### 3. Run the installation steps in order

```sh
cd /tmp/enable-tmc/scripts
chmod +x *
```

Then run the scripts one by one:

1. **Compatibility check (read-only):**
   ```sh
   ./00_preflight_check.sh
   ```
   Continue only if the last line is `PREFLIGHT OK`.
2. **Backup:** saves the original files in `/Data/mnt-wt/enable_tmc_backup`.
   ```sh
   ./01_backup.sh
   ```
3. **Installation:** applies the change:
   ```sh
   ./02_apply_enable_tmc.sh
   ```
   Wait for `Patch Pay-TMC appliqué avec succès` and the expected SHA-256 value.
4. **Restart the NAC:**
   ```sh
   reboot
   ```
   The SSH connection closes; this is normal. After the restart, traffic information appears wherever FM Pay-TMC is broadcast and enabled.

> [!NOTE]
> `/tmp` is cleared when the NAC restarts. If you need to roll back later, copy the module folder to `/tmp` again with WinSCP first; the backup itself stays in `/Data/mnt-wt/enable_tmc_backup`.

#### Rollback (undo everything)

Copy the module folder to `/tmp` again if needed (see step 1), then run:

```sh
cd /tmp/enable-tmc/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Documentation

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

### Installation

Le module s'installe depuis un ordinateur connecté au même réseau que le NAC. Il suffit de copier le dossier du module sur le NAC avec un client de transfert de fichiers, puis d'exécuter les scripts fournis dans l'ordre.

> [!IMPORTANT]
> Votre NAC Wave 4 doit déjà être rooté avec un accès SSH/SFTP. Le premier script vérifie que le firmware est bien `44.07.33.32_NAC-r0` avant toute modification.

#### 1. Copier le dossier `enable-tmc` sur le NAC (SCP/SFTP)

1. Récupérez le projet sur votre ordinateur : soit **téléchargez le ZIP** depuis GitHub ([AugmentedNacWave4](https://github.com/smeukinou/AugmentedNacWave4) → **Code → Download ZIP**) puis décompressez-le, soit clonez-le avec `git clone https://github.com/smeukinou/AugmentedNacWave4.git`. Gardez le dossier `enable-tmc` et son sous-dossier `scripts` ensemble.
2. Installez et ouvrez [WinSCP](https://winscp.net/) (gratuit, Windows). Sous macOS ou Linux, utilisez FileZilla ou la commande `scp`.
3. Créez une session avec :
   - **Protocole de fichier :** `SCP` (ou `SFTP`)
   - **Nom d'hôte :** l'adresse IP de votre NAC (normalement `192.168.4.2`)
   - **Numéro de port :** `22`
   - **Nom d'utilisateur :** `root`
   - **Mot de passe :** le mot de passe root de votre NAC
4. Cliquez sur **Connexion** et acceptez la clé d'hôte si demandé.
5. À droite (le NAC), ouvrez `/tmp`. À gauche (votre ordinateur), ouvrez le dossier du projet, puis faites glisser le dossier `enable-tmc` dans `/tmp`. Vous devez voir `/tmp/enable-tmc/scripts/` sur le NAC.
   - Équivalent en ligne de commande : `scp -r enable-tmc root@192.168.4.2:/tmp/`

#### 2. Ouvrir un terminal sur le NAC

Dans WinSCP, utilisez **Commandes → Ouvrir un terminal** (ou `Ctrl+T` puis acceptez PuTTY), ou connectez-vous avec n'importe quel client SSH sur `root@192.168.4.2`.

#### 3. Exécuter les étapes d'installation dans l'ordre

```sh
cd /tmp/enable-tmc/scripts
chmod +x *
```

Puis exécutez les scripts un par un :

1. **Vérification de compatibilité (lecture seule) :**
   ```sh
   ./00_preflight_check.sh
   ```
   Ne continuez que si la dernière ligne affiche `PREFLIGHT OK`.
2. **Sauvegarde :** enregistre les fichiers d'origine dans `/Data/mnt-wt/enable_tmc_backup`.
   ```sh
   ./01_backup.sh
   ```
3. **Installation :** applique la modification :
   ```sh
   ./02_apply_enable_tmc.sh
   ```
   Attendez le message `Patch Pay-TMC appliqué avec succès` et la valeur SHA-256 attendue.
4. **Redémarrer le NAC :**
   ```sh
   reboot
   ```
   La connexion SSH se ferme, c'est normal. Après le redémarrage, les informations trafic s'affichent là où le Pay-TMC FM est diffusé et activé.

> [!NOTE]
> `/tmp` est vidé lorsque le NAC redémarre. Si vous devez faire un rollback plus tard, copiez d'abord de nouveau le dossier du module dans `/tmp` avec WinSCP ; la sauvegarde, elle, reste dans `/Data/mnt-wt/enable_tmc_backup`.

#### Rollback (annuler toute l'installation)

Copiez de nouveau le dossier du module dans `/tmp` si nécessaire (voir étape 1), puis exécutez :

```sh
cd /tmp/enable-tmc/scripts
chmod +x *
./99_rollback.sh
reboot
```

### Documentation

- [ARCHITECTURE.md](ARCHITECTURE.md) — analyse technique pour utilisateurs avancés (en français).
