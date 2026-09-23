```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Discovery & Enumeration"
date: "2023-10-17"
status: complete
difficulty: intermediate
---

# Network Discovery and Service Enumeration

> **🎯 Objective:** Conduct initial reconnaissance and service-specific enumeration to gather information about the target network.

---

## 📋 Overview

The objective of this phase is to discover active hosts, open ports, and services running on those hosts. This involves using tools like `nmap` for scanning and identifying potential vulnerabilities or misconfigurations.

**Key Concepts:**
- Network Scanning
- Port Scanning
- Service Enumeration

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sn 192.168.1.0/24
```

### Service-Specific Enumeration
```bash
nmap -sV -p 80,443 192.168.1.10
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
| Outdated software versions | Increased risk of exploitation | High |
| Open ports with default services | Potential for known vulnerabilities | Medium |
| Weak authentication mechanisms | Easier to exploit | Low |

### Misconfiguration Checklist
- [ ] Default credentials in use
- [ ] Unencrypted data transmission
- [ ] Insecure file permissions

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: SQL Injection
```bash
sqlmap -u "http://example.com/vulnerable.php?id=1" --dbs
```

### Attack Vector 2: Directory Traversal
```bash
curl http://example.com/../../../../etc/passwd
```

### Attack Vector 3: XSS (Cross-Site Scripting)
```html
<script>alert('XSS');</script>
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
sudo -l
```

### Persistence & Lateral Movement
```bash
crackmapexec smb //192.168.1.5 -u user -p password --shares
```

---

## 🗺️ Exam Mental Model

```text
Discovery -> Enumeration -> Vulnerability Identification -> Exploitation -> Post-Exploitation
```

> [!SUCCESS] Discovery & Enumeration Rule of Thumb
> Always start with a broad network scan before diving into service-specific enumeration.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| SQL Injection | WAF rules, IDS signatures | Input validation, parameterized queries |
| Directory Traversal | Web application firewall (WAF) | Proper file path handling |
| XSS | Web application firewall (WAF), content security policy (CSP) | Output encoding |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `nmap` for initial reconnaissance and service enumeration.
> 2. Look for high-value targets like credentials files and backup archives.
> 3. Identify misconfigurations and outdated software to exploit.

---

## 🔗 Related Topics

- [[Network Scanning]]
- [[Service Enumeration]]
- [[Vulnerability Assessment]]

---

## 🧪 Practice

- [ ] HTB Room: `discovery`
- [ ] CTF Challenge: `sql-injection`
- [ ] Reproduce exploit manually without tools
```