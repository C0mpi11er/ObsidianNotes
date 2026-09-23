---
tags:
  - cpts
  - active-directory
  - living-off-the-land
  - lolbas
  - enumeration
  - windows
date: "2026-08-14"
status: complete
difficulty: intermediate
---

# 🌲 Living Off the Land (LOL)

> [!ABSTRACT] Objective
> Perform comprehensive Active Directory enumeration and reconnaissance using only native Windows tools and commands. This approach is essential for operating in restricted environments, maintaining maximum stealth, and evading EDR/AV solutions that flag external binaries.

> [!INFO] Overview
> "Living Off the Land" (LotL) refers to leveraging built-in Windows utilities, PowerShell cmdlets, and AD-integrated tools to map the environment without introducing foreign binaries. By relying on native capabilities, penetration testers can bypass restrictive upload policies and blend in with legitimate administrative activity.

---

## 🎯 Strategic Context

> [!CHECK] When to Use Living Off the Land
> - **Restricted Environments:** No internet access or file upload capabilities.
> - **Stealth Operations:** Minimizing detection by avoiding external tool signatures (e.g., Mimikatz, Rubeus).
> - **Managed Hosts:** Client-provided systems with restrictive AppLocker/WDAC policies.
> - **EDR Evasion:** Built-in tools are often whitelisted or generate less severe alerts.
> - **Baseline Operations:** Understanding what is natively possible before deploying specialized tooling.

> [!CAUTION] Operational Considerations
> - **Logging Awareness:** Many native commands generate logs in Event Viewer (e.g., Event ID 4688 for process creation).
> - **PowerShell Monitoring:** Script Block Logging (Event ID 4104) captures full command history.
> - **EDR Detection:** Even native tools can trigger behavioral analysis if used anomalously.
> - **Version Dependencies:** Tool availability and syntax vary across Windows versions.
> - **Privilege Requirements:** Some commands (like querying certain WMI classes or Defender configs) require elevated privileges.

---

## 🔧 Basic Environmental Reconnaissance

### 📊 Host Information Gathering

> [!CHECK] Essential System Commands
> | **Command** | **Purpose** | **Output** |
> |---|---|---|
> | `hostname` | Computer name | Host identifier |
> | `[System.Environment]::OSVersion.Version` | OS version | Build and revision details |
> | `wmic qfe get Caption,Description,HotFixID,InstalledOn` | Patch level | Security updates applied |
> | `ipconfig /all` | Network configuration | Adapter settings and IPs |
> | `set` | Environment variables | System and user variables |
> | `echo %USERDOMAIN%` | Domain name | Current domain affiliation |
> | `echo %logonserver%` | Domain controller | Authenticating DC |

> [!EXAMPLE] Comprehensive System Information
> ```cmd
> # Single command for complete system overview
> systeminfo
> ```
> 
> **Example Output Analysis:**
> ```cmd
> C:\htb> systeminfo
> 
> Host Name:                 ACADEMY-EA-MS01
> OS Name:                   Microsoft Windows Server 2019 Standard
> OS Version:                10.0.17763 N/A Build 17763
> Domain:                    INLANEFREIGHT.LOCAL
> Logon Server:              \\ACADEMY-EA-DC01
> Network Card(s):           2 NIC(s) Installed
>                           [01]: Intel(R) 82574L Gigabit Network Connection
>                                 Connection Name: Ethernet
>                                 DHCP Enabled:    No
>                                 IP address(es)
>                                 [01]: 172.16.5.25
> Hotfix(s):                 15 Hotfix(s) Installed
>                           [01]: KB4580422
> ```

---

## ⚡ PowerShell Reconnaissance

> [!EXAMPLE] PowerShell Environment Analysis
> ```powershell
> # Check available modules
> Get-Module
> 
> # Execution policy assessment
> Get-ExecutionPolicy -List
> 
> # Environment variable enumeration
> Get-ChildItem Env: | Format-Table Key,Value
> 
> # Command history discovery (PowerShell transcription/history)
> Get-Content $env:APPDATA\Microsoft\Windows\PowerShell\PSReadline\ConsoleHost_history.txt
> 
> # Current user context and privileges
> whoami
> whoami /priv
> whoami /groups
> ```

