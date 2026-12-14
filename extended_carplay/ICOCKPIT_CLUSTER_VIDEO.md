# Sortie Vidéo Combiné i-Cockpit (`/dev/fb2` / LVDS2) & Faisabilité CarPlay — NAC Wave4 (`44.07.33.32_NAC-r0`)

Ce document détaille l'architecture du firmware NAC Wave4 responsable de l'affichage de la carte GPS sur le combiné conducteur (i-Cockpit / « écran secondaire »), les mécanismes permettant d'injecter une autre source vidéo sur cette sortie, ainsi que l'analyse de faisabilité pour projeter la navigation Apple CarPlay sur le combiné.

---

## 1. Architecture native de la carte GPS sur le combiné i-Cockpit

Contrairement à l'écran central qui utilise le compositeur Wayland (`/dev/fb0`), la carte GPS du combiné conducteur est rendue directement sur un second framebuffer (**`/dev/fb2`**) transmis vers le combiné (CMB) via la liaison **LVDS2**.

```mermaid
flowchart TD
    A["Bus véhicule / Combiné (CMB)\nMode d'affichage: NO_VIDEO / FULL_SCREEN / FENETRE / POP_UP"] --> B["NavigationApp (navapp.service)\nlibNavigationAppLogicLib.so\nCClusterDisplay / CClusterDisplayController"]
    B -->|"D-Bus /org/genivi/mapviewer\n/com/tomtom/mapviewer\n(libMapViewerPlugin.so)"| C["GenKit (genkit.service)\nCMapViewer2AdapterCluster\n(thread dédié + libMapViewer2.so)"]
    D["NavKitApp (navkit.service)\nMoteur de navigation & cartes NDS"] --> C
    C -->|"libWindowManagerLib.so\nWM_EGLCreateBGSurface()\nfbGetDisplayByIndex / fbCreateWindow"| E["Surface EGL Vivante\n(FB_MULTI_BUFFER=3)"]
    C <-->|"FIFOs /tmp/wm_client_nav_*\nRenderingAllowed / SetGraphicsMode"| F["WindowManagerService\n(ovip-core-ssw-window-manager.service)\n/etc/windowmanager.conf"]
    F -->|"ExIPUHandler\nSet LVDS Graphics Mode"| G["/dev/fb2 (IPU / LVDS2)"]
    E --> G
    H["DisplayConfigurationService\n& DispMgrDaemon\n(LVDS2 Serializer/Deserializer)"] --> G
    G --> I["Combiné i-Cockpit (ECU CMB)"]
```

### Composants du firmware impliqués

