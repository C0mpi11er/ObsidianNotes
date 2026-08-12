```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Network Scanning"
date: "2023-10-05"
status: complete
difficulty: intermediate
---

# Network Scanning

> **🎯 Objective:** To discover and enumerate network services, hosts, and vulnerabilities.

---

## 📋 Overview

Network scanning is the process of identifying active devices on a network and discovering open ports and services. This phase is crucial for understanding the attack surface before proceeding with further penetration testing activities.

**Key Concepts:**
- Network Scanning
- Port Scanning
- Service Enumeration

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sn 192.168.1.0/24
```

### Service-Specific Enumeration
```bash
nmap -sV -p 80,443 192.168.1.10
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
| Open ports with default services | Potential for known vulnerabilities | Medium |
| Weak or missing authentication mechanisms | Easy access to sensitive data | Critical |

### Misconfiguration Checklist
- [ ] Default credentials used on devices
- [ ] Unencrypted communication channels
- [ ] Insecure file permissions

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Exploit Vulnerable Services
```bash
crackmapexec smb 192.168.1.10 -u admin -p 'password'
```

### Attack Vector 2: Brute Force Authentication
```bash
hydra -l admin -P /usr/share/wordlists/rockyou.txt ssh://192.168.1.10
```

### Attack Vector 3: Exploit Known Vulnerabilities
```bash
exploit/windows/smb/ms17_010_eternalblue
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
sudo -l
```

### Persistence & Lateral Movement
```bash
crackmapexec smb //192.168.1.10/C$ -u admin -p 'password' --cmd='copy c:\windows\syswow64\calc.exe C:\Windows\System32\svchost.exe'
```

---

## 🗺️ Exam Mental Model

```text
Network Scanning -> Initial Reconnaissance (nmap -sn) -> Service Enumeration (nmap -sV) -> Vulnerability Identification -> Exploitation (crackmapexec, hydra)
```

> [!SUCCESS] Network Scanning Rule of Thumb
> Always start with a basic network scan to identify active hosts before diving into detailed service enumeration.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Exploit Vulnerable Services | Intrusion Detection Systems (IDS) | Regular patch management and updates |
| Brute Force Authentication | Account lockout policies | Strong password policies |
| Known Vulnerabilities | Vulnerability scanners | Patch management |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `nmap` for initial reconnaissance and detailed service enumeration.
> 2. Identify outdated software versions and default services during vulnerability identification.
> 3. Exploit known vulnerabilities using tools like Metasploit.

---

## 🔗 Related Topics

- [[Network Scanning Techniques]]
- [[Service Enumeration]]
- [[Vulnerability Assessment]]

---

## 🧪 Practice

- [ ] HTB Room: Network Scan
- [ ] CTF Challenge: Identify and exploit a vulnerable service.
- [ ] Reproduce network scanning manually without tools.
```

This structured Markdown file is ready for use in preparing for the HTB CPTS certification exam.