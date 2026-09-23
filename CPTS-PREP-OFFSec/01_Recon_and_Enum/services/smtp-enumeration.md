---
tags:
  - cpts
  - penetration-testing
  - smtp-enumeration
date: "{{DATE}}"
status: complete
difficulty: intermediate

---

# SMTP (Simple Mail Transfer Protocol) Enumeration

> **🎯 Objective:** Understand and perform SMTP enumeration to identify security vulnerabilities.

---

## 📋 Overview

SMTP is a communication protocol for electronic mail transmission. During enumeration, SMTP servers can reveal valuable information about the system and valid user accounts.

**Key Characteristics:**
- **Port 25**: Standard SMTP port
- **Port 587**: SMTP submission port (often with STARTTLS)
- **Port 465**: SMTP over SSL/TLS (deprecated but still used)
- **Protocol**: Text-based, human-readable commands
- **Authentication**: Optional, varies by configuration

**SMTP Process Flow:**
```
Client (MUA) → Submission Agent (MSA) → Open Relay (MTA) → Mail Delivery Agent (MDA) → Mailbox (POP3/IMAP)
```

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
telnet target 25
nc target 25
nmap -p25 --script smtp-commands target
```

### Service-Specific Enumeration
```bash
nmap -p25,587,465 -sV -sC target
nmap -p25,587,465 --script smtp-enum-users,smtp-commands,smtp-open-relay target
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
| User Enumeration via VRFY/EXPN | Username harvesting for brute force attacks | High |
| Open Relay Configuration | Spam distribution, reputation damage, email spoofing | Critical |
| Information Disclosure through Banners and Error Messages | System information, software versions | Medium |
| Authentication Bypass | Unauthorized mail sending | High |
| Email Spoofing due to Lack of SPF/DKIM/DMARC Validation | Phishing attacks, reputation damage | High |

### Misconfiguration Checklist
- [ ] `mynetworks = 0.0.0.0/0` (Open Relay)
- [ ] VRFY and EXPN commands enabled
- [ ] Weak or missing authentication mechanisms
- [ ] Verbose error messages

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: User Enumeration via VRFY/EXPN
```bash
telnet target 25
VRFY root
VRFY admin
```

### Attack Vector 2: Open Relay Testing
```bash
nmap -p25 --script smtp-open-relay target
telnet target 25
EHLO test.com
MAIL FROM: <attacker@external.com>
RCPT TO: <victim@external.com>
DATA
Subject: Relay Test
This is a relay test
.
QUIT
```

### Attack Vector 3: Information Disclosure through Banners and Error Messages
```bash
telnet target 25
HELP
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
SMTP Enumeration -> Initial Reconnaissance (Banner Grabbing) -> Service-Specific Enumeration (VRFY/EXPN, Open Relay Testing)
```

> [!SUCCESS] SMTP Rule of Thumb
> Always test for VRFY and EXPN commands to identify valid user accounts.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| User Enumeration via VRFY/EXPN | Monitor logs for VRFY/EXPN requests | Disable VRFY/EXPN, use custom banners |
| Open Relay Configuration | Test with Nmap scripts and manual methods | Configure `mynetworks` properly, monitor SMTP logs |
| Information Disclosure through Banners and Error Messages | Analyze error messages in logs | Use generic banners, disable verbose error messages |
| Authentication Bypass | Monitor for unauthenticated mail sending attempts | Require authentication for all mail sending operations |
| Email Spoofing due to Lack of SPF/DKIM/DMARC Validation | Check SPF/DKIM/DMARC records | Implement and enforce SPF/DKIM/DMARC |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. SMTP enumeration can reveal user accounts, open relays, and other security issues.
> 2. Use tools like `smtp-user-enum` and Nmap scripts for automated enumeration.
> 3. Secure configurations include disabling VRFY/EXPN commands and implementing SPF/DKIM/DMARC.

---

## 🔗 Related Topics

- [[SMTP Configuration]]
- [[Email Security]]
- [[Penetration Testing Tools]]

---

## 🧪 Practice

- [ ] HTB Room: SMTP Enumeration Lab
- [ ] CTF Challenge: SMTP User Enumeration
- [ ] Reproduce exploit manually without tools