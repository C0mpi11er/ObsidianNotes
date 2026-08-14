```markdown
---
tags:
  - cpts
  - penetration-testing
  - imap-pop3
date: "2023-11-06"
status: complete
difficulty: intermediate
---

# IMAP/POP3 - Ports 143/993/110/995, Certificate Analysis

> **🎯 Objective:** Understand and exploit vulnerabilities in IMAP/POP3 services.

---

## 📋 Overview

IMAP (Internet Message Access Protocol) and POP3 (Post Office Protocol version 3) are commonly used for email retrieval. This section covers the discovery, enumeration, vulnerability identification, exploitation, and post-exploitation phases specific to these protocols.

**Key Concepts:**
- IMAP/POP3 ports
- Certificate analysis
- Email server vulnerabilities

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV --script imap-capabilities,imap-ntlm-info,smtp-commands,ldap-search -p 143,993,110,995 <target_ip>
```

### Service-Specific Enumeration
```bash
openssl s_client -connect <target_ip>:993 -starttls imap
openssl s_client -connect <target_ip>:995 -starttls pop3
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
| Weak IMAP/POP3 credentials | Unauthorized access to email accounts | High |
| Missing SSL/TLS certificates | Man-in-the-middle attacks possible | Medium |
| Outdated IMAP/POP3 server software | Exploitable vulnerabilities in the service | Critical |

### Misconfiguration Checklist
- [ ] Weak or default passwords for IMAP/POP3 services
- [ ] Insecure connections (no TLS/SSL)
- [ ] Missing or outdated SSL/TLS certificates

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Weak Credentials
```bash
hydra -l <username> -P /usr/share/seclists/Passwords/Common-Credentials/top100.txt imap://<target_ip>:993
```

### Attack Vector 2: Missing SSL/TLS Certificates
- Exploit man-in-the-middle attacks to intercept email traffic.

### Attack Vector 3: Outdated IMAP/POP3 Server Software
```bash
crackmapexec imap <target_ip> -u <username> -p <password>
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Use obtained email credentials to access sensitive information.
```

### Persistence & Lateral Movement
```bash
# None specific for IMAP/POP3, but use compromised accounts for lateral movement if possible.
```

---

## 🗺️ Exam Mental Model

```text
IMAP/POP3
├── Discovery (nmap scripts)
│   ├── Ports: 143, 993, 110, 995
│   └── Certificates (openssl s_client)
├── Vulnerability Identification
│   ├── Weak credentials
│   ├── Missing SSL/TLS certificates
│   └── Outdated software
└── Exploitation & Post-Exploitation
    ├── Weak Credentials (hydra)
    ├── Man-in-the-middle attacks
    └── Privilege escalation using compromised accounts
```

> [!SUCCESS] IMAP/POP3 Rule of Thumb
> Always verify SSL/TLS certificates and check for weak credentials when testing email services.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak Credentials | Use WAF rules to detect brute force attempts. | Enforce strong password policies. |
| Missing Certificates | Monitor SSL/TLS handshake failures. | Ensure all services use valid certificates. |
| Outdated Software | Regularly update and patch email servers. | Implement a robust patch management process. |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `nmap` scripts to discover IMAP/POP3 services.
> 2. Verify SSL/TLS certificates for secure connections.
> 3. Check for weak credentials and outdated software.

---

## 🔗 Related Topics

- [[SMTP]]
- [[LDAP]]
- [[Email-Security]]

---

## 🧪 Practice

- [ ] HTB Room: EmailServer
- [ ] CTF Challenge: SecureMail
- [ ] Reproduce exploit manually without tools
```

This structured Markdown file provides a comprehensive guide for the IMAP/POP3 services and certificate analysis, covering all necessary phases of penetration testing.