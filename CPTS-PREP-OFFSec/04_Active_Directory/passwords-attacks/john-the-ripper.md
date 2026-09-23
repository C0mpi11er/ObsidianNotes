```markdown
---
tags:
  - cpts
  - penetration-testing
  - john-the-ripper
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# John the Ripper (JtR)

> **🎯 Objective:** Understand and utilize John the Ripper for password cracking.

---

## 📋 Overview

John the Ripper is a fast password-cracking tool that supports multiple hash types. It can be used to identify weak passwords in various systems, including Unix-based systems and Windows environments.

**Key Concepts:**
- Hash formats
- Cracking modes (single, wordlist, incremental)
- Configuration options

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV <target>
```

### Service-Specific Enumeration
```bash
hydra -l admin -P /usr/share/wordlists/rockyou.txt ssh://<target> -vV
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Weak passwords | Compromised accounts | High |
| Default credentials | Unauthorized access | Medium |

### Misconfiguration Checklist
- [ ] Use of default or weak passwords
- [ ] Insecure password storage
- [ ] Missing security patches

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Weak Passwords
```bash
john --wordlist=/usr/share/wordlists/rockyou.txt <hash_file>
```

### Attack Vector 2: Default Credentials
```bash
hydra -l admin -P /usr/share/seclists/Usernames/top-10000-passwords.txt ssh://<target> -vV
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
crackmapexec smb <target> -u cracked_user -p cracked_password --shares
```

### Persistence & Lateral Movement
```bash
crackmapexec smb <target> -u cracked_user -p cracked_password --privs
```

---

## 🗺️ Exam Mental Model

```text
John the Ripper -> Hash Formats -> Cracking Modes (Single, Wordlist, Incremental) -> Configuration Options
```

> [!SUCCESS] John the Ripper Rule of Thumb
> Always specify hash format and use appropriate cracking mode for efficiency.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak passwords | Intrusion detection systems (IDS) | Strong password policies |
| Default credentials | Account lockout policies | Regular audits |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `john --format=<format>` to specify hash format.
> 2. Apply different cracking modes based on the scenario (single, wordlist, incremental).
> 3. Customize configurations for optimal performance.

---

## 🔗 Related Topics

- [[hash-cracking]]
- [[password-security]]
- [[penetration-testing-tools]]

---

## 🧪 Practice

- [ ] HTB Room: `john`
- [ ] CTF Challenge: `Password Cracking`
- [ ] Reproduce exploit manually without tools
```