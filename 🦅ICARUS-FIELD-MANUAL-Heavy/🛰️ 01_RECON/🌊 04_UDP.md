# 04 — UDP Enumeration
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ RECON_HUB]]

> [!TLDR]
> **WHEN:** TCP scan is complete; need to find stateless services (DNS, SNMP, NFS, SIP).
>
> **FLOW:** TARGETED SCAN → SERVICE PROBE → EXPLOIT MISCONFIG
>
> **PRIMARY CHECKS:** `nmap -sU`, `snmpwalk`, `showmount`, `dig`
>
> **GOAL:** Identify open UDP ports and exploit common misconfigurations in stateless protocols.

---

## 🎯 OBJECTIVE

Discover services that do not use TCP handshakes. These are often overlooked but can provide critical information (SNMP) or access vectors (NFS, TFTP).

---

# 🔎 01 — DISCOVERY

## Automated (Scanning)

```bash
# Top 100 UDP Ports (Fastest useful scan)
nmap -sU --top-ports 100 -T4 172.16.5.25 -oA udp_top100

# Specific Critical Ports
nmap -sU -p 53,69,161,162,500,514,1900,2049,111 172.16.5.25 -oA udp_crit
```

## Manual (Probing)

```bash
# DNS Check
dig @172.16.5.25 version.bind CH TXT

# SNMP Check
snmpwalk -v2c -c public 172.16.5.25

# NFS Check
showmount -e 172.16.5.25
```

> [!CHECK]  
> **Look for:**
> - `open|filtered`: Nmap cannot confirm if it's open.
> - `open`: Confirmed service.
> - Common communities: `public`, `private`, `manager`.

---

# 🧭 02 — DECISION TREE

```text
                     UDP PORT FOUND
                          │
                          ▼
                 Identify Service?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Protocol Specific  Try Banner Grab
              Enum               (nc -vu)
                    │           │
                    ▼           ▼
              Is it SNMP?      Is it DNS?
                    │           │
                   YES          YES
                    │           │
                    ▼           ▼
              snmpwalk       dig/nslookup
              (Public Comm?)  (Zone Transfer?)
                    │           │
                   YES          YES
                    │           │
                    ▼           ▼
              Dump Info       Dump Records
                    │           │
                    ▼           ▼
              Is it NFS?     Is it TFTP?
                    │           │
                   YES          YES
                    │           │
                    ▼           ▼
              showmount      tftp GET
              (No Root Squash?) (Readable Files?)
```

---

# 💥 03 — EXECUTION

## Vector 1 — SNMP Enumeration

> [!WHEN]  
> Port 161/162 is open.

### CHECK
```bash
# Test community strings
onesixtyone -c /usr/share/seclists/Discovery/SNMP/common-snmp-community-strings.txt 172.16.5.25
```

### EXPLOIT
```bash
# Dump entire MIB tree (if 'public' works)
snmpwalk -v2c -c public 172.16.5.25 > snmp_dump.txt

# Extract specific info
snmpwalk -v2c -c public 172.16.5.25 1.3.6.1.2.1.25.4.2.1.2 # Running Processes
snmpwalk -v2c -c public 172.16.5.25 1.3.6.1.4.1.77.1.2.25 # Windows Users
```

### VERIFY
Check `snmp_dump.txt` for usernames, processes, or installed software.

---

## Vector 2 — NFS Enumeration

> [!WHEN]  
> Port 2049 (NFS) and 111 (RPCBind) are open.

### CHECK
```bash
# List exported shares
showmount -e 172.16.5.25
rpcinfo -p 172.16.5.25
```

### EXPLOIT
```bash
# Mount the share locally
mkdir /tmp/nfs_mount
sudo mount -t nfs 172.16.5.25:/shared_folder /tmp/nfs_mount

# Check permissions
ls -la /tmp/nfs_mount
```

> [!WARNING]  
> If `no_root_squash` is enabled, you can write files as root on the target.

### NEXT
```text
Writable?
 ├── YES → Copy SSH key or SUID binary
 └── NO  → Check for readable sensitive files
```

---

## Vector 3 — DNS Enumeration

> [!WHEN]  
> Port 53 is open.

### CHECK
```bash
# Check for Zone Transfer (AXFR)
dig axfr @172.16.5.25 inlanefreight.local

# Enumerate subdomains
dnsrecon -d inlanefreight.local -t axfr -n 172.16.5.25
```

### EXPLOIT
If AXFR is allowed, you get a full map of the domain's internal hosts.

---

# 🧪 04 — VERIFICATION

After enumeration:

```bash
# Verify SNMP data
grep "HR-MIB" snmp_dump.txt | head

# Verify NFS access
touch /tmp/nfs_mount/test_file
ls -l /tmp/nfs_mount/test_file
```

> [!SUCCESS]  
> You have extracted user lists, process info, or mounted a remote filesystem.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Unmount NFS shares to avoid permission errors later.

```bash
sudo umount /tmp/nfs_mount
rmdir /tmp/nfs_mount
rm snmp_dump.txt
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
UDP ENUM
│
├── Scan Top 100 (-sU)
├── SNMP → snmpwalk (public)
├── NFS → showmount → mount
├── DNS → dig axfr
└── TFTP → tftp GET
```

---

# ⚡ 07 — QUICK REFERENCE

|Service|Port|Command|
|---|---|---|
|SNMP|161|`snmpwalk -v2c -c public 172.16.5.25`|
|NFS|2049|`showmount -e 172.16.5.25`|
|DNS|53|`dig axfr @172.16.5.25 inlanefreight.local`|
|TFTP|69|`tftp 172.16.5.25 GET file`|
|RPCBind|111|`rpcinfo -p 172.16.5.25`|
|Scan|All|`nmap -sU --top-ports 100 172.16.5.25`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Service|Risk|Mitigation|
|---|---|---|
|SNMP|Info Leak|Change default community strings|
|NFS|RCE/Access|Use `root_squash`; restrict IPs|
|DNS|Recon|Disable AXFR for external clients|
|TFTP|Data Theft|Disable if not needed|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **UDP is stateless.** Scans are slower and less reliable. Focus on high-value targets: SNMP for info, NFS for access.

> [!TLDR]  
> **1. Scan Top 100 → 2. SNMP Walk → 3. NFS Mount → 4. DNS AXFR → 5. Exploit.**

---

Next: **05_DNS**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ RECON_HUB]]  ·  Manual home → [[README]]

