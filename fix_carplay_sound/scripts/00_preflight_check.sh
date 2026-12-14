#!/bin/sh
# 00_preflight_check.sh — Vérification lecture seule avant patch Fix CarPlay Sound (NAC Wave4 44.07.33.32_NAC-r0)
set -u

ERR=0
LIB_CFG=/usr/lib/libprodControllerCfg.so.1.0.0
EXPECTED_SHA=80274c19bb57453d2e9b091df926f8ccb01ab22dcefc6be7fc41dbf63bec0923

echo "=== 1. Empreinte SHA-256 ==="
ACTUAL_SHA=$(sha256sum "$LIB_CFG" 2>/dev/null | awk '{print $1}')
if [ "$ACTUAL_SHA" = "$EXPECTED_SHA" ]; then
    echo "[OK]   $LIB_CFG ($ACTUAL_SHA)"
else
    echo "[FAIL] $LIB_CFG"
    echo "       attendu: $EXPECTED_SHA"
    echo "       actuel : $ACTUAL_SHA"
    ERR=1
fi

check_bytes() {
    offset="$1"
    expected="$2"
    actual=$(dd if="$LIB_CFG" bs=1 skip="$offset" count=4 2>/dev/null | hexdump -ve '1/1 "%02x"')
    if [ "$actual" = "$expected" ]; then
        echo "[OK]   @ $offset = $actual"
    else
        echo "[FAIL] @ $offset (attendu $expected, actuel $actual)"
        ERR=1
    fi
}

echo ""
echo "=== 2. Vérification des octets cibles ==="
check_bytes $((0x0450b4)) 0a000000
check_bytes $((0x0450cc)) 0a000000
check_bytes $((0x0462e4)) 03000000

echo ""
if [ "$ERR" -eq 0 ]; then
    echo "PREFLIGHT OK : libprodControllerCfg.so.1.0.0 correspond au firmware 44.07.33.32_NAC-r0."
else
    echo "PREFLIGHT ECHEC : ne pas appliquer le patch."
fi
exit "$ERR"
