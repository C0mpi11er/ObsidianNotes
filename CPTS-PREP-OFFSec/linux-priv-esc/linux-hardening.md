# Linux Hardening & Auditing

**Tags:** #linux #hardening #defense #lynis #hack-the-box #sysadmin
**Related:** [[Linux Privilege Escalation Overview]]

---

## 🛡️ Core Hardening Principles

To eliminate local privilege escalation vectors, implement these minimum baselines:

### 1. Updates & Patching
- Automate patching to remove "low-hanging fruit" (kernel/service CVEs).
- **Ubuntu/Debian:** `unattended-upgrades`
- **RHEL/CentOS:** `yum-cron`

### 2. Configuration Management
- Audit all **SUID/SGID binaries** and **writable directories**.
- Always use **absolute paths** in `cron` jobs and `/etc/sudoers`.
- Never store cleartext credentials in world-readable files.
- Regularly clean up home directories and `.bash_history`.
- Prevent low-privileged users from modifying custom libraries called by programs.
- Remove unnecessary packages/services to reduce the attack surface.
- Consider implementing **SELinux** or **AppArmor** for mandatory access control.

### 3. User Management
- Enforce the **Principle of Least Privilege** for sudo rights and group memberships.
- Enforce strong password policies (long passphrases > arbitrary rotation).
- Prevent password reuse using `/etc/security/opasswd` with PAM.

---

## 🤖 Automation & Monitoring
Use configuration management and monitoring tools to enforce baselines across fleets:
- **Puppet / SaltStack:** Automate configuration checks and remediation.
- **Zabbix / Nagios:** Monitor for anomalies, push alerts (Slack/Email), and perform **checksum verification** (`vfs.file.cksum`) to detect tampered binaries.

---

## 🔍 Auditing with Lynis

**Lynis** is the industry-standard open-source security auditing tool for Unix-based systems (Linux, macOS, BSD). It provides a baseline security configuration review and hardening tips.

### How to Use
```bash
# Clone and run (works non-privileged, but root is better)
git clone https://github.com/CISOfy/lynis.git
cd lynis
./lynis audit system