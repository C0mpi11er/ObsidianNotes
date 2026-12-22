# 00 — Windows Privileges Overview
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WINPE_HUB]]

> [!TLDR]
> **WHEN:** Starting any Windows privilege escalation assessment or analyzing a compromised account's capabilities.
>
> **FLOW:** ENUMERATE TOKEN → CHECK GROUPS → IDENTIFY PRIVILEGES → ENABLE (if disabled) → EXPLOIT
>
> **PRIMARY CHECKS:** `whoami /priv`, `whoami /all`, `Get-NetUser`, Event ID 4672
>
> **GOAL:** Understand the Windows authorization process, map assigned User Rights Assignments (privileges) to known abuse vectors, and identify paths to SYSTEM or Domain Admin.

---

## 🎯 OBJECTIVE

Establish a foundational understanding of Windows security principals, access tokens, and User Rights Assignments. Differentiate between *access rights* (permissions to objects) and *privileges* (rights to perform system-level operations), and learn how to identify and leverage misconfigured privileges for escalation.

---

# 🔎 01 — DISCOVERY

## Automated

```powershell
# WinPEAS (Flags dangerous privileges and group memberships)
.\winPEAS.exe quiet cmd

# PowerView (For Active Directory group context)
Get-NetUser -UserName $env:USERNAME | Select-Object memberof
```

## Manual

### Token & Privilege Enumeration

```cmd
# Full user context (SIDs, Groups, Privileges, Integrity Level)
whoami /all

# Filter specifically for enabled/disabled privileges
whoami /priv

# Check local group memberships
net localgroup
net localgroup "Backup Operators"
```

> [!CHECK]  
> **Look for:**
> - Privileges listed as **Disabled** (they can often be enabled via scripting).
> - Membership in high-value groups: `Backup Operators`, `Server Operators`, `DNS Admins`, `Hyper-V Administrators`.
> - Difference between standard user tokens and elevated (Admin) tokens.

---

# 🧭 02 — DECISION TREE

```text
                     ACCOUNT COMPROMISED
                          │
                          ▼
                 Run whoami /all
                    │
                    ▼
                 Check Group Memberships
                    │
        ┌───────────┼───────────┬───────────┐
        ▼           ▼           ▼           ▼
    Backup Ops   Server Ops   DNS Admins  Hyper-V Admins
        │           │           │           │
        ▼           ▼           ▼           ▼
    SeBackup     Service      DLL Load    VM Escape
    SeRestore    Manipulation (DC)        (Domain Admin)
        │
        ▼
                 Check whoami /priv
                    │
        ┌───────────┼───────────┬───────────┐
        ▼           ▼           ▼           ▼
   SeImpersonate SeDebug    SeTakeOwnership SeLoadDriver
        │           │           │           │
        ▼           ▼           ▼           ▼
    Potato      LSASS Dump   ACL Bypass    Malicious
    Attacks     (Mimikatz)   (Registry)    Driver
```

---

# 💥 03 — EXPLOITATION CONCEPTS

*Note: Specific exploitation techniques for each privilege are covered in dedicated modules. This section maps privileges to their primary abuse vectors.*

| Privilege / Group | Primary Abuse Vector | Target Outcome |
| :--- | :--- | :--- |
| **SeImpersonatePrivilege** | RoguePotato, PrintSpoofer, GodPotato | SYSTEM Shell |
| **SeAssignPrimaryTokenPrivilege** | Token manipulation attacks | SYSTEM Shell |
| **SeDebugPrivilege** | Process memory dumping (LSASS) | Credential Extraction |
| **SeTakeOwnershipPrivilege** | `takeown` + `icacls` to bypass ACLs | Read/Write Protected Files |
| **SeBackupPrivilege** | `diskshadow` + `SeBackup` module | NTDS.dit / SAM Extraction |
| **SeLoadDriverPrivilege** | Load malicious signed/unsigned driver | Kernel Execution / SYSTEM |
| **Backup Operators** | Shadow copies, remote registry read | Domain Hashes / File Access |
| **DNS Admins** | `dnscmd.exe` to load malicious DLL | DC Code Execution |
| **Server Operators** | Modify service `binpath` or backup files | Service Hijacking / SYSTEM |

---

# 🧪 04 — VERIFICATION

After identifying a privilege:

```cmd
# Verify if the privilege is currently enabled
whoami /priv | findstr "SeBackupPrivilege"

# If disabled, use a token manipulation script to enable it
# (e.g., EnableAllTokenPrivs.ps1 or custom C# tool)
```

> [!SUCCESS]  
> The privilege state changes from `Disabled` to `Enabled`, allowing the associated API calls to succeed.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Modifying access tokens or group memberships leaves forensic artifacts.

### Action
- Revert any modified Access Control Lists (ACLs) using `icacls <file> /reset`.
- Remove any malicious drivers or services created during `SeLoadDriverPrivilege` or `Server Operator` abuse.
- Clear PowerShell history: `Remove-Item (Get-PSReadlineOption).HistorySavePath`

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
WINDOWS AUTHORIZATION FLOW
│
├── Subject (User/Process) has Access Token
├── Token contains: User SID, Group SIDs, Privileges
├── Object (File/Registry/Service) has Security Descriptor (DACL)
├── System compares Token SIDs/Privileges against DACL ACEs
└── Decision: Grant or Deny Access
```

---

# ⚡ 07 — QUICK REFERENCE

| Concept | Command / Description |
| :--- | :--- |
| **List All Token Info** | `whoami /all` |
| **List Privileges** | `whoami /priv` |
| **Enable Privilege** | Requires custom script (e.g., `EnableAllTokenPrivs.ps1`) |
| **Backup Operators** | Treat as Domain Admin equivalent |
| **Event ID 4672** | "Special privileges assigned to new logon" (Detection) |
| **UAC Impact** | Admins have split tokens; elevated console required for full rights |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection | Mitigation |
| :--- | :--- | :--- |
| **Privilege Abuse** | Event ID 4672 (Special privileges assigned) | Enforce strict User Rights Assignment policies |
| **Token Manipulation** | Unusual process creation with elevated tokens | Deploy Credential Guard; Monitor for `SeImpersonate` usage |
| **Group Misconfiguration** | Auditing of high-value group memberships | Regular access reviews; JIT (Just-In-Time) administration |
| **UAC Bypass** | Event ID 4688 (Sysprep or unusual parent-child) | Set UAC to "Always Notify"; Application Allowlisting |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Privileges are not permissions.** Permissions (Access Rights) control *what* you can touch. Privileges (User Rights) control *what* you can do to the system itself. A disabled privilege in `whoami /priv` is not a dead end; it is often just a locked door waiting for a token manipulation script to turn the key.

> [!TLDR]  
> **1. whoami /all → 2. Identify High-Value Groups/Privileges → 3. Check State (Enabled/Disabled) → 4. Enable if needed → 5. Execute Specific Privilege Abuse.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WINPE_HUB]]  ·  Manual home → [[README]]

