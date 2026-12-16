#!/bin/sh
# 00_preflight_check.sh — Vérification lecture seule avant patch Extended CarPlay (NAC Wave4 44.07.33.32_NAC-r0)
set -u

ERR=0

echo "=== 1. Points de montage ==="
mount | grep -E ' / |mmc_ovip|datastore|mnt-wt' || true

echo ""
echo "=== 2. ScreenAreas.ini ==="
cat /usr/share/ovip/ScreenManager/ScreenAreas.ini || ERR=1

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
    count="$3"
    expected="$4"
    actual=$(dd if="$file" bs=1 skip="$offset" count="$count" 2>/dev/null | hexdump -ve '1/1 "%02x"')
    if [ "$actual" = "$expected" ]; then
        echo "[OK]   $file @ $offset ($count o) = $actual"
    else
        echo "[FAIL] $file @ $offset (attendu $expected, actuel $actual)"
        ERR=1
    fi
}

LIB_HMI=/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0
LIB_AL=/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0
LIB_IA=/usr/lib/ovip/HMIInternal/HMIInternalApplication/libHMIInternalApplication.so.1.0.0
LIB_PHONE=/usr/lib/ovip/Conn/libPhoneHMILib.so.1.0.0

echo ""
echo "=== 3. Empreintes SHA-256 (firmware 44.07.33.32_NAC-r0) ==="
check_sha256 /usr/share/ovip/ScreenManager/ScreenAreas.ini 921bcf5eb653b0c239ccefa9ca2998487bea262ecb106c15538fbfd9ba9247d1
check_sha256 "$LIB_HMI" 6841e16cdba3536285cbc9f2ebaaed29dffe1567aa2b7b9b72217464b6288245
check_sha256 "$LIB_AL"  d413022b0a324ac14c890c90892cc3ba246786a1d2e7e36a366f03d4d7c18377
check_sha256 "$LIB_IA"  aa2364a06f826f4562da9aa063e6909fadd9ac30287f1a8337671b18101483b6
check_sha256 "$LIB_PHONE" 414cd00aae1e177f056e219dcc5126bf91e9754926c4bbaacb1c85a927c066eb

echo ""
echo "=== 4. Vérification des octets ARM ==="
check_bytes "$LIB_HMI" $((0x032170)) 4  0170a093
check_bytes "$LIB_HMI" $((0x03f52c)) 24 0120a01308109ce50220a0030500a0e1cce18de58158ffeb
check_bytes "$LIB_HMI" $((0x043868)) 24 f04f2de981df4de2ec6b9fe5137e8de2e83b9fe560808de2
check_bytes "$LIB_AL"  $((0x0958b0)) 4  b780a0e3
check_bytes "$LIB_AL"  $((0x096548)) 4  9980a0e3
check_bytes "$LIB_IA"  $((0x01de70)) 48 000052e3000098e524008de50600001a244095e5060054e37100000a070054e3040054137040d5050000000a0140a0e3
check_bytes "$LIB_PHONE" $((0x057b20)) 4 34609605

echo ""
if [ "$ERR" -eq 0 ]; then
    echo "PREFLIGHT OK : tous les fichiers correspondent au firmware 44.07.33.32_NAC-r0."
else
    echo "PREFLIGHT ECHOUÉ : exécutez 99_rollback.sh si un ancien patch est présent, sinon NE PAS APPLIQUER !"
fi
exit "$ERR"
