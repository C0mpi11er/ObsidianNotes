---
tags:
  - cpts
  - penetration-testing
  - hashcat
date: "2023-11-08"
status: complete
difficulty: intermediate
---

# Hashcat

> **🎯 Objective:** Understand and utilize Hashcat for password cracking.

---

## 📋 Overview

Hashcat is a powerful tool used to crack hashed passwords. It supports various hash types, attack modes, and can leverage GPU acceleration for faster performance.

**Key Concepts:**
- Attack Modes
- Mask Attacks (Brute-force)
- Dictionary Attacks
- Rule Files
- Hash Type Detection

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
hashcat --help
```

### Service-Specific Enumeration
```bash
hashid -m <hash>
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `hash.txt` / `passwords.hash` | Hashed passwords |

> [!TIP] Keyword Search Strategy
> Always grep for these keywords in downloaded files:
> ```text
> hash | password | passwd | pwd | secret | token | key | credential
> conn | connect | auth | login | admin | root | backup
> ```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Weak Hash Type (MD5) | Easy to crack | High |
| No Salting or Peppering | Predictable hashes | Critical |
| Outdated Wordlists | Ineffective cracking attempts | Medium |

### Misconfiguration Checklist
- [ ] Use of weak hash types like MD5, SHA1
- [ ] Lack of salting and peppering in hashing algorithms
- [ ] Outdated wordlists for dictionary attacks

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Dictionary Attack
```bash
hashcat -a 0 -m 0 hash.txt /usr/share/wordlists/rockyou.txt
```

### Attack Vector 2: Mask Attack (Brute-force)
```bash
hashcat -a 3 -m 0 hash.txt "?l?l?l?l?l?l?l?l"
```

### Attack Vector 3: Hybrid Wordlist + Mask
```bash
hashcat -a 6 -m 1000 hash.txt /usr/share/wordlists/rockyou.txt -r /usr/share/hashcat/rules/best64.rule "?d?d?d?d"
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
hashcat --show hash.txt
```

### Persistence & Lateral Movement
```bash
hashcat -a 3 -m 0 hash.txt "?u?l?l?l?d?s"
```

---

## 🗺️ Exam Mental Model

```text
Hashcat -> Attack Modes -> Dictionary/Mask/Hybrid Attacks -> Hash Type Detection -> Rule Files
```

> [!SUCCESS] Hashcat Rule of Thumb
> Always use the most up-to-date wordlists and rule files for effective cracking.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak Hash Types | Use hashid to detect weak hashes | Implement strong hashing algorithms with salting |
| Outdated Wordlists | Monitor cracked passwords against common wordlists | Regularly update and maintain robust password policies |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Utilize `hashcat --help` for command options.
> 2. Use `hashid -m <hash>` to detect hash types.
> 3. Apply rules with `-r <rulefile>` for enhanced cracking.

---

## 🔗 Related Topics

- [[Password Cracking]]
- [[Hash Types]]
- [[Wordlists]]

---

## 🧪 Practice

- [ ] HTB Room: Hashcat
- [ ] CTF Challenge: Crack the Hash
- [ ] Reproduce dictionary attack without tools