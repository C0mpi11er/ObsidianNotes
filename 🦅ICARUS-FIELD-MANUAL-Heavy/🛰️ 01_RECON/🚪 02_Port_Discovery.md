# 🚪 02_Port_Discovery
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ RECON_HUB]]

> [!TLDR]
> **WHEN:** Live hosts identified; need to map open ports and services.
>
> **FLOW:** FAST SCAN → FULL SCAN → UDP SCAN → SERVICE DETECTION
>
> **PRIMARY CHECKS:** `rustscan`, `nmap -p-`, `masscan`
>
> **GOAL:** Identify all open TCP/UDP ports to determine the attack surface.

---

## 🎯 OBJECTIVE

Discover every open port on target hosts. Missing a single high-numbered port (e.g., 8080, 8443, 6379) can mean missing the entire entry point.

---

# 🔎 01 — DISCOVERY

## Automated (Speed)

```bash
# Rustscan: Fastest initial sweep (finds open ports in seconds)
rustscan -a 172.16.5.25 --ulimit 5000 -- -sC -sV -oA nmap_rust

# Masscan: Extreme speed for large subnets (use with caution)
sudo masscan -p1-65535 172.16.5.25 --rate=1000 -e tun0
```

## Manual (Precision)

### Nmap Full TCP

```bash
# Standard full scan
nmap -p- -T4 -v 172.16.5.25 -oA nmap_full_tcp
```

### Nmap Top Ports

```bash
# Quick check of most common 1000 ports
nmap --top-ports 1000 -T4 172.16.5.25
```

> [!CHECK]  
> **Look for:**
> - Non-standard ports running standard services (e.g., SSH on 2222).
> - High ports ( > 10000) often used for custom apps.
> - Filtered ports (may indicate firewall rules).

---

# 🧭 02 — DECISION TREE

```text
                     LIVE HOST
                          │
                          ▼
                 Speed Required?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Rustscan/Masscan  Nmap -p-
                    │           │
                    ▼           ▼
              Open Ports?     Open Ports?
                    │           │
                   YES          YES
                    │           │
                    ▼           ▼
              Service Detect  Service Detect
              (-sV -sC)       (-sV -sC)
                    │           │
                    ▼           ▼
              UDP Scan?       UDP Scan?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              nmap -sU        Proceed to Enum
```

---

# 💥 03 — EXECUTION

## Vector 1 — Rapid TCP Sweep

> [!WHEN]  
> Starting enumeration on a new host.

### CHECK
```bash
# Verify target is up
ping -c 1 172.16.5.25
```

### EXPLOIT
```bash
# Rustscan pipeline (Fast find + Nmap detail)
rustscan -a 172.16.5.25 --ulimit 5000 -- -sC -sV -oA nmap_quick
```

### VERIFY
Check `nmap_quick.nmap` for open ports.

---

## Vector 2 — Comprehensive TCP Scan

> [!WHEN]  
> Rustscan misses ports or you need a definitive record.

### EXPLOIT
```bash
# Full port range, aggressive timing
nmap -p- -T4 -v --min-rate 1000 172.16.5.25 -oA nmap_full
```

> [!WARNING]  
> `-T4` can be noisy. Use `-T3` if IDS evasion is needed.

---

## Vector 3 — UDP Discovery

> [!WHEN]  
> TCP scan complete; looking for DNS, SNMP, SIP, or NFS.

### EXPLOIT
```bash
# Top 100 UDP ports (fast)
nmap -sU --top-ports 100 -T4 172.16.5.25 -oA nmap_udp_top

# Specific critical UDP ports
nmap -sU -p 53,69,161,162,500,514,1900 172.16.5.25 -oA nmap_udp_crit
```

> [!CHECK]  
> UDP scanning is slow and unreliable. Focus on specific services if time is tight.

---

# 🧪 04 — VERIFICATION

After scanning:

```bash
# Consolidate open ports
grep "open" nmap_full.nmap | awk '{print $1}' | cut -d'/' -f1 | sort -n | tr '\n' ','
```

> [!SUCCESS]  
> List of open ports matches expected services (e.g., 80, 443, 445).

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Manage output files.

```bash
# Merge results if multiple scans were run
cat nmap_*.nmap > master_ports.txt
rm nmap_rust.xml nmap_quick.xml # Keep only essential
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
PORT DISCOVERY
│
├── Fast Scan (Rustscan)
├── Full Scan (Nmap -p-)
├── UDP Scan (Critical Ports)
└── Service Detect (-sV -sC)
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command|
|---|---|
|Fast Sweep|`rustscan -a 172.16.5.25 -- -sC -sV`|
|Full TCP|`nmap -p- -T4 172.16.5.25`|
|Top 1000|`nmap --top-ports 1000 172.16.5.25`|
|UDP Top 100|`nmap -sU --top-ports 100 172.16.5.25`|
|Specific UDP|`nmap -sU -p 53,161 172.16.5.25`|
|Extract Ports|`grep "open" file.nmap \| cut -d'/' -f1`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Technique|Detection Risk|Mitigation|
|---|---|---|
|Rustscan|High (burst)|Use `--ulimit` to control rate|
|Nmap -p-|Medium|Use `-T2` for stealth|
|UDP Scan|Low (slow)|Target specific ports only|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **If it’s not open, you can’t exploit it.** But if you miss an open port, you miss the box. Always verify with a full scan if time permits.

> [!TLDR]  
> **1. Rustscan (Fast) → 2. Nmap -p- (Complete) → 3. UDP (Specific) → 4. Log Results.**

---

Next: **03_Service_Enumeration**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ RECON_HUB]]  ·  Manual home → [[README]]

