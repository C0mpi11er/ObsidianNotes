# Enumerating & Retrieving Password Policies — AD Reconnaissance
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR]
> **WHEN:** You have initial network access to an Active Directory environment and need to determine the safety parameters for credential attacks (e.g., password spraying).
>
> **FLOW:** IDENTIFY TARGET DC → ATTEMPT NULL/ANONYMOUS ENUMERATION → FALLBACK TO CREDENTIALED ENUMERATION → ANALYZE LOCKOUT/COMPLEXITY RULES
>
> **PRIMARY CHECKS:** `rpcclient -U "" -N 172.16.5.25` → `enum4linux-ng -P 172.16.5.25` → `crackmapexec smb 172.16.5.25 -u forend -p Klmcargo2 --pass-pol`
>
> **GOAL:** Determine the exact lockout threshold, reset window, and complexity requirements to safely plan password spraying attacks without triggering defensive account lockouts.

---

## 🎯 OBJECTIVE

Systematically extract Active Directory password and lockout policies using both unauthenticated (NULL session, anonymous LDAP) and authenticated (CrackMapExec, PowerView) methods. This intelligence is critical for calculating safe attack velocities and avoiding operational disruption.

---

## ⚡ QUICK REFERENCE COMMANDS

### 🐧 Linux-Based Enumeration
```bash
# 1. CrackMapExec (Credentialed - Most Reliable)
crackmapexec smb 172.16.5.5 -u avazquez -p Password123 --pass-pol

# 2. rpcclient (Unauthenticated NULL Session)
rpcclient -U "" -N 172.16.5.5
rpcclient $> getdompwinfo

# 3. enum4linux-ng (Modern, Structured Output)
enum4linux-ng -P 172.16.5.5 -oA ilfreight

# 4. ldapsearch (Anonymous Bind)
ldapsearch -H ldap://172.16.5.5 -x -b "DC=INLANEFREIGHT,DC=LOCAL" -s sub "*" | grep -E "minPwdLength|lockoutThreshold"
```

### 🪟 Windows-Based Enumeration
```cmd
# 1. Built-in net command (Credentialed/Local)
net accounts

# 2. NULL Session Test
net use \\DC01\ipc$ "" /u:""
```
```powershell
# 3. PowerView (Credentialed)
Import-Module .\PowerView.ps1
Get-DomainPolicy
```

---

## 📊 POLICY ANALYSIS MATRIX

| Setting | Example Value | Operational Impact |
|---|---|---|
| **Minimum Length** | 8 | Allows weak, predictable passwords (e.g., `Welcome1`). |
| **Lockout Threshold** | 5 | **Safe Spray Limit:** 2–3 attempts per user per cycle. |
| **Lockout Duration** | 30 mins | Accounts auto-unlock; wait 31+ mins between spray rounds. |
| **Password Complexity** | Enabled (1) | Requires 3/4 character types (Upper, Lower, Number, Symbol). |
| **Max Password Age** | Unlimited | Passwords never expire; older, weaker passwords persist. |

---

## 🛡️ DEFENSIVE BEST PRACTICES (For Reporting)
- **Enforce Minimum Length:** 12–14 characters.
- **Lockout Threshold:** 3–5 attempts with a 15–30 minute duration.
- **Disable Legacy Protocols:** Block SMB NULL sessions and LDAP anonymous binds.
- **Monitoring:** Alert on Event IDs **4625** (Failed Logon), **4740** (Account Locked Out), and **4767** (Account Unlocked).

---

**How would you like to proceed?** 
- Answer a specific HTB Academy lab question based on this text?
- Generate a custom password spraying wordlist strategy based on a specific policy?
- Expand on evasion techniques for password spraying?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

