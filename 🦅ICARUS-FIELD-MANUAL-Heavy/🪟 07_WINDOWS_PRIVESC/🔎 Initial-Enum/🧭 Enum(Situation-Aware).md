# 🧭 Enum(Situation-Aware)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WINPE_HUB]]

> [!TLDR]
> **WHEN:** You have just gained initial access to a Windows system and need to map the environment before attempting exploitation.
>
> **FLOW:** NETWORK TOPOLOGY → SECURITY CONTROLS (AV/EDR/AppLocker) → SYSTEM CONTEXT → PLAN ATTACK
>
> **PRIMARY CHECKS:** `ipconfig /all`, `Get-MpComputerStatus`, `Get-AppLockerPolicy`, `whoami /all`
>
> **GOAL:** Establish a comprehensive understanding of the host's network position, defensive posture, and current privilege level to safely and effectively plan privilege escalation or lateral movement.

---

## 🎯 OBJECTIVE

Execute a systematic, low-noise reconnaissance phase immediately upon gaining access. Identify dual-homed interfaces, active security controls (like Windows Defender or AppLocker), and current user privileges to avoid detection and select the correct exploitation vectors.

---

# 🔎 01 — DISCOVERY

## Automated

```powershell
# WinPEAS (Provides a quick overview of network, users, and software)
.\winPEAS.exe quiet cmd

# Custom Situational Awareness Script (if available)
# Run tailored checks for AppLocker, Defender, and network routes
```

## Manual

### Network Topology

```cmd
# Complete interface and DNS information
ipconfig /all

# View recent communications (ARP cache)
arp -a

# Analyze routing table for accessible segments
route print -4
```

### Security Posture

```powershell
# Windows Defender Status
Get-MpComputerStatus | Select-Object AntivirusEnabled, RealTimeProtectionEnabled, BehaviorMonitorEnabled

# AppLocker Effective Policy
Get-AppLockerPolicy -Effective | Select-Object -ExpandProperty RuleCollections

# Check for common EDR/AV processes
Get-Process | Where-Object {$_.ProcessName -match "carbon|crowd|defend|malware|sentinel"}
```

### System Context

```cmd
# Full user context (Privileges, Groups, SID, Integrity Level)
whoami /all

# OS Version and Patch Level
systeminfo | findstr /B /C:"OS Name" /C:"OS Version" /C:"System Type"
```

> [!CHECK]  
> **Look for:**
> - **Dual-homed systems:** Multiple IPv4 addresses indicating access to internal networks (e.g., `10.x.x.x` and `192.168.x.x`).
> - **AppLocker Denials:** Policies blocking `powershell.exe`, `cmd.exe`, or unsigned executables in `%USERPROFILE%`.
> - **Defender Status:** `RealTimeProtectionEnabled : True` means you need to obfuscate or bypass AV.
> - **High-Value Groups:** Membership in `Backup Operators`, `Remote Management Users`, or `Administrators`.

---

# 🧭 02 — DECISION TREE

```text
                     INITIAL ACCESS GAINED
                          │
                          ▼
                 Check Network Topology
                 (ipconfig /all, route print)
                          │
                          ▼
                 Dual-Homed or Internal Access?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Plan Port       Check Security Controls
              Forwarding      (Defender / AppLocker)
                    │           │
                    ▼           ▼
              Map Internal    AV/EDR Active?
              Targets               │
                    │              YES
                    ▼               │
              Check Context   Plan Evasion / LOLBAS
              (whoami /all)         │
                    │               ▼
                    ▼         AppLocker Restrictive?
              High-Value Priv?            │
                    │                    YES
                   YES                   │
                    │                    ▼
                    ▼              Identify Writable 
              Target Specific      Bypass Paths 
              Escalation           (%WINDIR%\Tasks, etc.)
```

---

# 💥 03 — EXECUTION

## Phase 1 — Network Mapping

> [!WHEN]  
> First 60 seconds of access. Determine where you are and where you can go.