> [!ATTENTION] PowerShell Version Downgrade (Stealth Technique)
> PowerShell v2.0 lacks many modern logging capabilities (like Script Block Logging). Downgrading can help evade telemetry.
> ```powershell
> # Check current PowerShell version
> Get-Host
> 
> # Downgrade to PowerShell v2.0
> powershell.exe -version 2
> 
> # Verify downgrade success
> Get-Host
> ```
> *Note: This requires the .NET Framework 2.0/3.5 to be installed on the target, which is often disabled on modern Windows 10/11 and Server 2016+ systems.*

---

## 🛡️ Security Controls Assessment

> [!EXAMPLE] Windows Firewall Enumeration
> ```cmd
> # Complete firewall profile analysis
> netsh advfirewall show allprofiles
> 
> # Firewall rules enumeration
> netsh advfirewall firewall show rule name=all
> ```

> [!EXAMPLE] Windows Defender Assessment
> ```cmd
> # Service status check
> sc query windefend
> 
> # Detailed configuration analysis (PowerShell)
> Get-MpComputerStatus
> 
> # Threat detection settings & Exclusion lists
> Get-MpPreference | Select-Object ExclusionPath, ExclusionExtension, ExclusionProcess
> ```
> 
> **Example Defender Analysis:**
> ```powershell
> PS C:\htb> Get-MpComputerStatus
> AMEngineVersion                  : 1.1.19000.8
> AMProductVersion                 : 4.18.2202.4
> AMRunningMode                    : Normal
> AntivirusEnabled                 : True
> IsTamperProtected                : True
> RealTimeProtectionEnabled        : True
> ```

> [!EXAMPLE] Session and User Analysis
> ```cmd
> # Active sessions enumeration
> qwinsta
> 
> # Logged on users
> query user
> ```

---

## 🌐 Network Intelligence Gathering

> [!EXAMPLE] Network Configuration Discovery
> ```cmd
> # ARP table analysis (known hosts)
> arp -a
> 
> # Routing table enumeration
> route print
> 
> # DNS configuration & cache
> ipconfig /all
> ipconfig /displaydns
> 
> # Network statistics & active connections
> netstat -an
> netstat -rn
> ```

> [!INFO] Network Intelligence Analysis
> - **ARP Entries:** Reveal recently contacted hosts (potential lateral movement targets).
> - **Routing Table:** Identifies known network segments and gateways.
> - **DNS Cache:** Shows previously resolved domains and internal hostnames.
> - **Active Connections:** Highlights current network activity, listening services, and established C2/DB connections.

---

## 🔍 WMI (Windows Management Instrumentation)

> [!EXAMPLE] Core WMI Queries
> ```cmd
> # Patch and hotfix information
> wmic qfe get Caption,Description,HotFixID,InstalledOn
> 
> # Basic host information
> wmic computersystem get Name,Domain,Manufacturer,Model,Username,Roles /format:List
> 
> # Domain and trust information
> wmic ntdomain list /format:list
> 
> # Local groups and users
> wmic group list /format:list
> wmic useraccount list /format:list
> ```

> [!EXAMPLE] Advanced WMI Techniques
> ```cmd
> # Remote system information (requires credentials)
> wmic /node:"TARGETHOST" /user:"DOMAIN\USER" /password:"PASSWORD" computersystem get Name,Domain
> 
> # Service enumeration (great for finding unquoted service paths)
> wmic service get name,displayname,pathname,startmode
> 
> # Installed software
> wmic product get name,version,vendor
> ```

---

## 🌐 Net Commands

> [!CHECK] Essential Net Command Reference
> | **Command** | **Purpose** |
> |---|---|
> | `net accounts /domain` | Domain password & lockout policy |
> | `net group /domain` | All domain security groups |
> | `net group "Domain Admins" /domain` | Domain Admin group membership |
> | `net user /domain` | All domain user accounts |
> | `net user USERNAME /domain` | Specific user information |
> | `net localgroup administrators` | Local administrators on current host |
> | `net share` | Shared resources on current host |
> | `net view /domain` | Visible domain-joined computers |

