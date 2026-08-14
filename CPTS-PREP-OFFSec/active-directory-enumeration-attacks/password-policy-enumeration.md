---
tags:
  - cpts
  - active-directory
  - password-policy
  - enumeration
  - smb
  - ldap
date: "2026-08-14"
status: complete
difficulty: beginner
---

# 🔐 Enumerating & Retrieving Password Policies

> [!ABSTRACT] Overview
> Password policy enumeration is a critical reconnaissance step in Active Directory assessments. Understanding the domain's password requirements, lockout thresholds, and complexity rules helps determine the feasibility of password spraying attacks and guides credential attack strategies.

> [!INFO] Why Password Policies Matter
> **Assessment Value:**
> - **Password Spraying Planning:** Determines safe attack parameters to avoid locking out users.
> - **Lockout Avoidance:** Critical for maintaining stealth and preventing denial-of-service.
> - **Attack Vector Selection:** Influences credential attack methodology (e.g., spraying vs. brute-forcing).
> - **Risk Assessment:** Weak policies indicate higher security risk and poor administrative hygiene.
> 
> **Key Policy Settings to Hunt For:**
> - **Minimum Password Length:** Dictates baseline password complexity.
> - **Lockout Threshold:** Maximum failed attempts before an account is locked.
> - **Lockout Duration:** How long accounts remain locked (and if admin intervention is required).
> - **Password Complexity:** Character type requirements (uppercase, lowercase, numbers, symbols).
> - **Password History:** Prevents immediate password reuse.

---

## 🐧 Linux-Based Enumeration

### 🔑 Credentialed Enumeration

> [!EXAMPLE] CrackMapExec (NetExec) - Password Policy
> ```bash
> # Enumerate password policy with valid credentials
> crackmapexec smb 172.16.5.5 -u avazquez -p Password123 --pass-pol
> ```
> 
> **Example Output:**
> ```text
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  [*] Windows 10.0 Build 17763 x64 (name:ACADEMY-EA-DC01) (domain:INLANEFREIGHT.LOCAL) (signing:True) (SMBv1:False)
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  [+] INLANEFREIGHT.LOCAL\avazquez:Password123 
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  [+] Dumping password info for domain: INLANEFREIGHT
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  Minimum password length: 8
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  Password history length: 24
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  Maximum password age: Not Set
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  Password Complexity Flags: 000001
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  	Domain Password Complex: 1
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  Minimum password age: 1 day 4 minutes 
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  Reset Account Lockout Counter: 30 minutes 
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  Locked Account Duration: 30 minutes 
> SMB         172.16.5.5      445    ACADEMY-EA-DC01  Account Lockout Threshold: 5
> ```

### 🔓 SMB NULL Session Enumeration

> [!EXAMPLE] rpcclient - NULL Session
> If SMB signing is not enforced and NULL sessions are allowed, you can query the policy without credentials.
> ```bash
> # Connect with NULL session
> rpcclient -U "" -N 172.16.5.5
> 
> # Query domain information
> rpcclient $> querydominfo
> 
> # Get password policy
> rpcclient $> getdompwinfo
> min_password_length: 8
> password_properties: 0x00000001
> 	DOMAIN_PASSWORD_COMPLEX
> ```

> [!EXAMPLE] enum4linux & enum4linux-ng
> ```bash
> # Legacy tool enumeration
> enum4linux -P 172.16.5.5
> 
> # Modern rewrite with structured export (YAML/JSON)
> enum4linux-ng -P 172.16.5.5 -oA ilfreight
> ```

> [!CHECK] Tool Port Usage Reference
> | **Tool** | **Ports Used** |
> |---|---|
> | `nmblookup` / `nbtstat` | 137/UDP |
> | `rpcclient` | 135/TCP (RPC) |
> | `smbclient` / `crackmapexec` | 445/TCP (SMB) |
> | `net` | 139/TCP, 135/TCP, 49152-65535 |

### 🌐 LDAP Anonymous Bind

> [!EXAMPLE] ldapsearch - LDAP Query
> If LDAP anonymous binding is enabled, you can query the domain naming context directly.
> ```bash
> # Query password policy via LDAP (Note: use -H ldap://IP on newer versions)
> ldapsearch -h 172.16.5.5 -x -b "DC=INLANEFREIGHT,DC=LOCAL" -s sub "*" | grep -m 1 -B 10 pwdHistoryLength
> ```
> 
> **Example Output:**
> ```text
> forceLogoff: -9223372036854775808
> lockoutDuration: -18000000000
> lockOutObservationWindow: -18000000000
> lockoutThreshold: 5
> maxPwdAge: -9223372036854775808
> minPwdAge: -864000000000
> minPwdLength: 8
> pwdProperties: 1
> pwdHistoryLength: 24
> ```
> *Note: LDAP stores time values in 100-nanosecond intervals (negative values indicate time spans).*