### ACTION
```cmd
# Identify all active interfaces
ipconfig

# Check active connections to identify admin tools in use
netstat -anb

# Test reachability to internal segments identified in routing table
ping 192.168.20.1
```

---

## Phase 2 — Security Control Assessment

> [!WHEN]  
> Before dropping any binaries or running offensive PowerShell scripts.

### ACTION
```powershell
# Test AppLocker against common binaries
Get-AppLockerPolicy -Local | Test-AppLockerPolicy -Path C:\Windows\System32\powershell.exe -User Everyone
Get-AppLockerPolicy -Local | Test-AppLockerPolicy -Path C:\Windows\System32\certutil.exe -User Everyone

# If AppLocker is enforced, identify writable allowed paths
# e.g., C:\Windows\Tasks\ or C:\ProgramData\
```

> [!WARNING]  
> If `RealTimeProtectionEnabled` is True, assume any standard offensive tool (Mimikatz, SharpChrome, raw `nc.exe`) will be flagged. Plan to use LOLBAS (Living Off The Land Binaries) or custom obfuscation.

---

## Phase 3 — Context & Privilege Validation

> [!WHEN]  
> Confirming exactly what your current token can do.

### ACTION
```cmd
# Check for powerful privileges
whoami /priv | findstr "Enabled"

# Check group memberships
whoami /groups | findstr /i "admin backup operator remote"
```

---

# 🧪 04 — VERIFICATION

After assessment:

```cmd
# Verify AppLocker bypass viability
echo "test" > C:\Windows\Tasks\test.txt
# If successful, this path can be used for payload execution

# Verify network reachability
Test-NetConnection -ComputerName 192.168.20.50 -Port 445
```

> [!SUCCESS]  
> You have a clear map of the network, know which security controls are active, and understand your current privilege boundaries.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Situational awareness is primarily read-only, but testing AppLocker or network reachability can leave minor artifacts.

### Action
- Delete any test files created in writable directories (e.g., `C:\Windows\Tasks\test.txt`).
- Clear PowerShell history: `Remove-Item (Get-PSReadlineOption).HistorySavePath`
- Clear command prompt history: `doskey /reinstall`

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
SITUATIONAL AWARENESS
│
├── Network: ipconfig /all → route print → arp -a
├── Security: Get-MpComputerStatus → Get-AppLockerPolicy
├── Context: whoami /all → systeminfo
└── Plan: Map internal targets & select LOLBAS/Evasion
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command|
|---|---|
|Full Network Info|`ipconfig /all`|
|Routing Table|`route print -4`|
|ARP Cache|`arp -a`|
|Defender Status|`Get-MpComputerStatus`|
|AppLocker Test|`Get-AppLockerPolicy -Local \| Test-AppLockerPolicy -Path <exe> -User Everyone`|
|User Context|`whoami /all`|
|OS/Patch Info|`systeminfo \| findstr /B /C:"OS Name" /C:"OS Version"`|
|EDR Processes|`Get-Process \| Where-Object {$_.Name -match "carbon\|crowd\|defend"}`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Enumeration Activity|Detection|Mitigation|
|---|---|---|
|`ipconfig` / `route`|Low (Normal admin behavior)|N/A|
|`Get-MpComputerStatus`|Process creation (powershell.exe)|Constrained Language Mode (CLM)|
|AppLocker Testing|Event ID 8004 (AppLocker Policy Applied)|Monitor for repeated "Denied" events from unusual paths|
|`whoami /all`|Low|N/A|
|Process Enumeration|High volume of WMI/Get-Process calls|Monitor for suspicious parent-child process relationships|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **You cannot exploit what you do not understand.** Rushing to run `winPEAS` or drop Mimikatz without checking for AppLocker or Defender is the fastest way to get your session killed. Always map the terrain before advancing.

> [!TLDR]  
> **1. Network (ipconfig/route) → 2. Security (Defender/AppLocker) → 3. Context (whoami /all) → 4. Plan Attack.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WINPE_HUB]]  ·  Manual home → [[README]]

