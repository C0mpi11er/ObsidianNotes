``
---
tags:
  - cpts
  - penetration-testing
  - linux-services-internals-enumeration
date: "2023-10-05"
status: complete
difficulty: intermediate
---

# Linux Services & Internals Enumeration

> **🎯 Objective:** Deep enumeration of running services, internal processes, user activities, and system internals to identify privilege escalation vectors and attack opportunities.

---

## 📋 Overview

Deeply analyze the operational heartbeat of a Linux system by identifying running processes, user activities, network configurations, and system internals that can be leveraged for privilege escalation or further exploitation.

**Key Concepts:**
- Network Interfaces & Connectivity
- User Activity Analysis
- Scheduled Tasks & Automation
- Installed Software & Packages
- Process & Service Analysis
- Configuration & Script Discovery
- System Internals

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
ip a
ifconfig -a
cat /etc/hosts
lastlog
w
who
last
history
find / -type f \( -name *_hist -o -name *_history \) -exec ls -l {} \; 2>/dev/null
cat /home/*/.bash_history 2>/dev/null
cat /root/.bash_history 2>/dev/null
```

### Service-Specific Enumeration
```bash
# ==========================================
# CRON & SCHEDULED TASKS
# ==========================================
ls -la /etc/cron*                 # Lists cron dirs. Finds writable cron scripts to hijack.
cat /etc/crontab                  # Reads system crontab. Shows tasks, timing, and user (often root).
crontab -l                        # Lists current user's cron jobs.
ls -la /var/spool/cron/crontabs/  # Lists user-specific cron files. Can we read/overwrite root's?
systemctl list-timers             # Lists systemd timers (modern cron). Find writable root scripts.

# ==========================================
# SOFTWARE, VERSIONS & GTFOBINS
# ==========================================
# Cleans and saves installed packages to a list for cross-referencing with CVEs/GTFOBins.
apt list --installed | tr "/" " " | cut -d" " -f1,3 | sed 's/[0-9]://g' | tee installed_pkgs.list

sudo -V                           # Check sudo version. Look for CVE-2021-3156 or env_keep (LD_PRELOAD).
ls -l /bin /usr/bin/ /usr/sbin/   # Quick visual check for unusual SUID bits in common paths.

# Cross-references installed packages with GTFOBins website automatically.
for i in $(curl -s https://gtfobins.github.io/ | html2text | cut -d" " -f1 | sed '/^[[:space:]]*$/d');do if grep -q "$i" installed_pkgs.list;then echo "Check GTFO for: $i";fi;done

# ==========================================
# PROCESSES & SERVICES
# ==========================================
ps aux                            # List all processes. Look for root processes or hardcoded creds in args.
pstree -p                         # Process tree with PIDs. Visualize parent-child root services.
systemctl list-units --type=service # List active systemd services. Find misconfigured root services.
systemctl list-sockets            # List active sockets. Look for exposed Docker.sock or custom sockets.
ss -tulpn                         # List listening ports. Find internal-only services to port-forward.

# Reads cmdline args of all running processes. Reveals hardcoded passwords/API keys in memory.
find /proc -name cmdline -exec cat {} \; 2>/dev/null | tr " " "\n"

# Lists memory maps. Filters for Read-Write-Execute (RWX) segments for shellcode injection/LD_PRELOAD.
cat /proc/*/maps 2>/dev/null | grep -E "(rwx|rw-)" | head

# ==========================================
# FILES, CONFIGS & SECRETS
# ==========================================
# Finds world-writable config files that might be read by root services (logrotate, systemd).
find / -type f \( -name *.conf -o -name *.config \) -exec ls -l {} \; 2>/dev/null

find / -name "*sql*" -type f 2>/dev/null # Find DB dumps, scripts, or configs with cleartext DB creds.
find / -name "*db*" -type f 2>/dev/null  # Find .sqlite or .db files containing sensitive data.

# Searches web dirs for config files (wp-config.php, .env) containing DB/API credentials.
find /var/www -name "*.conf" -o -name "config.*" 2>/dev/null

find /etc -name "*apache*" -o -name "*nginx*" 2>/dev/null # Find web server vhost configs for hidden dirs.

# Finds custom shell scripts (excluding noisy dirs) that might be executed by root.
find / -type f -name "*.sh" 2>/dev/null | grep -v "src\|snap\|share"

find / -name "*.sh" -mtime -7 2>/dev/null     # Find scripts modified in last 7 days (active dev).
find / -type f -name "*.sh" -writable 2>/dev/null # Find writable shell scripts. Direct PrivEsc if run by root.

# ==========================================
# SYSTEM, KERNEL & NETWORK
# ==========================================
cat /proc/version                 # Exact kernel version. Search for Dirty Pipe, PwnKit, Netfilter CVEs.
cat /proc/cpuinfo                 # CPU architecture (32 vs 64 bit) to ensure compiled exploits match.
cat /proc/meminfo                 # RAM stats. Ensures target won't crash when compiling exploits.
lsmod                             # List loaded kernel modules. Find vulnerable 3rd party modules.

cat /proc/net/tcp                 # Hexadecimal TCP connections. Find hidden internal listening ports.
cat /proc/net/udp                 # Hexadecimal UDP connections. Find internal DNS/SNMP.
cat /proc/net/route               # Kernel routing table. Identifies internal subnets for lateral movement.

