# Initial Domain Enumeration — Active Directory Reconnaissance
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR]
> **WHEN:** Starting an Active Directory penetration test unauthenticated or with low-privileged credentials in a grey-box, non-evasive engagement.
>
> **FLOW:** PASSIVE ANALYSIS → ACTIVE HOST DISCOVERY → SERVICE ENUMERATION → USER ENUMERATION → DOCUMENT FINDINGS
>
> **PRIMARY CHECKS:** `responder -A` → `fping -asgq` → `nmap -A -Pn` → `kerbrute userenum`
>
> **GOAL:** Systematically map the internal network, identify Domain Controllers and legacy systems, and harvest valid usernames without triggering account lockouts, IDS alerts, or system instability.

---

## 🎯 OBJECTIVE

Execute a methodical, phased reconnaissance strategy against an Active Directory environment. By progressing from passive observation to targeted active scanning, the goal is to identify critical infrastructure (Domain Controllers, SQL servers, legacy hosts), map service versions, and build a validated list of domain usernames for subsequent password spraying or targeted attacks, all while strictly adhering to operational security (OpSec) and non-evasive testing rules.

---

# 🔎 01 — DISCOVERY

## Automated

```bash
# 1. Passive Traffic Analysis (Non-intrusive)
sudo tcpdump -i ens224 -w capture.pcap
sudo responder -I ens224 -A  # Passive analysis mode (NO poisoning)

# 2. Active Host Discovery (ICMP Sweep)
fping -asgq 172.16.5.0/23 > live_hosts.txt

# 3. Comprehensive Service Enumeration
sudo nmap -v -A -iL live_hosts.txt -oA /home/htb-student/Documents/host-enum
```

## Manual

### Passive Network Analysis
- **Wireshark:** Monitor for ARP packets (reveals active IPs like `172.16.5.5`, `172.16.5.25`) and MDNS queries (reveals hostnames like `ACADEMY-EA-WEB01.local`).
- **Responder (-A):** Passively listens for LLMNR, NBT-NS, and MDNS broadcasts to discover additional hosts and naming conventions without sending spoofed responses.

### Key Data Points to Document
| Data Point | Description | Use Cases |
|---|---|---|
| **AD Users** | Valid user accounts discovered | Password spraying, targeted phishing/attacks |
| **AD Computers** | DCs, file servers, SQL, web, Exchange | Service enumeration, lateral movement paths |
| **Key Services** | Kerberos (88), LDAP (389), DNS (53) | Protocol-specific attacks (Kerberoasting, ASREPRoast) |
| **Vulnerable Hosts** | Legacy systems (e.g., Server 2008 R2) | Quick wins, remote code execution (RCE) |

> [!CHECK]  
> **Paths to SYSTEM-Level Access (The Ultimate Goal):**
> Gaining `NT AUTHORITY\SYSTEM` on a domain-joined host provides:
> - Domain enumeration via computer account impersonation.
> - Ability to perform Kerberoasting/ASREPRoasting.
> - Net-NTLMv2 hash gathering (Inveigh) and SMB relay attacks.
> - Token impersonation and ACL abuse.
> *Common Methods:* Remote exploits (EternalBlue, MS08-067), Service abuse (SeImpersonate/Juicy Potato), Local PE, or Local Admin + PsExec.

---

# 🧭 02 — DECISION TREE

```text
                     START: UNAUTHENTICATED / LOW PRIV
                          │
                          ▼
                 Phase 1: Passive Analysis
                 (Wireshark, Responder -A)
                          │
                          ▼
                 Phase 2: Active Host Discovery
                 (fping -asgq 172.16.5.0/23)
                          │
                          ▼
                 Phase 3: Service Enumeration
                 (nmap -A -Pn on live hosts)
                          │
                          ├─► Identify Domain Controller (Ports 53, 88, 389, 445)
                          ├─► Identify Legacy Systems (e.g., IIS 7.5, SQL 2008)
                          └─► Identify Key Services (MSSQL, RDP, SMB)
                          │
                          ▼
                 Phase 4: User Enumeration
                 (kerbrute userenum against DC)
                          │
                          ▼
                 Document Findings → Plan Next Phase
                 (Password Spraying, Vulnerability Assessment)
```

---

# 💥 03 — ENUMERATION VECTORS

