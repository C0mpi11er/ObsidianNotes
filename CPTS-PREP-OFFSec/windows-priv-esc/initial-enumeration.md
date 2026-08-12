```markdown
---
tags:
  - cpts
  - penetration-testing
  - windows-enumeration
date: "2023-10-05"
status: complete
difficulty: intermediate
---

# Windows Initial Enumeration

> **🎯 Objective:** Gather comprehensive information about the system, users, services, and configurations to identify privilege escalation paths.

---

## 📋 Overview

Initial enumeration is crucial for identifying privilege escalation paths. After gaining low-privileged access, we must systematically gather information about the system, users, services, and configurations to find attack vectors.

**Key Concepts:**
- System Information
- Patches & Updates
- Installed Programs
- Network Services
- User & Group Enumeration

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance

```cmd
# Running processes with services
tasklist /svc

# Key processes to identify:
- System processes (smss.exe, csrss.exe, winlogon.exe, lsass.exe)
- Non-standard processes (FileZilla, custom services)
- Security tools (MsMpEng.exe = Windows Defender)
```

### Service-Specific Enumeration

```cmd
# Display all environment variables
set

# Key variables to examine:
PATH       # Custom paths, DLL hijacking opportunities
HOMEDRIVE  # Network drives, file shares
USERPROFILE # User directory access
TEMP       # Temporary directories
```

**Critical PATH Analysis:**
- Custom applications in PATH (Python, Java)
- Writable directories in PATH (DLL injection)
- Order matters: left-to-right execution priority

### Detailed System Information

```cmd
# Complete system details
systeminfo

# Key information:
- OS Name & Version (exploit targeting)
- Hotfix(s) Installed (patch level)
- System Boot Time (last restart)
- Network Card(s) (dual-homed systems)
```

```powershell
# PowerShell alternative
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, TotalPhysicalMemory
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
| Missing critical updates | High | Critical |
| Non-standard services running on default ports | Medium | High |
| Custom applications with known vulnerabilities | Low to Medium | High |
| Weak password policies | Low to Medium | Medium |

### Misconfiguration Checklist
- [ ] Missing critical patches
- [ ] Non-standard services running on default ports
- [ ] Custom applications with known vulnerabilities
- [ ] Weak password policies

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: DLL Hijacking
```bash
# Example command to inject a malicious DLL into PATH
copy evil.dll C:\Windows\System32\evil.dll
```

### Attack Vector 2: Service Impersonation
```cmd
# Example command to impersonate a service
sc config "ServiceName" obj= "NT AUTHORITY\LocalService"
```

### Attack Vector 3: Exploiting Vulnerable Applications
```bash
# Example command to exploit a known vulnerable application
exploit -t target_ip -p python_exploit_module
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```cmd
# Example commands for privilege escalation
whoami /priv
net localgroup administrators
```

### Persistence & Lateral Movement
```bash
# Example command to create a backdoor service
sc create Backdoor binPath= "C:\Windows\System32\backdoor.exe"
```

---

## 🗺️ Exam Mental Model

```text
System Enumeration -> Patches and Updates -> Installed Programs -> Network Services -> User & Group Enumeration -> Privilege Escalation Paths
```

> [!SUCCESS] Windows Initial Enumeration Rule of Thumb
> Always start with `systeminfo` and `tasklist /svc` to get a quick overview.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| DLL Hijacking | Monitor PATH environment variable changes | Harden PATH by removing writable directories |
| Service Impersonation | Use process monitoring tools (Sysmon) | Restrict service configuration permissions |
| Exploiting Vulnerable Applications | Patch management and regular updates | Implement strict application whitelisting |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. **Systematic approach** - Don't skip basic enumeration steps.
> 2. **Privilege identification** - Special privileges = escalation paths.
> 3. **Service analysis** - Non-standard services often vulnerable.
> 4. **Group membership** - Powerful groups provide direct escalation.
> 5. **Environment awareness** - PATH, shares, and custom configurations matter.
> 6. **Session monitoring** - Other logged-in users = additional targets.

---

## 🔗 Related Topics

- [[Windows Privilege Escalation]]
- [[Network Service Enumeration]]
- [[User and Group Management]]

---

## 🧪 Practice

- [ ] HTB Room: ACADEMY-WINLPE-SRV01
- [ ] CTF Challenge: Windows Initial Enumeration
- [ ] Reproduce exploit manually without tools
```