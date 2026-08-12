```markdown
---
tags:
  - cpts
  - penetration-testing
  - credentialed-enumeration-linux
date: "2023-10-09"
status: complete
difficulty: intermediate
---

# Credentialed Enumeration from Linux

> **🎯 Objective:** Perform comprehensive Active Directory enumeration using valid domain credentials and various Linux-based tools.

---

## 📋 Overview

After gaining initial access with valid domain user credentials, the next phase involves deep enumeration of the Active Directory environment. This includes gathering detailed information about users, computers, groups, Group Policy Objects (GPOs), permissions, Access Control Lists (ACLs), trusts, and attack paths using tools like CrackMapExec, SMBMap, rpcclient, Impacket, Windapsearch, and BloodHound.py.

**Key Concepts:**
- Active Directory enumeration
- Credential usage in Linux-based tools
- Comprehensive AD assessment

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
crackmapexec smb -h
smbmap -h
rpcclient -U "INLANEFREIGHT.LOCAL\forend%Klmcargo2" 172.16.5.5
```

### Service-Specific Enumeration
```bash
sudo crackmapexec smb 172.16.5.5 -u forend -p Klmcargo2 --users
sudo crackmapexec smb 172.16.5.5 -u forend -p Klmcargo2 --groups
smbmap -u forend -p Klmcargo2 -d INLANEFREIGHT.LOCAL -H 172.16.5.5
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
| Weak password policies | Compromised accounts can lead to lateral movement | High |
| Unrestricted share permissions | Sensitive data exposure and privilege escalation | Medium |
| Misconfigured GPOs | Unauthorized access to critical resources | High |
| Default service account usage | Easy targets for credential harvesting | Low |

### Misconfiguration Checklist
- [ ] Weak password policies
- [ ] Unrestricted share permissions
- [ ] Misconfigured GPOs
- [ ] Default service accounts

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: User Enumeration via CrackMapExec
```bash
sudo crackmapexec smb 172.16.5.5 -u forend -p Klmcargo2 --users
```

### Attack Vector 2: Group Membership Analysis with rpcclient
```bash
rpcclient -U "INLANEFREIGHT.LOCAL\forend%Klmcargo2" 172.16.5.5
rpcclient $> enumdomgroups | grep -i interns
```

### Attack Vector 3: Share Exploration using SMBMap
```bash
smbmap -u forend -p Klmcargo2 -d INLANEFREIGHT.LOCAL -H 172.16.5.5 -R 'Department Shares' --dir-only
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
sudo crackmapexec smb 172.16.5.5 -u forend -p Klmcargo2 --groups | grep "Domain Admins"
python3 windapsearch.py --dc-ip 172.16.5.5 -u forend@inlanefreight.local -p Klmcargo2 --da
```

### Persistence & Lateral Movement
```bash
sudo bloodhound-python -u 'forend' -p 'Klmcargo2' -ns 172.16.5.5 -d inlanefreight.local -c all
zip -r ilfreight_bh.zip *.json
```

---

## 🗺️ Exam Mental Model

```text
Credentialed Enumeration -> Tools (CrackMapExec, SMBMap, rpcclient) -> User/Group/Share Info -> Vulnerability Identification -> Exploitation Paths -> Post-Exploitation Actions
```

> [!SUCCESS] Rule of Thumb for Credentialed Enumeration
> Always leverage multiple tools to gather comprehensive AD intelligence.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| User enumeration via CrackMapExec | Monitor SMB traffic for unusual user queries | Implement strong password policies and monitor failed login attempts |
| Group membership analysis with rpcclient | Log and review group changes | Regularly audit GPOs and group memberships |
| Share exploration using SMBMap | Monitor file access patterns | Restrict share permissions to least privilege |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Valid credentials are essential for deep AD enumeration.
> 2. Use multiple tools like CrackMapExec, SMBMap, rpcclient, and Impacket for comprehensive coverage.
> 3. Focus on privileged groups (Domain Admins, Backup Operators) during enumeration.

---

## 🔗 Related Topics

- [[Active Directory Fundamentals]]
- [[Penetration Testing Tools Overview]]
- [[Post-Exploitation Techniques]]

---

## 🧪 Practice

- [ ] HTB Room: Credentialed Enumeration
- [ ] CTF Challenge: AD Reconnaissance
- [ ] Reproduce user enumeration manually without tools
```