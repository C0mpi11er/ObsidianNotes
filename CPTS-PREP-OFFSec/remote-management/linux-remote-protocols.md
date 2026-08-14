```markdown
---
tags:
  - cpts
  - penetration-testing
  - linux-remote-management
date: "2023-10-09"
status: complete
difficulty: intermediate
---

# Linux Remote Management Protocols

> **🎯 Objective:** Understand and enumerate common remote management protocols used in Linux systems.

---

## 📋 Overview

Linux systems commonly use various remote management protocols for secure access and file transfer. These protocols enable remote administration, file synchronization, and system management across networks.

**Key Concepts:**
- SSH (Secure Shell)
- Rsync
- R-Services (RSH, RCP, RLOGIN)

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -p22,873,513,514 target
```

### Service-Specific Enumeration
```bash
# SSH
ssh-keygen -l -f /etc/ssh/ssh_host_rsa_key.pub
nmap -p22 --script ssh-hostkey,ssh2-enum-algos target

# Rsync
rsync target::
rsync rsync://target/

# R-Services
nc target 513
nc target 514
rsh target "id"
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `ssh_config` / `sshd_config` | SSH daemon and client configurations |
| `rsyncd.conf` | Rsync daemon configuration |
| `.rhosts` / `/etc/hosts.equiv` | Host-based authentication files |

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
| Weak SSH authentication | Unauthorized access | High |
| Unprotected private keys | Key compromise | Critical |
| Insecure Rsync configuration | Data exfiltration | Medium |
| Default R-Service ports open | Remote command execution | High |

### Misconfiguration Checklist
- [ ] Weak or default passwords in SSH
- [ ] Public key authentication disabled
- [ ] Rsync daemon accessible from untrusted networks
- [ ] R-Services enabled and exposed

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: SSH Brute Force
```bash
hydra -l username -P passwords.txt ssh://target
```

### Attack Vector 2: Rsync Data Exfiltration
```bash
rsync -av target::module/ ./
```

### Attack Vector 3: R-Service Command Execution
```bash
rsh target "id; whoami"
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
ssh user@target sudo -l
ssh user@target su -
```

### Persistence & Lateral Movement
```bash
ssh-copy-id -i ~/.ssh/id_rsa.pub user@next_target
ssh next_target "echo 'command=/bin/bash' >> /etc/ssh/sshd_config"
```

---

## 🗺️ Exam Mental Model

```text
Linux Remote Management Protocols
  ├── SSH
  │   ├── Authentication Methods
  │   └── Enumeration & Exploitation
  ├── Rsync
  │   ├── Modes of Operation
  │   └── Security Issues
  └── R-Services (RSH, RCP, RLOGIN)
      ├── Components
      └── Security Vulnerabilities
```

> [!SUCCESS] Linux Remote Management Rule of Thumb
> Always check for default configurations and weak authentication mechanisms.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| SSH Brute Force | Intrusion detection systems (IDS) | Use key-based authentication, disable password auth |
| Rsync Data Exfiltration | File integrity monitoring | Restrict rsync access to trusted networks |
| R-Service Command Execution | Network scanning and logging | Disable R-Services, use secure alternatives |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. SSH uses port 22 by default.
> 2. Rsync can be used for efficient file synchronization over TCP.
> 3. R-Services are inherently insecure and should not be used in production.

---

## 🔗 Related Topics

- [[SSH]]
- [[Rsync]]
- [[R-Services]]

---

## 🧪 Practice

- [ ] HTB Room: `Linux Remote Management`
- [ ] CTF Challenge: `Secure Shell Break-In`
- [ ] Reproduce exploit manually without tools
```