---

## 🪟 Windows-Based Enumeration

### 🔓 NULL Session from Windows

> [!EXAMPLE] net use Command
> ```cmd
> # Establish NULL session to IPC$ share
> net use \\DC01\ipc$ "" /u:""
> 
> # Test with guest/empty credentials
> net use \\DC01\ipc$ "password" /u:guest
> ```
> 
> **Common Error Messages:**
> - **System error 1331:** Account is currently disabled.
> - **System error 1326:** User name or password is incorrect.
> - **System error 1909:** Referenced account is currently locked out.

### 🔑 Credentialed Windows Enumeration

> [!EXAMPLE] net.exe - Built-in Tool
> ```cmd
> # Query account policy from a domain-joined host
> net accounts
> ```
> 
> **Example Output:**
> ```text
> Force user logoff how long after time expires?:       Never
> Minimum password age (days):                          1
> Maximum password age (days):                          Unlimited
> Minimum password length:                              8
> Length of password history maintained:                24
> Lockout threshold:                                    5
> Lockout duration (minutes):                           30
> Lockout observation window (minutes):                 30
> Computer role:                                        SERVER
> ```

> [!EXAMPLE] PowerView - PowerShell Module
> ```powershell
> # Import and query domain policy (reads directly from SYSVOL GPO)
> Import-Module .\PowerView.ps1
> Get-DomainPolicy
> ```
> 
> **Example Output:**
> ```powershell
> Unicode        : @{Unicode=yes}
> SystemAccess   : @{MinimumPasswordAge=1; MaximumPasswordAge=-1; MinimumPasswordLength=8; PasswordComplexity=1;
>                  PasswordHistorySize=24; LockoutBadCount=5; ResetLockoutCount=30; LockoutDuration=30; ...}
> KerberosPolicy : @{MaxTicketAge=10; MaxRenewAge=7; MaxServiceAge=600; MaxClockSkew=5; TicketValidateClient=1}
> Path           : \\INLANEFREIGHT.LOCAL\sysvol\...\GptTmpl.inf
> GPODisplayName : Default Domain Policy
> ```

---

## 📊 Password Policy Analysis

> [!ATTENTION] INLANEFREIGHT.LOCAL Analysis & Spraying Implications
> | **Setting** | **Value** | **Implication for Attacker** |
> |---|---|---|
> | **Minimum Length** | 8 characters | Allows weak passwords like `Welcome1` or `Company1`. |
> | **Lockout Threshold** | 5 attempts | Safe for **2-3 password spraying attempts** per user. |
> | **Lockout Duration** | 30 minutes | Accounts auto-unlock (no admin helpdesk ticket required). |
> | **Password Complexity** | Enabled | 3/4 character types required (e.g., `Summer2022!`). |
> | **Password History** | 24 passwords | Prevents immediate reuse, but old passwords might be reused elsewhere. |
> | **Maximum Age** | Unlimited | Passwords never expire; users likely haven't changed them in years. |
> 
> **Attack Strategy:**
> - **Safe Attempt Count:** 2-3 attempts per user per round.
> - **Wait Time:** 31+ minutes between spray rounds to let the lockout counter reset.
> - **Target Passwords:** `Welcome1`, `Password123`, `Companyname2022!`

> [!CHECK] Default Domain Password Policy (Windows Baseline)
> | **Policy** | **Default Value** |
> |---|---|
> | Enforce password history | 24 passwords |
> | Maximum password age | 42 days |
> | Minimum password age | 1 day |
> | **Minimum password length** | **7 characters** |
> | Password complexity | Enabled |
> | Account lockout threshold | 0 (Disabled) |

---

## 🎯 HTB Academy Lab Walkthrough

