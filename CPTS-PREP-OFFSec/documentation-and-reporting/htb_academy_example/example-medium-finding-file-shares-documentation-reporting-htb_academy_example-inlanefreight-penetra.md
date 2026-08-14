```markdown
---
tags:
  - cpts
  - penetration-testing
  - insecure-file-shares
date: "2023-10-17"
status: complete
difficulty: medium
---

# 🟡 Example Medium Finding - Insecure File Shares

> **🎯 Objective:** Identify and exploit insecure file shares to gain unauthorized access.

---

## 📋 Overview

Insecure file shares can expose sensitive data and provide a foothold for further exploitation. This section covers the discovery, enumeration, and exploitation of vulnerable SMB/CIFS shares.

**Key Concepts:**
- SMB/CIFS Protocol
- File Share Enumeration
- Lateral Movement via Shares

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV --script=smb-enum-shares.nse -p445 <target_ip>
```

### Service-Specific Enumeration
```bash
crackmapexec smb <target_ip> -u <username> -p <password> --shares
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `*.bak` / `*.old` | Forgotten sensitive data |
| `web.config` / `config.php` | DB connection strings |
| `groups.xml` / `services.xml` | GPP Password (cpassword) |
| `id_rsa` / `id_ed25519` | SSH private keys |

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
| Insecure file shares with weak permissions | Data exposure, lateral movement | Medium |
| Default credentials used on file shares | Unauthorized access, data theft | High |

### Misconfiguration Checklist
- [ ] File shares accessible to anonymous users
- [ ] Weak or default passwords used for authentication
- [ ] Sensitive files stored in publicly accessible directories

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: SMB/CIFS Share Access
```bash
crackmapexec smb <target_ip> -u <username> -p <password> --shares
```

### Attack Vector 2: Lateral Movement via Shares
```bash
crackmapexec smb <target_ip> -d <domain_name> -u <username> -p <password> --share <share_name>
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
crackmapexec smb <target_ip> -u <username> -p <password> --privs
```

### Persistence & Lateral Movement
```bash
crackmapexec smb <target_ip> -d <domain_name> -u <username> -p <password> --share <share_name> --upload /path/to/backdoor.exe
```

---

## 🗺️ Exam Mental Model

```text
Insecure File Shares -> SMB/CIFS Enumeration -> Weak Permissions -> Lateral Movement
```

> [!SUCCESS] Insecure File Shares Rule of Thumb
> Always check for default credentials and weak permissions on file shares.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Unauthorized access to file shares | Monitor SMB/CIFS traffic, use SIEM alerts | Implement strong authentication, restrict share permissions |
| Lateral movement via shares | Network segmentation, monitor for unusual file transfers | Use least privilege principles, enable auditing and logging |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. SMB/CIFS enumeration is critical to identify insecure file shares.
> 2. Weak permissions on file shares can lead to data exposure and lateral movement.
> 3. Default credentials are a common vulnerability in file share configurations.

---

## 🔗 Related Topics

- [[Insecure Services]]
- [[Lateral Movement]]
- [[Privilege Escalation]]

---

## 🧪 Practice

- [ ] HTB Room: Inlanefreight
- [ ] CTF Challenge: SMB/CIFS Enumeration
- [ ] Reproduce exploit manually without tools
```