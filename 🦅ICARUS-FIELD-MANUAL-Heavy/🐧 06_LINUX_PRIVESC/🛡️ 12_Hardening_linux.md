# Linux Hardening — Privilege Escalation Defense
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ LINPE_HUB]]

> [!TLDR]
> **WHEN:** Proactively securing a system, or remediating a system post-compromise to eliminate persistence and escalation vectors.
>
> **FLOW:** AUDIT → PRIORITIZE → PATCH → CONFIGURE → MONITOR
>
> **PRIMARY CHECKS:** `lynis audit system` → `uname -r` → `find / -perm -4000` → `sudo -l`
>
> **GOAL:** Eliminate privilege escalation vectors through systematic application of security controls, regular updates, and strict least-privilege enforcement.

---

## 🎯 OBJECTIVE

Comprehensively harden a Linux system to eliminate the vast majority of privilege escalation opportunities. This involves systematic security configuration, timely patching, strict access controls, and continuous monitoring to create a robust defense against both known exploits and misconfiguration abuse.

---

# 🔎 01 — DISCOVERY (Auditing)

## Automated

```bash
# Run comprehensive security audit (Lynis)
git clone https://github.com/CISOfy/lynis.git
cd lynis
sudo ./lynis audit system

# Custom quick hardening audit script
./harden_audit.sh
```

## Manual

### System & Kernel Analysis
```bash
# Check current kernel and pending updates
uname -r
apt list --upgradable 2>/dev/null | grep linux-image
dnf check-update kernel
```

### Permission & Binary Auditing
```bash
# Audit SUID/SGID binaries
find / -type f -perm -4000 -exec ls -la {} \; 2>/dev/null > /tmp/suid_audit.txt
find / -type f -perm -2000 -exec ls -la {} \; 2>/dev/null > /tmp/sgid_audit.txt

# Find world-writable files and directories
find / -type f -perm -002 2>/dev/null | head -10
find / -type d -perm -002 2>/dev/null | head -10
```

### User, Group, & Service Analysis
```bash
# Audit dangerous group memberships
for group in lxd docker disk adm shadow; do
    getent group "$group" 2>/dev/null | cut -d: -f4
done

# Check for cleartext credentials
grep -r -i "password\|secret\|passwd" /etc/ /opt/ /var/www/ 2>/dev/null | head -10

# Identify unnecessary enabled services
systemctl list-units --type=service --state=enabled
```

> [!CHECK]  
> **Critical Findings to Prioritize:**
> - Outdated kernels vulnerable to known CVEs (e.g., Dirty Pipe, Netfilter).
> - Unnecessary SUID/SGID binaries, especially in `/tmp`, `/home`, or `/opt`.
> - Users in high-risk groups (`docker`, `lxd`, `disk`, `sudo`).
> - Cron jobs or sudo rules using wildcards (`*`) or relative paths.

---

# 🧭 02 — DECISION TREE

```text
                     HARDENING AUDIT COMPLETE
                          │
                          ▼
                 Are there pending kernel updates?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Schedule Reboot   Check SUID/SGID 
              & Patch Kernel    binaries
                    │                 │
                    └────────┬────────┘
                             ▼
                 Are there dangerous sudo/cron 
                 configurations (wildcards, relative paths)?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Fix paths &     Check user/group
              remove wildcards memberships
                    │                 │
                    └────────┬────────┘
                             ▼
                 Enable Logging (auditd) 
                 & Automated Monitoring
                             │
                             ▼
                       SECURED
```

---

# 🛡️ 03 — IMPLEMENTATION / REMEDIATION

## Hardening Vector 1 — Kernel & Patch Management

> [!WHEN]  
> The system is running an outdated kernel or has pending security updates, leaving it vulnerable to known local exploits.

### REMEDIATION

```bash
# Debian/Ubuntu: Enable automatic security updates
sudo apt install unattended-upgrades
sudo dpkg-reconfigure unattended-upgrades

# Prioritize kernel updates
sudo apt update && sudo apt upgrade linux-image-generic

# RHEL/CentOS: Enable automatic updates
sudo yum install yum-cron
sudo systemctl enable --now yum-cron
```

---

## Hardening Vector 2 — File System & SUID Restrictions

> [!WHEN]  
> Audit reveals unnecessary SUID/SGID binaries or world-writable files that could be abused for privilege escalation.

### REMEDIATION

```bash
# Remove unnecessary SUID bits (example: ping, if not needed)
sudo chmod u-s /bin/ping
sudo chmod u-s /usr/bin/su

# Find and fix world-writable files (add sticky bit for directories like /tmp)
sudo chmod +t /tmp /var/tmp

# Mount sensitive filesystems with restrictive options (in /etc/fstab)
# /tmp defaults,nodev,nosuid,noexec 0 0
```

---

## Hardening Vector 3 — Sudo & Cron Job Security

> [!WHEN]  
> `sudoers` files or cron jobs contain wildcards, relative paths, or overly broad permissions.

### REMEDIATION

```bash
# 1. Edit sudoers securely
sudo visudo
# BAD: user ALL=(ALL) NOPASSWD: /usr/bin/tar *
# GOOD: user ALL=(ALL) NOPASSWD: /usr/bin/tar -czf /backup/archive.tar.gz /specific/dir

# 2. Secure cron directories
sudo chmod 600 /etc/crontab
sudo chown root:root /etc/cron.d/*
sudo chmod 700 /etc/cron.daily /etc/cron.hourly

# 3. Enforce absolute paths in all custom cron scripts
# BAD: tar czf backup.tar.gz *
# GOOD: /bin/tar -czf /backup/archive.tar.gz /var/www/html
```

