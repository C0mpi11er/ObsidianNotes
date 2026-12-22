# 
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ LINPE_HUB]]

> [!TLDR]
> **WHEN:** You have gained initial, low-privileged access to a Linux host and need to map the environment for privilege escalation vectors.
>
> **FLOW:** BASIC ORIENTATION → OS/KERNEL FINGERPRINTING → USER/GROUP ANALYSIS → FILE SYSTEM & NETWORK MAPPING → IDENTIFY VECTORS
>
> **PRIMARY CHECKS:** `whoami`, `id`, `sudo -l`, `uname -a`, `cat /etc/os-release`, `netstat -tulpn`, `find / -perm -4000`
>
> **GOAL:** Systematically gather situational awareness to identify misconfigurations, exposed credentials, vulnerable software, or permission flaws that lead to root or higher-privileged access.

---

## 🎯 OBJECTIVE

Establish a comprehensive understanding of the compromised Linux environment. Effective enumeration is the foundation of all privilege escalation; skipping manual checks or relying solely on automated scripts often misses context-specific, high-impact attack vectors like writable PATH directories, exposed SSH keys, or custom cron jobs.

---

# 🔎 01 — DISCOVERY

## Automated

```bash
# Quick automated baselines (use cautiously in stealth scenarios)
linpeas.sh -a          # Comprehensive enumeration
linux-smart-enumeration -l 1  # Selective, less noisy
```

## Manual

### Initial Situational Awareness
```bash
# Identity & Context
whoami
id
groups

# System & Network
hostname
uname -a
ip a
```

> [!CHECK]  
> **Look for immediate "easy wins":**
> - `sudo -l` returning `(ALL) NOPASSWD: ALL` or specific binaries.
> - Sensitive data in `env` (e.g., `DB_PASSWORD`, `AWS_SECRET_ACCESS_KEY`).
> - Unusual SUID binaries or world-writable directories in `$PATH`.

---

# 🧭 02 — DECISION TREE

```text
                     INITIAL LOW-PRIV ACCESS
                          │
                          ▼
                 Run Basic Orientation
                 (whoami, id, sudo -l, env)
                          │
                          ▼
                 Immediate Escalation Possible?
                 (e.g., sudo NOPASSWD, readable /etc/shadow)
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Escalate to Root  Deep Dive Enumeration
                                │
                    ┌───────────┼───────────┐
                    ▼           ▼           ▼
              OS/Kernel Info  Users/Groups  File System
              (uname -a)      (/etc/passwd) (lsblk, mount)
                    │           │           │
                    └─────┬─────┴─────┬─────┘
                          ▼           ▼
                    Network Map   Hidden/Temp Files
                    (netstat)     (/tmp, /home/*/.ssh)
                          │
                          ▼
                 Cross-Reference & Plan Attack
```

---

# 💥 03 — EXPLOITATION (ENUMERATION VECTORS)

## Attack Vector 1 — Basic Context & Easy Wins

> [!WHEN]  
> First moments of access. Always check for low-hanging fruit before deep diving.

### EXPLOIT
```bash
# 1. Check sudo privileges
sudo -l

# 2. Check environment variables for secrets
env | grep -iE "pass|key|secret|token"

# 3. Check current PATH for hijacking opportunities
echo $PATH
# Look for writable directories like /tmp or /home/user/bin appearing BEFORE /usr/bin
```

---

## Attack Vector 2 — OS & Kernel Fingerprinting

> [!WHEN]  
> You need to identify the OS distribution, version, and kernel to search for known CVEs (e.g., Dirty COW, OverlayFS).

### EXPLOIT
```bash
# 1. OS Distribution & Version
cat /etc/os-release
cat /etc/issue

# 2. Kernel Version & Architecture
uname -a
cat /proc/version

# 3. Available Shells (check for rbash restrictions or vulnerable versions)
cat /etc/shells
bash --version
```

---

## Attack Vector 3 — User, Group & Home Directory Analysis

> [!WHEN]  
> You need to identify other users, high-privilege groups, or leftover credentials in home directories.

### EXPLOIT
```bash
# 1. Enumerate users with login shells
grep -E "/bin/(bash|sh|zsh)$" /etc/passwd

# 2. Check high-privilege group memberships
getent group sudo
getent group docker
getent group wheel

# 3. Hunt for credentials in home directories
find /home -type f \( -name "*.conf" -o -name "*history*" -o -name "id_*" -o -name "*.sh" \) -exec ls -la {} \; 2>/dev/null

# 4. Check for readable SSH keys
find /home -name "id_rsa" -o -name "id_ed25519" 2>/dev/null
```

---

## Attack Vector 4 — File System & Network Mapping

