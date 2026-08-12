```markdown
---
tags:
  - cpts
  - penetration-testing
  - "password-spraying"
date: "{{DATE}}"
status: complete
difficulty: medium
---

# Password Spraying - Making a Target User List

> **🎯 Objective:** Create an accurate and comprehensive user list for successful password spraying attacks.

---

## 📋 Overview

Creating an accurate and comprehensive user list is the foundation of successful password spraying attacks. This process involves gathering valid domain usernames through various enumeration techniques, while respecting account lockout policies to avoid disrupting operations.

**Key Concepts:**
- User Enumeration
- Account Lockouts
- Password Policies

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
enum4linux -U 172.16.5.5 | grep "user:" | cut -f2 -d"[" | cut -f1 -d"]"
rpcclient -U "" -N 172.16.5.5
crackmapexec smb 172.16.5.5 --users
ldapsearch -H ldap://172.16.5.5 -x -b "DC=INLANEFREIGHT,DC=LOCAL" -s sub "(&(objectclass=user))" | grep sAMAccountName: | cut -f2 -d" "
./windapsearch.py --dc-ip 172.16.5.5 -u "" -U
kerbrute userenum -d inlanefreight.local --dc 172.16.5.5 /opt/jsmith.txt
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
| Weak Password Policies | High | Critical |
| Account Lockout Misconfiguration | Medium | High |
| Kerberos Pre-Authentication Disabled | Low | Medium |

### Misconfiguration Checklist
- [ ] Weak password policies
- [ ] Inadequate account lockout thresholds
- [ ] Missing Kerberos pre-authentication

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: SMB NULL Session Enumeration
```bash
enum4linux -U 172.16.5.5 | grep "user:" | cut -f2 -d"[" | cut -f1 -d"]"
rpcclient -U "" -N 172.16.5.5
crackmapexec smb 172.16.5.5 --users
```

### Attack Vector 2: LDAP Anonymous Bind Enumeration
```bash
ldapsearch -H ldap://172.16.5.5 -x -b "DC=INLANEFREIGHT,DC=LOCAL" -s sub "(&(objectclass=user))" | grep sAMAccountName: | cut -f2 -d" "
./windapsearch.py --dc-ip 172.16.5.5 -u "" -U
```

### Attack Vector 3: Kerbrute User Enumeration
```bash
kerbrute userenum -d inlanefreight.local --dc 172.16.5.5 /opt/jsmith.txt
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
crackmapexec smb 172.16.5.5 -u htb-student -p Academy_student_AD! --users
```

### Persistence & Lateral Movement
N/A

---

## 🗺️ Exam Mental Model

```text
Password Spraying -> User Enumeration -> Valid Username List -> Password Policy Review -> Targeted Wordlist Creation -> Spray Execution
```

> [!SUCCESS] Password Spraying Rule of Thumb
> Always validate usernames before attempting password spraying to avoid account lockouts.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| SMB NULL Session Enumeration | Event ID 4624/4625 | Implement strict lockout policies, monitor for unusual authentication patterns |
| LDAP Anonymous Bind Enumeration | Minimal events | Disable anonymous binds, monitor Kerberos events |
| Kerbrute User Enumeration | Event ID 4768 | Monitor Kerberos TGT requests, implement honey accounts |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use multiple enumeration techniques for comprehensive coverage.
> 2. Respect account lockout policies to avoid disruptions.
> 3. Validate usernames before attempting password spraying.

---

## 🔗 Related Topics

- [[User Enumeration Techniques]]
- [[Password Policy Review]]
- [[Kerberos Authentication]]

---

## 🧪 Practice

- [ ] HTB Room: Academy-EA
- [ ] CTF Challenge: Kerbrute Enumeration
- [ ] Reproduce exploit manually without tools
```