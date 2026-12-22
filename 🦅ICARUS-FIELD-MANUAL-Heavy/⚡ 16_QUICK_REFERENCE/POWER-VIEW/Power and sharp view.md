# 🛡️ PowerView & SharpView Command Cheat Sheet
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

---

> [!INFO] 🧩 Core Concept: PowerView vs. SharpView
>
> **PowerView**: Legacy PowerShell AD enumeration tool. Highly monitored by modern EDRs. Outputs native PowerShell objects (easy to pipe/filter).
> **SharpView**: Modern .NET (C#) port of PowerView. Much more stealthy. Outputs **strings**, meaning you cannot easily use `Select-Object` to filter results.
> 
> **Example (SharpView Execution)**
> ```powershell
> .\SharpView.exe Get-DomainUser -KerberosPreauthNotRequired
> ```

---

> [!TIP] 🔧 Misc Helper Functions
>
> Useful for translating data or preparing for specific attacks (like AS-REP Roasting).
>
> **Convert Username to SID**
> ```powershell
> .\SharpView.exe ConvertTo-SID -Name sally.jones
> ```
> **Convert SID to Username**
> ```powershell
> .\SharpView.exe Convert-ADName -ObjectName S-1-5-21-...-1724
> ```
> **Decode UAC Values (Human Readable)**
> ```powershell
> Get-DomainUser harry.jones | ConvertFrom-UACValue -showall
> # Look for: PASSWD_NOTREQD, DONT_REQ_PREAUTH, DONT_EXPIRE_PASSWORD
> ```

---

> [!INFO] 🌐 Domain / LDAP Enumeration
>
> The bread and butter of AD mapping. Used to understand the layout of users, computers, and structure.
>
> **Get Domain Info**
> ```powershell
> .\SharpView.exe Get-Domain
> ```
> **List Organizational Units (OUs)**
> ```powershell
> .\SharpView.exe Get-DomainOU | findstr /b "name"
> ```
> **Find AS-REP Roasting Targets**
> ```powershell
> .\SharpView.exe Get-DomainUser -KerberosPreauthNotRequired
> ```
> **List Domain Computers**
> ```powershell
> Get-DomainComputer | select dnshostname, useraccountcontrol
> ```

---

> [!TIP] 📜 Group Policy Object (GPO) Enumeration
>
> GPOs dictate security rules. Misconfigurations here are a goldmine for privilege escalation.
>
> **List All GPOs**
> ```powershell
> .\SharpView.exe Get-DomainGPO | findstr displayname
> ```
> **Check Default Domain Password/Lockout Policy**
> ```powershell
> Get-DomainPolicy
> ```
> **Map GPOs to a Specific Host**
> ```powershell
> Get-DomainGPO -ComputerIdentity WS01 | select displayname
> ```

---

> [!INFO] 💻 Computer Enumeration Functions
>
> Used to gather intel on specific local machines rather than the whole domain.
>
> **Test for Local Admin Access**
> ```powershell
> Test-AdminAccess -ComputerName SQL01
> ```
> **Enumerate Open Network Shares**
> ```powershell
> .\SharpView.exe Get-NetShare -ComputerName DC01
> ```

---

> [!TIP] 🕸️ Threaded 'Meta'-Functions (Automated Hunting)
>
> Scans the *entire domain* for specific conditions, saving you from manual checks.
>
> **Find Where Specific Users Are Logged In**
> ```powershell
> Find-DomainUserLocation
> ```
> **Find All Machines Where Current User is Local Admin**
> ```powershell
> Find-LocalAdminAccess
> ```
> **Find Readable Shares & Interesting Files**
> ```powershell
> Find-DomainShare
> Find-InterestingDomainShareFile
> ```

---

> [!INFO] 🌍 Domain Trust Functions
>
> Used in larger environments to find bridges between different domains or forests for lateral movement.
>
> **Enumerate Domain Trusts**
> ```powershell
> Get-DomainTrust
> ```
> **Map All Trusts Recursively**
> ```powershell
> Get-DomainTrustMapping
> ```

---

> [!WARNING] 🚫 Operational Security (OpSec) Warning
>
> **Token Impersonation**: PowerView can temporarily run commands as another user without spawning a new process (`Invoke-UserImpersonation`). 
> ⚠️ **Risk**: This *still generates a Windows logon event*. If you impersonate a high-value target (like a Domain Admin), it will likely trigger security alerts.

---

> [!INFO] 🔌 HTB Lab Connection Syntax
>
> Use `xfreerdp` to connect to the Active Directory lab targets.
>
> **Example**
> ```bash
> xfreerdp /v:<TARGET IP> /u:htb-student /p:Academy_student_AD!
> ```
> 💡 **Pro Tip**: Always wait **3–5 minutes** after spawning the machine before connecting. AD services take time to fully initialize.

---

# 🧠 Mental Model

> [!QUOTE] 🎯 Think Like This
>
> ```text
> Initial Access → Map Domain (LDAP) → Find Weak Users/Shares → Check Local Admin → Lateral Movement
> ```
> 
> **Typical Enumeration Flow:**
> 1. `Get-Domain` / `Get-DomainOU` *(Understand the layout)*
> 2. `Get-DomainUser -KerberosPreauthNotRequired` *(Find easy targets)*
> 3. `Find-LocalAdminAccess` *(See where you already have power)*
> 4. `Get-NetShare` / `Find-InterestingDomainShareFile` *(Hunt for credentials)*
> 5. `Get-DomainTrust` *(Plan the path to the Domain Admin)*

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

