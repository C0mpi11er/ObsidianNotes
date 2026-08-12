```markdown
---
tags:
  - cpts
  - penetration-testing
  - "custom-wordlists"
date: "{{DATE}}"
status: complete
difficulty: intermediate
---

# Custom Wordlists and Rules

> **🎯 Objective:** Understand how to create custom wordlists and rules for targeted password attacks.

---

## 📋 Overview

Custom wordlists and rules are essential in penetration testing, especially when dealing with specific targets. This section covers common patterns, OSINT techniques, rule functions, and practical examples.

**Key Concepts:**
- Common Password Patterns
- OSINT Techniques
- Hashcat Rule Functions
- Custom Wordlist Generation

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Gather information about the target
whois example.com
dig +short mx example.com
nmap -sV example.com
```

### Service-Specific Enumeration
```bash
# Enumerate web services
curl -s https://example.com | grep -i password
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Weak Password Policies | Increased risk of brute force attacks | High |
| Predictable Password Patterns | Easy to crack with custom rules | Medium |

### Misconfiguration Checklist
- [ ] Insecure password policies
- [ ] Lack of multi-factor authentication
- [ ] Unrestricted access to sensitive files

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Custom Wordlist Generation
```bash
# Generate a custom wordlist using OSINT data
cewl https://example.com -d 4 -m 6 --lowercase -w osint_wordlist.txt
```

### Attack Vector 2: Password Cracking with Rules
```bash
# Apply rules to the generated wordlist
hashcat --force osint_wordlist.txt -r best64.rule --stdout | sort -u > mut_password.list

# Test against hash
hashcat -a 0 -m 1000 hash.txt mut_password.list
```

### Attack Vector 3: Targeted Brute Force Attacks
```bash
# Use custom wordlists for brute force attacks
hydra -L usernames.txt -P passwords.txt target_ip http-post-form "/login:username=^USER^&password=^PASS^"
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Use discovered credentials to escalate privileges
sudo -l
```

### Persistence & Lateral Movement
```bash
# Maintain persistence and move laterally within the network
crackmapexec smb target_ip -u jane_smith -p 3n4J!! --shares
```

---

## 🗺️ Exam Mental Model

```text
Custom Wordlists -> OSINT Data Collection -> Rule Creation -> Password Generation -> Cracking Attempts
```

> [!SUCCESS] Custom Wordlist Rule of Thumb
> Always tailor wordlists and rules to the specific target's environment.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak password policies | Monitor for failed login attempts | Enforce strong password policies |
| Predictable password patterns | Use anomaly detection systems | Educate users on secure password practices |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Gather OSINT data to create targeted wordlists.
> 2. Utilize Hashcat rules for efficient password generation and cracking.
> 3. Apply custom wordlists in brute force attacks.

---

## 🔗 Related Topics

- [[OSINT Techniques]]
- [[Password Cracking Tools]]
- [[Brute Force Attacks]]

---

## 🧪 Practice

- [ ] HTB Room: Custom Wordlists
- [ ] CTF Challenge: Password Policy Compliance
- [ ] Reproduce exploit manually without tools
```