```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Discovery & Enumeration"
date: "2023-11-07"
status: complete
difficulty: intermediate
---

# HTB CPTS Discovery & Enumeration

> **🎯 Objective:** Conduct thorough reconnaissance and enumeration to gather information about the target environment.

---

## 📋 Overview

The discovery phase involves gathering as much information as possible about the target network, including IP addresses, open ports, services, and potential vulnerabilities. This phase is crucial for identifying high-value targets and planning subsequent phases of penetration testing.

**Key Concepts:**
- Network Scanning
- Service Enumeration
- Information Gathering

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV -O --script vuln <TARGET_IP>
```

### Service-Specific Enumeration
```bash
nmap -p80,443 --script=http-vhosts,http-userdir-enum,http-apache-negotiation,http-default-accounts,http-methods,http-dir-indexes,http-iis-webdav-vuln <TARGET_IP>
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
| Default credentials in use | Immediate access without further effort | Critical |

### Misconfiguration Checklist
- [ ] Open ports with no firewall rules
- [ ] Services running on default configurations
- [ ] Insecure file permissions
- [ ] Missing security patches

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: SQL Injection
```bash
sqlmap -u "http://<TARGET_IP>/vulnerable_page.php?id=1" --dbs
```

### Attack Vector 2: Remote Code Execution (RCE)
```bash
curl http://<TARGET_IP>:8080/shell.php?cmd=id
```

### Attack Vector 3: Directory Traversal
```bash
curl -I "http://<TARGET_IP>/../../../../etc/passwd"
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
sudo -l
```

### Persistence & Lateral Movement
```bash
crackmapexec smb <TARGET_IP> -u user -p password --shares
```

---

## 🗺️ Exam Mental Model

```text
Discovery -> Enumeration -> Vulnerability Identification -> Exploitation -> Post-Exploitation
```

> [!SUCCESS] Discovery & Enumeration Rule of Thumb
> Always start with a broad network scan before diving into detailed service enumeration.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| SQL Injection | Intrusion Detection Systems (IDS) | Input validation and parameterized queries |
| RCE | Network monitoring tools | Regular security updates and patches |
| Directory Traversal | Web application firewalls (WAF) | Secure file permissions |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use nmap for initial reconnaissance.
> 2. Look for default credentials and outdated software versions.
> 3. Exploit identified vulnerabilities to gain access.

---

## 🔗 Related Topics

- [[Network Scanning]]
- [[Service Enumeration]]
- [[Vulnerability Assessment]]

---

## 🧪 Practice

- [ ] HTB Room: Discovery
- [ ] CTF Challenge: Reconnaissance
- [ ] Reproduce exploit manually without tools
```