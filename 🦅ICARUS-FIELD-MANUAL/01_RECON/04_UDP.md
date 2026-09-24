# 04 — UDP Enumeration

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
nmap -sU --top-ports 100 -T4 <TARGET_IP> -oA udp_top100

# Specific Critical Ports
nmap -sU -p 53,69,161,162,500,514,1900,2049,111 <TARGET_IP> -oA udp_crit
```

## Manual (Probing)

```bash
# DNS Check
dig @<TARGET_IP> version.bind CH TXT

# SNMP Check
snmpwalk -v2c -c public <TARGET_IP>

# NFS Check
showmount -e <TARGET_IP>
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
onesixtyone -c /usr/share/seclists/Discovery/SNMP/common-snmp-community-strings.txt <TARGET_IP>
```

### EXPLOIT
```bash
# Dump entire MIB tree (if 'public' works)
snmpwalk -v2c -c public <TARGET_IP> > snmp_dump.txt

# Extract specific info
snmpwalk -v2c -c public <TARGET_IP> 1.3.6.1.2.1.25.4.2.1.2 # Running Processes
snmpwalk -v2c -c public <TARGET_IP> 1.3.6.1.4.1.77.1.2.25 # Windows Users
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
showmount -e <TARGET_IP>
rpcinfo -p <TARGET_IP>
```

### EXPLOIT
```bash
# Mount the share locally
mkdir /tmp/nfs_mount
sudo mount -t nfs <TARGET_IP>:/shared_folder /tmp/nfs_mount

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
dig axfr @<TARGET_IP> <DOMAIN>

# Enumerate subdomains
dnsrecon -d <DOMAIN> -t axfr -n <TARGET_IP>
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
|SNMP|161|`snmpwalk -v2c -c public <IP>`|
|NFS|2049|`showmount -e <IP>`|
|DNS|53|`dig axfr @<IP> <DOMAIN>`|
|TFTP|69|`tftp <IP> GET file`|
|RPCBind|111|`rpcinfo -p <IP>`|
|Scan|All|`nmap -sU --top-ports 100 <IP>`|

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