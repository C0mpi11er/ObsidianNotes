```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Network Scanning"
date: "2023-11-08"
status: complete
difficulty: intermediate
---

# Network Scanning

> **🎯 Objective:** To discover and enumerate network services, hosts, and vulnerabilities.

---

## 📋 Overview

Network scanning is the process of discovering active hosts and open ports on a target network. This phase involves using various tools to gather information about the network topology, live hosts, and running services. The goal is to create an inventory of potential targets for further exploitation.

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
| Outdated Services | Service vulnerabilities can be exploited to gain access. | High |
| Open Ports with No Services | Potential misconfiguration or backdoors. | Medium |
| Weak Authentication Mechanisms | Credentials may be easily compromised. | Critical |

### Misconfiguration Checklist
- [ ] Unnecessary services running on hosts.
- [ ] Default credentials used for authentication.
- [ ] Insecure file permissions.

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Service Vulnerabilities
```bash
nmap --script vuln 192.168.1.0/24
```

### Attack Vector 2: Weak Authentication
```bash
hydra -l admin -P /usr/share/seclists/Passwords/Common-Credentials/10-million-password-list-top-10000.txt ssh://192.168.1.10
```

### Attack Vector 3: Misconfigured Services
```bash
crackmapexec smb 192.168.1.0/24 -u 'user' -p 'password'
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
sudo -l
```

### Persistence & Lateral Movement
```bash
crackmapexec smb 192.168.1.0/24 -u 'user' -p 'password' --shares
```

---

## 🗺️ Exam Mental Model

```text
Network Scanning -> Initial Reconnaissance (nmap -sn) -> Service-Specific Enumeration (nmap -sV)
-> Vulnerability Identification (nmap --script vuln) -> Exploitation (hydra, crackmapexec)
-> Post-Exploitation (sudo -l, crackmapexec smb)
```

> [!SUCCESS] Network Scanning Rule of Thumb
> Always start with a broad network scan to identify live hosts before diving into detailed service enumeration.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Service Vulnerabilities | Intrusion Detection Systems (IDS) monitoring for known attack patterns. | Regular patch management and vulnerability scanning. |
| Weak Authentication | Monitoring login attempts and failed authentication logs. | Enforcing strong password policies and multi-factor authentication. |
| Misconfigured Services | Network segmentation to limit lateral movement. | Regular security audits and configuration reviews. |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `nmap` for initial reconnaissance and detailed service enumeration.
> 2. Identify vulnerabilities using automated scripts like NSE in nmap.
> 3. Exploit identified weaknesses with tools such as Hydra and CrackMapExec.

---

## 🔗 Related Topics

- [[Network Scanning]]
- [[Service Enumeration]]
- [[Vulnerability Assessment]]

---

## 🧪 Practice

- [ ] HTB Room: NetworkScanning
- [ ] CTF Challenge: NmapChallenge
- [ ] Reproduce exploit manually without tools
```