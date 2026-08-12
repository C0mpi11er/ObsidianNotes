---
tags:
  - cpts
  - penetration-testing
  - email-enumeration
date: "2023-10-18"
status: complete
difficulty: intermediate
---

# Email Enumeration (IMAP/POP3)

> **🎯 Objective:** Enumerate IMAP and POP3 services to gather valuable information about the organization, system configuration, and potentially access email data.

---

## 📋 Overview

IMAP and POP3 are email retrieval protocols that allow clients to access email messages stored on mail servers. During enumeration, these services can reveal valuable information such as server configurations, folder structures, and even plaintext credentials.

**Key Characteristics:**
- **POP3**: Port 110 (plain), 995 (SSL/TLS)
- **IMAP**: Port 143 (plain), 993 (SSL/TLS)
- **Protocol**: Text-based commands
- **Authentication**: Username/password based
- **Encryption**: STARTTLS or SSL/TLS

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -p110,143,993,995 -sV -sC target
```

### Service-Specific Enumeration
```bash
# POP3 banner grabbing
telnet target 110
nc target 110

# IMAP banner grabbing
telnet target 143
nc target 143

# SSL certificate analysis for IMAPS and POP3S
openssl s_client -connect target:993
openssl s_client -connect target:995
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
| Weak Authentication | Unauthorized access to email accounts | High |
| Plaintext Transmission | Intercepted credentials and data | Medium |
| Information Disclosure | Revealed server configurations, folder structures | Low |

### Misconfiguration Checklist
- [ ] Disable plaintext authentication
- [ ] Force SSL/TLS encryption
- [ ] Implement strong password policies

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Weak Authentication
```bash
# Test common credentials manually
USER admin
PASS admin

USER root
PASS root
```

### Attack Vector 2: Information Disclosure
```bash
# Extract organization name from SSL certificate
openssl s_client -connect target:993 | grep "organizationName"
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
Email Enumeration -> Discovery (Port Scan, Banner Grabbing) -> SSL Certificate Analysis -> Authentication Testing -> Information Gathering -> Exploitation (Weak Auth, Info Disclosure)
```

> [!SUCCESS] Email Enumeration Rule of Thumb
> Always check for weak authentication and information disclosure vulnerabilities.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak Authentication | Monitor failed login attempts | Enforce strong password policies, disable plaintext auth |
| Information Disclosure | Analyze logs for verbose error messages | Disable debug logging, monitor server configurations |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `nmap` and `openssl` to discover IMAP/POP3 services.
> 2. Extract SSL certificate details to identify organization names and FQDNs.
> 3. Test for weak authentication by attempting common credentials.

---

## 🔗 Related Topics

- [[SMTP Enumeration]]
- [[Web Application Testing]]
- [[Network Scanning Techniques]]

---

## 🧪 Practice

- [ ] HTB Room: EmailEnumeration
- [ ] CTF Challenge: IMAP/POP3 Reconnaissance