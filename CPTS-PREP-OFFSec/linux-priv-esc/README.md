```markdown
---
tags:
  - cpts
  - penetration-testing
  - linux-privilege-escalation
date: "2023-10-15"
status: complete
difficulty: advanced
---

# Linux Privilege Escalation

> **🎯 Objective:** Master comprehensive Linux privilege escalation techniques, methodologies, and tools.

## 📋 Overview

This module covers extensive Linux privilege escalation techniques, including systematic enumeration, misconfiguration exploitation, service vulnerabilities, container escapes, kernel exploits, and defensive hardening practices. It is crucial for penetration testers to gain elevated access on compromised systems through various attack vectors.

**Key Concepts:**
- System reconnaissance
- Service analysis
- Credential discovery
- Path manipulation
- SUID/SGID binary exploitation
- Kernel-level vulnerabilities

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
uname -a
id
whoami
sudo -l
find / -type f \( -perm -4000 -o -perm -2000 \) -exec ls -ld {} \; 2>/dev/null
```

### Service-Specific Enumeration
```bash
ps aux | grep sshd
netstat -tuln
systemctl list-units --type=service
cat /etc/passwd
cat /etc/shadow
grep -r 'password' /etc/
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
| Excessive sudo permissions | Full system control | High |
| Writable files in PATH | Command hijacking | Medium |
| SUID/SGID binaries on sensitive executables | Privilege escalation vectors | Critical |
| Unpatched kernel vulnerabilities | Kernel-level attacks | Critical |
| Service running as root unnecessarily | Misconfiguration exploitation | High |

### Misconfiguration Checklist
- [ ] Excessive sudo permissions
- [ ] Writable files in PATH
- [ ] SUID/SGID binaries on sensitive executables
- [ ] Unpatched kernel vulnerabilities

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Path Abuse
```bash
export PATH=/path/to/writable/directory:$PATH
```

### Attack Vector 2: Sudo Rights Abuse
```bash
sudo -l
sudo /bin/bash
```

### Attack Vector 3: Kernel Exploits
```bash
# Example for CVE-2021-4034 Pwnkit
python3 pwnkit.py --target <ip> --user <username>
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
sudo -l
find / -type f \( -perm -4000 -o -perm -2000 \) -exec ls -ld {} \; 2>/dev/null
```

### Persistence & Lateral Movement
```bash
# Example for cron job persistence
echo "*/5 * * * * whoami > /tmp/whoami.txt" | crontab -
```

---

## 🗺️ Exam Mental Model

```text
Linux Privilege Escalation
├── Environment Enumeration
│   ├── System Information Gathering
│   ├── User and Group Analysis
│   ├── Network Configuration
│   └── File System Analysis
├── Services & Internals Enumeration
│   ├── Running Services Analysis
│   ├── User Activity Investigation
│   ├── Scheduled Tasks Discovery
│   ├── Installed Software Assessment
│   └── Process Investigation
├── Credential Hunting
├── PATH Abuse
├── Wildcard Abuse
├── Escaping Restricted Shells
├── Special Permissions
├── Sudo Rights Abuse
├── Privileged Groups
├── Capabilities
├── Vulnerable Services
├── Cron Job Abuse
├── LXD Container Escape
├── Docker Container Escape
├── Logrotate Exploitation
├── Miscellaneous Techniques
├── Shared Libraries
├── Shared Object Hijacking
├── Python Library Hijacking
├── Sudo CVE Exploits
├── Polkit/Pwnkit
├── Dirty Pipe
└── Netfilter Kernel Exploits
```

> [!SUCCESS] Linux Privilege Escalation Rule of Thumb
> Always start with basic enumeration before moving to advanced techniques.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Excessive sudo permissions | Audit logs, file integrity monitoring | Least privilege enforcement |
| Writable files in PATH | File permission checks, SELinux/AppArmor | Restrict write access to critical directories |
| SUID/SGID binaries on sensitive executables | Binary analysis tools (binwalk) | Remove unnecessary SUID/SGID flags |
| Unpatched kernel vulnerabilities | Kernel updates, vulnerability scanning | Regular system patching |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Perform thorough environment enumeration before attempting privilege escalation.
> 2. Identify and exploit common misconfigurations to gain elevated privileges.
> 3. Utilize automated tools effectively while understanding manual techniques.

---

## 🔗 Related Topics

- [[Linux Fundamentals]]
- [[Security Concepts]]
- [[Kernel Exploitation]]

---

## 🧪 Practice

- [ ] HTB Room: `LinPriv`
- [ ] CTF Challenge: `Pwnable.kr - pwnme`
- [ ] Reproduce exploit manually without tools
```