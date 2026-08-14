---
tags:
  - cpts
  - penetration-testing
  - subdomain-enumeration-dns-discovery

date: "{{DATE}}"
status: complete
difficulty: intermediate

---

# 🌐 Subdomain Enumeration & DNS Discovery

> **🎯 Objective:** Discover hidden subdomains and services, map DNS infrastructure, identify cloud resources, analyze DNS security configurations, enumerate zone transfers, and detect DNS vulnerabilities.

---

## 📋 Overview

Subdomain enumeration is a critical phase of web reconnaissance that focuses on discovering subdomains and DNS infrastructure. This process reveals the attack surface by identifying additional hosts, services, and potential entry points that might not be immediately visible.

**Key Concepts:**
- Subdomain discovery
- DNS record types (A, AAAA, MX, NS, TXT)
- Zone transfers
- Passive vs active enumeration

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
dig example.com A
dig example.com AAAA
dig example.com MX
dig example.com NS
dig example.com TXT
```

### Service-Specific Enumeration
```bash
dnsenum --enum example.com -f /usr/share/seclists/Discovery/DNS/subdomains-top1million-20000.txt
amass enum -d example.com
subfinder -d example.com
assetfinder example.com
theHarvester -d example.com -l 500 -b all
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `creds.txt` / `credentials.xml` | Plaintext credentials |
| `backup.zip` / `*.bak` / `*.old` | Forgotten sensitive data |
| `KeePass (*.kdbx)` | Password database |
| `web.config` / `config.php` | DB connection strings |
| `groups.xml` / `services.xml` | GPP Password (cpassword) |
| `id_rsa` / `id_ed25519` | SSH private keys |
| `database.yml` / `.env` | Framework DB configs |
| `*.vpn` / `*.ovpn` | VPN profiles |
| `unattend.xml` / `sysprep.inf` | Windows unattend creds |
| `NTDS.dit` / `SAM` / `SYSTEM` | Domain hash extraction |

> [!TIP] Keyword Search Strategy
> Always grep for these keywords in downloaded files:
> ```text
> password | passwd | pwd | secret | token | key | credential
> conn | connect | auth | login | admin | root | backup
> ```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Zone transfers enabled on name servers | Unauthorized access to DNS records | High |
| Weak DNSSEC implementation | Potential for DNS spoofing and cache poisoning | Medium |
| Insecure WHOIS information | Exposure of sensitive details like IP addresses, contact info | Low |
| Unrestricted zone transfer permissions | Full disclosure of internal network structure | Critical |

### Misconfiguration Checklist
- [ ] Zone transfers enabled on name servers
- [ ] Weak DNSSEC implementation
- [ ] Insecure WHOIS information
- [ ] Unrestricted zone transfer permissions

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Unauthorized Zone Transfers
```bash
dig @ns1.example.com example.com AXFR
```

### Attack Vector 2: DNSSEC Bypass
```bash
dig +dnssec example.com
```

### Attack Vector 3: Insecure WHOIS Information
```bash
whois example.com
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Use discovered credentials and subdomains for further exploitation
crackmapexec smb //subdomain.example.com -u username -p password --shares
```

### Persistence & Lateral Movement
```bash
# Establish persistence on compromised hosts
ssh-copy-id user@compromised_host
```

---

## 🗺️ Exam Mental Model

```text
Subdomain Enumeration -> DNS Tools Overview -> Manual DNS Enumeration -> Automated DNS Enumeration -> Advanced Subdomain Discovery -> Passive Subdomain Discovery -> Tool Selection Guide -> Recommended Workflow -> HTB Academy Lab Examples -> Security Considerations -> Defensive Measures -> Key Takeaways
```

> [!SUCCESS] Subdomain Enumeration Rule of Thumb
> Always start with passive enumeration tools like amass and subfinder before moving to active brute-forcing.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Unauthorized zone transfers | Monitor DNS logs for AXFR requests | Restrict zone transfer permissions |
| Weak DNSSEC implementation | Regularly audit DNSSEC configurations | Strengthen DNSSEC keys and policies |
| Insecure WHOIS information | Use privacy services or restrict public access to WHOIS data | Implement strict access controls |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. **dig is essential** for manual DNS analysis and troubleshooting.
> 2. **dnsenum provides** comprehensive automated enumeration.
> 3. **amass offers** maximum subdomain coverage with 70+ sources.
> 4. **puredns excels** at high-performance brute-forcing.
> 5. **Passive enumeration** (amass passive, subfinder) avoids detection.
> 6. **Rate limiting** is crucial to prevent blocking.
> 7. **Zone transfers** should be tested on all name servers.
> 8. **Certificate transparency** provides valuable subdomain data.
> 9. **Tool combination** yields better results than single tools.
> 10. **DNS security** can be assessed through enumeration attempts.

---

## 🔗 Related Topics

- [[Information Gathering]]
- [[Network Scanning]]
- [[Web Application Security]]

---

## 🧪 Practice

- [ ] HTB Room: DNS Analysis
- [ ] CTF Challenge: Subdomain Enumeration
- [ ] Reproduce exploit manually without tools