> [!EXAMPLE] Domain Enumeration Examples
> ```cmd
> # Domain Admins identification
> net group "Domain Admins" /domain
> 
> # User account details
> net user /domain wrouse
> 
> # Network shares on remote host
> net view \\HOSTNAME /ALL
> ```

> [!TIP] Net1 Stealth Technique
> Use `net1` instead of `net` to avoid potential monitoring triggers that specifically look for `net.exe` execution.
> ```cmd
> net1 group "Domain Admins" /domain
> net1 user /domain
> ```
> *`net1.exe` functions identically to `net.exe` but may evade basic string-based EDR detection rules.*

---

## 🔍 Dsquery (Directory Services Query)

> [!INFO] Overview
> `dsquery` is a native Active Directory command-line tool for LDAP-based queries. It exists on all domain-joined systems (with RSAT installed) and provides powerful search capabilities without requiring PowerShell modules.

> [!EXAMPLE] User and Computer Enumeration
> ```cmd
> # All domain users
> dsquery user
> 
> # All domain computers
> dsquery computer
> 
> # Specific organizational unit
> dsquery user "OU=Finance,OU=Employees,OU=Corp,DC=INLANEFREIGHT,DC=LOCAL"
> ```

> [!EXAMPLE] Advanced LDAP Filtering
> ```cmd
> # Users with password not required flag (UAC 32)
> dsquery * -filter "(&(objectCategory=person)(objectClass=user)(userAccountControl:1.2.840.113556.1.4.803:=32))" -attr distinguishedName userAccountControl
> 
> # Domain Controllers (UAC 8192)
> dsquery * -filter "(userAccountControl:1.2.840.113556.1.4.803:=8192)" -limit 5 -attr sAMAccountName
> 
> # Service accounts (Kerberoastable targets)
> dsquery * -filter "(&(objectCategory=person)(objectClass=user)(servicePrincipalName=*))" -attr sAMAccountName servicePrincipalName
> 
> # Administrative accounts (adminCount=1)
> dsquery * -filter "(&(objectCategory=person)(objectClass=user)(adminCount=1))" -attr sAMAccountName
> ```

> [!CHECK] LDAP Filter Components & UAC Values
> **OID Rules:**
> - `1.2.840.113556.1.4.803`: Bitwise AND (Exact bit match required)
> - `1.2.840.113556.1.4.804`: Bitwise OR (Any matching bit)
> - `1.2.840.113556.1.4.1941`: Distinguished Name (Membership/ownership chains)
> 
> **Common UserAccountControl (UAC) Values:**
> - `2`: ACCOUNTDISABLE
> - `16`: LOCKOUT
> - `32`: PASSWD_NOTREQD
> - `64`: PASSWD_CANT_CHANGE
> - `512`: NORMAL_ACCOUNT
> - `8192`: SERVER_TRUST_ACCOUNT (Domain Controller)
> - `65536`: DONT_EXPIRE_PASSWORD

---

## 🎯 HTB Academy Lab Solutions

> [!SUCCESS] Question 1: Defender AMProductVersion
> **Question:** "Enumerate the host's security configuration information and provide its AMProductVersion."
> 
> **Solution Process:**
> ```powershell
> Get-MpComputerStatus | Select-Object AMProductVersion
> ```
> **✅ Answer:** `4.18.2202.4`

> [!SUCCESS] Question 2: Local Administrators Group Member
> **Question:** "What domain user is explicitly listed as a member of the local Administrators group on the target host?"
> 
> **Solution Process:**
> ```cmd
> net localgroup administrators
> ```
> *Look for domain users explicitly added (e.g., `INLANEFREIGHT\damundsen`), excluding the default `Administrator` and `Domain Admins` group.*
> **✅ Answer:** `damundsen`

> [!SUCCESS] Question 3: Hidden Flag in Disabled Admin Account
> **Question:** "Utilizing techniques learned in this section, find the flag hidden in the description field of a disabled account with administrative privileges. Submit the flag as the answer."
> 
> **Solution Process:**
> ```cmd
> # Find disabled users (UAC bitwise AND 2) with adminCount=1
> dsquery * -filter "(&(objectCategory=person)(objectClass=user)(userAccountControl:1.2.840.113556.1.4.803:=2)(adminCount=1))" -attr sAMAccountName description
> ```
> *Review the description field of the returned accounts for the flag format.*
> **✅ Answer:** `HTB{...}` *(Extract the exact flag string from the output)*

