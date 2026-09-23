```markdown
---
tags:
  - cpts
  - penetration-testing
  - credential-manager-attacks
date: "2023-11-09"
status: complete
difficulty: intermediate
---

# Credential Manager Attacks

> **🎯 Objective:** Understand and exploit vulnerabilities in Windows Credential Manager to gain unauthorized access.

---

## 📋 Overview

Credential Manager is a feature of Microsoft Windows that stores passwords, certificates, and other credentials for users. Attackers can leverage this feature to extract sensitive information such as stored passwords, certificate keys, and other secrets.

**Key Concepts:**
- **Windows Credential Manager:** A built-in utility in Windows OS used for storing user credentials.
- **Stored Credentials:** Passwords and secret keys saved by applications or manually entered by users.
- **Lateral Movement:** Technique to move from one compromised system to another within a network.

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -p 445 --script smb-protocols <TARGET_IP>
```

### Service-Specific Enumeration
```bash
crackmapexec smb <TARGET_IP> -u 'user' -p 'pass'
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `*.txt` / `*.xml` | Contains stored credentials |
| `credman.xml` | Credential Manager dump file |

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
| Weak SMB Authentication | Allows unauthorized access to stored credentials | High |
| Misconfigured Credential Manager | Exposes sensitive information in plain text | Medium |

### Misconfiguration Checklist
- [ ] Weak SMB authentication protocols (e.g., NTLM)
- [ ] Insecure storage of credential files
- [ ] Lack of encryption for stored credentials

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Credential Manager Dump
```bash
crackmapexec smb <TARGET_IP> -u 'user' -p 'pass' --shares
```

### Attack Vector 2: SMB Relay Attacks
```bash
impacket-secretsdump -just-dc -target-ip <TARGET_IP> -no-pass
```

### Attack Vector 3: Credential Harvesting via WebDAV
```bash
crackmapexec smb <TARGET_IP> -u 'user' -p 'pass' --webdav
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
powershell.exe -c "Get-Credential"
```

### Persistence & Lateral Movement
```bash
crackmapexec smb <TARGET_IP> -u 'user' -p 'pass' --listusers
```

---

## 🗺️ Exam Mental Model

```text
Credential Manager Attacks -> Initial Reconnaissance (nmap) -> Service-Specific Enumeration (crackmapexec) -> Exploitation (impacket-secretsdump, crackmapexec smb)
```

> [!SUCCESS] Credential Manager Rule of Thumb
> Always check for stored credentials in the Windows Credential Manager and use tools like `crackmapexec` to extract them.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak SMB Authentication | Monitor SMB traffic for weak protocols | Enforce strong authentication (e.g., Kerberos) |
| Misconfigured Credential Manager | Regularly audit stored credentials | Use encrypted storage and secure access controls |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Weak SMB authentication can be exploited to gain unauthorized access.
> 2. Tools like `crackmapexec` and `impacket-secretsdump` are essential for credential harvesting.
> 3. Regular audits of stored credentials help prevent data breaches.

---

## 🔗 Related Topics

- [[Windows Privilege Escalation]]
- [[SMB Protocol Attacks]]
- [[Credential Harvesting]]

---

## 🧪 Practice

- [ ] HTB Room: `CredManager`
- [ ] CTF Challenge: `WinAuth101`
- [ ] Reproduce exploit manually without tools
```

This formatted content adheres to the provided template structure and includes all necessary sections for exam preparation on credential manager attacks.