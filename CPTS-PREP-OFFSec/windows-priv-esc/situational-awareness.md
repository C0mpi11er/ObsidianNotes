---
tags:
  - cpts
  - penetration-testing
  - windows-privilege-escalation
date: "{{DATE}}"
status: complete
difficulty: intermediate

---

# Windows Privilege Escalation - Situational Awareness

> **🎯 Objective:** Gather comprehensive situational awareness to inform subsequent attack strategies.

---

## 📋 Overview

Situational awareness is the first critical step in Windows privilege escalation. Before attempting any escalation techniques, we must understand:

- Network topology and dual-homed systems
- Security protections in place (AV, EDR, AppLocker)
- System context and current privileges
- Network connectivity and potential lateral movement paths

> **"We cannot function and react effectively without an understanding of our current surroundings."**

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance

#### Interface and IP Address Enumeration
```cmd
# Complete network interface information
ipconfig /all

# Quick IP address overview
ipconfig

# DNS configuration
ipconfig /displaydns
```

**Key Network Details to Note:**
- Multiple network interfaces (dual-homed systems)
- DNS servers and domain information
- DHCP configuration
- IPv6 addresses and tunneling adapters

#### ARP Cache Analysis
```cmd
# View ARP cache for recent communications
arp -a

# Analyze per interface
arp -a -N [interface_ip]
```

**Strategic Value:**
- Recent communications
- Network discovery
- Lateral movement targets
- Administrative patterns (RDP/WinRM connection evidence)

#### Routing Table Examination
```cmd
# Complete routing information
route print

# IPv4 routes only
route print -4

# IPv6 routes only
route print -6
```

**Analysis Points:**
- Network segments accessible:
  ```plaintext
  Network Destination    Netmask          Gateway       Interface
  10.129.0.0            255.255.0.0      10.129.0.1    10.129.43.8  # External
  192.168.20.0          255.255.255.0    192.168.20.1  192.168.20.56 # Internal

  Default routes - potential egress points:
  0.0.0.0               0.0.0.0          10.129.0.1    # Primary route
  0.0.0.0               0.0.0.0          192.168.20.1  # Secondary route
  ```

#### Advanced Network Discovery
```cmd
# Active TCP connections
netstat -an

# Processes and associated connections
netstat -anb

# Network statistics
netstat -s

# Network interfaces with statistics
netstat -i
```
```powershell
# PowerShell network cmdlets
Get-NetIPConfiguration
Get-NetRoute
Get-NetAdapter
Get-NetTCPConnection -State Established
```

### Security Protection Enumeration

#### Windows Defender Status
```powershell
# Comprehensive Defender status
Get-MpComputerStatus

# Key status indicators
Get-MpComputerStatus | Select-Object AntivirusEnabled, RealTimeProtectionEnabled, BehaviorMonitorEnabled

# Threat detection settings
Get-MpPreference | Select-Object DisableRealtimeMonitoring, DisableBehaviorMonitoring
```

**Critical Status Fields:**
- `AntivirusEnabled` - AV engine status
- `RealTimeProtectionEnabled` - Live scanning
- `BehaviorMonitorEnabled` - Behavioral analysis
- `OnAccessProtectionEnabled` - File access monitoring

#### AppLocker Policy Assessment
```powershell
# Current effective AppLocker rules
Get-AppLockerPolicy -Effective | select -ExpandProperty RuleCollections

# Local AppLocker policy only
Get-AppLockerPolicy -Local

# Domain AppLocker policy
Get-AppLockerPolicy -Domain

# Test specific executable against policy
Get-AppLockerPolicy -Local | Test-AppLockerPolicy -path C:\Windows\System32\cmd.exe -User Everyone
```

**AppLocker Rule Types:**
- Executable Rules (controls .exe, .com files)
- Windows Installer Rules (controls .msi, .msp files)
- Script Rules (controls .ps1, .bat, .cmd files)
- Packaged App Rules (controls Windows Store apps)
- DLL Rules (controls .dll files)

#### Additional Security Services
```cmd
# Running services (potential EDR)
net start | findstr /i "carbon\|crowd\|cylinder\|defend\|fire\|malware\|secure"

# Process list for security tools
tasklist | findstr /i "carbon\|crowd\|cylinder\|defend\|fire\|malware"
```
```powershell
# PowerShell security service enumeration
Get-Service | Where-Object {$_.Name -match "Defend|Malware|Antivirus|Carbon|Crowd|Fire"}

# Check for common EDR processes
Get-Process | Where-Object {$_.ProcessName -match "cb|crowd|fire|defend|malware"}
```

### System Context Assessment

#### Current User and Privileges
```cmd
# Current user information
whoami /all

# User privileges
whoami /priv

# Group memberships
whoami /groups

# Current user only
whoami
```
```powershell
# PowerShell user context
[System.Security.Principal.WindowsIdentity]::GetCurrent().Name
Get-LocalUser | Where-Object {$_.Enabled -eq $true}
Get-LocalGroupMember -Group "Administrators"
```

#### System Information
```cmd
# System details
systeminfo | findstr /i "system\|os\|service\|hotfix"

# OS version
ver

# Environment variables
set

# Installed software
wmic product get name,version
```
```powershell
# PowerShell system information
Get-ComputerInfo | Select-Object WindowsProductName, WindowsVersion, TotalPhysicalMemory
Get-WmiObject -Class Win32_OperatingSystem
Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding                  | Impact               | Severity |
|--------------------------|----------------------|----------|
| Dual-homed systems       | Potential lateral movement | High     |
| Disabled Windows Defender| Increased attack surface   | Medium    |
| Weak AppLocker policies  | Easier exploitation      | High     |
| Open network ports       | Exposure to attacks      | Medium    |

### Misconfiguration Checklist
- [ ] Multiple network interfaces present
- [ ] Inactive or disabled security services
- [ ] Permissive AppLocker rules
- [ ] Unrestricted outbound firewall rules

---

## ⚔️ Phase 3: Exploitation

N/A

---

## 🧠 Phase 4: Post-Exploitation

N/A

---

## 🗺️ Exam Mental Model

```text
Situational Awareness -> Network Discovery -> Security Assessment -> System Context Evaluation
```

> [!SUCCESS] Situational Awareness Rule of Thumb
> Always gather comprehensive network and security information before attempting any exploitation.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Lateral Movement via Dual-homed Systems | Network monitoring for unusual traffic patterns | Segment networks, restrict lateral movement |
| Exploitation of Disabled Security Services | Intrusion detection systems (IDS) alerts | Enable and configure security services |
| Bypassing AppLocker Policies | Policy enforcement logs | Strengthen policy rules, monitor deviations |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Network topology understanding - Dual-homed systems provide lateral movement opportunities.
> 2. Security awareness - Early protection enumeration prevents detection.
> 3. Context establishment - Know your current privileges before escalation attempts.
> 4. Tool restrictions - AppLocker policies affect available attack vectors.
> 5. Systematic approach - Complete situational awareness before technical exploitation.

---

## 🔗 Related Topics

- [[network-discovery]]
- [[security-assessment]]
- [[system-context-evaluation]]

---

## 🧪 Practice

- [ ] HTB Room: Situational Awareness
- [ ] CTF Challenge: Network Discovery and Security Assessment