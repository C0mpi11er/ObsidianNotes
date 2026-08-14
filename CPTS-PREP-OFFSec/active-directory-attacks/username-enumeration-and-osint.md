```markdown
---
tags:
  - cpts
  - penetration-testing
  - username-enumeration-osint
date: "2023-11-07"
status: complete
difficulty: intermediate
---

# Username Enumeration & OSINT

> **🎯 Objective:** Identify and enumerate valid usernames on a target system using various reconnaissance techniques.

---

## 📋 Overview

Username enumeration is the process of identifying valid user accounts on a system. This phase often involves gathering information through social media, public databases, and other publicly available sources to compile a list of potential usernames that can be used for further attacks such as brute-forcing passwords or lateral movement within an organization.

**Key Concepts:**
- Username enumeration
- OSINT (Open Source Intelligence)
- Social Engineering

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Gather information from social media platforms
whois example.com
dig +short mx example.com
nslookup -type=txt _domainkey.example.com
```

### Service-Specific Enumeration
```bash
# Use tools like theHarvester for email harvesting and OSINT gathering
theHarvester -d example.com -b google
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `usernames.txt` / `users.csv` | List of usernames |
| `employees.json` / `staff.xml` | Employee details |

> [!TIP] Keyword Search Strategy
> Always grep for these keywords in downloaded files:
> ```text
> username | user | admin | root | employee | staff
> ```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Weak password policies | Increased risk of brute-force attacks | High |
| Insecure API endpoints | Exposure to unauthorized access and data leakage | Medium |
| Misconfigured SaaS applications | Unauthorized access to sensitive information | High |

### Misconfiguration Checklist
- [ ] Weak or default passwords in use
- [ ] Unsecured API endpoints exposed publicly
- [ ] Lack of proper authentication mechanisms

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Brute-forcing Passwords
```bash
# Use hydra to brute-force SSH credentials
hydra -l admin -P /usr/share/wordlists/rockyou.txt ssh://example.com
```

### Attack Vector 2: Social Engineering Attacks
```bash
# Craft a phishing email using gathered information
echo "Dear [employee name], please update your password at https://phishing-site.com" | mail -s "Password Update Required" employee@example.com
```

### Attack Vector 3: Exploiting Misconfigured SaaS Applications
```bash
# Use crackmapexec to exploit misconfigured SaaS applications
crackmapexec saas example.com --user admin --password 'weakpass'
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Elevate privileges using a known vulnerability or misconfiguration
sudo -l
```

### Persistence & Lateral Movement
```bash
# Maintain persistence and move laterally within the network
ssh-copy-id admin@example.com
```

---

## 🗺️ Exam Mental Model

```text
Username Enumeration -> OSINT Gathering -> Vulnerability Identification -> Exploitation -> Post-Exploitation
```

> [!SUCCESS] Username Enumeration Rule of Thumb
> Always start with OSINT to gather as much information about the target as possible before attempting any technical exploitation.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Brute-force attacks | Intrusion detection systems (IDS) and rate limiting | Strong password policies, multi-factor authentication |
| Social engineering | Employee training and awareness programs | Regular security audits |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. OSINT is crucial for identifying potential usernames.
> 2. Weak passwords are a common vulnerability that can be exploited through brute-force attacks.
> 3. Misconfigured SaaS applications pose significant risks and should be regularly audited.

---

## 🔗 Related Topics

- [[password-cracking]]
- [[social-engineering]]
- [[network-mapping]]

---

## 🧪 Practice

- [ ] HTB Room: username-enumeration
- [ ] CTF Challenge: osint-challenge
- [ ] Reproduce exploit manually without tools
```

---