> [!WHEN]  
> You need to understand mounted drives, network shares, and listening services for lateral movement or local privilege escalation.

### EXPLOIT
```bash
# 1. Block devices & LVM (look for unmounted backup/dev drives)
lsblk

# 2. Mounted file systems & fstab (look for embedded credentials)
mount | grep -v "tmpfs"
cat /etc/fstab | grep -v "#"

# 3. Network interfaces & routing
ip a
ip route show

# 4. Listening services & internal connections
netstat -tulpn 2>/dev/null
ss -tulpn 2>/dev/null

# 5. ARP table (discover internal hosts)
arp -a
```

---

# 🧪 04 — VERIFICATION

After identifying a potential vector, verify it manually before launching an exploit:

```bash
# Verify a writable directory in PATH
touch /tmp/test_file && echo "Writable"

# Verify an SUID binary is exploitable
ls -la /usr/bin/custom_suid_binary
file /usr/bin/custom_suid_binary

# Verify a found SSH key is valid and readable
cat /home/user/.ssh/id_rsa | head -n 1
# Expected: -----BEGIN OPENSSH PRIVATE KEY-----
```

> [!SUCCESS]  
> The environment vector is confirmed (e.g., you can write to the PATH directory, or the SSH key is readable and unlocked), paving the way for exploitation.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Enumeration is generally read-only, but aggressive `find` commands or automated scripts can trigger EDR/auditd alerts or fill up `/tmp`.

### Action
- Avoid running noisy commands like `find / -type f -name "*password*"` without redirecting errors (`2>/dev/null`).
- Do not leave automated enumeration scripts (e.g., `linpeas.sh`) in `/tmp` or `/dev/shm` longer than necessary.
- Clear shell history if required by engagement rules: `history -c && unset HISTFILE`.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
LINUX ENUMERATION WORKFLOW
│
├── 1. Orient: whoami, id, hostname, ip a
├── 2. Quick Wins: sudo -l, env, $PATH
├── 3. Fingerprint: /etc/os-release, uname -a
├── 4. Users/Groups: /etc/passwd, getent group sudo/docker
├── 5. File System: lsblk, mount, /etc/fstab, find /home
├── 6. Network: netstat -tulpn, arp -a
└── 7. Synthesize: Cross-reference findings to plan the escalation path
```

---

# ⚡ 07 — QUICK REFERENCE

| Goal | Command |
|---|---|
| Current User & Groups | `whoami` ; `id` ; `groups` |
| Sudo Privileges | `sudo -l` |
| OS Version | `cat /etc/os-release` |
| Kernel Version | `uname -a` |
| Environment Secrets | `env \| grep -iE "pass\|key\|secret"` |
| Users with Shells | `grep -E "/bin/(bash\|sh)$" /etc/passwd` |
| High-Priv Groups | `getent group sudo` ; `getent group docker` |
| Block Devices | `lsblk` |
| Mounts & Credentials | `cat /etc/fstab` |
| Listening Services | `netstat -tulpn` |
| Internal Hosts | `arp -a` |
| Hidden Files in /home | `find /home -type f -name ".*" -exec ls -la {} \; 2>/dev/null` |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection | Mitigation |
|---|---|---|
| Aggressive `find` commands | Auditd alerts on mass file reads; high CPU/I/O usage | Implement rate limiting on file system scans; monitor for `find` executing as non-root. |
| Automated Scripts (LinPEAS) | Execution of known script hashes; suspicious `/tmp` or `/dev/shm` activity | Deploy EDR with script blocking; restrict execution permissions in `/tmp` (`noexec` mount). |
| Env/Config Reading | Unusual read access to `/etc/shadow`, `/etc/fstab`, or user `.bash_history` | Enforce strict file permissions (e.g., `600` for sensitive configs); use `auditd` rules on sensitive files. |
| Network Mapping | Spikes in internal port scanning or ARP requests | Implement network segmentation; monitor for anomalous internal traffic from endpoint IPs. |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Enumeration is not a race; it is a puzzle.** Automated tools like LinPEAS are excellent supplements, but they often generate noise and miss context. A manual check of `sudo -l`, `$PATH`, or `/etc/fstab` takes seconds and frequently yields the easiest path to root. Always prioritize high-impact areas (sudo, SUID, cron, writable configs) before diving into deep, noisy file system searches. Understand *why* a finding matters, not just that it exists.

> [!TLDR]  
> **1. Orient → 2. Check Easy Wins (`sudo -l`, `env`) → 3. Fingerprint OS/Kernel → 4. Map Users/FS/Network → 5. Synthesize & Exploit.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ LINPE_HUB]]  ·  Manual home → [[README]]