| Couche | Service / Binaire / Bibliothèque | Chemin sur le NAC | Rôle |
|---|---|---|---|
| **Logique HMI & contrôle** | `navapp.service` / `NavigationApp` / `libNavigationAppLogicLib.so.1.0.0` | `/usr/bin/ovip/Nav/NavigationApp`<br>`/usr/lib/ovip/Nav/libNavigationAppLogicLib.so.1.0.0` | Classes `CClusterDisplay` et `CClusterDisplayController`. Vérifie le télécodage (`doesClusterDisplayExist`), écoute les demandes de mode du combiné (`processDisplayModeSignal` : `NO_VIDEO`, `FULL_SCREEN`, `FENETRE`, `POP_UP`) et pilote l'instance de carte combiné en D-Bus via `libMapViewerPlugin.so.1.0.0`. |
| **Rendu 3D carte combiné** | `genkit.service` / `GenKit` / `libMapViewer2.so` | `/usr/bin/GenKit`<br>`/usr/lib/navkit/libMapViewer2.so`<br>`/etc/navkit/deauville-genkit-config.xml` | La classe **`CMapViewer2AdapterCluster`** (distincte de `CMapViewer2AdapterPrimary` qui utilise Wayland) gère un thread de rendu dédié pour le combiné, configuré par `fast_fps_cluster` (20 FPS) et `slow_fps_cluster` (8 FPS) et alimenté par `NavKitApp`. |
| **Thèmes graphiques combiné** | Assets `SceneRenderer` | `/usr/share/navkit/data/home/SceneRenderer/schemes-preset/` | Thèmes spécifiques au combiné : `NDS_3D_day_Cluster`, `NDS_3D_night_Cluster`, `NDS_3D_night_Cluster_Peugeot`. |
| **Client EGL framebuffer** | `libWindowManagerLib.so` | `/usr/lib/libWindowManagerLib.so` | Crée directement la surface EGL sur le framebuffer Vivante (`WM_ClientInit`, `WM_RegisterNewClient`, `WM_EGLCreateBGSurface`, `fbGetDisplayByIndex`, `fbCreateWindow`, `WM_SetGraphicsMode`, `WM_SetVisibility`, `WM_RenderingAllowed_RegisterCallback`). |
| **Arbitre & mode LVDS2** | `ovip-core-ssw-window-manager.service` / `WindowManagerService` | `/usr/bin/WindowManagerService`<br>`/etc/windowmanager.conf` | Arbitre l'accès exclusif à `/dev/fb2` entre clients par priorité, bascule l'IPU en *LVDS Graphics Mode* (`ExIPUHandler`), conditionné par la clé de télécodage `ERG_OVIP_DBZ_BTEL_ATT_DG_ECRAN_SECOND_000`. |
| **Configuration LVDS2** | `DisplayConfigurationService` & `DispMgrDaemon` | `/usr/bin/DisplayConfigurationService`<br>`/usr/bin/DispMgrDaemon` | Configure les timings vidéo du second écran (`ERG_OVIP_EG6_BTEL_VIDEO_CODING_2_000`, `ERG_OVIP_*_2`) ainsi que le sérialiseur/désérialiseur LVDS2 vers le combiné (`configureLVDS2Serializer`, `configureLVDS2Deserializer`, paramètres `*_CMB`). |

### Distinction avec la chaîne « Export » (guidage non-graphique)

À ne pas confondre avec la chaîne **Export** :
- `libAfwNavExport.so.1.0.0` → `/usr/bin/ExportController` (`ovip-core-ssw-export-controller.service`) → `/usr/bin/ExportProtocol` (`ovip-core-ssw-export-protocol.service`).
- Cette chaîne n'envoie **pas** la carte graphique mais les **données structurées de guidage** (`InfoNavMsg`, `NavLaneMsg`, `NavZoomMsg` : pictogrammes, noms de rues, voies, limitations de vitesse, radars) sur le bus CAN ou le canal de données LVDS (`nav_lvds`, `media_lvds`, `phone_lvds`).
- Note : `ExportProtocol` ouvre également `/dev/fb2` pour la transmission des trames de données LVDS ; passer par `WindowManagerService` garantit une coexistence propre entre *Data Mode* et *Graphics Mode*.

---

## 2. Envoyer une autre source vidéo sur `/dev/fb2` (LVDS2)

### Gestion des priorités dans `/etc/windowmanager.conf`

```text
NAV  /tmp/wm_client_nav_sv_out  /tmp/wm_client_nav_sv_in  2 200 190
RVC  /tmp/wm_client_rvc_sv_out  /tmp/wm_client_rvc_sv_in  1 200 190
WMDM /tmp/wm_client_demo_sv_out /tmp/wm_client_demo_sv_in 3 200 190
WindowManagerService 200 180
```

Plus la priorité numérique est faible, plus le client est prioritaire (`RVC` = `1` > `NAV` = `2` > `WMDM` = `3`). Lorsqu'un client plus prioritaire demande le rendu, `WindowManagerService` retire automatiquement la permission à `GenKit` (`"%s wins rendering permission over %s"` → `CMapViewer2AdapterCluster::RenderingAllowed(false)`).

### Méthode 1 (recommandée) : client `libWindowManagerLib.so` prioritaire

1. Compiler un binaire ARM lié à `/usr/lib/libWindowManagerLib.so`.
2. S'enregistrer auprès de `WindowManagerService` avec une priorité supérieure à `NAV` (`2`) :
   - soit en utilisant le slot `RVC` (priorité `1`) s'il est libre sur `/dev/fb2`,
   - soit en ajoutant une entrée dédiée (priorité `0` ou `1`) dans `/etc/windowmanager.conf`.
