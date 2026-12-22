# 📡 01_Host_Discovery
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ RECON_HUB]]

> [!TLDR]
> **WHEN:** Mapping a new subnet or identifying live targets in scope.
>
> **FLOW:** ICMP → ARP → TCP/UDP PROBE → DOCUMENT
>
> **PRIMARY CHECKS:** `ping`, `arp-scan`, `nmap -sn`, `masscan`
>
> **GOAL:** Accurately identify all live hosts while minimizing noise and false negatives.

---

## 🎯 OBJECTIVE

Determine which IP addresses are active within the target scope using multiple discovery methods to account for firewall filtering and host configurations.

---

# 🔎 01 — DISCOVERY

## Automated (Broad Sweep)

```bash
# Fast ICMP + ARP sweep (Local Network)
sudo arp-scan -l --interface=tun0

# Nmap Ping Sweep (Routed Networks)
nmap -sn -T4 172.16.5.0/23/24 -oG hosts_live.gnmap
```

## Manual (Targeted)

### ICMP Echo

```bash
# Standard ping
ping -c 3 172.16.5.25

# Parallel ping sweep
fping -a -g 172.16.5.0/23/24 2>/dev/null
```

### TCP SYN Probe

> [!CHECK]  
> Use when ICMP is blocked by firewalls. Common ports: 80, 443, 22, 445.

```bash
nmap -sn -PS80,443,22,445 172.16.5.0/23/24
```

---

# 🧭 02 — DECISION TREE

```text
                     NEW SUBNET
                          │
                          ▼
                 Local Segment?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              ARP Scan       ICMP Sweep
              (arp-scan)     (nmap -sn)
                    │           │
                    ▼           ▼
              Hosts Found?   Hosts Found?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Log to Tracker  TCP SYN Probe
                              (-PS80,443)
                                    │
                                    ▼
                              Hosts Found?
                                    │
                                   YES
                                    │
                                    ▼
                              Log to Tracker
```

---

# 💥 03 — EXECUTION

## Vector 1 — ARP Discovery (Layer 2)

> [!WHEN]  
> Target is on the same broadcast domain / VLAN.

### CHECK
```bash
ip route | grep tun0  # Confirm interface
```

### EXPLOIT
```bash
sudo arp-scan -l --interface=tun0
```

### VERIFY
Cross-reference MAC vendors to identify device types (Windows, Linux, Printer, etc.).

---

## Vector 2 — ICMP Discovery (Layer 3)

> [!WHEN]  
> Target is across a router / VPN tunnel.

### CHECK
```bash
# Verify routing
traceroute -m 5 <KNOWN_HOST>
```

### EXPLOIT
```bash
nmap -sn -T4 172.16.5.0/23/24 -oG hosts_icmp.gnmap
grep "Up" hosts_icmp.gnmap | awk '{print $2}' > live_hosts.txt
```

### NEXT
```text
Hosts found?
 ├── YES → Proceed to Port Discovery
 └── NO  → Try TCP SYN or UDP probes
```

---

## Vector 3 — TCP SYN Discovery

> [!WHEN]  
> ICMP is filtered; need to bypass stateless firewalls.

### EXPLOIT
```bash
# Probe common services
nmap -sn -PS21,22,23,25,53,80,110,139,443,445,3389 172.16.5.0/23/24 -oG hosts_tcp.gnmap
```

> [!WARNING]  
> This generates more traffic than ICMP. Use `-T3` if stealth is required.

---

# 🧪 04 — VERIFICATION

After discovery:

```bash
# Consolidate results
sort -u hosts_*.txt > all_live_hosts.txt
wc -l all_live_hosts.txt
```

> [!SUCCESS]  
> Live host count matches expectations based on scope documentation.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Remove intermediate scan files to keep workspace clean.

```bash
rm hosts_icmp.gnmap hosts_tcp.gnmap
# Keep only consolidated list and nmap XML output
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
HOST DISCOVERY
│
├── Local? → ARP Scan
├── Routed? → ICMP Sweep
├── Filtered? → TCP SYN Probe
└── Always → Log to Target Tracker
```

---

# ⚡ 07 — QUICK REFERENCE

|Method|Command|Best For|
|---|---|---|
|ARP|`sudo arp-scan -l`|Local segment|
|ICMP|`nmap -sn 172.16.5.0/23`|Routed networks|
|TCP SYN|`nmap -sn -PS80,443 172.16.5.0/23`|ICMP-filtered|
|Parallel Ping|`fping -a -g 172.16.5.0/23/24`|Fast bulk check|
|Extract IPs|`grep "Up" *.gnmap \| awk '{print $2}'`|Parsing results|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Technique|Detection Risk|Mitigation|
|---|---|---|
|ARP Scan|High (broadcast)|Limit to local segment only|
|ICMP Sweep|Medium|Use `-T2` for stealth|
|TCP SYN|Medium-High|Target only essential ports|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **No single method finds everything.** Firewalls block ICMP; routers block ARP. Layer your discovery techniques.

> [!TLDR]  
> **1. ARP (local) → 2. ICMP (routed) → 3. TCP SYN (filtered) → 4. Consolidate & Track.**

---

Next: **02_Port_Discovery**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ RECON_HUB]]  ·  Manual home → [[README]]

