
# ⚔️ OSCP MASTER CHECKLIST

> [!TLDR]
> **Mission:** Enumerate → Identify Attack Surface → Foothold → PrivEsc → Pivot → Capture Proof → Document.
>
> **Rule:** Never abandon enumeration because an exploit looks interesting.
>
> **HUD:** 🔵 Recon → 🟢 Exploit → 🟡 Verify → 🟠 Caution → 🔴 Failure/Danger → 🟣 Payload

---

## 🧭 00 — MISSION CONTROL

> [!CHECK] **Pre-Engagement**
> - [ ] VPN connected
> - [ ] Routing verified
> - [ ] Target IPs recorded
> - [ ] `/etc/hosts` configured
> - [ ] Workspace created
> - [ ] tmux sessions ready
> - [ ] Screenshot workflow ready

> [!EXAMPLE] **Workspace**
> ```bash
> mkdir -p ~/exam/{ad,box1,box2,box3}/{scans,loot,exploits,screenshots}
> ```

> [!ATTENTION] **Do This Immediately**
> - [ ] Start TCP scans against every target
> - [ ] Start UDP reconnaissance
> - [ ] Record discovered hostnames
> - [ ] Begin service-specific enumeration while scans run

---

# 🔎 01 — UNIVERSAL ENUMERATION

> [!TLDR]
> **Every machine follows the same loop:**
>
> `DISCOVER → ENUMERATE → IDENTIFY → EXPLOIT → VERIFY → PRIVESC`

### 🛰️ Host Discovery

- [ ] Identify all target IPs
- [ ] Confirm reachability
- [ ] Identify OS where possible
- [ ] Record hostnames
- [ ] Identify domain membership

> [!EXAMPLE] **Fast TCP Recon**
> ```bash
> nmap -sV --open -T4 <TARGET_IP>
> ```

> [!EXAMPLE] **Full TCP**
> ```bash
> nmap -p- -sV -sC --open -T4 <TARGET_IP> -oN full_tcp.txt
> ```

> [!EXAMPLE] **UDP**
> ```bash
> nmap -sU --top-ports 20 <TARGET_IP> -oN udp.txt
> ```

> [!ATTENTION]
> **Never treat a top-1000 TCP scan as complete enumeration.**
>
> - [ ] Full `-p-` scan completed
> - [ ] UDP scan completed
> - [ ] Non-standard ports investigated

---

## 🌐 02 — WEB ENUMERATION

> [!CHECK] **Fingerprint**
> - [ ] HTTP/S detected
> - [ ] Server/version identified
> - [ ] Technology stack identified
> - [ ] Framework/CMS identified
> - [ ] Cookies inspected
> - [ ] Response headers inspected
> - [ ] Source code inspected
> - [ ] JavaScript inspected

> [!EXAMPLE] **Fingerprint**
> ```bash
> whatweb http://<TARGET_IP> -v
> curl -I http://<TARGET_IP>
> ```

> [!CHECK] **Content Discovery**
> - [ ] `/robots.txt`
> - [x] `/.git/`
> - [x] `/.env`
> - [x] `/backup/`
> - [x] `/config.php`
> - [x] `/.htaccess`
> - [ ] Backup extensions
> - [ ] Source comments
> - [ ] Hidden parameters
> - [ ] Virtual hosts
> - [ ] Subdomains

> [!EXAMPLE] **Feroxbuster**
> ```bash
> feroxbuster -u http://<TARGET_IP> \
> -w /usr/share/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt \
> -x php,html,txt,aspx -t 100 --depth 3
> ```

> [!ATTENTION]
> **Do not stop at directories.**
>
> - [ ] Parameters identified
> - [ ] File inclusion tested
> - [ ] Authentication tested
> - [ ] Upload functionality tested
> - [ ] Injection points tested
> - [ ] Version/CVE research completed

---

# 🐧 03 — LINUX PRIVILEGE ESCALATION

