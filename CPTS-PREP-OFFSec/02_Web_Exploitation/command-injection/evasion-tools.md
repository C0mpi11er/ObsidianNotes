```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Evasion Tools"
date: "{{DATE}}"
status: complete
difficulty: intermediate
---

# Evasion Tools

> **🎯 Objective:** Understand and utilize automated obfuscation tools for bypassing advanced security mechanisms.

---

## 📋 Overview

If we are dealing with advanced security tools, manual obfuscation techniques may fail. In such cases, automated obfuscation tools can be used to generate sophisticated payloads that evade detection by WAFs and other security measures.

**Key Concepts:**
- Automated Obfuscation Tools
- Environment Variable Encoding
- Payload Customization

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV -O <target>
```

### Service-Specific Enumeration
```bash
nikto -h <target> -C all
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `creds.txt` / `credentials.xml` | Plaintext credentials |
| `backup.zip` / `*.bak` / `*.old` | Forgotten sensitive data |
| `KeePass (*.kdbx)` | Password database |
| `web.config` / `config.php` | DB connection strings |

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
| WAF detection is highly sophisticated | High impact on payload delivery | Critical |
| Multiple filter layers are present | Payloads may be blocked by multiple stages of filtering | High |

### Misconfiguration Checklist
- [ ] WAF rules not updated for new threats
- [ ] Filter rules too generic, allowing easy bypasses
- [ ] No rate limiting or IP blocking

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Linux Obfuscation
```bash
# Navigate to binary directory
cd ./bashfuscator/bin/

# Basic Command Obfuscation
./bashfuscator -c 'cat /etc/passwd' -s 1 -t 1 --no-mangling --layers 1
```

### Attack Vector 2: Windows Obfuscation
```powershell
Invoke-DOSfuscation> SET COMMAND type C:\Users\htb-student\Desktop\flag.txt
Invoke-DOSfuscation> encoding
Invoke-DOSfuscation\Encoding> 1
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Execute obfuscated command on target system
bash -c 'eval "$(W0=(w \  t e c p s a \/ d);for Ll in 4 7 2 1 8 3 2 4 8 5 7 6 6 0 9;{ printf %s "${W0[$Ll]}";};)"'
```

### Persistence & Lateral Movement
```bash
# Add obfuscated command to startup scripts or scheduled tasks
crontab -e
```

---

## 🗺️ Exam Mental Model

```text
Evasion Tools -> Automated Obfuscation -> Bashfuscator (Linux) -> DOSfuscation (Windows)
```

> [!SUCCESS] Evasion Rule of Thumb
> Use automated tools for rapid, reliable obfuscation when manual techniques fail.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| WAF bypass using Bashfuscator | Monitor payload sizes and patterns | Update WAF rules regularly |
| DOSfuscation usage on Windows | Analyze environment variable changes | Implement strict access controls |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Automated obfuscation tools are essential for bypassing sophisticated security measures.
> 2. Bashfuscator and DOSfuscation provide reliable methods for generating complex payloads on Linux and Windows respectively.
> 3. Always test obfuscated commands before deployment to ensure they work as expected.

---

## 🔗 Related Topics

- [[Web Application Firewalls]]
- [[Payload Injection Techniques]]
- [[Security Configuration Hardening]]

---

## 🧪 Practice

- [ ] HTB Room: Evasion
- [ ] CTF Challenge: Obfuscation
- [ ] Reproduce exploit manually without tools
```