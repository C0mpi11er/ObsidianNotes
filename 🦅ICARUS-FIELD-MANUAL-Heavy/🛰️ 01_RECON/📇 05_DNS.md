# 05 — DNS Enumeration
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ RECON_HUB]]

> [!TLDR]
> **WHEN:** Port 53 (UDP/TCP) is open, or you have a domain name but need to map internal hosts.
>
> **FLOW:** REVERSE LOOKUP → ZONE TRANSFER → BRUTE FORCE → RECORD ANALYSIS
>
> **PRIMARY CHECKS:** `dig`, `nslookup`, `dnsrecon`, `gobuster vhost`
>
> **GOAL:** Map the internal network structure, find hidden subdomains, and identify misconfigured DNS servers.

---

## 🎯 OBJECTIVE

Extract information from DNS servers to discover internal IP addresses, hostnames, and services that are not publicly advertised. This is critical for mapping Active Directory environments.

---

# 🔎 01 — DISCOVERY

## Automated

```bash
# Comprehensive DNS Recon
dnsrecon -d inlanefreight.local -t std,axfr,srv,brute -n <DNS_SERVER_IP>

# Subdomain Brute Force
gobuster dns -d inlanefreight.local -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt
```

## Manual

### Basic Lookup

```bash
# A Record (IP Address)
dig @172.16.5.5 inlanefreight.local A

# MX Records (Mail Servers)
dig @172.16.5.5 inlanefreight.local MX

# NS Records (Name Servers)
dig @172.16.5.5 inlanefreight.local NS
```

> [!CHECK]  
> **Look for:**
> - Internal IPs (10.x.x.x, 172.16.x.x, 192.168.x.x) in public records.
> - Multiple A records for load balancing.
> - TXT records for SPF/DKIM (may reveal email structures).

---

# 🧭 02 — DECISION TREE

```text
                     DNS SERVER FOUND
                          │
                          ▼
                 Zone Transfer (AXFR)?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Full Dump      Reverse Lookup
              (Gold Mine)    (PTR Records)
                    │           │
                    ▼           ▼
              Parse Hosts    Brute Force Subdomains
                    │           │
                    ▼           ▼
              Add to Tracker  Check SRV Records
                    │           │
                    ▼           ▼
              Enumerate Hosts  Identify Services
              (SMB/LDAP)       (Kerberos/LDAP)
```

---

# 💥 03 — EXECUTION

## Attack Vector 1 — Zone Transfer (AXFR)

> [!WHEN]  
> DNS server allows unrestricted zone transfers.

### CHECK

```bash
# Test AXFR
dig axfr @172.16.5.5 inlanefreight.local
```

### EXPLOIT

If successful, you receive every record in the zone.

```bash
# Save and parse
dig axfr @172.16.5.5 <DOMAIN > zone_dump.txt
grep "A" zone_dump.txt | awk '{print $1, $5}'
```

### VERIFY

Look for internal hostnames like `dc01.internal.corp` or `fileserver.local`.

---

## Attack Vector 2 — Reverse DNS Lookup

> [!WHEN]  
> You have an IP range but no hostnames.

### CHECK

```bash
# Single PTR lookup
dig -x 172.16.5.25 @172.16.5.5

# Bulk Reverse Lookup
dnsrecon -r <START_IP>-<END_IP> -n 172.16.5.5
```

### EXPLOIT

Map IPs to hostnames to identify key servers (e.g., `10.10.10.5` → `DC01`).

---

## Attack Vector 3 — SRV Record Enumeration

> [!WHEN]  
> Looking for specific services like Kerberos or LDAP in AD.

### CHECK

```bash
# Find Domain Controllers
dig @172.16.5.5 _ldap._tcp.dc._msdcs.inlanefreight.local SRV

# Find Kerberos
dig @172.16.5.5 _kerberos._tcp.inlanefreight.local SRV
```

### NEXT

Use discovered hostnames for targeted SMB/LDAP enumeration.

---

# 🧪 04 — VERIFICATION

After enumeration:

```bash
# Verify hostname resolution
ping -c 1 <DISCOVERED_HOSTNAME>

# Cross-reference with Nmap
nmap -sL 172.16.5.0/23 | grep "inlanefreight.local"
```

> [!SUCCESS]  
> You have a list of valid hostnames and their corresponding IPs.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> DNS queries are generally low-risk, but excessive brute-forcing can trigger alerts.

### Action
- Remove temporary zone dump files.
- Consolidate discovered hosts into your Target Tracker.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
DNS ENUM
│
├── AXFR (Zone Transfer)
├── Reverse Lookup (PTR)
├── Subdomain Brute Force
├── SRV Records (AD Services)
└── Map Hosts to IPs
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command|
|---|---|
|Zone Transfer|`dig axfr @172.16.5.25 inlanefreight.local`|
|Reverse Lookup|`dig -x 172.16.5.25 @172.16.5.5`|
|SRV Record|`dig @172.16.5.25 _ldap._tcp.inlanefreight.local SRV`|
|Brute Force|`gobuster dns -d inlanefreight.local -w <WORDLIST>`|
|Full Recon|`dnsrecon -d inlanefreight.local -n 172.16.5.25`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Attack Vector|Detection|Mitigation|
|---|---|---|
|AXFR|Single large query|Restrict AXFR to secondary NS|
|Brute Force|High volume NXDOMAIN|Rate limit DNS queries|
|Reverse Lookup|Sequential PTR queries|Disable unnecessary PTR records|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **DNS is the phonebook of the network.** If you can read the whole book (AXFR), you know everyone's address.

> [!TLDR]  
> **1. Try AXFR → 2. Reverse Lookup → 3. Brute Force → 4. Check SRV → 5. Map Targets.**

---

Next: **06_OSINT**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ RECON_HUB]]  ·  Manual home → [[README]]