> [!TLDR]
> After obtaining a shell:
>
> **WHOAMI → SUDO → SUID → CAPABILITIES → CRON → SERVICES → FILES → CREDS → KERNEL**

> [!CHECK] **Identity**
> - [ ] `whoami`
> - [ ] `id`
> - [ ] `hostname`
> - [ ] `uname -a`
> - [ ] `sudo -l`

> [!CHECK] **Privilege Escalation**
> - [ ] SUID binaries
> - [ ] SGID binaries
> - [ ] Linux capabilities
> - [ ] Writable `/etc/passwd`
> - [ ] Writable `/etc/shadow`
> - [ ] Cron jobs
> - [ ] Systemd services
> - [ ] Writable scripts
> - [ ] PATH hijacking
> - [ ] NFS misconfiguration
> - [ ] Docker/LXC groups
> - [ ] Interesting processes
> - [ ] Credentials
> - [ ] SSH keys
> - [ ] Shell history
> - [ ] Kernel exploits

> [!EXAMPLE] **Automated Enumeration**
> ```bash
> ./linpeas.sh
> ```

> [!ATTENTION]
> Don't blindly execute every suggestion from `linpeas`.
>
> - [ ] Understand why the finding is exploitable
> - [ ] Manually verify the permission/configuration
> - [ ] Record the attack path

> [!SUCCESS] **Root Obtained**
> - [ ] `whoami` → root
> - [ ] Capture `local.txt`
> - [ ] Capture `proof.txt`
> - [ ] Record exact exploitation path
> - [ ] Take proof screenshot

---

# 🪟 04 — WINDOWS PRIVILEGE ESCALATION

> [!TLDR]
> **PRIVS → SERVICES → TASKS → CREDS → TOKENS → REGISTRY → FILES → PATCHES**

> [!CHECK] **Initial Enumeration**
> - [ ] `whoami`
> - [ ] `whoami /priv`
> - [ ] `whoami /groups`
> - [ ] `systeminfo`
> - [ ] `hostname`
> - [ ] `ipconfig /all`
> - [ ] `net users`
> - [ ] `net localgroup administrators`

> [!CHECK] **Privilege Escalation Vectors**
> - [ ] SeImpersonatePrivilege
> - [ ] SeBackupPrivilege
> - [ ] SeRestorePrivilege
> - [ ] SeTakeOwnershipPrivilege
> - [ ] AlwaysInstallElevated
> - [ ] Unquoted service paths
> - [ ] Writable service binaries
> - [ ] Weak service permissions
> - [ ] Scheduled tasks
> - [ ] Stored credentials
> - [ ] `cmdkey`
> - [ ] PowerShell history
> - [ ] Autologon credentials
> - [ ] Registry secrets
> - [ ] SAM/SYSTEM
> - [ ] LAPS
> - [ ] Kernel/CVE

> [!WARNING] **Credential Handling**
> Never spray recovered credentials blindly against unrelated external systems. In the exam/lab, validate credentials against the authorized target scope.

---

# 🏰 05 — ACTIVE DIRECTORY

> [!TLDR]
> **Provided Credentials → BloodHound → Quick Wins → Foothold → PrivEsc → Pivot → ACL Abuse → DA → DC**

> [!ATTENTION] **OSCP AD Mental Model**
> The AD set is not a blind external assessment. Start with the credentials provided for the environment and immediately enumerate the domain.

### 🩸 BloodHound

- [ ] Domain identified
- [ ] DC identified
- [ ] Provided credentials tested
- [ ] BloodHound collection completed
- [ ] Shortest path to DA checked
- [ ] Kerberoastable users checked
- [ ] AS-REP roastable users checked
- [ ] Unconstrained delegation checked
- [ ] DCSync principals checked
- [ ] High-value targets identified

> [!CHECK] **Quick Wins**
> - [ ] AS-REP Roasting
> - [ ] Kerberoasting
> - [ ] User descriptions
> - [ ] SMB shares
> - [ ] SYSVOL
> - [ ] GPP credentials
> - [ ] Password reuse
> - [ ] MSSQL service accounts

