# Living Off the Land (LOL) — Native Windows & AD Enumeration
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR]
> **WHEN:** Operating in restricted, monitored, or managed Windows environments where external tools cannot be uploaded, or when maximum stealth is required to evade EDR and behavioral analysis.
>
> **FLOW:** SYSTEM RECON → SECURITY ASSESSMENT → NETWORK/WMI ENUM → DOMAIN QUERY (Net/Dsquery) → ANALYZE
>
> **PRIMARY CHECKS:** `systeminfo` → `Get-MpComputerStatus` → `whoami /all` → `dsquery` / `net group /domain`
>
> **GOAL:** Perform comprehensive Active Directory enumeration and reconnaissance using *only* native, built-in Windows utilities to map the attack surface, identify security controls, and discover lateral movement paths without introducing foreign binaries.

---

## 🎯 OBJECTIVE

Leverage native Windows commands, PowerShell cmdlets, and AD-integrated tools (WMI, Net, Dsquery) to execute a complete reconnaissance phase. By "Living Off the Land," operators blend malicious enumeration with legitimate administrative activity, bypassing file upload restrictions and reducing the probability of triggering signature-based security controls.

---

# 🔎 01 — DISCOVERY

## Automated

```powershell
# Comprehensive system overview
systeminfo

# Defender status and configuration
Get-MpComputerStatus | Format-List
Get-MpPreference | Select-Object ExclusionPath, ExclusionExtension, ExclusionProcess

# PowerShell environment and logging assessment
Get-ExecutionPolicy -List
Get-Module
Get-ChildItem Env: | Format-Table Key,Value
```

## Manual

### Host & Network Context
```cmd
:: Basic identity and domain affiliation
hostname
echo %USERDOMAIN%
echo %LOGONSERVER%

:: Network topology and known hosts
ipconfig /all
arp -a
route print
netstat -an
```

### Session & User Analysis
```cmd
:: Active sessions and logged-on users
qwinsta
query user
wmic computersystem get username
```

> [!CHECK]  
> **Operational Considerations:**
> - **Logging Awareness:** Many native commands generate Event Viewer logs (e.g., Event ID 4688 for process creation).
> - **PowerShell Monitoring:** Script Block Logging (Event ID 4104) captures command history.
> - **Version Dependencies:** Tool availability and features vary across Windows versions (e.g., Windows Server 2019 vs. 2012).
> - **Privilege Requirements:** Commands like `Get-MpComputerStatus` or certain WMI queries may require elevated privileges.

---

# 🧭 02 — DECISION TREE

```text
                     INITIAL WINDOWS ACCESS GAINED
                          │
                          ▼
                 Assess Environment Restrictions
                 (Can we upload? Is EDR active?)
                          │
                          ▼
                 Choose Native Enumeration Path:
                    │
        ┌───────────┼───────────┬───────────────┐
        ▼           ▼           ▼               ▼
    Basic CMD   PowerShell   WMI Queries    AD Native Tools
   (systeminfo,  (Get-ADUser,  (wmic qfe,    (net group, 
    ipconfig)     PSReadline)   wmic ntdomain) dsquery)
        │           │           │               │
        └─────┬─────┴─────┬─────┴───────┬───────┘
              ▼           ▼             ▼
         Bypass Modern Logging?  Target Specific AD Objects?
              │                         │
             YES                       YES
              │                         │
              ▼                         ▼
         Downgrade to PS v2.0      Use LDAP Filters 
         (powershell -version 2)   (dsquery * -filter ...)
              │                         │
              └──────────┬──────────────┘
                         ▼
                 Correlate Findings for 
                 Lateral Movement / Privesc
```

---

# 💥 03 — EXPLOITATION

## Attack Vector 1 — Basic Host & Network Reconnaissance

> [!WHEN]  
> You need immediate situational awareness of the host's role, patch level, and network neighborhood without executing complex scripts.

### CHECK & EXPLOIT
```cmd
:: 1. Complete system overview (OS, Domain, Hotfixes, Boot Time)
systeminfo

:: 2. Patch level analysis
wmic qfe get Caption,Description,HotFixID,InstalledOn

:: 3. Network configuration and DNS cache
ipconfig /all
ipconfig /displaydns

:: 4. Discover recently contacted hosts (lateral movement targets)
arp -a
```

---

## Attack Vector 2 — Security Controls Assessment

> [!WHEN]  
> You need to understand the defensive posture of the host (Firewall, Defender, active sessions) before executing noisy commands.

### CHECK & EXPLOIT
```cmd
:: 1. Windows Firewall profile analysis
netsh advfirewall show allprofiles
netsh advfirewall firewall show rule name=all

:: 2. Windows Defender status (Requires PowerShell)
powershell -c "Get-MpComputerStatus | Select-Object AMProductVersion, RealTimeProtectionEnabled, IsTamperProtected"
powershell -c "Get-MpPreference | Select-Object ExclusionPath"

:: 3. Active user sessions
qwinsta
query user
```

