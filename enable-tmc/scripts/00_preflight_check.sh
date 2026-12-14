#!/bin/sh
# 00_preflight_check.sh — Vérification lecture seule avant patch Enable Pay-TMC (NAC Wave4 44.07.33.32_NAC-r0)
set -u

ERR=0

echo "=== 1. Points de montage ==="
mount | grep -E ' / |datastore_rw|mnt-wt' || true

echo ""
echo "=== 2. État actuel de mctx.dat ==="
ls -la /media/datastore_rw/nav/navengine/home/*mctx* /usr/share/navkit/data/home/mctx.dat 2>&1 || true

check_sha256() {
    file="$1"
    expected="$2"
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

check_bytes() {
    file="$1"
    offset="$2"
    expected="$3"
    actual=$(dd if="$file" bs=1 skip="$offset" count=4 2>/dev/null | hexdump -ve '1/1 "%02x"')
    if [ "$actual" = "$expected" ]; then
        echo "[OK]   $file @ $offset = $actual"
    else
        echo "[FAIL] $file @ $offset (attendu $expected, actuel $actual)"
        ERR=1
    fi
}

echo ""
echo "=== 3. Empreintes SHA-256 (firmware 44.07.33.32_NAC-r0) ==="
check_sha256 /usr/bin/NavKitApp aed78b5b212e0f084f2bd6cfdc63bb46a0bfff378cedc2c225e1ac32887573df
check_sha256 /usr/share/navkit/data/home/mctx.dat 706c5634a80d042819974d22eb43ec9cd3bdaecf47e47b87a306bd5905c4afef

echo ""
echo "=== 4. Vérification des octets ARM (CRDSTMCServiceLinux::DoOnAcquire) ==="
check_bytes /usr/bin/NavKitApp $((0x0379c4)) c78900eb

echo ""
if [ "$ERR" -eq 0 ]; then
    echo "PREFLIGHT OK : tous les fichiers correspondent au firmware 44.07.33.32_NAC-r0."
else
    echo "PREFLIGHT ECHOUÉ : NE PAS APPLIQUER LE PATCH BINAIRE sans vérification !"
fi
exit "$ERR"
