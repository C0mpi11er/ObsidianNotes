---
tags:
  - cpts
  - penetration-testing
  - active-directory-enumeration

date: "{{DATE}}"
status: complete
difficulty: intermediate

---
---
tags:
  - cpts
  - active-directory
  - enumeration
  - network-scanning
  - kerbrute
  - nmap
  - initial-access
date: "2026-08-14"
status: complete
difficulty: intermediate
---

# 🔍 Initial Enumeration of the Domain

> [!ABSTRACT] Objective
> Execute the starting phase of Active Directory penetration testing against the Inlanefreight domain. Begin from an attack host placed inside the network without domain credentials to enumerate the internal network, document findings, and find a path to domain user or SYSTEM access.

> [!INFO] Test Environment Setup
> **Client Configuration:**
> - Custom pentest VM within internal network (calls back to jump host).
> - Windows host available for tool loading.
> - Starting unauthenticated with standard domain user account available (`htb-student`).
> - **Network range:** `172.16.5.0/23`
> - **Testing approach:** Grey box, Non-evasive.

> [!CHECK] Key Objectives
> 1. **Enumerate internal network** - identify hosts, services, attack vectors.
> 2. **Document findings** for later use.
> 3. **Find domain user account** or SYSTEM access on a domain-joined host.

---

## 📡 1. Passive Network Analysis

> [!EXAMPLE] Wireshark Traffic Capture
> Monitor network traffic to identify hosts and services without sending packets.
> ```bash
> # Start Wireshark GUI
> sudo -E wireshark
> 
> # Command line alternative
> sudo tcpdump -i ens224
> ```
> **Key Findings:**
> - **ARP packets** reveal active hosts: `172.16.5.5`, `172.16.5.25`, `172.16.5.50`, `172.16.5.100`, `172.16.5.125`.
> - **MDNS queries** reveal hostnames: `ACADEMY-EA-WEB01.local`.

> [!EXAMPLE] Responder Passive Analysis
> Analyze LLMNR, NBT-NS, and MDNS traffic passively (no poisoning).
> ```bash
> # Passive analysis mode
> sudo responder -I ens224 -A
> ```
> **Benefits:** Non-intrusive reconnaissance, discovers additional hosts not seen in basic scans, identifies naming conventions and network structure.

---

## 🎯 2. Active Host Discovery

