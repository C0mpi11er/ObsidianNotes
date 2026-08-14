```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Discovery & Enumeration"
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# HTB CPTS Prep Notes: Discovery & Enumeration

> **🎯 Objective:** Learn how to perform initial reconnaissance and service-specific enumeration.

---

## 📋 Overview

Initial reconnaissance involves gathering information about the target network or system before launching an attack. This phase is crucial for understanding the environment, identifying potential vulnerabilities, and planning subsequent phases of penetration testing.

**Key Concepts:**
- Network Scanning
- Service Enumeration
- Information Gathering

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sC -sV -oN nmap/initial_scan.txt <TARGET_IP>
```

### Service-Specific Enumeration
```bash
# For HTTP services
nikto -h http://<TARGET_IP>:80 -output nikto/http_report.txt

# For SMB services
crackmapexec smb <TARGET_IP> --shares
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
| Weak authentication mechanisms | Easier to bypass security controls | Medium |
| Unencrypted data transmission | Data interception and theft possible | High |

### Misconfiguration Checklist
- [ ] Open ports with default services
- [ ] Insecure file permissions
- [ ] Missing or weak password policies

---

## ⚔️ Phase 3: Exploitation

N/A

---

## 🧠 Phase 4: Post-Exploitation

N/A

---

## 🗺️ Exam Mental Model

```text
Discovery & Enumeration -> Initial Reconnaissance (nmap) -> Service-Specific Enumeration (nikto, crackmapexec)
```

> [!SUCCESS] Discovery Rule of Thumb
> Always start with a broad network scan before diving into specific service enumeration.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Network Scanning | Intrusion detection systems (IDS) | Regular patch management and updates |
| Weak Authentication | Security audits | Strong password policies and multi-factor authentication |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `nmap` for initial reconnaissance.
> 2. Enumerate services using tools like `nikto` and `crackmapexec`.
> 3. Look for high-value targets such as backup files, configuration files, and password databases.

---

## 🔗 Related Topics

- [[Network Scanning]]
- [[Service Enumeration]]
- [[Information Gathering]]

---

## 🧪 Practice

- [ ] HTB Room: Discovery
- [ ] CTF Challenge: Reconnaissance
- [ ] Reproduce exploit manually without tools
```