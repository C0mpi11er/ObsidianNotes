# ⚙️ ENUM AUTOMATION — `enum.sh`

> [!forge] Stop retyping nmap
> One script, one IP → full TCP sweep → auto-extract open ports → service/script scan → UDP top 100. Kills the recon monotony. Output lands in `scans/<ip>/`.
> 🗂️ Section hub → [[🗂️ RECON_HUB]]  ·  🏛️ [[🏛️ HOME]]

---

## 🚀 USAGE
```bash
chmod +x enum.sh
./enum.sh 10.129.1.14            # IP as folder name
./enum.sh 10.129.1.14 dc01      # friendly folder name

RATE=2000 ./enum.sh 10.129.1.14  # faster sweep for labs
SKIP_UDP=1 ./enum.sh 10.129.1.14 # skip the slow UDP pass
```

## 🧭 WHAT IT RUNS
1. **Full TCP** — `nmap -Pn -p- --min-rate 1000 -T4 --reason`
2. **Extract** open ports from the result
3. **Service + scripts** — `nmap -sC -sV` on only those ports
4. **UDP top-100** — `nmap -sU --top-ports 100 -sV`

> [!oracle] Then what?
> Feed the open ports into [[🗂️ ENUM_HUB]] — every service has its own enum note. SMB/LDAP/MSSQL/Kerberos = loud free wins; chase those first.

## 📜 THE SCRIPT
> [!scroll] Full source lives beside this note as `enum.sh` in `01_RECON/`.
```bash
#!/usr/bin/env bash
# enum.sh - one-shot nmap enumeration. ./enum.sh <ip> [name]
set -uo pipefail
TARGET="${1:-}"; NAME="${2:-$TARGET}"; RATE="${RATE:-1000}"
[ -z "$TARGET" ] && { echo "Usage: $0 <ip> [name]"; exit 1; }
command -v nmap >/dev/null || { echo "nmap not installed"; exit 1; }
OUT="scans/${NAME}"; mkdir -p "$OUT"
echo "[*] Full TCP sweep..."
sudo nmap -Pn -p- --min-rate "$RATE" -T4 --reason "$TARGET" -oA "$OUT/tcp_full" >/dev/null
PORTS=$(grep -E '^[0-9]+/tcp[[:space:]]+open' "$OUT/tcp_full.nmap" | cut -d/ -f1 | paste -sd, -)
if [ -n "$PORTS" ]; then
  echo "[+] Open: $PORTS"
  echo "[*] Service scan..."
  sudo nmap -Pn -sC -sV --reason -p "$PORTS" "$TARGET" -oA "$OUT/tcp_services" >/dev/null
fi
[ "${SKIP_UDP:-0}" = "1" ] || { echo "[*] UDP top-100..."; sudo nmap -Pn -sU --top-ports 100 -sV --reason "$TARGET" -oA "$OUT/udp_top100" >/dev/null; }
echo "[*] Done -> $OUT/"
```

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ RECON_HUB]]  ·  Next → [[🗂️ ENUM_HUB]]  ·  🏛️ Home → [[🏛️ HOME]]