---

## Attack Vector 3 — PowerShell Evasion & Environment Analysis

> [!WHEN]  
> You need to use PowerShell but want to bypass modern logging mechanisms like Script Block Logging (introduced in PS v3.0+).

### CHECK & EXPLOIT
```powershell
# 1. Check current PowerShell version
Get-Host

# 2. Downgrade to PowerShell v2.0 (Bypasses Script Block Logging)
powershell.exe -version 2

# 3. Verify downgrade success
Get-Host
# Output should show Version: 2.0

# 4. Read PowerShell command history (if accessible)
Get-Content $env:APPDATA\Microsoft\Windows\PowerShell\PSReadline\ConsoleHost_history.txt
```

---

## Attack Vector 4 — Domain Enumeration via Net Commands

> [!WHEN]  
> You need to enumerate domain users, groups, and policies quickly using legacy, universally available commands.

### CHECK & EXPLOIT
```cmd
:: 1. Domain password policy
net accounts /domain

:: 2. Enumerate all domain groups
net group /domain

:: 3. Identify privileged users
net group "Domain Admins" /domain
net group "Enterprise Admins" /domain

:: 4. Enumerate domain users and specific user details
net user /domain
net user forend /domain

:: 5. Local administrators (check for domain users added locally)
net localgroup administrators

:: 6. STEALTH TECHNIQUE: Use 'net1' instead of 'net'
:: 'net1' functions identically but may evade basic string-based detection rules.
net1 group /domain
net1 user /domain
```

---

## Attack Vector 5 — Advanced LDAP Queries via Dsquery

> [!WHEN]  
> You need precise, filtered Active Directory enumeration (e.g., finding disabled admin accounts, SPNs, or specific OUs) without importing external modules like PowerView.

### CHECK & EXPLOIT
```cmd
:: 1. Basic user and computer enumeration
dsquery user
dsquery computer

:: 2. Find Domain Controllers
dsquery * -filter "(userAccountControl:1.2.840.113556.1.4.803:=8192)" -attr sAMAccountName

:: 3. Find Service Accounts (SPNs)
dsquery * -filter "(&(objectCategory=person)(objectClass=user)(servicePrincipalName=*))" -attr sAMAccountName servicePrincipalName

:: 4. Find Disabled Accounts with Admin Privileges (High-Value Target)
dsquery * -filter "(&(objectCategory=person)(objectClass=user)(userAccountControl:1.2.840.113556.1.4.803:=2)(adminCount=1))" -attr sAMAccountName description

:: 5. Find Accounts with "Password Not Required" Flag (32)
dsquery * -filter "(&(objectCategory=person)(objectClass=user)(userAccountControl:1.2.840.113556.1.4.803:=32))" -attr distinguishedName
```

> [!CHECK]  
> **Key `userAccountControl` Bitwise Flags:**
> - `2`: ACCOUNTDISABLE
> - `32`: PASSWD_NOTREQD
> - `64`: PASSWD_CANT_CHANGE
> - `128`: ENCRYPTED_TEXT_PWD_ALLOWED
> - `8192`: SERVER_TRUST_ACCOUNT (Domain Controller)
> - `65536`: DONT_EXPIRE_PASSWORD

---

# 🧪 04 — VERIFICATION (HTB Academy Lab Context)

### Lab Question 1: Enumerate the host's security configuration and provide its `AMProductVersion`.
```powershell
Get-MpComputerStatus | Select-Object AMProductVersion
# OR
wmic /namespace:\\root\Microsoft\Windows\Defender path MSFT_MpComputerStatus get AMProductVersion
```
> [!SUCCESS]  
> **Answer:** `4.18.2202.4`

### Lab Question 2: What domain user is explicitly listed as a member of the local Administrators group?
```cmd
net localgroup administrators
```
> [!SUCCESS]  
> **Answer:** `damundsen` (or `INLANEFREIGHT\damundsen`)

### Lab Question 3: Find the flag hidden in the description field of a disabled account with administrative privileges.
```cmd
dsquery * -filter "(&(objectCategory=person)(objectClass=user)(userAccountControl:1.2.840.113556.1.4.803:=2)(adminCount=1))" -attr sAMAccountName description
```
> [!SUCCESS]  
> **Answer:** `HTB{...}` (Found in the description attribute of the disabled admin account, e.g., `backup_svc`).

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> While LOL techniques are read-heavy, operational security requires cleaning up any artifacts created during the session.