> [!SUCCESS] Lab Questions & Solutions
> **Question 1:** *"What is the default Minimum password length when a new domain is created?"*
> **Question 2:** *"What is the minPwdLength set to in the INLANEFREIGHT.LOCAL domain?"*
> 
> **Step-by-Step Solution:**
> ```bash
> # 1. SSH to target system
> ssh htb-student@TARGET_IP
> 
> # 2. Method 1: enum4linux
> enum4linux -P 172.16.5.5
> 
> # 3. Method 2: rpcclient NULL Session
> rpcclient -U "" -N 172.16.5.5
> rpcclient $> getdompwinfo
> 
> # 4. Method 3: ldapsearch
> ldapsearch -h 172.16.5.5 -x -b "DC=INLANEFREIGHT,DC=LOCAL" -s sub "*" | grep minPwdLength
> ```
> 
> **✅ Answers:**
> 1. **Default minimum password length:** `7`
> 2. **INLANEFREIGHT.LOCAL minPwdLength:** `8`

---

## 🛡️ Best Practices, Detection & Monitoring

> [!CHECK] Strong Policy Recommendations & Hardening
> **Strong Policy Recommendations:**
> - **Minimum Length:** 12-14 characters (NIST recommends length over complexity).
> - **Lockout Threshold:** 3-5 attempts (balances security with helpdesk load).
> - **Lockout Duration:** 15-30 minutes (auto-unlock prevents DoS).
> - **Password Age:** 90-180 days maximum (or rely on MFA and remove expiration).
> 
> **Disable Legacy Features:**
> - **SMB NULL Sessions:** Prevent anonymous access via GPO.
> - **LDAP Anonymous Bind:** Require authentication for all LDAP queries.
> - **LM Hash Storage:** Ensure LM hashes are never stored.
> - **Reversible Encryption:** Never enable "Store passwords using reversible encryption".

> [!INFO] Detection & Monitoring (Event IDs)
> **Key Windows Event IDs to Monitor:**
> - **4625:** Failed logon attempts (Look for high volumes from single IPs).
> - **4740:** Account lockout events (Sudden spikes indicate spraying).
> - **4767:** Account unlock events.
> - **4724:** Password reset attempts (Monitor for unauthorized resets).
> 
> **Anomaly Detection Triggers:**
> - Multiple failed authentications from a single source IP.
> - Unusual authentication patterns across hundreds of accounts simultaneously.
> - Service account lockouts (often indicates an attacker spraying service accounts).
> - Authentication attempts outside normal business hours.

---

## ⚡ Quick Reference Commands

> [!EXAMPLE] Linux Enumeration Cheatsheet
> ```bash
> # CrackMapExec with credentials
> crackmapexec smb TARGET -u USER -p PASS --pass-pol
> 
> # rpcclient NULL session
> rpcclient -U "" -N TARGET
> rpcclient $> getdompwinfo
> 
> # enum4linux-ng modern
> enum4linux-ng -P TARGET -oA output
> 
> # LDAP anonymous bind
> ldapsearch -H ldap://TARGET -x -b "DC=DOMAIN,DC=LOCAL" -s sub "*" | grep -A10 -B10 pwdHistoryLength
> ```

> [!EXAMPLE] Windows Enumeration Cheatsheet
> ```cmd
> # Built-in Windows command
> net accounts
> 
> # NULL session test
> net use \\DC\ipc$ "" /u:""
> ```
> ```powershell
> # PowerView
> Import-Module .\PowerView.ps1
> Get-DomainPolicy
> ```

---

## 🔑 Key Takeaways

> [!TLDR] Summary
> **Enumeration Success Factors:**
> - **Multiple Methods:** Always try various approaches (SMB, LDAP, RPC) as one might be blocked.
> - **Legacy Misconfigurations:** NULL sessions and anonymous LDAP binds often work on older or poorly hardened domains.
> - **Tool Redundancy:** Use both traditional (`enum4linux`) and modern (`enum4linux-ng`, `crackmapexec`) tools.
> 
> **Critical Considerations:**
> - **Lockout Avoidance:** *Never* exceed safe attempt thresholds. Locking out the entire domain is a quick way to fail an engagement or cause a massive outage.
> - **Stealth Operations:** Avoid generating excessive authentication logs that trigger SIEM alerts.
> - **Policy Documentation:** Record all discovered settings to build a precise, safe password spraying schedule.
> 
> **Next Steps:**
> 1. **User Enumeration:** Gather target user lists (e.g., via Kerbrute or LDAP).
> 2. **Password List Creation:** Build spraying wordlists based on company name, year, and complexity rules.
> 3. **Attack Timing:** Plan spray intervals (e.g., 3 attempts every 35 minutes) based on the lockout policy.
> 
> *Understanding the password policy is the fundamental first step to executing safe, effective, and stealthy credential attacks in Active Directory environments.*