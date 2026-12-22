#!/usr/bin/env bash
#
# enum.sh - one-shot nmap enumeration so you never type the same 4 commands again.
#
#   TCP full sweep  ->  extract open ports  ->  service/script scan  ->  UDP top 100
#
# Usage:
#   ./enum.sh <ip> [name]
#
# Examples:
#   ./enum.sh 172.16.5.25
#   ./enum.sh 10.129.1.14 dc01
#
# Output: scans/<name-or-ip>/{tcp_full,tcp_services,udp_top100}.{nmap,gnmap,xml}
#
# Requires: nmap + sudo.  Flags via env:
#   RATE=2000   SKIP_UDP=1   ./enum.sh <ip>

set -uo pipefail

# ---- colors ----
R='\033[0;31m'; G='\033[0;32m'; Y='\033[1;33m'; B='\033[0;36m'; D='\033[2m'; N='\033[0m'
say(){ echo -e "${B}[*]${N} $*"; }
ok(){  echo -e "${G}[+]${N} $*"; }
warn(){ echo -e "${Y}[!]${N} $*"; }
die(){ echo -e "${R}[x]${N} $*" >&2; exit 1; }

# ---- args ----
TARGET="${1:-}"
NAME="${2:-$TARGET}"
RATE="${RATE:-1000}"
[ -z "$TARGET" ] && die "Usage: $0 <ip> [name]"
command -v nmap >/dev/null 2>&1 || die "nmap is not installed."

OUT="scans/${NAME}"
mkdir -p "$OUT"

echo -e "${R}"
echo "  ____ _____ _   _ _   _ __  __ "
echo " | ___|  ___| \ | | | | |  \/  |   ICARUS recon"
echo " |  _| |  _| |  \| | | | | |\/| |   target: ${TARGET}"
echo " |___|_|___|_| \__|\___/|_|  |_|   out:    ${OUT}/"
echo -e "${N}"

START=$(date +%s)

# ---- 1. full TCP port sweep ----
say "[1/3] Full TCP sweep (all 65535 ports, --min-rate ${RATE})..."
sudo nmap -Pn -p- --min-rate "$RATE" -T4 --reason "$TARGET" -oA "$OUT/tcp_full" >/dev/null \
  || die "TCP sweep failed."

# ---- 2. extract open ports ----
PORTS=$(grep -E '^[0-9]+/tcp[[:space:]]+open' "$OUT/tcp_full.nmap" | cut -d/ -f1 | paste -sd, -)

if [ -z "$PORTS" ]; then
  warn "No open TCP ports found."
else
  ok "Open TCP ports: ${G}${PORTS}${N}"
  # ---- 3. targeted service/script scan ----
  say "[2/3] Service + default-script scan on open ports..."
  sudo nmap -Pn -sC -sV --reason -p "$PORTS" "$TARGET" -oA "$OUT/tcp_services" >/dev/null \
    || warn "Service scan hit an error (partial results may be saved)."
  ok "Service scan -> ${OUT}/tcp_services.nmap"
fi

# ---- 4. UDP top 100 ----
if [ "${SKIP_UDP:-0}" = "1" ]; then
  warn "Skipping UDP (SKIP_UDP=1)."
else
  say "[3/3] UDP top-100 scan (slower, be patient)..."
  sudo nmap -Pn -sU --top-ports 100 -sV --reason "$TARGET" -oA "$OUT/udp_top100" >/dev/null \
    || warn "UDP scan hit an error (partial results may be saved)."
  UDP=$(grep -E '^[0-9]+/udp[[:space:]]+open([[:space:]]|$)' "$OUT/udp_top100.nmap" \
        | grep -v 'open|filtered' | cut -d/ -f1 | paste -sd, -)
  [ -n "$UDP" ] && ok "Open UDP ports: ${G}${UDP}${N}" || warn "No clearly-open UDP ports."
fi

# ---- summary ----
END=$(date +%s); MIN=$(( (END-START)/60 )); SEC=$(( (END-START)%60 ))
echo
echo -e "${R}--- done in ${MIN}m ${SEC}s ---${N}"
echo -e "${D}results:${N} $OUT/"
[ -n "$PORTS" ] && echo -e "${D}next:${N} review ${OUT}/tcp_services.nmap, then hit each service's enum note"
