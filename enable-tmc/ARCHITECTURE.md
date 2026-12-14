# Architecture technique — Désactivation du Pay-TMC dans `NavKitApp` (`44.07.33.32_NAC-r0`)

## 1. Chaîne RDS-TMC / Pay-TMC sur NAC Wave4

Le service de trafic radio FM (RDS-TMC) fonctionne localement sans dépendance au cloud PSA :

```mermaid
flowchart LR
    FM["Tuner FM Continental (com.conti.radio.TMCService)"] -->|"D-Bus (TMCDataStatus — groupes RDS 8A)"| TMCSRV["tmcserver (/usr/share/navkit/data/tmcserver)"]
    MCTX["/media/datastore_rw/nav/navengine/home/mctx.dat (TX01 — clés Pay-TMC)"] -->|"Chargé par CTMCTableManager"| TMCSRV
    NAVKIT["NavKitApp (CRDSTMCServiceLinux)"] -->|"1. DoOnAcquire() : rename mctx.dat -> disabled_mctx.dat\n2. Lance ./tmcserver"| TMCSRV
    TMCSRV -->|"TTMP local"| NAVKIT
    NAVKIT -->|"GenKit / TrafficFeedStatusHandler"| HMI["NavigationApp (RDS-TMC vs TomTom HD Traffic)"]
```

### Fichiers impliqués

| Fichier | Emplacement | Rôle |
|---|---|---|
| `NavKitApp` | `/usr/bin/NavKitApp` | Lance `tmcserver` après avoir exécuté `CRDSTMCServiceLinux::DoOnAcquire()`. |
| `tmcserver` | `/usr/share/navkit/data/tmcserver` (lien dans `/media/datastore_rw/nav/navengine/tmcserver`) | Décode les trames RDS-TMC du tuner FM (`com.conti.radio.TMCService`) et déchiffre les services Pay-TMC via `mctx.dat`. |
| `mctx.dat` (original) | `/usr/share/navkit/data/home/mctx.dat` | Table de services chiffrés TomTom (`TX01`, 20 octets, SHA-256 `706c5634a80d042819974d22eb43ec9cd3bdaecf47e47b87a306bd5905c4afef`). |
| `mctx.dat` (runtime) | `/media/datastore_rw/nav/navengine/home/mctx.dat` | Lien/fichier utilisé par `tmcserver` (dans `WorkingDirectory=/media/datastore_rw/nav/navengine` défini par `navkit.service`). Renommé en `disabled_mctx.dat` par `NavKitApp` dès le premier démarrage. |

---

## 2. Pourquoi le Pay-TMC est inactif dans `44.07.33.32_NAC-r0`

Dans `CRDSTMCServiceLinux::DoOnAcquire()` (`/usr/bin/NavKitApp`, section `.text` chargée à `vaddr = 0x15008`, `file_offset = 0xd008`, soit `diff = vaddr - file_offset = 0x8000`) :

1. `NavKitApp` lit la marque du véhicule en persistance (`ERG_OVIP_DME_BTEL_DAT_DG_BRAND_CFG_000` à `0x03f500`).
2. Il teste si la valeur est dans `0..7` (`cmp r7, #7` à `0x03f510` : Peugeot, Citroën, DS, Opel, Vauxhall, Toyota, Fiat). Même si la valeur est `> 7`, la branche d'erreur (`0x03f8e0`) logue `"Key value %d is not valid."` puis saute quand même à `0x03f518`.
3. Pour **toutes les marques**, il vérifie l'existence de `disabled_mctx.dat` puis de `mctx.dat` :
   * si `disabled_mctx.dat` existe déjà et `mctx.dat` est absent → logue `"TMC Pay was disabled in a previous lifecycle"` (`0x03f84c`) ;
   * si `mctx.dat` est un fichier régulier (`status == 2` à `0x03f598`) ou un lien symbolique (`symlink_status == 4` à `0x03f5bc`) → saute en `0x03f9b0` pour renommer `mctx.dat` en `disabled_mctx.dat`.
4. Ensuite (`0x03f5ec`), `NavKitApp` lance `./tmcserver`, qui échoue alors à trouver `mctx.dat` (*« Encrypted services file mctx.dat not found »*) et n'active aucun service Pay-TMC.

---

## 3. Désassemblage ARM et patch minimal (1 instruction = 4 octets)

### Bloc de renommage (`0x03f9b0`–`0x03f9c8`, offsets fichier `0x0379b0`–`0x0379c8`)

```arm
; Avant patch :
va=0x03f9b0 foff=0x0379b0 [b4 11 9f e5]: ldr r1, [pc, #0x1b4]
va=0x03f9b4 foff=0x0379b4 [00 20 a0 e3]: mov r2, #0
va=0x03f9b8 foff=0x0379b8 [01 a0 8f e0]: add sl, pc, r1
va=0x03f9bc foff=0x0379bc [08 00 8a e2]: add r0, sl, #8        ; "mctx.dat"
va=0x03f9c0 foff=0x0379c0 [04 10 8a e2]: add r1, sl, #4        ; "disabled_mctx.dat"
va=0x03f9c4 foff=0x0379c4 [c7 89 00 eb]: bl  #0x620e8          ; boost::filesystem::rename(r0, r1, 0)
va=0x03f9c8 foff=0x0379c8 [07 ff ff ea]: b   #0x3f5ec          ; suite : démarrage de tmcserver

; Après patch :
va=0x03f9c4 foff=0x0379c4 [00 f0 20 e3]: nop                   ; remplace bl #0x620e8
va=0x03f9c8 foff=0x0379c8 [07 ff ff ea]: b   #0x3f5ec          ; suite inchangée
```

### Sûreté des registres

En `0x03f5ec` (cible de `b #0x3f5ec`), les premières instructions écrasent immédiatement `r2`, `sl`, `r7`, `r0`, `sb` et `r1` :
```arm
0x03f5ec: ldr r2, [r4]
0x03f5f0: sub sl, fp, #0x44
0x03f5f4: sub r7, fp, #0x54
0x03f5f8: mov r0, r4
0x03f5fc: ldr sb, [r2, #0x38]
0x03f600: blx sb
```
Le remplacement de `bl #0x620e8` par `nop` (`00 f0 20 e3`) n'a donc aucun effet de bord sur la pile ni sur les registres.

---

## 4. Empreintes de référence (`44.07.33.32_NAC-r0`)

| Fichier | Taille | SHA-256 |
|---|---|---|
| `/usr/bin/NavKitApp` (original, eMMC & NAND) | `2 757 452` octets | `aed78b5b212e0f084f2bd6cfdc63bb46a0bfff378cedc2c225e1ac32887573df` |
| `/usr/bin/NavKitApp` (patché `0x0379c4` → `00f020e3`) | `2 757 452` octets | `be3c8422867ff426f89d013e5e3c393ba12ac8050c76610c37d9f0efe5fedaab` |
| `/usr/share/navkit/data/home/mctx.dat` | `20` octets (`TX01...`) | `706c5634a80d042819974d22eb43ec9cd3bdaecf47e47b87a306bd5905c4afef` |
