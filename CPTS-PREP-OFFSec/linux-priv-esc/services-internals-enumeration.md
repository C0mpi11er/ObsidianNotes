```markdown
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
ls -la /etc/cron*
cat /etc/crontab
crontab -l
ls -la /var/spool/cron/crontabs/
systemctl list-timers
apt list --installed | tr "/" " " | cut -d" " -f1,3 | sed 's/[0-9]://g' | tee installed_pkgs.list
sudo -V
ls -l /bin /usr/bin/ /usr/sbin/
for i in $(curl -s https://gtfobins.github.io/ | html2text | cut -d" " -f1 | sed '/^[[:space:]]*$/d');do if grep -q "$i" installed_pkgs.list;then echo "Check GTFO for: $i";fi;done
ps aux
pstree -p
systemctl list-units --type=service
systemctl list-sockets
ss -tulpn
find /proc -name cmdline -exec cat {} \; 2>/dev/null | tr " " "\n"
cat /proc/*/maps 2>/dev/null | grep -E "(rwx|rw-)" | head
find / -type f \( -name *.conf -o -name *.config \) -exec ls -l {} \; 2>/dev/null
find / -name "*sql*" -type f 2>/dev/null
find / -name "*db*" -type f 2>/dev/null
find /var/www -name "*.conf" -o -name "config.*" 2>/dev/null
find /etc -name "*apache*" -o -name "*nginx*" 2>/dev/null
find / -type f -name "*.sh" 2>/dev/null | grep -v "src\|snap\|share"
find / -name "*.sh" -mtime -7 2>/dev/null
find / -type f -name "*.sh" -writable 2>/dev/null
cat /proc/version
cat /proc/cpuinfo
cat /proc/meminfo
cat /proc/net/tcp
cat /proc/net/udp
cat /proc/net/route
lsmod
cat /proc/modules
find / -type f -mtime -1 2>/dev/null | head -20
find / -type f -size +10M 2>/dev/null
find / -type f -mtime 0 2>/dev/null
which gcc g++ python python3 perl ruby node java
dpkg -l | grep -E "(python|perl|ruby|gcc|java)"
which netcat nc nmap curl wget socat telnet
which strace ltrace gdb
find / -type f \( -perm -4000 -o -perm -2000 \) 2>/dev/null
echo $PATH | tr ':' '\n' | xargs ls -ld 2>/dev/null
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