## Vector 1 — Passive Network Analysis

> [!WHEN]  
> You need to map the network with zero risk of triggering intrusion detection systems or destabilizing fragile systems (e.g., ICS/SCADA).

### EXECUTE
```bash
# GUI Traffic Analysis
sudo -E wireshark

# Command Line Traffic Capture
sudo tcpdump -i ens224

# Passive Responder (Listens only, does not poison)
sudo responder -I ens224 -A
```

---

## Vector 2 — Active Host Discovery

> [!WHEN]  
> Passive analysis yields limited results, and you need a fast, low-noise way to identify live hosts across a subnet.

### EXECUTE
```bash
# Quick ICMP sweep with summary statistics
fping -asgq 172.16.5.0/23

# Flags:
# -a : Show targets that are alive
# -s : Print stats at end of scan
# -g : Generate target list from CIDR
# -q : Quiet (don't show per-target ping results)
```

---

## Vector 3 — Service & Version Enumeration

> [!WHEN]  
> Live hosts are identified, and you need to determine OS versions, running services, and potential vulnerabilities.

### EXECUTE
```bash
# Targeted aggressive scan against specific hosts
sudo nmap -A -v -Pn 172.16.5.5

# Network-wide scan with grepable output for easy parsing
sudo nmap -A -Pn -T5 -oG ./nmapOutput 172.16.5.0/23
```

### CRITICAL TARGET ANALYSIS
**Domain Controller (e.g., 172.16.5.5):**
- `53/tcp`: Simple DNS Plus
- `88/tcp`: Microsoft Windows Kerberos
- `389/tcp`, `3268/tcp`: Active Directory LDAP
- `445/tcp`: Microsoft-DS (SMB)
- `3389/tcp`: Microsoft Terminal Services (RDP)

**Legacy System (e.g., 172.16.5.100):**
- `80/tcp`: Microsoft IIS httpd 7.5
- `445/tcp`: Windows Server 2008 R2 Standard 7600
- `1433/tcp`: Microsoft SQL Server 2008 R2
> [!WARNING]  
> Legacy systems present high-value targets for exploits like EternalBlue (MS17-010) or MS08-067. **Always get explicit client approval** before exploiting to avoid catastrophic system instability (Blue Screen of Death).

---

## Vector 4 — Kerberos User Enumeration

> [!WHEN]  
> You need to build a list of valid domain usernames for password spraying, but want to avoid triggering account lockout policies or noisy authentication logs.

### SETUP & EXECUTE
```bash
# 1. Clone and compile Kerbrute
git clone https://github.com/ropnop/kerbrute.git
cd kerbrute
make all
sudo mv kerbrute_linux_amd64 /usr/local/bin/kerbrute

# 2. Enumerate users against the Domain Controller
kerbrute userenum -d INLANEFREIGHT.LOCAL --dc 172.16.5.5 jsmith.txt -o valid_ad_users
```

### EXPECTED OUTPUT
```text
[+] VALID USERNAME:       jjones@INLANEFREIGHT.LOCAL
[+] VALID USERNAME:       sbrown@INLANEFREIGHT.LOCAL  
...
Done! Tested 48705 usernames (56 valid) in 9.940 seconds
```
> [!CHECK]  
> **Benefits:** Stealthy (Kerberos pre-auth failures often do not generate standard security logs), extremely fast, and builds a highly targeted list for subsequent password spraying.

---

# 🧪 04 — VERIFICATION (Lab Context)

After enumeration, validate findings against known targets or lab questions.

### Verify Domain Controller Identity
```bash
# Check SSL-Cert details under port 3389 (RDP) or 636 (LDAPS)
sudo nmap -A -v -Pn 172.16.5.5
```
> [!SUCCESS]  
> **Lab Answer 1:** CommonName of host `172.16.5.5` is `ACADEMY-EA-DC01.INLANEFREIGHT.LOCAL`.

### Verify Specific Service Versions
```bash
# Extract specific service versions from grepable Nmap output
awk '/1433\/open/ {print $2}' nmapOutput
grep "Microsoft SQL Server 2019 15.00.2000.00" nmapOutput
```
> [!SUCCESS]  
> **Lab Answer 2:** Host running Microsoft SQL Server 2019 `15.00.2000.00` is `172.16.5.130`.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> While enumeration is generally non-destructive, operational security requires cleaning up artifacts to avoid leaving evidence of reconnaissance.

