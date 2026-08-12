```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Web Application Security"
date: "2023-10-05"
status: complete
difficulty: intermediate
---

# Web Application Security

> **🎯 Objective:** Understand and apply techniques to identify vulnerabilities in web applications.

---

## 📋 Overview

This section covers the identification of common security weaknesses in web applications, including misconfigurations, insecure coding practices, and outdated software. Key concepts include:

**Key Concepts:**
- HTTP Methods
- Authentication Mechanisms
- Injection Attacks (SQLi, XSS)
- Insecure Direct Object References (IDOR)

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV --script=http-vhosts,http-userdir-enum,http-apache-negotiation,http-default-accounts,http-git,http-iis-webdav-vuln <TARGET_IP>
```

### Service-Specific Enumeration
```bash
nikto -h http://<TARGET_IP>:80
wpscan --url http://<TARGET_IP>/wordpress
dirb http://<TARGET_IP> /usr/share/dirb/wordlists/common.txt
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
| SQL Injection | Data Loss, Account Takeover | High |
| Cross-Site Scripting (XSS) | Session Hijacking, Phishing Attacks | Medium |
| Insecure Direct Object References (IDOR) | Unauthorized Access to Sensitive Data | High |
| Weak Password Policies | Easy to Guess Credentials | Low |

### Misconfiguration Checklist
- [ ] Unprotected directories and files
- [ ] Default credentials still in use
- [ ] Outdated software versions
- [ ] Missing security headers

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: SQL Injection
```bash
sqlmap -u "http://<TARGET_IP>/vulnerable.php?id=1" --dbs
```

### Attack Vector 2: Cross-Site Scripting (XSS)
```bash
curl -I http://<TARGET_IP>/search?q=<script>alert('XSS')</script>
```

### Attack Vector 3: Insecure Direct Object References (IDOR)
```bash
curl -i "http://<TARGET_IP>/user/profile.php?id=1"
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
crackmapexec smb <TARGET_IP> -u admin -p 'password' --shares
```

### Persistence & Lateral Movement
```bash
crackmapexec smb <TARGET_IP> -u admin -p 'password' --privs
```

---

## 🗺️ Exam Mental Model

```text
Web App Security -> Reconnaissance -> Enumeration -> Vulnerability Identification -> Exploitation -> Post-Exploitation
```

> [!SUCCESS] Web Application Security Rule of Thumb
> Always validate user inputs and sanitize data to prevent injection attacks.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| SQL Injection | WAF rules, IDS/IPS signatures | Input validation, parameterized queries |
| XSS | Web application firewalls (WAF), content security policies (CSP) | Output encoding, strict CSP |
| IDOR | Access control checks, RBAC enforcement | Proper authorization checks |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. SQL Injection can be detected using tools like sqlmap.
> 2. XSS attacks are mitigated by proper input/output encoding and CSP policies.
> 3. IDOR vulnerabilities require strict access control mechanisms.

---

## 🔗 Related Topics

- [[Web Application Firewalls]]
- [[Input Validation Techniques]]
- [[Access Control Mechanisms]]

---

## 🧪 Practice

- [ ] HTB Room: WebGoat
- [ ] CTF Challenge: OverTheWire Bandit
- [ ] Reproduce exploit manually without tools
```