---
tags:
  - cpts
  - penetration-testing
  - active-directory
  - powerview
  - sharpview
date: "2026-08-31"
status: complete
difficulty: intermediate
---

# Active Directory User Enumeration
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

> **🎯 Objective:** Understand and apply techniques to enumerate Active Directory users to identify misconfigurations, weak credentials, and high-value targets for lateral and vertical movement.

---

## 📋 Overview

This section covers the identification of security weaknesses in AD user accounts using PowerView (PowerShell) and SharpView (.NET). SharpView is preferred for stealth (bypasses PowerShell logging), while PowerView is useful for its object-piping capabilities. 

**Key Concepts:**
- **PowerView vs. SharpView**: Object-based (PowerShell) vs. String-based (.NET) output.
- **UserAccountControl (UAC)**: Flags indicating account states (e.g., `DONT_REQ_PREAUTH`, `TRUSTED_FOR_DELEGATION`).
- **Service Principal Names (SPN)**: Indicators of accounts vulnerable to Kerberoasting.
- **Password Age Analysis**: Using `pwdlastset` to build intelligent password spraying lists.

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial User Reconnaissance
```powershell
# Count total domain users
(Get-DomainUser).count

# Get detailed info on a specific user (PowerView)
Get-DomainUser -Identity harry.jones -Domain inlanefreight.local | Select-Object -Property name,samaccountname,description,memberof,whencreated,pwdlastset,lastlogontimestamp,admincount,useraccountcontrol

# Export ALL users to CSV for offline analysis (PowerView)
Get-DomainUser * -Domain inlanefreight.local | Select-Object -Property name,samaccountname,description,memberof,pwdlastset,lastlogontimestamp,admincount,useraccountcontrol | Export-Csv .\users.csv -NoTypeInformation
```

### SharpView Equivalent (Stealth)
```powershell
# Note: SharpView outputs strings, so use its built-in -Properties flag instead of Select-Object
.\SharpView.exe Get-DomainUser -Identity harry.jones -Properties name,samaccountname,description,memberof,pwdlastset,useraccountcontrol
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Indicator / Flag | Impact | Severity |
|---|---|---|---|
| **AS-REP Roasting** | `DONT_REQ_PREAUTH` | Offline password cracking | High |
| **Kerberoasting** | `serviceprincipalname` (SPN) is not null | Offline password cracking | High |
| **Delegation Abuse** | `TRUSTED_FOR_DELEGATION` or `TRUSTED_TO_AUTH` | Impersonation / Domain Compromise | Critical |
| **Exposed Credentials** | Text in the `description` field | Immediate Account Takeover | Critical |
| **Stale Accounts** | `pwdlastset` > 1 year ago | High probability of weak/reused passwords | Medium |

### Misconfiguration Checklist
- [ ] Users with `admincount: 1` (current or former privileged users)
- [ ] Accounts with Kerberos Pre-authentication disabled
- [ ] Service accounts with SPNs and weak password policies
- [ ] Foreign domain users mapped to local high-privilege groups

---

## ⚔️ Phase 3: Exploitation Preparation

### Attack Vector 1: AS-REP Roasting Targets
```powershell
# Find users that do not require Kerberos pre-authentication
.\SharpView.exe Get-DomainUser -KerberosPreauthNotRequired -Properties samaccountname,useraccountcontrol,memberof
```

### Attack Vector 2: Kerberoasting Targets
```powershell
# Find users with Service Principal Names (SPNs)
.\SharpView.exe Get-DomainUser -SPN -Properties samaccountname,memberof,serviceprincipalname
```

### Attack Vector 3: Delegation Abuse
```powershell
# Find users with Constrained Delegation
.\SharpView.exe Get-DomainUser -TrustedToAuth -Properties samaccountname,useraccountcontrol,memberof

# Find users with Unconstrained Delegation (LDAP Filter)
.\SharpView.exe Get-DomainUser -LDAPFilter "(userAccountControl:1.2.840.113556.1.4.803:=524288)"
```

### Attack Vector 4: Exposed Credentials Hunt
```powershell
# Find users with text in the description field
Get-DomainUser -Properties samaccountname,description | Where {$_.description -ne $null}
```

---

## 🧠 Phase 4: Post-Exploitation & Lateral Movement

### Password Spraying Intelligence
```powershell
# Sort all users by password set date to find old/stale accounts
Get-DomainUser -Properties samaccountname,pwdlastset,lastlogon | select samaccountname, pwdlastset, lastlogon | Sort-Object -Property pwdlastset

# Find accounts with passwords older than 90 days (prime spray targets)
Get-DomainUser -Properties samaccountname,pwdlastset,lastlogon | select samaccountname, pwdlastset, lastlogon | where { $_.pwdlastset -lt (Get-Date).addDays(-90) }
```

### Cross-Domain Trust Enumeration
```powershell
# Find foreign users who have group membership in the current domain
Find-ForeignGroup

# Resolve a foreign SID to a readable username
Convert-SidToName S-1-5-21-888139820-103978830-333442103-1602

# Hunt for Kerberoastable accounts in a trusted foreign domain
Get-DomainUser -SPN -Domain freightlogistics.local | select samaccountname,memberof,serviceprincipalname
```

---

## 🗺️ Exam Mental Model

```text
AD User Enum -> Count/Export -> Filter for Weak Configs (AS-REP/Kerberos/Delegation) -> Analyze Password Ages -> Cross-Domain Checks -> Attack
```

> [!SUCCESS] AD Enumeration Rule of Thumb
> Always export your initial user list to a CSV. It is much faster to grep/search a local file for keywords like "admin", "svc", or "backup" than to query the Domain Controller repeatedly and trigger alerts.

---

## 🛡️ Defensive Perspective

| Attack / Weakness | Detection | Mitigation |
|---|---|---|
| **AS-REP Roasting** | Event ID 4768 (Kerberos TGT request) without pre-auth | Enforce "Require Kerberos Preauthentication" for all users |
| **Kerberoasting** | Event ID 4769 (Kerberos Service Ticket requested) with RC4 encryption | Use strong, long passwords (25+ chars) for service accounts; disable RC4 |
| **Password Spraying** | Multiple Event ID 4625 (Failed Logon) across many accounts from one IP | Enforce account lockout policies; monitor for distributed, low-and-slow login attempts |
| **Description Leaks** | Audit logs showing modifications to user objects | Implement strict change management; regularly audit user description fields |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. **SharpView** is for stealth (strings), **PowerView** is for flexibility (objects). Know how to translate between them.
> 2. **`pwdlastset` analysis** is critical for building smart password spraying lists that avoid account lockouts.
> 3. **Foreign Security Principals** (`Find-ForeignGroup`) are often the hidden bridge to compromising a parent or child domain.

---

## 🔗 Related Topics

- [[🍖 11_Kerberoasting]]
- [[🍖 10_ASREP_Roasting]]
- [[🤝 14_Delegation]]
- [[💦 09_Password_Spraying]]

---

## 🧪 Practice

- [ ] Run `(Get-DomainUser).count` and export the results to a CSV.
- [ ] Identify all AS-REP Roastable users in the HTB lab environment.
- [ ] Find a user with a password older than 180 days and analyze their group memberships.
- [ ] Practice translating a PowerView command (e.g., `Get-DomainUser -SPN`) into its SharpView equivalent.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