> [!DANGER] **High-Impact AD Abuse**
> - [ ] GenericAll
> - [ ] GenericWrite
> - [ ] WriteDACL
> - [ ] WriteOwner
> - [ ] RBCD
> - [ ] Shadow Credentials
> - [ ] DCSync
> - [ ] GPO abuse
> - [ ] Delegation abuse

> [!SUCCESS] **Domain Compromise**
> - [ ] Domain Admin obtained
> - [ ] DC access obtained
> - [ ] `proof.txt` captured
> - [ ] NTDS/hash extraction documented
> - [ ] Final proof screenshot captured

---

# 🗺️ 06 — PIVOTING & TUNNELING

> [!TLDR]
> **Compromised Host = Pivot Point**
>
> `ATTACKER → PIVOT HOST → INTERNAL TARGET`

- [ ] Identify internal interfaces
- [ ] Identify internal routes
- [ ] Identify inaccessible hosts
- [ ] Identify internal services
- [ ] Establish tunnel
- [ ] Route traffic
- [ ] Validate connectivity
- [ ] Enumerate internal target
- [ ] Exploit internal target
- [ ] Capture proof

> [!CHECK] **Verification**
> - [ ] `ip addr`
> - [ ] `ip route`
> - [ ] `route print`
> - [ ] Internal ping/connectivity tested
> - [ ] Proxy/tunnel confirmed

---

# 🧠 07 — IF STUCK: RESET

> [!WARNING]
> **Do not spend an hour tunneling down one rabbit hole.**

> [!CHECK] **15-Point Reset**
> - [ ] Full TCP scan finished?
> - [ ] UDP scanned?
> - [ ] Web source reviewed?
> - [ ] `robots.txt` checked?
> - [ ] `.git` checked?
> - [ ] `.env` checked?
> - [ ] Backups checked?
> - [ ] Found credentials tested everywhere?
> - [ ] Default credentials tested?
> - [ ] Version researched?
> - [ ] `searchsploit` checked?
> - [ ] SMB shares fully enumerated?
> - [ ] SQLi tested?
> - [ ] LFI tested?
> - [ ] PrivEsc enumeration fully reviewed?

> [!QUESTION]
> **Am I missing a simpler attack path?**

---

# 🏁 08 — PROOF COLLECTION

> [!ATTENTION]
> **Capture proof immediately. Do not wait until the end of the exam.**

### 🐧 Linux

- [ ] `local.txt`
- [ ] `proof.txt`
- [ ] `whoami`
- [ ] `hostname`
- [ ] `ip addr`
- [ ] Screenshot

> [!EXAMPLE]
> ```bash
> cat /root/proof.txt && whoami && hostname && ip addr show
> ```

### 🪟 Windows

- [ ] `local.txt`
- [ ] `proof.txt`
- [ ] `whoami`
- [ ] `hostname`
- [ ] `ipconfig`
- [ ] Screenshot

> [!EXAMPLE]
> ```cmd
> type C:\Users\Administrator\Desktop\proof.txt & whoami & hostname & ipconfig /all
> ```

---

# 📋 09 — FINAL EXAM CHECK

> [!DONE] **Before Submission**
> - [ ] Every compromised machine documented
> - [ ] Every flag recorded
> - [ ] Every screenshot captured
> - [ ] Attack paths reproduced
> - [ ] Commands recorded
> - [ ] Credentials documented
> - [ ] Pivot paths documented
> - [ ] Privilege escalation paths documented
> - [ ] Evidence organized
> - [ ] Report reviewed

> [!SUCCESS]
> **ENUMERATE → EXPLOIT → ESCALATE → PIVOT → PROVE → DOCUMENT**

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  Methodology → [[🦅ICARUS-FIELD-MANUAL-Heavy/README|Field Manual]]
