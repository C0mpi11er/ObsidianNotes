---
tags:
  - cpts
  - penetration-testing
  - "Attacking Enterprise Networks"
date: "{{DATE}}"
status: complete
difficulty: advanced

---
---
tags:
  - cpts
  - enterprise-networks
  - capstone
  - methodology
  - active-directory
  - pivoting
date: "2026-08-14"
status: complete
difficulty: expert
---

# 🌐 Attacking Enterprise Networks

> [!ABSTRACT] Overview
> **Attacking Enterprise Networks** demonstrates a **complete external-to-internal penetration testing methodology** covering the full attack chain from **external reconnaissance** to **Domain Administrator access** and **protected network compromise**. This module provides comprehensive coverage of **real-world enterprise assessment techniques** with practical HTB Academy lab solutions, serving as the capstone for the CPTS learning path.

---

## 🏆 Complete Attack Chain

> [!INFO] Phase-by-Phase Progression
> ```text
> Phase 1: External Reconnaissance
> DNS zone transfers → 11 subdomains → Web application discovery
>      ↓
> Phase 2: Web Application Testing  
> EyeWitness automation → 11 vulnerabilities → Command injection RCE
>      ↓
> Phase 3: Initial Access & Persistence
> Reverse shell → TTY upgrade → Root access → SSH key extraction
>      ↓
> Phase 4: Internal Reconnaissance
> SSH pivoting → Host discovery → NFS exploitation → Credential harvesting
>      ↓
> Phase 5: Lateral Movement
> BloodHound enumeration → Share hunting → Multiple host compromise
>      ↓
> Phase 6: Active Directory Compromise  
> GenericWrite abuse → Targeted Kerberoasting → DCSync → Domain Admin
>      ↓
> Phase 7: Protected Network Access
> Double pivoting → SSH keys → Management network → DirtyPipe root
> ```

---

## 📋 Module Curriculum

> [!CHECK] Core Topics Covered
> **🔍 External & Web:**
> - **External Information Gathering:** Nmap, DNS AXFR, VHost discovery, Attack surface mapping.
> - **Service Enumeration:** FTP anonymous access, SSH assessment, SMTP user enumeration.
> - **Web Exploitation:** EyeWitness, HTTP Verb Tampering, File Uploads, SQLi, XSS, SSRF, XXE, Command Injection filter bypasses.
> 
> **🚀 Initial Access & Internal:**
> - **Initial Access:** Socat reverse shells, character filter bypasses, TTY upgrades, audit log mining.
> - **Post-Exploitation Persistence:** SSH key extraction, GTFOBins (OpenSSL), stable access establishment.
> - **Internal Recon:** SSH dynamic port forwarding, Metasploit autoroute, NFS share exploitation.
> - **Privilege Escalation:** DotNetNuke (DNN) admin abuse, `xp_cmdshell`, PrintSpoofer, SAM/Registry extraction.
> 
> **👑 AD Compromise & Post-Exploitation:**
> - **Lateral Movement:** BloodHound, `ForceChangePassword` abuse, Kerberoasting, Password spraying, Sysax Automation abuse.
> - **AD Compromise:** `GenericWrite` ACL abuse, Targeted Kerberoasting, Server Admins escalation, DCSync.
> - **Post-Exploitation:** DPAT password analysis, PingCastle AD auditing, Double pivoting, DirtyPipe (CVE-2022-0847) kernel exploitation.

---

## 📊 Assessment Statistics & Techniques

> [!EXAMPLE] Comprehensive Coverage Metrics
> - **Vulnerabilities discovered:** 15+ high/medium risk findings.
> - **Hosts compromised:** 4 systems (`dmz01`, `DEV01`, `MS01`, `MGMT01`).
> - **Network segments:** 3 networks (External, Internal, Management).
> - **Credentials harvested:** 10+ account compromises.
> - **Privilege levels:** User → Local Admin → Domain Admin → Root.
> - **Lab solutions:** 20+ hands-on exercises with detailed walkthroughs.

> [!ATTENTION] Attack Techniques Demonstrated
> **Web Application Attacks:**
> - HTTP verb tampering, file upload bypasses, SQL injection (SQLMap).
> - XSS session hijacking, SSRF file read, XXE injection, advanced command injection filter bypasses.
> 
> **Network & AD Attacks:**
> - DNS zone transfers, SSH tunneling, Metasploit routing, ProxyChains integration.
> - BloodHound enumeration, ACL abuse, Kerberoasting, Password spraying, DCSync.
> 
> **Post-Exploitation:**
> - Credential harvesting, persistence establishment, network segmentation bypass, kernel exploitation.

---

## 🛡️ Defensive Value & Prerequisites

> [!CAUTION] Security Recommendations (Remediation)
> **Application Security:** Strict input validation/sanitization, secure file upload implementations, proper authentication mechanisms.
> **Network Security:** Proper network segmentation (DMZ isolation), monitoring/detection systems (NIDS/EDR), strict access controls.
> **Active Directory:** Least privilege principles, regular ACL/permission audits, strong password policies (15+ chars to defeat Kerberoasting), advanced threat detection for DCSync/Lateral Movement.

> [!INFO] Prerequisites & Required Knowledge
> **Technical Foundations:** Web app security, Linux/Windows privilege escalation, AD enumeration/attacks, network pivoting.
> **Tools Proficiency:** Nmap, Burp Suite, SQLMap, BloodHound, PowerView, CrackMapExec, Metasploit, Mimikatz, Impacket.
> 
> **Related/Prerequisite Modules:**
> - Web Application Security Testing
> - Windows/Linux Privilege Escalation
> - Active Directory Enumeration & Attacks
> - Pivoting, Tunneling, and Port Forwarding

---

## 🚀 Getting Started & Success Metrics

> [!TODO] Recommended Study Order
> 1. External Information Gathering
> 2. Service Enumeration & Exploitation  
> 3. Web Enumeration & Exploitation
> 4. Initial Access & Post-Exploitation Persistence
> 5. Internal Information Gathering & Privilege Escalation
> 6. Lateral Movement & Active Directory Compromise
> 7. Post-Exploitation & Protected Network Access

> [!TLDR] Success Metrics (Completion Indicators)
> - ✅ **External reconnaissance mastery** (DNS, VHosts, OSINT).
> - ✅ **Web application exploitation proficiency** (RCE chains, filter bypasses).
> - ✅ **Internal pivoting capabilities** (Double pivoting, SOCKS proxies, Metasploit routing).
> - ✅ **Active Directory compromise techniques** (ACL abuse, Kerberoasting, DCSync).
> - ✅ **Post-exploitation value demonstration** (PingCastle, DPAT, Crown Jewel access).
> - ✅ **Professional documentation and executive reporting standards.**
> 
> *This module represents the **pinnacle of penetration testing education**, combining all previous learning into a **comprehensive enterprise assessment methodology** that mirrors **real-world professional engagements**.*