> [!EXAMPLE] FPing Network Sweep
> ICMP sweep to identify live hosts quickly.
> ```bash
> # Quick ICMP sweep with summary
> fping -asgq 172.16.5.0/23
> ```
> 
> **Example Output:**
> ```text
> 172.16.5.5
> 172.16.5.25
> 172.16.5.50
> 172.16.5.100
> 172.16.5.125
> 172.16.5.200
> 172.16.5.225
> 172.16.5.238
> 172.16.5.240
> 
>      510 targets
>        9 alive
>      501 unreachable
> ```
> 
> **Flags Explained:**
> - `-a` : Show targets that are alive
> - `-s` : Print stats at end of scan  
> - `-g` : Generate target list from CIDR
> - `-q` : Quiet (don't show per-target results)

---

## 🛠️ 3. Service Enumeration

> [!EXAMPLE] Nmap Comprehensive Scanning
> Detailed service and version detection.
> ```bash
> # Aggressive scan against host list
> sudo nmap -v -A -iL hosts.txt -oN /home/htb-student/Documents/host-enum
> 
> # Single host detailed scan
> sudo nmap -A -v -Pn 172.16.5.5
> 
> # Network-wide scan with grepable output
> sudo nmap -A -Pn -T5 -oG ./nmapOutput 172.16.5.0/23
> ```

> [!ATTENTION] Critical Service Discovery: Domain Controller
> **Target:** `172.16.5.5` (ACADEMY-EA-DC01.INLANEFREIGHT.LOCAL)
> ```text
> PORT     STATE SERVICE       VERSION
> 53/tcp   open  domain        Simple DNS Plus
> 88/tcp   open  kerberos-sec  Microsoft Windows Kerberos
> 135/tcp  open  msrpc         Microsoft Windows RPC
> 139/tcp  open  netbios-ssn   Microsoft Windows netbios-ssn
> 389/tcp  open  ldap          Microsoft Windows Active Directory LDAP
> 445/tcp  open  microsoft-ds
> 464/tcp  open  kpasswd5
> 593/tcp  open  ncacn_http    Microsoft Windows RPC over HTTP 1.0
> 636/tcp  open  ssl/ldap      Microsoft Windows Active Directory LDAP
> 3268/tcp open  ldap          Microsoft Windows Active Directory LDAP
> 3269/tcp open  ssl/ldap      Microsoft Windows Active Directory LDAP
> 3389/tcp open  ms-wbt-server Microsoft Terminal Services
> ```

> [!WARNING] Critical Service Discovery: Legacy System (Potential Quick Win)
> **Target:** `172.16.5.100`
> ```text
> PORT     STATE SERVICE      VERSION
> 80/tcp   open  http         Microsoft IIS httpd 7.5
> 135/tcp  open  msrpc        Microsoft Windows RPC
> 139/tcp  open  netbios-ssn  Microsoft Windows netbios-ssn
> 445/tcp  open  microsoft-ds Windows Server 2008 R2 Standard 7600
> 1433/tcp open  ms-sql-s     Microsoft SQL Server 2008 R2 10.50.1600.00
> ```
> **⚠️ Security Note:** Legacy systems present high-value targets for exploits like EternalBlue or MS08-067. **Always get client approval before exploiting** to avoid system instability or crashing legacy applications.

---

## 👤 4. User Enumeration

> [!EXAMPLE] Kerbrute Installation & Setup
> Leverage Kerberos pre-authentication username enumeration.
> ```bash
> # Clone repository
> sudo git clone https://github.com/ropnop/kerbrute.git
> cd kerbrute
> 
> # View compile options
> make help
> 
> # Compile for all platforms
> sudo make all
> 
> # Install binary
> sudo mv kerbrute_linux_amd64 /usr/local/bin/kerbrute
> ```

> [!EXAMPLE] Username Enumeration Attack
> Leverage Kerberos pre-auth failures (often doesn't trigger account lockouts or alerts).
> ```bash
> # Enumerate users against DC with wordlist
> kerbrute userenum -d INLANEFREIGHT.LOCAL --dc 172.16.5.5 jsmith.txt -o valid_ad_users
> ```
> 
> **Example Results:**
> ```text
> [+] VALID USERNAME:       jjones@INLANEFREIGHT.LOCAL
> [+] VALID USERNAME:       sbrown@INLANEFREIGHT.LOCAL  
> [+] VALID USERNAME:       tjohnson@INLANEFREIGHT.LOCAL
> [+] VALID USERNAME:       evalentin@INLANEFREIGHT.LOCAL
> [+] VALID USERNAME:       sgage@INLANEFREIGHT.LOCAL
> [+] VALID USERNAME:       jshay@INLANEFREIGHT.LOCAL
> [+] VALID USERNAME:       jhermann@INLANEFREIGHT.LOCAL
> [+] VALID USERNAME:       whouse@INLANEFREIGHT.LOCAL
> [+] VALID USERNAME:       emercer@INLANEFREIGHT.LOCAL
> [+] VALID USERNAME:       wshepherd@INLANEFREIGHT.LOCAL
> 
> Done! Tested 48705 usernames (56 valid) in 9.940 seconds
> ```

> [!ATTENTION] Benefits & Cautions of Kerbrute
> - ✅ **Stealthy:** Pre-auth failures often don't log as failed logons in Windows Event Logs.
> - ✅ **Fast:** Tests thousands of usernames in seconds.
> - ✅ **Targeted:** Builds a verified target list for password spraying.
> - ⚠️ **Caution:** Can still cause account lockouts if the target environment has aggressive lockout policies and you accidentally guess a correct password or hit the threshold.

---

## 📊 Key Data Points to Document

> [!CHECK] Enumeration Tracking Matrix
> | Data Point | Description | Use Cases |
> |---|---|---|
> | **AD Users** | Valid user accounts discovered | Password spraying, targeted attacks |
> | **AD Computers** | Domain Controllers, file servers, SQL servers, web servers, Exchange | Service enumeration, lateral movement |
> | **Key Services** | Kerberos, NetBIOS, LDAP, DNS | Protocol-specific attacks |
> | **Vulnerable Hosts** | Legacy systems, unpatched services | Quick wins, privilege escalation |

---

## 🚪 Paths to Domain Access

> [!INFO] SYSTEM-Level Access Benefits
> Gaining **NT AUTHORITY\SYSTEM** on a domain-joined host provides:
> - Domain enumeration capabilities (computer account impersonation).
> - Kerberoasting/ASREPRoasting attacks.
> - Net-NTLMv2 hash gathering with Inveigh.
> - SMB relay attacks.
> - Token impersonation for privileged accounts.
> - ACL attacks.

> [!EXAMPLE] Common SYSTEM Access Methods
> 1. **Remote exploits:** MS08-067, EternalBlue, BlueKeep.
> 2. **Service abuse:** SYSTEM services + SeImpersonate (Juicy Potato).
> 3. **Local privilege escalation:** Windows Task Scheduler 0-day.
> 4. **Local admin + Psexec:** Launch SYSTEM cmd window.

---

## 🛡️ Scanning Best Practices

> [!CAUTION] Operational Security Considerations
> - **Evasive vs Non-evasive:** Understand engagement rules before scanning.
> - **Network impact:** Some scans (especially aggressive Nmap scripts) can destabilize legacy systems.
> - **Industrial environments:** Be extremely cautious with SCADA/sensors/controllers.
> - **Documentation:** Always use `-oA` flag for multiple output formats (Normal, XML, Grepable).

> [!CHECK] Recommended Scan Approach
> 1. **Start passive:** Wireshark, Responder analysis.
> 2. **Light active:** `fping`, basic port scans (`-sn`).
> 3. **Targeted enumeration:** Focus on discovered services.
> 4. **Deep dive:** Service-specific enumeration tools.

---

## 🧪 Lab Questions & Solutions

> [!SUCCESS] Question 1: CommonName of host 172.16.5.5
> **Task:** Find the commonName in SSL certificate.
> 
> **Solution:**
> ```bash
> # SSH to attack host
> ssh htb-student@10.129.226.51
> # Password: HTB_@cademy_stdnt!
> 
> # Scan target host
> sudo nmap -A -v -Pn 172.16.5.5
> ```
> **Location:** Found in SSL-Cert details under port 3389 (RDP).
> **✅ Answer:** `ACADEMY-EA-DC01.INLANEFREIGHT.LOCAL`

> [!SUCCESS] Question 2: Host running Microsoft SQL Server 2019 15.00.2000.00
> **Task:** Find IP address of host running specific SQL Server version.
> 
> **Solution:**
> ```bash
> # Network-wide scan with grepable output
> sudo nmap -A -Pn -T5 -oG ./nmapOutput 172.16.5.0/23
> 
> # Extract SQL Server hosts
> awk '/1433\/open/ {print $2}' nmapOutput
> 
> # Alternative: grep for SQL Server version
> grep "Microsoft SQL Server 2019 15.00.2000.00" nmapOutput
> ```
> **Location:** Found on port 1433 during service detection.
> **✅ Answer:** `172.16.5.130`

---

## 🧠 Key Takeaways & Next Steps

> [!TLDR] Summary
> 1. **Methodical approach:** Passive → Active → Targeted enumeration.
> 2. **Documentation crucial:** Save all scan outputs (`-oA`) for later analysis.
> 3. **Multiple tools:** Different tools reveal different information (Wireshark vs Nmap vs Kerbrute).
> 4. **Legacy systems:** High-value targets but require caution and client approval.
> 5. **User enumeration:** Critical for subsequent password attacks (Kerbrute).
> 6. **Service focus:** Target AD-specific protocols (LDAP, Kerberos, DNS).

> [!TODO] Next Steps
> - [ ] Password spraying against enumerated users.
> - [ ] Service-specific enumeration (SMB, LDAP, etc.).
> - [ ] Vulnerability assessment of discovered hosts.
> - [ ] Search for foothold opportunities.

> [!INFO] Useful Wordlists
> - **Usernames:** `jsmith.txt`, `jsmith2.txt` (from Insidetrust repository).
> - **Passwords:** Common corporate passwords, season+year patterns.
> - **Subdomain enumeration:** SecLists various wordlists.

---

## ⚡ Command Reference

> [!EXAMPLE] Network Discovery
> ```bash
> # Passive analysis
> sudo wireshark
> sudo tcpdump -i ens224
> sudo responder -I ens224 -A
> 
> # Active discovery  
> fping -asgq 172.16.5.0/23
> sudo nmap -sn 172.16.5.0/23
> 
> # Service enumeration
> sudo nmap -A -v -Pn TARGET
> sudo nmap -A -Pn -T5 -oA scan_results 172.16.5.0/23
> ```

> [!EXAMPLE] User Enumeration
> ```bash
> # Kerbrute setup
> git clone https://github.com/ropnop/kerbrute.git
> make all
> sudo mv kerbrute_linux_amd64 /usr/local/bin/kerbrute
> 
> # Username enumeration
> kerbrute userenum -d DOMAIN --dc DC_IP wordlist.txt -o valid_users
> ```

> [!EXAMPLE] Data Processing
> ```bash
> # Extract specific services from grepable output
> awk '/PORT_NUMBER\/open/ {print $2}' nmap_output.gnmap
> grep "SERVICE_NAME" nmap_output
> 
> # Format for further tools (strip domain from kerbrute output)
> cat valid_users | cut -d@ -f1 > usernames.txt
> ```