---

## 🔧 Advanced Native Techniques

> [!EXAMPLE] PowerShell One-Liners (Requires AD Module)
> ```powershell
> # Domain user enumeration with details
> Get-ADUser -Filter * -Properties * | Select-Object Name, SamAccountName, Enabled, LastLogonDate, AdminCount | Format-Table
> 
> # Service Principal Name discovery (Kerberoasting targets)
> Get-ADUser -Filter {ServicePrincipalName -ne "$null"} -Properties ServicePrincipalName | Select-Object Name, ServicePrincipalName
> 
> # Find user accounts with "Password Never Expires" flag (UAC 65536)
> Get-ADUser -Filter * -Properties UserAccountControl | Where-Object {$_.UserAccountControl -band 0x10000} | Select-Object Name
> ```

> [!EXAMPLE] Registry-Based Discovery
> ```cmd
> # Cached logons count
> reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v CachedLogonsCount
> 
> # Auto-logon credentials (often left behind by sysadmins)
> reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultUserName
> reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultPassword
> 
> # Installed software (great for finding vulnerable versions)
> reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall" /s | findstr "DisplayName"
> ```

---

## ⚡ Quick Reference Commands

> [!CHECK] Essential Command Matrix
> | **Category** | **Command** | **Purpose** |
> |---|---|---|
> | **System Info** | `systeminfo` | Complete system overview & patch level |
> | **Network** | `arp -a` / `route print` | Known hosts discovery & network topology |
> | **Security** | `Get-MpComputerStatus` | Defender configuration & exclusions |
> | **Sessions** | `qwinsta` / `query user` | Active RDP/Console sessions |
> | **Domain** | `net group /domain` | Domain groups enumeration |
> | **Domain** | `net user USERNAME /domain` | Specific user details & group memberships |
> | **LDAP** | `dsquery * -filter "..."` | Advanced AD object querying |
> | **WMI** | `wmic service get name,pathname` | Service enumeration (unquoted paths) |

> [!EXAMPLE] Rapid Enumeration Batch Script
> ```cmd
> @echo off
> echo === Basic Host Information ===
> hostname & echo %USERDOMAIN% & echo %LOGONSERVER%
> 
> echo === Network Configuration ===
> ipconfig /all | findstr /i "IP Address\|Subnet\|Gateway\|DNS"
> 
> echo === Domain Groups ===
> net group /domain
> 
> echo === Local Administrators ===
> net localgroup administrators
> 
> echo === Security Configuration ===
> sc query windefend
> 
> echo === Active Sessions ===
> qwinsta
> 
> echo === ARP Table ===
> arp -a
> ```

---

## 🔑 Key Takeaways

> [!TLDR] Summary & Best Practices
> **Native Tool Advantages:**
> - **No File Transfer:** Built-in tools eliminate upload requirements and bypass AppLocker.
> - **Reduced Detection:** Lower probability of triggering AV/EDR signature alerts.
> - **Legitimate Activity:** Commands blend seamlessly with normal administrative tasks.
> 
> **Strategic Enumeration Priorities:**
> 1. **System Context:** Understand host role, patch level, and privilege level.
> 2. **Security Posture:** Assess defensive capabilities (Defender, Firewall, EDR).
> 3. **Network Topology:** Map accessible systems via ARP/Routing tables.
> 4. **Domain Structure:** Identify high-value users, groups, and trust relationships.
> 
> **Operational Security (OPSEC):**
> - **PowerShell Logging:** Be aware of Script Block Logging; consider `net1.exe` or `cmd.exe` alternatives.
> - **Event Generation:** `net` commands and WMI queries create Event Log entries (e.g., 4688, 4624).
> - **Next Steps:** Use native recon to identify targets for credential harvesting, privilege escalation (unquoted paths, misconfigured services), and lateral movement (PSRemoting, WMI).
> 
> *Living off the land demonstrates that comprehensive Active Directory enumeration is possible using only native Windows tools - proving that security through obscurity is insufficient and that proper access controls and monitoring are essential for domain protection.*