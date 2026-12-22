# 🛠️ 03_Service_Enumeration
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ RECON_HUB]]

> [!TLDR]
> **WHEN:** Open ports identified; need to determine exact software, version, and configuration.
>
> **FLOW:** BANNER GRAB → VERSION DETECT → SCRIPT SCAN → MANUAL PROBE
>
> **PRIMARY CHECKS:** `nmap -sV`, `nc`, `openssl`, `curl`
>
> **GOAL:** Identify specific service versions to find CVEs and misconfigurations.

---

## 🎯 OBJECTIVE

Move beyond "Port 80 is open" to "Apache 2.4.49 is running on Port 80." Precise versioning allows for targeted exploit selection and vulnerability assessment.

---

# 🔎 01 — DISCOVERY

## Automated (Nmap)

```bash
# Standard Service + Version + Default Scripts
nmap -sV -sC -p <PORTS> 172.16.5.25 -oA nmap_enum

# Aggressive Scan (OS Detect + Version + Scripts + Traceroute)
nmap -A -p <PORTS> 172.16.5.25 -oA nmap_aggressive
```

## Manual (Banner Grabbing)

```bash
# TCP Banner Grab
nc -nv 172.16.5.25 <PORT>
# Type: HEAD / HTTP/1.0 [Enter] [Enter]

# SSL/TLS Banner
openssl s_client -connect 172.16.5.25:443
```

> [!CHECK]  
> **Look for:**
> - Exact version numbers (e.g., `OpenSSH_7.4p1`).
> - Server headers (e.g., `Server: Microsoft-IIS/10.0`).
> - Certificate details (CN, SAN, Expiry).

---

# 🧭 02 — DECISION TREE

```text
                     OPEN PORT
                          │
                          ▼
                 Is it Web (80/443)?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              HTTP Enum       Protocol-Specific
              (See Web Sec)   Enum (FTP/SMB/etc)
                    │           │
                    ▼           ▼
              Check Certs     Banner Grab
              (SSL/TLS)       (nc/openssl)
                    │           │
                    ▼           ▼
              Version Match?  Version Match?
                    │           │
                   YES          YES
                    │           │
                    ▼           ▼
              Search CVEs     Search CVEs
              (searchsploit)  (searchsploit)
```

---

# 💥 03 — EXECUTION

## Vector 1 — Nmap Service Detection

> [!WHEN]  
> Initial enumeration of any open port.

### CHECK
```bash
# Verify port is still open
nmap -p <PORT> 172.16.5.25
```

### EXPLOIT
```bash
# Detailed version detection
nmap -sV --version-intensity 5 -p <PORT> 172.16.5.25
```

### VERIFY
Check output for `Service Info` or `OS Details`.

---

## Vector 2 — Manual Protocol Probing

> [!WHEN]  
> Nmap returns "unknown" or generic service name.

### ACTION
```bash
# SSH
ssh -v user@172.16.5.25 -p <PORT>

# SMTP
nc -nv 172.16.5.25 25
EHLO example.com

# FTP
ftp 172.16.5.25 <PORT>
# Or anonymous login attempt
```

> [!WARNING]  
> Some services may disconnect if invalid data is sent. Use `-v` (verbose) in clients to see handshake details.

---

## Vector 3 — SSL/TLS Inspection

> [!WHEN]  
> Ports 443, 8443, 993, 995, etc.

### ACTION
```bash
# Get Certificate Details
echo | openssl s_client -connect 172.16.5.25:443 -servername 172.16.5.25 2>/dev/null | openssl x509 -noout -dates -subject -issuer

# Check for Weak Ciphers
nmap --script ssl-enum-ciphers -p 443 172.16.5.25
```

### NEXT
```text
Cert CN matches IP?
 ├── YES → Valid Host
 └── NO  → Check for Virtual Hosts
```

---

# 🧪 04 — VERIFICATION

After enumeration:

```bash
# Search for known vulnerabilities
searchsploit <SERVICE> <VERSION>
sploits <SERVICE> <VERSION> # If using Sploitus
```

> [!SUCCESS]  
> You have a specific version number and a list of potential CVEs.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Keep notes organized by service.

### Action
- Move detailed script outputs to specific service notes (e.g., `01_FTP.md`).
- Delete temporary pcap files if Wireshark was used.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
SERVICE ENUM
│
├── Nmap -sV (Version)
├── Nmap -sC (Scripts)
├── Manual Banner (nc/openssl)
├── Check CVEs (searchsploit)
└── Map to Specific Enum Note
```

---

# ⚡ 07 — QUICK REFERENCE

|Service|Command|
|---|---|
|Generic Version|`nmap -sV -p <PORT> 172.16.5.25`|
|HTTP Header|`curl -I http://172.16.5.25:<PORT>`|
|SSH Version|`ssh -v 172.16.5.25 -p <PORT>`|
|SSL Cert|`openssl s_client -connect 172.16.5.25:443`|
|SMB Version|`nmap --script smb-os-discovery -p 445 172.16.5.25`|
|CVE Search|`searchsploit <Service> <Version>`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Technique|Detection Risk|Mitigation|
|---|---|---|
|Nmap Scripts|Medium|Use `-sV` only if scripts trigger IDS|
|Banner Grab|Low|Standard protocol handshake|
|SSL Enum|Low-Medium|Passive certificate reading|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Version numbers are keys.** A generic "HTTP" tells you nothing. "Apache 2.4.49" tells you exactly which exploit to try.

> [!TLDR]  
> **1. Nmap -sV → 2. Manual Banner → 3. Check CVEs → 4. Proceed to Specific Enum.**

---

Next: **04_UDP**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ RECON_HUB]]  ·  Manual home → [[README]]