3. Créer la surface EGL avec `WM_EGLCreateBGSurface`, activer le mode graphique (`WM_SetGraphicsMode`) et la visibilité (`WM_SetVisibility`).
4. Rendre le contenu souhaité en OpenGL ES (GPU Vivante). Lorsque le client relâche la visibilité, `GenKit` reprend automatiquement le rendu de la carte GPS native.

### Méthode 2 (PoC rapide en SSH) : écriture directe sur `/dev/fb2`

1. Placer le combiné i-Cockpit en vue **Navigation** (pour activer le multiplexeur vidéo du combiné et le *LVDS Graphics Mode*).
2. Arrêter temporairement `GenKit` :
   ```sh
   systemctl stop genkit.service
   ```
3. Relever la résolution et le format pixel réels sur la cible :
   ```sh
   cat /sys/class/graphics/fb2/virtual_size
   cat /sys/class/graphics/fb2/bits_per_pixel
   ```
4. Écrire directement dans `/dev/fb2` (ex. `mmap` C ou `ffmpeg -f fbdev /dev/fb2`).

### Contrainte côté combiné (ECU CMB)

Le NAC diffuse le signal LVDS2, mais **le combiné reste maître de son affichage** : il n'affiche l'entrée vidéo LVDS2 que lorsqu'une vue compatible est sélectionnée par le conducteur (vue *Navigation* ou vue *Personnel* intégrant la zone Navigation).

---

## 3. Faisabilité : afficher la navigation CarPlay sur le combiné

### Limite de la pile CarPlay native du NAC (`libNmeCarPlay.so`)

L'analyse de `/usr/lib/cinemo/libNmeCarPlay.so` et `/usr/bin/conn_DigitalIPodOut` montre :
- **Version embarquée** : SDK Apple **`AirPlay/320.17.2`** (antérieur à iOS 13).
- **Flux supportés** : un seul flux vidéo (`_ScreenSetup` / `_ScreenThread`, `mainAudio / altAudio / screen`).
- **Absences confirmées** : aucun support d'`AltScreen` (flux vidéo secondaire `type 111`), de `viewAreas`, ni d'*Instrument Cluster* multi-écran iOS 13+.
- **CarPlay Ultra** : non applicable (requiert une architecture et une certification Apple/ECU entièrement différentes).

L'iPhone ne peut donc pas envoyer un second flux vidéo H.264 indépendant vers `libNmeCarPlay.so` tel quel.

### Pistes réalisables

#### Option A (la plus réaliste) — Recopie / recadrage de la carte CarPlay vers `/dev/fb2`
En combinant avec le mod plein écran `1920×720` (`extended_carplay`), le **CarPlay Dashboard** place systématiquement la carte (Apple Plans, Waze, Google Maps) dans un rectangle fixe à gauche de l'écran central.

- Un démon ARM client de `libWindowManagerLib.so` (priorité `1`) :
  1. détecte quand CarPlay est actif au premier plan ;
  2. capture la zone carte de l'écran principal (via `/dev/fb0` ou `libwayland-screenshooter-client.so`) ;
  3. recadre (*crop*) et redimensionne (*scale*) cette zone en OpenGL ES (GPU Vivante) vers la surface EGL de `/dev/fb2` à ~15–20 FPS ;
  4. relâche automatiquement `/dev/fb2` quand CarPlay passe en arrière-plan pour rendre la main au GPS natif.
- **Avantages** : 100 % logiciel sur le NAC, compatible Apple Plans / Waze / Google Maps, sans boîtier externe.
- **Limite** : miroir de la zone carte de l'écran principal (dépend de ce qui est affiché sur l'écran central).

#### Option B — Vrai second flux vidéo indépendant (style CarPlay double-écran iOS 13+)
- **En pur logiciel sur le NAC** : nécessiterait de remplacer `libNmeCarPlay.so` par un récepteur CarPlay/AirPlay moderne gérant `displays` + `AltScreen` (`type 111`) tout en conservant l'authentification MFi (`libNmeAppleAuth.so`) — très complexe.
- **Via matériel externe** : un boîtier/dongle négociant le flux *Instrument Cluster* et le transmettant (H.264/MJPEG sur USB/Wi-Fi) au démon client `libWindowManagerLib.so` sur le NAC pour décodage VPU i.MX6 et affichage sur `/dev/fb2`.
