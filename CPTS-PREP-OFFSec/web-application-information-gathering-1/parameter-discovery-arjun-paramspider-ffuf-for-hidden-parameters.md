```markdown
---
tags:
  - cpts
  - penetration-testing
  - parameter-discovery
date: "{{DATE}}"
status: complete
difficulty: intermediate
---

# Parameter Discovery

> **🎯 Objective:** Identify and exploit hidden or undocumented parameters in web applications.

---

## 📋 Overview

Parameter discovery is the process of identifying all possible query string parameters, form fields, and other inputs that can be manipulated to gain unauthorized access. This phase often involves using tools like `arjun`, `paramspider`, and `ffuf` to uncover hidden or undocumented parameters.

**Key Concepts:**
- Query String Parameters
- Form Fields
- Hidden Inputs

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV --script http-enum <TARGET_IP>
```

### Service-Specific Enumeration
```bash
arjun --url https://example.com/
paramspider --url https://example.com/ --output-file params.txt
ffuf -u https://example.com/FUZZ -w words.txt -mc 200,403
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
| Insecure Direct Object References (IDOR) | Data Exposure | High |
| SQL Injection via Query Parameters | Database Access | Critical |
| Command Injection via Form Fields | System Control | Critical |

### Misconfiguration Checklist
- [ ] Unprotected API endpoints
- [ ] Missing CSRF tokens
- [ ] Weak or default credentials

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: SQL Injection
```bash
sqlmap -u https://example.com/?id=1 --dbs
```

### Attack Vector 2: Command Injection
```bash
curl -s "https://example.com/cmd?cmd=$(echo 'whoami')"
```

### Attack Vector 3: IDOR Exploitation
```bash
curl -s "https://example.com/user/2"
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
crackmapexec smb <TARGET_IP> -u admin -p 'password' --shares
```

### Persistence & Lateral Movement
```bash
crackmapexec smb <TARGET_IP> -u user -p 'password' --smb-shell
```

---

## 🗺️ Exam Mental Model

```text
Parameter Discovery -> arjun, paramspider, ffuf -> Identify Hidden Parameters -> Exploit Vulnerabilities (SQL Injection, Command Injection, IDOR)
```

> [!SUCCESS] Parameter Discovery Rule of Thumb
> Always use automated tools to discover hidden parameters before attempting manual exploitation.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| SQL Injection | WAF rules | Input validation and parameterized queries |
| Command Injection | IDS signatures | Least privilege principle |
| IDOR Exploitation | Access control checks | Role-based access controls |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use tools like `arjun`, `paramspider`, and `ffuf` to discover hidden parameters.
> 2. SQL Injection, Command Injection, and IDOR are common vulnerabilities in web applications.
> 3. Implement proper input validation and access controls to mitigate these risks.

---

## 🔗 Related Topics

- [[Web Application Security]]
- [[SQL Injection]]
- [[Command Injection]]

---

## 🧪 Practice

- [ ] HTB Room: `webgoat`
- [ ] CTF Challenge: `pwnable.kr/sqlmap`
- [ ] Reproduce exploit manually without tools
```