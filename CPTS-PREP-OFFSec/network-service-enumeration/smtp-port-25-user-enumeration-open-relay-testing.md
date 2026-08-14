```markdown
---
tags:
  - cpts
  - penetration-testing
  - smtp
date: "2023-11-08"
status: complete
difficulty: intermediate
---

# SMTP Enumeration and Open Relay Testing

> **🎯 Objective:** Enumerate SMTP services to identify potential vulnerabilities such as open relays, user enumeration, and misconfigurations.

---

## 📋 Overview

SMTP (Simple Mail Transfer Protocol) is used for sending emails. It operates on port 25 by default. This section covers techniques to enumerate SMTP services and test for common vulnerabilities like open relay configurations and user enumeration.

**Key Concepts:**
- SMTP Enumeration
- Open Relay Testing
- User Enumeration

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV --script smtp-vuln-cve2010-4344,smtp-open-relay,smtp-strangeport,smtp-commands <TARGET_IP>
```

### Service-Specific Enumeration
```bash
telnet <TARGET_IP> 25
HELO example.com
MAIL FROM: user@example.com
RCPT TO: testuser@targetdomain.com
QUIT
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
| Open Relay Configuration | Emails can be sent through the SMTP server without authentication, leading to spam and abuse. | High |
| User Enumeration | Reveals whether a user exists on the system by testing for valid email addresses. | Medium |

### Misconfiguration Checklist
- [ ] Check if the SMTP server allows relaying emails from any domain.
- [ ] Verify if the server responds differently when querying with existing vs non-existing users.

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Open Relay Testing
```bash
telnet <TARGET_IP> 25
HELO example.com
MAIL FROM: user@example.com
RCPT TO: testuser@targetdomain.com
DATA
From: user@example.com
To: testuser@targetdomain.com
Subject: Test Email

This is a test email.
.
QUIT
```

### Attack Vector 2: User Enumeration
```bash
telnet <TARGET_IP> 25
HELO example.com
MAIL FROM: user@example.com
RCPT TO: existinguser@targetdomain.com
QUIT
```
If the server responds with `250 OK`, the user exists. If it responds with `550 User unknown`, the user does not exist.

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
N/A
```

### Persistence & Lateral Movement
```bash
N/A
```

---

## 🗺️ Exam Mental Model

```text
SMTP Enumeration -> Open Relay Testing -> User Enumeration
```

> [!SUCCESS] SMTP Rule of Thumb
> Always test for open relay configurations and user enumeration when assessing an SMTP service.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Open Relay Configuration | Monitor SMTP logs for unauthorized relaying attempts. | Configure the server to restrict relaying only from trusted domains or IP addresses. |
| User Enumeration | Analyze SMTP responses for discrepancies in user existence checks. | Implement strict authentication policies and disable unnecessary features like VRFY command. |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `nmap` scripts to quickly identify potential vulnerabilities.
> 2. Manually test SMTP services for open relay configurations using telnet commands.
> 3. Verify user enumeration capabilities by testing with both existing and non-existing users.

---

## 🔗 Related Topics

- [[SMTP Enumeration]]
- [[Open Relay Testing]]
- [[User Enumeration]]

---

## 🧪 Practice

- [ ] HTB Room: SMTP
- [ ] CTF Challenge: SMTP Vulnerabilities
- [ ] Reproduce exploit manually without tools
```