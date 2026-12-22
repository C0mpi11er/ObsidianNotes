---


`
---

# Enumerating Computers
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

tags:
  - cpts
  - penetration-testing
  - active-directory
  - powerview
  - sharpview
  - computer-enumeration
date: "2026-08-31"
status: complete
difficulty: intermediate
---

# Active Directory Computer Enumeration

> **🎯 Objective:** Identify domain-joined computers and servers to find vulnerable operating systems, stale machines, and misconfigured delegation settings for lateral movement and privilege escalation.

---

## 📋 Overview

This section covers the enumeration of AD computer objects. Computers are the endpoints where users authenticate and where data resides. Finding the right machine (e.g., stale, outdated, or misconfigured) is often the key to a successful attack chain.

**Key Concepts:**
- **LastLogonTimeStamp:** Identifies stale machines (>90 days) that may be unpatched or have weak local credentials.
- **OperatingSystem:** Differentiates between vulnerable legacy OS (Windows 7) and hardened modern OS (Windows 10 Enterprise with Credential Guard).
- **UserAccountControl (UAC):** Flags indicating special permissions, specifically Unconstrained (`TRUSTED_FOR_DELEGATION`) and Constrained (`TRUSTED_TO_AUTH_FOR_DELEGATION`) delegation.

---

## 🔍 Phase 1: Discovery & Mapping

### Initial Computer Reconnaissance
```powershell
# Get hostname, OS, last logon, and UAC flags for all computers (SharpView)
.\SharpView.exe Get-DomainComputer -Properties dnshostname,operatingsystem,lastlogontimestamp,useraccountcontrol

# Export all computer data to CSV for offline sorting and analysis (PowerView)
Get-DomainComputer -Properties dnshostname,operatingsystem,lastlogontimestamp,useraccountcontrol | Export-Csv .\inlanefreight_computers.csv -NoTypeInformation
```

### Hunting Stale & Vulnerable Machines
*Manually review the exported CSV for:*
- [ ] `lastlogontimestamp` older than 90 days (Stale, likely unpatched).
- [ ] Legacy Operating Systems (Windows 7, Server 2008/2012).
- [ ] Windows 10 Professional (lacks Credential Guard, better for Mimikatz than Enterprise).

---

## 💥 Phase 2: Delegation Vulnerability Identification

### Attack Vector 1: Unconstrained Delegation
*Machines with this flag save the TGT of any user who logs in. Compromise the machine, dump LSASS, steal the TGT.*
```powershell
# Find all computers with Unconstrained Delegation enabled
.\SharpView.exe Get-DomainComputer -Unconstrained -Properties dnshostname,useraccountcontrol
```
> [!WARNING] Note: Domain Controllers have this flag by default. Focus on finding *other* servers or workstations with this setting, as they are easier to compromise and yield the same result.

### Attack Vector 2: Constrained Delegation
*Machines with this flag can impersonate users to access specific, predefined services (e.g., SQL, CIFS).*
```powershell
# Find all computers with Constrained Delegation enabled
Get-DomainComputer -TrustedToAuth | select -Property dnshostname,useraccountcontrol
```

---

## ⚔️ Phase 3: Exploitation Preparation

### Target Prioritization Matrix

| Target Profile | Indicators | Attack Path | Severity |
|---|---|---|---|
| **The Forgotten Box** | `lastlogontimestamp` > 90 days, Old OS | Exploit unpatched vulns (e.g., EternalBlue), brute-force weak local admin | High |
| **The Delegation Bridge** | `TRUSTED_TO_AUTH_FOR_DELEGATION` | Abuse S4U2Self/S4U2Proxy to impersonate Domain Admin to a specific service | Critical |
| **The Credential Vault** | `TRUSTED_FOR_DELEGATION` (Non-DC) | Compromise host, wait for admin login, dump TGT from LSASS | Critical |
| **The Soft Target** | Windows 10 Professional, active user | Logon spoofing, Mimikatz credential dumping (No Credential Guard) | Medium |

---

## 🗺️ Exam Mental Model

```text
Computer Enum -> Export CSV -> Filter for Stale/Old OS -> Check Delegation Flags -> Compromise Weakest Link -> Dump Credentials / Abuse Delegation -> Pivot
```

> [!SUCCESS] Computer Enumeration Rule of Thumb
> Always export computer data to a CSV. Sorting by `lastlogontimestamp` in Excel is the fastest way to find the "forgotten" machines that sysadmins have stopped patching and monitoring.

---

## 🛡️ Defensive Perspective

| Attack / Weakness | Detection | Mitigation |
|---|---|---|
| **Stale Machine Exploitation** | Unusual network traffic from inactive IPs; legacy SMB connections | Implement automated account/machine disablement after 90 days of inactivity |
| **Unconstrained Delegation** | Unexpected TGT requests from non-DC machines | Remove `TRUSTED_FOR_DELEGATION` from all machines except Domain Controllers |
| **Constrained Delegation Abuse** | Event ID 4624 (Logon) with unusual service tickets (S4U2Proxy) | Audit `msDS-AllowedToDelegateTo` attributes regularly; restrict to necessary services only |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. **Stale machines are goldmines.** They are unpatched, unmonitored, and often have weak local passwords.
> 2. **Windows 10 Pro > Windows 10 Enterprise** for attackers, due to the absence of Credential Guard.
> 3. **Delegation is a double-edged sword.** Unconstrained requires waiting for a victim; Constrained allows active ticket forging (S4U).

---

## 🔗 Related Topics

- [[🤝 14_Delegation]]
- [[🪟 06_Windows_Credentials]]
- [[🤝 14_Delegation]]
- **LAPS (Local Administrator Password Solution)**

---

## 🧪 Practice

- [ ] Run `Get-DomainComputer` and export the results to a CSV file.
- [ ] Sort the CSV to identify the oldest active machine in the domain.
- [ ] Use SharpView to specifically query for computers with `-Unconstrained` delegation.
- [ ] Identify a machine with `-TrustedToAuth` and note which services it is allowed to delegate to.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

