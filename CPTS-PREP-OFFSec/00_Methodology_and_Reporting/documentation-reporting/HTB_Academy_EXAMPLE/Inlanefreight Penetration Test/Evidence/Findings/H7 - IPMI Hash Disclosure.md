```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Network Scanning"
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# Network Scanning

> **🎯 Objective:** To learn how to perform network scanning and enumeration using tools like Nmap.

---

## 📋 Overview

Network scanning is a critical phase in penetration testing that involves discovering live hosts, open ports, services, and vulnerabilities on a target network. This information helps in planning further stages of the attack such as exploitation and post-exploitation activities.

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
| Open Ports with Default Services | Exposure to known vulnerabilities | High |
| Weak Password Policies | Increased risk of brute force attacks | Medium |
| Unencrypted Sensitive Data | Risk of data leakage | Critical |

### Misconfiguration Checklist
- [ ] Open ports without proper firewall rules
- [ ] Default credentials on services
- [ ] Insecure protocols in use

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Weak Passwords
```bash
hydra -l admin -P /usr/share/wordlists/rockyou.txt ssh://192.168.1.10
```

### Attack Vector 2: Default Services
```bash
crackmapexec smb 192.168.1.10 -u administrator -p 'Password1!'
```

### Attack Vector 3: Unencrypted Data
```bash
curl http://192.168.1.10/backup.zip --output backup.zip
unzip backup.zip
grep -r "password" *
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
sudo -l
sudo /bin/bash
```

### Persistence & Lateral Movement
```bash
crackmapexec smb 192.168.1.10 -u administrator -p 'Password1!' --shares
crackmapexec smb 192.168.1.11 -u administrator -p 'Password1!'
```

---

## 🗺️ Exam Mental Model

```text
Network Scanning -> Initial Reconnaissance (nmap -sn) -> Service-Specific Enumeration (nmap -sV)
-> Vulnerability Identification -> Exploitation (hydra, crackmapexec) -> Post-Exploitation (sudo, lateral movement)
```

> [!SUCCESS] Network Scanning Rule of Thumb
> Always start with a basic network scan to identify live hosts and open ports before diving into service-specific enumeration.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak Passwords | Intrusion Detection Systems (IDS) monitoring for failed login attempts | Enforce strong password policies |
| Default Services | Regularly update and patch services to remove default configurations | Disable unused services |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use Nmap for initial reconnaissance and service-specific enumeration.
> 2. Identify open ports with default services as they pose a high risk.
> 3. Exploit weak passwords using tools like Hydra.

---

## 🔗 Related Topics

- [[Port Scanning]]
- [[Service Enumeration]]
- [[Exploitation]]

---

## 🧪 Practice

- [ ] HTB Room: Network Scan
- [ ] CTF Challenge: Identify and exploit default services
- [ ] Reproduce network scanning manually without tools
```