# ==========================================
# RECENT & LARGE FILES
# ==========================================
find / -type f -mtime -1 2>/dev/null | head -20 # Files modified in last 24 hrs. Active logs or new configs.
find / -type f -size +10M 2>/dev/null           # Files >10MB. Find DB dumps, backups, or large logs with secrets.
find / -type f -mtime 0 2>/dev/null             # Files modified today.

# ==========================================
# AVAILABLE TOOLS
# ==========================================
which gcc g++ python python3 perl ruby node java # Check for compilers/interpreters to run custom exploits.
dpkg -l | grep -E "(python|perl|ruby|gcc|java)"  # Check installed dev packages if 'which' is restricted.
which netcat nc nmap curl wget socat telnet      # Check for file transfer and reverse shell tools.
which strace ltrace gdb                          # Check for debuggers to reverse engineer custom SUID binaries.

# ==========================================
# THE "HOLY GRAIL" PRIVILEGE ESCALATION VECTORS
# ==========================================
# Finds ALL files with SUID (4000) or SGID (2000) bits. Cross-reference with GTFOBins!
find / -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null

# Lists permissions of all directories in $PATH. Finds writable dirs for PATH Hijacking!
echo $PATH | tr ':' '\n' | xargs ls -ld 2>/dev/null

# Finds world-writable files. Can we modify a root script, config, or cron job?
find / -type f -perm -002 2>/dev/null | head -20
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
| SUID/SGID binaries with writable paths | High | Critical |
| Cron jobs running as root with misconfigurations | Medium | High |
| Config files containing plaintext credentials | Low | Medium |
| Writable directories in PATH | Medium | High |
| World-writable files | Low | Medium |

### Misconfiguration Checklist
- [ ] SUID/SGID binaries with writable paths
- [ ] Cron jobs running as root with misconfigurations
- [ ] Config files containing plaintext credentials
- [ ] Writable directories in PATH

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: SUID/SGID Binaries
```bash
find / -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null
```

### Attack Vector 2: Cron Jobs Misconfigurations
```bash
crontab -l
ls -la /var/spool/cron/crontabs/
```

### Attack Vector 3: Config Files with Credentials
```bash
find / -type f \( -name *.conf -o -name *.config \) -exec ls -l {} \; 2>/dev/null
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
find / -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null
echo $PATH | tr ':' '\n' | xargs ls -ld 2>/dev/null
```

### Persistence & Lateral Movement
```bash
which netcat nc nmap curl wget socat telnet
which strace ltrace gdb
find / -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null
echo $PATH | tr ':' '\n' | xargs ls -ld 2>/dev/null
```

---

## 🗺️ Exam Mental Model

```text
Linux Services & Internals Enumeration
├── Network Interfaces & Connectivity
│   ├── ip a
│   └── ifconfig -a
├── User Activity Analysis
│   ├── lastlog
│   ├── w
│   ├── who
│   ├── last
│   ├── history
│   └── find / -type f \( -name *_hist -o -name *_history \) -exec ls -l {} \;
├── Scheduled Tasks & Automation
│   ├── crontab -l
│   ├── systemctl list-timers
│   └── apt list --installed | tr "/" " " | cut -d" " -f1,3 | sed 's/[0-9]://g' | tee installed_pkgs.list
├── Installed Software & Packages
│   ├── sudo -V
│   ├── ls -l /bin /usr/bin/ /usr/sbin/
│   └── for i in $(curl -s https://gtfobins.github.io/ | html2text | cut -d" " -f1 | sed '/^[[:space:]]*$/d');do if grep -q "$i" installed_pkgs.list;then echo "Check GTFO for: $i";fi;done
├── Process & Service Analysis
│   ├── ps aux
│   ├── pstree -p
│   ├── systemctl list-units --type=service
│   └── ss -tulpn
├── Configuration & Script Discovery
│   ├── find / -type f \( -name *.conf -o -name *.config \) -exec ls -l {} \;
│   ├── find / -name "*sql*" -type f 2>/dev/null
│   └── find /var/www -name "*.conf" -o -name "config.*" 2>/dev/null
├── System Internals
│   ├── cat /proc/version
│   ├── cat /proc/cpuinfo
│   ├── cat /proc/meminfo
│   ├── cat /proc/net/tcp
│   └── lsmod
└── Available Tools Assessment
    ├── which gcc g++ python python3 perl ruby node java
    └── find / -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null
```

> [!SUCCESS] Linux Services & Internals Enumeration Rule of Thumb
> Always check for writable directories in PATH and SUID/SGID binaries.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Cron jobs running as root with misconfigurations | Log analysis for unusual cron job activity | Implement least privilege principles, restrict cron access to necessary users only |
| Config files containing plaintext credentials | Regular audits of config files and use of encrypted secrets management tools | Use secret management solutions like HashiCorp Vault or AWS Secrets Manager |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Network interfaces, hosts file analysis, and user login history are critical for initial reconnaissance.
> 2. Cron jobs running as root with misconfigurations can be exploited to gain elevated privileges.
> 3. Config files containing plaintext credentials pose a significant risk if not properly secured.

---

## 🔗 Related Topics

- [[Linux Privilege Escalation]]
- [[Cron Job Exploitation]]
- [[SUID/SGID Binaries]]

---

## 🧪 Practice

- [ ] HTB Room: `linux-services-internals`
- [ ] CTF Challenge: `cron-job-challenge`
- [ ] Reproduce exploit manually without tools
```