### Cleanup Procedures
```powershell
# 1. Clear PowerShell command history
Remove-Item $env:APPDATA\Microsoft\Windows\PowerShell\PSReadline\ConsoleHost_history.txt -ErrorAction SilentlyContinue
Clear-History

# 2. Clear CMD history (if applicable)
doskey /reinstall

# 3. Close any opened sessions or query windows
exit
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
LIVING OFF THE LAND WORKFLOW
│
├── 1. INITIAL CONTEXT
│    └── systeminfo, hostname, echo %USERDOMAIN%, echo %LOGONSERVER%
│
├── 2. SECURITY ASSESSMENT
│    ├── netsh advfirewall show allprofiles
│    └── Get-MpComputerStatus (Defender status/exclusions)
│
├── 3. NETWORK TOPOLOGY
│    ├── ipconfig /all, arp -a, route print
│    └── Identify adjacent hosts and DCs
│
├── 4. DOMAIN ENUMERATION
│    ├── Quick: net group /domain, net user /domain, net localgroup administrators
│    └── Stealth: net1 (instead of net)
│
├── 5. ADVANCED LDAP (Dsquery)
│    ├── dsquery user / dsquery computer
│    └── dsquery * -filter "(userAccountControl...)" for SPNs, disabled admins, etc.
│
└── 6. EVASION (If needed)
     └── powershell.exe -version 2 (Bypass Script Block Logging)
```

---

# ⚡ 07 — QUICK REFERENCE

| Category | Command | Purpose |
|---|---|---|
| **System Info** | `systeminfo` | Complete OS, domain, and hotfix overview |
| **Network** | `arp -a` | Discover recently contacted hosts (lateral movement targets) |
| **Network** | `route print` | Map known network segments and gateways |
| **Security** | `Get-MpComputerStatus` | Check Windows Defender real-time protection and exclusions |
| **Security** | `netsh advfirewall show allprofiles` | Enumerate firewall state and rules |
| **Sessions** | `qwinsta` | List active RDP/console sessions |
| **Domain** | `net group /domain` | List all domain security groups |
| **Domain** | `net user forend /domain` | Get detailed info on a specific domain user |
| **Stealth** | `net1 group /domain` | Evade basic string detection monitoring the `net` command |
| **WMI** | `wmic ntdomain get DomainName,DomainControllerAddress` | Identify domain trusts and DC IPs |
| **LDAP** | `dsquery * -filter "(userAccountControl:1.2.840.113556.1.4.803:=8192)"` | Find Domain Controllers |
| **LDAP** | `dsquery * -filter "(&(objectClass=user)(servicePrincipalName=*))"` | Find Kerberoastable service accounts |
| **Evasion** | `powershell.exe -version 2` | Downgrade PS to bypass Script Block Logging |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection Signature (Event IDs) | Mitigation |
|---|---|---|
| **PowerShell Downgrade** | Event ID 4103/4104 showing invocation of `powershell.exe -version 2`. | Disable PowerShell v2.0 via Windows Features. Enforce Constrained Language Mode. |
| **Net Command Enumeration** | Event ID 4688 (Process Creation) for `net.exe` or `net1.exe` with arguments like `/domain`. | Monitor for high-frequency execution of `net` commands. Implement AppLocker/WDAC. |
| **Dsquery / WMI Queries** | Event ID 4662 (Directory Service Access) or Event ID 5858 (WMI Activity). | Enable detailed AD auditing. Monitor for unusual LDAP query volumes from non-admin workstations. |
| **Defender Enumeration** | Event ID 4688 for `Get-MpComputerStatus` or `Get-MpPreference`. | Alert on non-IT accounts querying Defender exclusions or status. |
| **Session Enumeration** | Event ID 4672 (Special Privileges Assigned) or 4624 (Logon) correlated with `qwinsta`. | Monitor for unusual interactive logon attempts or session listing. |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **The vulnerability is not "the tools exist."**
> 
> The vulnerability is **the assumption that native administrative tools are inherently safe. Attackers leverage the legitimate functionality of these tools to perform malicious reconnaissance, blending in with normal administrative noise.**

> [!TLDR]  
> **1. Assess host context (`systeminfo`) → 2. Check security controls (`Get-MpComputerStatus`) → 3. Enumerate domain (`net` / `dsquery`) → 4. Use advanced LDAP filters for high-value targets → 5. Downgrade PS v2 if logging is too aggressive.**

> [!WARNING]  
> **Living Off the Land is not invisible.** While it avoids binary uploads, modern EDRs heavily monitor the *behavior* and *command-line arguments* of native tools. Using `net1` instead of `net` is a minor evasion tactic, but PowerShell Script Block Logging (Event ID 4104) will still capture the execution of malicious one-liners unless explicitly downgraded to v2.0 (which itself is a detectable anomaly). Always correlate native enumeration findings with privileged access opportunities.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

