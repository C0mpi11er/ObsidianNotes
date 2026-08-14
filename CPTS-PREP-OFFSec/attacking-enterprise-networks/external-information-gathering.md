```markdown
---
tags:
  - cpts
  - penetration-testing
  - "external-information-gathering"
date: "{{DATE}}"
status: complete
difficulty: intermediate
---

# External Information Gathering

> **🎯 Objective:** Systematically map the external attack surface of an enterprise network to identify services, subdomains, and potential vulnerabilities.

---

## 📋 Overview

**External Information Gathering** is the critical first phase of enterprise network attacks. This process involves systematic reconnaissance to map the attack surface, identify services, discover subdomains, and gather intelligence for targeted exploitation against external-facing infrastructure.

**Key Concepts:**
- Initial Reconnaissance
- Service Enumeration
- DNS Zone Transfer
- Virtual Host Discovery

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Initial top 1000 ports scan
sudo nmap --open -oA target_tcp_1k -iL scope

# Key findings analysis:
PORT     STATE SERVICE
21/tcp   open  ftp
22/tcp   open  ssh
25/tcp   open  smtp
53/tcp   open  domain
80/tcp   open  http
110/tcp  open  pop3
143/tcp  open  imap
993/tcp  open  imaps
995/tcp  open  pop3s
8080/tcp open  http-proxy

# Service categories identified:
- Web services (80, 8080)
- Email services (25, 110, 143, 993, 995)
- File transfer (21)
- Remote access (22)
- DNS services (53)
```

### Service-Specific Enumeration
```bash
# Full port aggressive scan
sudo nmap --open -p- -A -oA target_tcp_all_svc -iL scope

# Key service discoveries:
21/tcp   open  ftp      vsftpd 3.0.3
22/tcp   open  ssh      OpenSSH 8.2p1 Ubuntu 4ubuntu0.5
25/tcp   open  smtp     Postfix smtpd
53/tcp   open  domain   (unknown banner: 1337_HTB_DNS)
80/tcp   open  http     Apache httpd 2.4.41 ((Ubuntu))
8080/tcp open  http     Apache httpd 2.4.41 ((Ubuntu))

# Anonymous FTP access discovered:
| ftp-anon: Anonymous FTP login allowed (FTP code 230)
|_-rw-r--r--    1 0        0              38 May 30 17:16 flag.txt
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
| Anonymous FTP access | Immediate foothold opportunity | High |
| Weak service versions (e.g., vsftpd 3.0.3) | Potential for exploitation | Medium |
| Unknown DNS banner (1337_HTB_DNS) | Possible misconfiguration or custom setup | Low |

### Misconfiguration Checklist
- [ ] Anonymous FTP access allowed
- [ ] Weak service versioning
- [ ] Unusual DNS banners

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Anonymous FTP Access
```bash
# Exploit anonymous FTP access to retrieve flag.txt
ftp TARGET_IP
```

### Attack Vector 2: Service Version Vulnerabilities
```bash
# Check for known vulnerabilities in vsftpd 3.0.3
searchsploit vsftpd 3.0.3
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
N/A

### Persistence & Lateral Movement
N/A

---

## 🗺️ Exam Mental Model

```text
External Information Gathering -> Initial Reconnaissance -> Service Enumeration -> DNS Zone Transfer -> Virtual Host Discovery -> Documentation
```

> [!SUCCESS] External Information Gathering Rule of Thumb
> Always document findings and use multiple enumeration methods to ensure comprehensive coverage.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Anonymous FTP access | Monitor FTP logs for unauthorized access attempts | Disable anonymous FTP or restrict access |
| Weak service versions | Regularly update services to the latest version | Patch management and vulnerability scanning |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Systematic enumeration reveals complete attack surface.
> 2. DNS zone transfers provide valuable subdomain intelligence.
> 3. VHost discovery uncovers hidden applications.
> 4. Service versioning enables vulnerability research.
> 5. Anonymous access often provides immediate foothold opportunities.
> 6. Comprehensive documentation essential for attack planning.
> 7. Multiple enumeration methods ensure complete coverage.

---

## 🔗 Related Topics

- [[network-mapping]]
- [[service-enumeration]]
- [[dns-reconnaissance]]

---

## 🧪 Practice

- [ ] HTB Room: inlanefreight
- [ ] CTF Challenge: DNS Zone Transfer Flag Hunt
- [ ] Reproduce exploit manually without tools
```