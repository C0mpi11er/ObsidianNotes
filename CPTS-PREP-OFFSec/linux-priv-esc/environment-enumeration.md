```markdown
---
tags:
  - cpts
  - penetration-testing
  - linux-privilege-escalation
date: "2023-11-06"
status: complete
difficulty: intermediate
---

# Linux Privilege Escalation - Environment Enumeration

> **🎯 Objective:** Conduct a systematic environment enumeration to identify potential attack vectors and misconfigurations for privilege escalation.

---

## 📋 Overview

Environment enumeration is the foundation of successful Linux privilege escalation. After gaining initial access, thorough enumeration helps identify valuable information that can lead to privilege escalation.

**Key Concepts:**
- Initial situational awareness
- OS version detection
- System environment analysis
- Security controls detection
- Storage and file system analysis
- Network configuration analysis

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
whoami                 # Current user context
id                     # User groups
hostname               # Server name
uname -a              # Kernel information
ifconfig              # Network interfaces
ip a                  # Alternative network interface command
sudo -l               # Sudo permissions without password
```

### Service-Specific Enumeration

#### OS Version Detection
```bash
cat /etc/os-release    # Distribution and version details
cat /etc/issue         # Additional OS information
cat /etc/redhat-release # Red Hat/CentOS systems
lsb_release -a        # LSB information (if available)
```

#### System Environment Analysis
```bash
echo $PATH             # PATH variable
env                    # All environment variables
env | grep -i pass     # Sensitive information in env
env | grep -i key      # API keys and tokens
env | grep -i secret   # Secrets
env | grep -i token    # Tokens
```

#### Kernel and Hardware Information
```bash
uname -a              # Kernel version
cat /proc/version      # Detailed kernel info
lscpu                  # CPU information
free -h                # Memory information
lshw -short            # Hardware overview
dmidecode -t system    # System information (requires root)
```

#### Available Shells and Interpreters
```bash
cat /etc/shells        # List of available shells
bash --version         # Shell version checking
which python python3 perl ruby  # Interpreter versions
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
| `sudo -l` showing passwordless commands | Immediate privilege escalation possible | High |
| SUID binaries with known exploits | Potential for immediate root access | High |
| Writable files in PATH | Path hijacking possible | Medium |
| Kernel version with public exploits | Vulnerable kernel may be exploited | High |
| Passwords in configuration files | Credentials can be harvested | High |
| SSH private keys | Unauthorized access to remote systems | High |
| Database credentials | Access to sensitive data | High |
| API keys and tokens | Compromise of services | Medium |

### Misconfiguration Checklist
- [ ] `sudo -l` showing passwordless commands
- [ ] SUID binaries with known exploits
- [ ] Writable files in PATH
- [ ] Kernel version with public exploits

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Path Hijacking
```bash
# Check writable directories in PATH
echo $PATH | tr ':' '\n' | xargs -I {} find {} -type d -writable -prune
```

### Attack Vector 2: SUID Binaries
```bash
find / -perm -4000 -type f 2>/dev/null
```

### Attack Vector 3: Kernel Exploits
```bash
# Check for known kernel vulnerabilities
uname -a | grep "5.4.0-122-generic"
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
find / -perm -4000 -type f 2>/dev/null # SUID binaries
grep -l "ALL" /etc/sudoers.d/*         # Sudo rules
```

### Persistence & Lateral Movement
```bash
# Add cron job for persistence
echo "* * * * * /bin/bash -c 'whoami > /tmp/whoami.txt'" | sudo tee /var/spool/cron/root

# Move laterally using SSH keys
ssh-copy-id user@target-host
```

---

## 🗺️ Exam Mental Model

```text
Environment Enumeration -> Initial Reconnaissance -> OS Detection -> System Environment Analysis -> Security Controls -> File System Analysis -> Network Configuration -> User and Group Analysis -> Home Directory Investigation -> Hidden Files -> Temporary Files -> Documentation
```

> [!SUCCESS] Rule of Thumb for Linux Privilege Escalation
> Thorough environment enumeration is critical to identify potential attack vectors and misconfigurations.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Path hijacking | Log file monitoring | Restrict write permissions in PATH directories |
| SUID binary exploitation | File integrity checks | Remove unnecessary SUID binaries |
| Kernel exploits | Patch management | Keep systems up-to-date with security patches |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Conduct thorough initial reconnaissance to understand the system.
> 2. Identify potential attack vectors such as writable files in PATH and SUID binaries.
> 3. Document findings meticulously for further exploitation.

---

## 🔗 Related Topics

- [[Linux Privilege Escalation Techniques]]
- [[Post-Exploitation Strategies]]
- [[Security Configuration Hardening]]

---

## 🧪 Practice

- [ ] HTB Room: `linux-privilege`
- [ ] CTF Challenge: `pwnable.kr/revshell`
- [ ] Reproduce exploit manually without tools
```