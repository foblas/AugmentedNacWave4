#!/bin/sh
# 00_preflight_check.sh — Vérification lecture seule avant installation Better Camera (NAC Wave4 44.07.33.32_NAC-r0)
set -u

ERR=0

echo "=== 1. Points de montage ==="
mount | grep -E ' / |mmc_ovip|datastore|mnt-wt' || true

echo ""
echo "=== 2. Outils requis ==="
for cmd in base64 gunzip sha256sum systemctl; do
    if which "$cmd" >/dev/null 2>&1 || [ -x "/bin/$cmd" ] || [ -x "/usr/bin/$cmd" ]; then
        echo "[OK]   $cmd"
    else
        echo "[FAIL] $cmd introuvable"
        ERR=1
    fi
done

check_sha256() {
    file="$1"
    expected="$2"
    if [ ! -f "$file" ]; then
        echo "[SKIP] $file absent"
        return
    fi
    actual=$(sha256sum "$file" 2>/dev/null | awk '{print $1}')
    if [ "$actual" = "$expected" ]; then
        echo "[OK]   $file"
    else
        echo "[FAIL] $file"
        echo "       attendu: $expected"
        echo "       actuel : $actual"
        ERR=1
    fi
}

echo ""
echo "=== 3. Empreintes SHA-256 (firmware 44.07.33.32_NAC-r0) ==="
check_sha256 /usr/bin/ovip/Vehicle/parkaid           19aefbd53c39feb94f37629f03f90420604eb1fc9821884b18c690840a32f593
check_sha256 /usr/lib/ovip/Vehicle/libVP1.so         e1942467c78c3b89fc57eece72827c8974f2e0452c822e1787ef9af35ff5b1e2
check_sha256 /usr/lib/ovip/Vehicle/libVP2.so         ca067fc0bae2775828145068d0c1e05211ab9157a53ea430143ed87cfd845e78
check_sha256 /usr/lib/libxsg.so                      d4e36b40d6bb0c3ef0cea7b7c4387666bdeafde0489e2d8145120881e2bc3c5a
check_sha256 /usr/lib/ovip/Vehicle/libvpcore_g1N.so  ccfddb853b7bcd0d83e975f22e14084bd164b8ec7b9bc8fc97be74d29af739eb
check_sha256 /usr/lib/ovip/Vehicle/libvpcore_g2N.so  855491ba375e18817ab2c4c111338ddb771a69b6020c73da4f275009dfd883cd
check_sha256 /usr/lib/ovip/Vehicle/libvpcore_g2P.so  f3946b3e239be504a3e44a42fe945567e950a4b0d3e9014a535d8c098fdf07cf

echo ""
echo "=== 4. État actuel de ovip-parking-aid.service ==="
systemctl status ovip-parking-aid.service --no-pager 2>/dev/null | head -n 10 || true

echo ""
if [ "$ERR" -eq 0 ]; then
    echo "PREFLIGHT OK : le système correspond au firmware 44.07.33.32_NAC-r0."
else
    echo "PREFLIGHT ECHOUÉ : vérifiez les erreurs ci-dessus avant de continuer !"
fi
exit "$ERR"
