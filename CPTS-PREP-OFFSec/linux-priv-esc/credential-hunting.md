```markdown
---
tags:
  - cpts
  - penetration-testing
  - credential-hunting
date: "{{DATE}}"
status: complete
difficulty: intermediate
---

# Credential Hunting

> **🎯 Objective:** Systematically search for stored credentials across the Linux file system.

---

## 📋 Overview

Credential hunting involves searching for stored credentials in configuration files, scripts, history files, backups, databases, and various application-specific locations. This process helps identify potential entry points and privilege escalation vectors within a target environment.

**Key Concepts:**
- Configuration Files
- SSH Keys Discovery
- History & Log Files
- Backup & Archive Files
- Database & Application Files
- Mail & Spool Directories

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# All config files
find / ! -path "*/proc/*" -iname "*config*" -type f 2>/dev/null

# Web application configs
find /var/www -name "wp-config.php" 2>/dev/null
find /var/www -name "config.php" 2>/dev/null
find /etc -name "*sql*" -o -name "*db*" 2>/dev/null
```

### Service-Specific Enumeration

#### WordPress Database Credentials
```bash
# WordPress config files
find / -name "wp-config.php" -exec cat {} \; 2>/dev/null

# Extract DB credentials
grep 'DB_USER\|DB_PASSWORD\|DB_HOST' /var/www/*/wp-config.php
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Plaintext passwords in config files | Immediate access to services | High |
| Connection strings with embedded credentials | Unauthorized database access | Medium |
| SSH private keys without passphrases | Easy lateral movement | Critical |
| Database credentials for privilege escalation | Full control over databases | High |
| Service account passwords for lateral movement | Widespread access within the network | High |

### Misconfiguration Checklist
- [ ] WordPress `wp-config.php` with default credentials
- [ ] Backup files containing production passwords
- [ ] Development configs deployed to production
- [ ] SSH keys in world-readable locations

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Test Discovered Credentials
```bash
# Test against local users
su - username  # Use discovered password

# SSH to localhost/other hosts
ssh user@localhost
ssh user@discovered_host

# Database connections
mysql -u user -p'password'
psql -U user -h localhost
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Check for writable files in /etc/sudoers.d/
find /etc/sudoers.d/ -type f -writable -exec ls -l {} \;

# Look for SUID binaries
find / -perm -4000 -user root 2>/dev/null

# Search for writable directories
find / -type d \( -perm -2000 -o -perm -002 \) -print
```

### Persistence & Lateral Movement
```bash
# Add cron job for persistence
echo "*/5 * * * * /bin/bash -c 'cd /home/user && ./malware.sh'" > /var/spool/cron/root

# Move laterally using SSH keys
ssh user@target_host
```

---

## 🗺️ Exam Mental Model

```text
Credential Hunting -> Initial Reconnaissance -> Service-Specific Enumeration -> Vulnerability Identification -> Exploitation -> Post-Exploitation
```

> [!SUCCESS] Credential Hunting Rule of Thumb
> Always prioritize searching for plaintext credentials and SSH keys as they provide immediate access.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Plaintext passwords in config files | File integrity monitoring | Encrypt sensitive data |
| Connection strings with embedded credentials | Database activity logging | Use environment variables for secrets |
| SSH private keys without passphrases | Key management tools | Enforce passphrase protection on keys |
| Database credentials for privilege escalation | Intrusion detection systems | Rotate credentials regularly |
| Service account passwords for lateral movement | Network segmentation | Limit service accounts' permissions |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Search for plaintext passwords in configuration files.
> 2. Look for SSH private keys without passphrases.
> 3. Check history and log files for stored credentials.

---

## 🔗 Related Topics

- [[File Enumeration]]
- [[Privilege Escalation]]
- [[SSH Key Management]]

---

## 🧪 Practice

- [ ] HTB Room: `CREDENTIALS`
- [ ] CTF Challenge: `FLAG4`
- [ ] Reproduce exploit manually without tools
```