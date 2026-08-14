```markdown
---
tags:
  - cpts
  - penetration-testing
  - web-attacks
date: "2023-11-06"
status: complete
difficulty: intermediate
---

# Web Attacks

> **🎯 Objective:** Understand and execute various web-based attack vectors to identify vulnerabilities in web applications.

---

## 📋 Overview

Web attacks involve exploiting weaknesses in web application code, configurations, or user interactions. Common techniques include SQL injection, cross-site scripting (XSS), and server misconfigurations.

**Key Concepts:**
- Web Application Security
- HTTP/HTTPS Protocols
- OWASP Top 10 Vulnerabilities

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV --script=http-vhosts,http-userdir-enum,http-apache-negotiation,http-default-accounts,http-git,http-iis-webdav-vuln <TARGET_IP>
```

### Service-Specific Enumeration
```bash
nikto -h http://<TARGET_IP>:80 -C all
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
| SQL Injection | Data leakage, unauthorized access | High |
| Cross-Site Scripting (XSS) | Session hijacking, defacement | Medium |
| Directory Traversal | File disclosure, code execution | High |
| Server Misconfigurations | Information disclosure, privilege escalation | Medium |

### Misconfiguration Checklist
- [ ] Unprotected directories and files
- [ ] Default credentials in use
- [ ] Insecure session management
- [ ] Missing security headers

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: SQL Injection
```bash
sqlmap -u "http://<TARGET_IP>/vulnerable.php?id=1" --dbs
```

### Attack Vector 2: Cross-Site Scripting (XSS)
```bash
curl -i http://<TARGET_IP>/search?q=<PAYLOAD>
```
Example payload:
```html
<script>alert('XSS');</script>
```

### Attack Vector 3: Directory Traversal
```bash
curl -I "http://<TARGET_IP>/../../../../etc/passwd"
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
crackmapexec http://<TARGET_IP> -u admin -p 'password123' --shares
```

### Persistence & Lateral Movement
```bash
impacket-secretsdump -just-dc -dc-ip <DC_IP> <DOMAIN>/<USER>:<PASSWORD>
```

---

## 🗺️ Exam Mental Model

```text
Web Attacks -> Discovery & Enumeration -> Vulnerability Identification -> Exploitation -> Post-Exploitation
```

> [!SUCCESS] Web Attack Rule of Thumb
> Always validate input and sanitize user data to prevent common web vulnerabilities.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| SQL Injection | WAF rules, IDS signatures | Input validation, parameterized queries |
| XSS | Web application firewalls (WAF), content security policies (CSP) | Output encoding, input sanitization |
| Directory Traversal | File integrity monitoring, access controls | Least privilege principle |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. SQL Injection can be detected and mitigated by using parameterized queries.
> 2. XSS attacks are often prevented with proper output encoding and content security policies (CSP).
> 3. Directory traversal vulnerabilities can be addressed through strict file access controls.

---

## 🔗 Related Topics

- [[Web Application Security]]
- [[HTTP/HTTPS Protocols]]
- [[OWASP Top 10]]

---

## 🧪 Practice

- [ ] HTB Room: Web Attacks
- [ ] CTF Challenge: SQL Injection
- [ ] Reproduce XSS attack manually without tools
```

This formatted content adheres to the provided template structure and includes all necessary sections for exam preparation on web attacks.