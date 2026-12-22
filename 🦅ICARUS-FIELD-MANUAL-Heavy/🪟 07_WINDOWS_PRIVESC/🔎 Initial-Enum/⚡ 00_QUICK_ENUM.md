---
tags:
  - windows-enumeration
---

# ⚡ 00_QUICK_ENUM
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WINPE_HUB]]

> [!TLDR]
> **WHEN:** You have just gained initial low-privileged access to a Windows system.
>
> **FLOW:** SYSTEM INFO → USER CONTEXT → NETWORK/SERVICES → SOFTWARE/PATCHES
>
> **PRIMARY CHECKS:** `whoami /all`, `systeminfo`, `netstat -ano`, `wmic qfe`
>
> **GOAL:** Rapidly build a comprehensive picture of the host to identify immediate privilege escalation vectors, misconfigurations, and lateral movement opportunities.

---

## 🎯 OBJECTIVE

Execute a systematic, high-yield enumeration phase immediately upon gaining access. Identify the OS version, patch level, current user privileges, group memberships, running services, and network context to formulate a targeted exploitation strategy.

---

# 🔎 01 — DISCOVERY

## Automated

```powershell
# Run comprehensive enumeration suites
.\winPEAS.exe quiet cmd
.\SharpUp.exe audit
```

## Manual

### Context Gathering

```cmd
# Complete user context (Privileges, Groups, SID)
whoami /all

# System architecture and OS version
systeminfo | findstr /B /C:"OS Name" /C:"OS Version" /C:"System Type"

# Running processes and associated services
tasklist /svc | findstr /V /C:"N/A"
```

> [!CHECK]  
> **Look for:**
> - `SeImpersonatePrivilege` or `SeAssignPrimaryTokenPrivilege` (Potato attacks).
> - `SeBackupPrivilege` or `SeTakeOwnershipPrivilege`.
> - Membership in `Backup Operators`, `Server Operators`, or `Administrators`.
> - Non-standard processes (e.g., `tomcat8`, custom apps).

---

# 🧭 02 — DECISION TREE

```text
                     INITIAL ACCESS GAINED
                          │
                          ▼
                 Run whoami /all
                    │
                    ▼
                 High-Value Privilege/Group?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Target Specific  Check OS & Patches
              Vector          (systeminfo / wmic qfe)
                    │           │
                    ▼           ▼
              Execute Exploit  Missing Critical KBs?
                    │           │
                   FAIL        YES
                    │           │
                    ▼           ▼
              Check Network   Search Exploit-DB
              (netstat -ano)        │
                    │               ▼
                    ▼         Transfer & Execute
              Local Services?       │
                    │               ▼
                   YES        Verify SYSTEM
                    │
                    ▼
              Check Software
              (wmic product / Registry)
                    │
                    ▼
              Vulnerable App?
                    │
                   YES
                    │
                    ▼
              Research & Exploit
```

---

# 💥 03 — EXECUTION

## Phase 1 — User & Group Context

> [!WHEN]  
> First 60 seconds of access.

### ACTION
```cmd
# Check specific high-value group memberships
net localgroup "Backup Operators"
net localgroup "Remote Management Users"
net localgroup administrators

# Check password policy (avoid lockouts during spraying)
net accounts
```
> [!EXAMPLE]  
> If `sarah` is in `Backup Operators`, she likely has `SeBackupPrivilege` (see **17_BuiltIn_Groups**).

---

## Phase 2 — OS & Patch Analysis

> [!WHEN]  
> Identifying potential kernel or service-level exploits.

### ACTION
```cmd
# List installed hotfixes
wmic qfe get Description, HotFixID, InstalledOn

# PowerShell alternative (sorted)
Get-HotFix | Sort-Object InstalledOn -Descending
```
> [!NEXT]  
> Cross-reference missing KBs with Exploit-DB or `Watson.exe` / `Sherlock.ps1`.

---

## Phase 3 — Network & Service Mapping

> [!WHEN]  
> Looking for internal-only services or port forwarding opportunities.

### ACTION
```cmd
# Find listening ports and map to PIDs
netstat -ano | findstr LISTENING
#check servieces replace port numbers
Get-Process -Id 100, 4, 1040, 80, 760, 608, 1204, 1788, 2744, 752, 2952 | Select-Object Id, ProcessName, Path | Format-Table -AutoSize

# Map PID to process name
tasklist /fi "PID eq <PID>"
```
> [!EXAMPLE]  
> `127.0.0.1:8080` listening with PID `1234` → `tasklist /fi "PID eq 1234"` reveals `tomcat8.exe`. This is a prime local privilege escalation or port-forwarding target.

---

## Phase 4 — Software & Environment

> [!WHEN]  
> Hunting for vulnerable third-party apps or DLL hijacking paths.

### ACTION
```cmd
# Check environment variables (especially PATH)
set

# Enumerate installed software (Registry is faster/more reliable than wmic)
reg query HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall
reg query HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall
```
> [!CHECK]  
> Look for writable directories in the `PATH` variable, or software like FileZilla, PuTTY, or custom dev tools that may store cleartext credentials.

---

# 🧪 04 — VERIFICATION

After initial enumeration:

```cmd
# Confirm findings
whoami /priv | findstr "Enabled"
net user forend
```

> [!SUCCESS]  
> You have a prioritized list of 2-3 viable privilege escalation vectors to investigate further.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Initial enumeration is primarily read-only, but avoid triggering unnecessary alerts.

### Action
- Do not run noisy, unapproved automated scanners (like full `winPEAS` with all flags) if stealth is required.
- Clear PowerShell history if you used it: `Remove-Item (Get-PSReadlineOption).HistorySavePath`

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
QUICK ENUMERATION
│
├── whoami /all (Privs & Groups)
├── systeminfo & wmic qfe (OS & Patches)
├── netstat -ano & tasklist (Network & Services)
├── reg query Uninstall (Software)
└── net accounts (Lockout Policy)
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command|
|---|---|
|Full User Context|`whoami /all`|
|OS Details|`systeminfo \| findstr /B /C:"OS Name" /C:"OS Version"`|
|Patch List|`wmic qfe get HotFixID, InstalledOn`|
|Running Services|`tasklist /svc`|
|Listening Ports|`netstat -ano \| findstr LISTENING`|
|Installed Apps|`reg query HKLM\...\Uninstall`|
|Local Admins|`net localgroup administrators`|
|Password Policy|`net accounts`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Enumeration Activity|Detection|Mitigation|
|---|---|---|
|`whoami /all`|Low (Normal admin behavior)|N/A|
|`wmic qfe`|Process creation (wmic.exe)|Deprecate WMIC; Use PowerShell logging|
|`netstat -ano`|Low|N/A|
|Automated Scanners|High volume of process creation|EDR behavioral analysis; AppLocker|
|Registry Queries|Event ID 4663 (Registry access)|Audit sensitive registry keys|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Enumeration is the foundation of exploitation.** Rushing to run exploits without understanding the OS version, patch level, or user context is the fastest way to waste time or crash a target. Always know *who* you are and *where* you are before deciding *what* to do next.

> [!TLDR]  
> **1. whoami /all → 2. systeminfo/wmic qfe → 3. netstat/tasklist → 4. Software/PATH → 5. Prioritize Vectors.**

---

This completes the **00_QUICK_ENUM** note! 

Would you like to proceed to **01_Users** (Windows Privilege Escalation) or jump to **08_ACTIVE_DIRECTORY** (`00_AD_QUICKSTART`)?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WINPE_HUB]]  ·  Manual home → [[README]]