---

## Hardening Vector 4 — User & Group Management

> [!WHEN]  
> Users are members of high-risk groups (`docker`, `lxd`, `disk`, `adm`) or accounts are dormant.

### REMEDIATION

```bash
# Remove users from dangerous groups
sudo deluser username docker
sudo deluser username lxd
sudo deluser username disk

# Lock unused or service accounts
sudo usermod -L unused_user
sudo usermod -s /sbin/nologin service_account

# Enforce password aging and complexity
sudo apt install libpam-pwquality
sudo chage -M 90 username  # 90-day max password age
```

---

## Hardening Vector 5 — Credential & History Security

> [!WHEN]  
> Cleartext passwords, API keys, or sensitive command history are found in configuration files or user directories.

### REMEDIATION

```bash
# Remove or rotate cleartext credentials
# Replace with environment variables or a secrets manager (e.g., HashiCorp Vault)

# Secure bash history for all users (add to /etc/profile or ~/.bashrc)
export HISTCONTROL=ignoreboth:erasedups
export HISTSIZE=1000
export HISTFILESIZE=2000

# Securely delete sensitive files that are no longer needed
shred -vfz -n 3 /path/to/sensitive_file
```

---

# 🧪 04 — VERIFICATION

After implementing hardening measures:

```bash
# 1. Re-run Lynis to check hardening index improvement
sudo ./lynis audit system

# 2. Verify SUID count has decreased
find / -type f -perm -4000 2>/dev/null | wc -l

# 3. Verify dangerous group memberships are empty
getent group docker lxd disk

# 4. Confirm kernel is updated
uname -r
```

> [!SUCCESS]  
> Expected: Lynis hardening index increases (target > 80), high-risk vectors are eliminated, and audit logs confirm no unauthorized escalation attempts.

---

# 🧹 05 — MAINTENANCE & MONITORING

> [!WARNING]  
> Hardening is not a one-time task. Continuous monitoring and automation are required to maintain the security posture.

### Enable Advanced Logging (Auditd)

```bash
sudo systemctl enable --now auditd

# Monitor /etc/passwd changes
sudo auditctl -w /etc/passwd -p wa -k passwd_changes

# Monitor privilege escalation attempts (su/sudo)
sudo auditctl -w /bin/su -p x -k privilege_escalation
sudo auditctl -a always,exit -F arch=b64 -S execve -C uid!=euid -k suid_exec
```

### Log Sudo Usage

```bash
sudo visudo
# Add: Defaults logfile="/var/log/sudo.log"
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
LINUX HARDENING PRIORITIES
│
├── Kernel outdated?
│      └── YES → Patch & Reboot (Eliminates kernel exploits)
│
├── Unnecessary SUID/SGID binaries?
│      └── YES → chmod u-s / g-s (Eliminates SUID abuse)
│
├── Sudo/Cron using wildcards or relative paths?
│      └── YES → Enforce absolute paths, remove '*' (Eliminates PATH/Wildcard abuse)
│
├── Users in docker/lxd/disk groups?
│      └── YES → deluser (Eliminates container/raw disk escape)
│
└── Logging disabled?
       └── YES → Enable auditd & sudo logging (Enables detection)
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command|
|---|---|
|Run security audit|`sudo lynis audit system`|
|Check kernel updates|`apt list --upgradable \| grep linux-image`|
|Audit SUID binaries|`find / -type f -perm -4000 2>/dev/null`|
|Remove SUID bit|`sudo chmod u-s /path/to/binary`|
|Find world-writable files|`find / -type f -perm -002 2>/dev/null`|
|Remove user from group|`sudo deluser username groupname`|
|Lock user account|`sudo usermod -L username`|
|Securely delete file|`shred -vfz -n 3 filename`|
|Monitor passwd changes|`auditctl -w /etc/passwd -p wa -k passwd_changes`|
|Check sudo logs|`cat /var/log/sudo.log`|

---

# 📊 08 — COMPLIANCE & STANDARDS

When hardening for enterprise or regulated environments, align configurations with established frameworks:

|Framework|Focus Area|
|---|---|
|**CIS Benchmarks**|Comprehensive, step-by-step OS hardening guidelines (Level 1 & 2).|
|**DISA STIGs**|Strict Department of Defense security requirements for Linux.|
|**PCI-DSS**|Focuses on credential protection, logging, and network segmentation.|
|**ISO 27001**|Broad information security management system (ISMS) controls.|
|**HIPAA**|Protects healthcare data, emphasizing access controls and audit trails.|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Hardening is not about making a system "unhackable."**
> 
> It is about **systematically raising the cost and complexity of an attack** by eliminating low-hanging fruit (misconfigurations, outdated software, excessive privileges) and ensuring that any malicious activity is rapidly detected.

> [!TLDR]  
> **1. Audit (Lynis/Custom) → 2. Patch Kernel → 3. Strip SUID/Sudo/Cron risks → 4. Clean Groups/Credentials → 5. Enable Auditd → 6. Automate via Ansible/Chef.**

> [!WARNING]  
> **Always test hardening changes in a staging environment first.** Removing a critical SUID binary, altering `sudoers` incorrectly, or mounting `/tmp` as `noexec` can break legitimate applications or lock out administrators. Use configuration management tools (Ansible, Puppet, Chef) to ensure consistent, reversible deployments.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ LINPE_HUB]]  ·  Manual home → [[README]]