### Cleanup Procedures
```bash
# Stop any running passive listeners
sudo pkill responder
sudo pkill tcpdump

# Remove temporary scan files if required by engagement rules
rm -f capture.pcap nmapOutput valid_ad_users

# Format and consolidate final findings for the report
cat valid_ad_users | cut -d@ -f1 > final_usernames.txt
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
INITIAL AD ENUMERATION WORKFLOW
│
├── 1. PASSIVE RECON
│    └── Wireshark / Responder -A → Find IPs & Hostnames silently
│
├── 2. ACTIVE DISCOVERY
│    └── fping -asgq 172.16.5.0/23 → Filter down to live hosts only
│
├── 3. SERVICE ENUMERATION
│    ├── Nmap -A -Pn on DC (Look for 88, 389, 445)
│    └── Nmap -A -Pn on Legacy (Look for 1433, 80, 445)
│
├── 4. USER ENUMERATION
│    └── kerbrute userenum -d DOMAIN --dc 172.16.5.25 wordlist.txt
│
└── 5. DOCUMENT & PLAN
     ├── Save all outputs (-oA)
     └── Plan next phase: Password Spraying or Vulnerability Assessment
```

---

# ⚡ 07 — QUICK REFERENCE

| Goal | Command / Syntax |
|---|---|
| **Passive Responder** | `sudo responder -I ens224 -A` |
| **ICMP Sweep** | `fping -asgq 172.16.5.0/23` |
| **Nmap Aggressive** | `sudo nmap -A -v -Pn 172.16.5.25` |
| **Nmap Network Grep** | `sudo nmap -A -Pn -T5 -oG ./nmapOutput 172.16.5.0/23` |
| **Compile Kerbrute** | `make all && sudo mv kerbrute_linux_amd64 /usr/local/bin/kerbrute` |
| **Kerbrute Userenum** | `kerbrute userenum -d inlanefreight.local --dc 172.16.5.5 /usr/share/wordlists/rockyou.txt -o <output>` |
| **Extract Open Ports** | `awk '/<PORT>\/open/ {print $2}' nmap_output.gnmap` |
| **Format Usernames** | `cat valid_users \| cut -d@ -f1 > usernames.txt` |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Enumeration Activity | Detection Signature | Mitigation |
|---|---|---|
| **ICMP Sweeps (fping)** | Spike in ICMP Echo Request/Reply traffic; IDS alerts on rapid sequential pings. | Configure host-based firewalls to drop ICMP; monitor for volumetric ICMP anomalies. |
| **Nmap Service Scans** | Rapid sequential TCP SYN packets to multiple ports; distinct Nmap TTL/window sizes. | Deploy IDS/IPS signatures for Nmap scan patterns; rate-limit connection attempts. |
| **Kerbrute Userenum** | High volume of Kerberos AS-REQ packets with `PREAUTH_FAILED` (Event ID 4771). | Monitor for abnormal spikes in Event ID 4771 from a single source IP; implement account lockout thresholds (use cautiously). |
| **Passive Responder** | Difficult to detect directly, but anomalous MDNS/LLMNR traffic spikes may indicate an attacker is listening. | Disable LLMNR and NetBIOS via Group Policy to reduce the attack surface for active poisoning later. |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **The vulnerability is not "the network is accessible."**
> 
> The vulnerability is **the lack of network segmentation, the presence of unpatched legacy systems, and the ability to silently enumerate valid usernames via Kerberos pre-authentication, which lays the groundwork for all subsequent domain compromise.**

> [!TLDR]  
> **1. Start passive (Responder -A) → 2. Sweep live hosts (fping) → 3. Enumerate services (Nmap -A) → 4. Enumerate users (Kerbrute) → 5. Document everything (-oA) → 6. Plan the attack.**

> [!WARNING]  
> **Operational Security is paramount.** Always start passive. Understand the engagement rules regarding evasive vs. non-evasive testing. Legacy systems (like Windows Server 2008 R2) are highly fragile; aggressive scanning or exploitation can cause immediate denial of service. Always document scan outputs with `-oA` to avoid rescanning and generating unnecessary noise.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

