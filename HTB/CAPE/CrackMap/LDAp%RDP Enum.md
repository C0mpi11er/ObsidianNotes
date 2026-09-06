

---

### 📋 Part 2: The Cheat Sheet

``
---
tags:
  - cpts
  - penetration-testing
  - "Active Directory"
  - "LDAP"
  - "RDP"
date: "2026-09-05"
status: complete
difficulty: intermediate
---

# LDAP & RDP Enumeration

> **🎯 Objective:** Leverage LDAP to query Active Directory for misconfigurations, privileged accounts, and gMSA passwords, and use RDP for visual reconnaissance and desktop access.

---

## 📋 Overview

While SMB handles file sharing and authentication, **LDAP** is the backbone of Active Directory, storing all directory objects and their attributes. **RDP** provides graphical access to targets. Mastering these protocols in CrackMapExec allows for deep directory reconnaissance and visual intelligence gathering.

**Key Concepts:**
- LDAP Attribute Querying (`adminCount`, `PASSWD_NOTREQD`, `TRUSTED_FOR_DELEGATION`)
- Group Managed Service Accounts (gMSA) Extraction
- RDP Screenshotting (NLA vs. Authenticated)

---

## 🔍 Phase 1: LDAP Enumeration

> [!WARNING] FQDN Requirement
> LDAP queries **require** a Fully Qualified Domain Name (e.g., `dc01.inlanefreight.htb`). They will fail with a raw IP address. Ensure the FQDN is in your `/etc/hosts` file.

### 1. Basic User & Group Enumeration
```bash
# Enumerate enabled domain users and their descriptions
cme ldap <target_fqdn> -u <user> -p '<pass>' --users

# Enumerate domain groups
cme ldap <target_fqdn> -u <user> -p '<pass>' --groups
```

### 2. Hunting Misconfigurations & Privileged Accounts
```bash
# Find accounts exempt from the domain password policy (may have blank/weak passwords)
cme ldap <target_fqdn> -u <user> -p '<pass>' --password-not-required

# Find accounts/computers vulnerable to Kerberos Unconstrained Delegation
cme ldap <target_fqdn> -u <user> -p '<pass>' --trusted-for-delegation

# Find protected, highly privileged accounts (adminCount=1)
cme ldap <target_fqdn> -u <user> -p '<pass>' --admin-count

# Retrieve the domain's base Security Identifier (SID)
cme ldap <target_fqdn> -u <user> -p '<pass>' --get-sid
```

### 3. Extracting gMSA Passwords
Group Managed Service Accounts have 240+ character passwords managed by AD. If your user has read permissions, you can dump their NTLM hash.

```bash
# Step 1: Identify which users can read gMSA passwords (requires WinRM/PowerShell)
cme winrm <target_fqdn> -u <user> -p '<pass>' -X "Get-ADServiceAccount -Filter * -Properties PrincipalsAllowedToRetrieveManagedPassword"

# Step 2: If your user is listed, extract the gMSA NTLM hash
cme ldap <target_fqdn> -u <user> -p '<pass>' --gmsa

# Step 3: Use the extracted hash to authenticate (Pass-the-Hash)
cme smb <target_fqdn> -u <gmsa_account>$ -H <extracted_ntlm_hash> --shares
```

---

## 💥 Phase 2: RDP Enumeration & Reconnaissance

### 1. Unauthenticated Reconnaissance (NLA Disabled)
If Network Level Authentication is disabled, you can view the login screen without credentials.
```bash
# Capture the RDP login prompt (reveals domain name and sometimes valid usernames)
cme rdp <target> --nla-screenshot
```

### 2. Authenticated Desktop Screenshots
If you have valid credentials, you can capture the active desktop.
```bash
# Take a screenshot of the logged-in desktop
cme rdp <target> -u <user> -p '<pass>' --screenshot

# Adjust wait time (in seconds) for slow-loading desktops (default: 10)
cme rdp <target> -u <user> -p '<pass>' --screenshot --screentime 15

# Adjust resolution to ensure the entire desktop is captured (default: 1024x768)
cme rdp <target> -u <user> -p '<pass>' --screenshot --res 1920x1080
```

> [!TIP] Viewing Screenshots
> CME saves screenshots to `~/.cme/screenshots/`. On Linux, you can quickly open them from the terminal using:
> `eom ~/.cme/screenshots/<filename>.png` (Eye of MATE) or `xdg-open ~/.cme/screenshots/<filename>.png`.

---

## 🗺️ Exam Mental Model

```text
Valid Creds -> LDAP FQDN Check -> Hunt for Weak Flags (--password-not-required, --admin-count) -> Check for Delegation (--trusted-for-delegation) -> Attempt gMSA Dump (--gmsa) -> RDP Visual Recon (--nla-screenshot or --screenshot).
```

> [!SUCCESS] LDAP Rule of Thumb
> Always run `--admin-count` and `--trusted-for-delegation` early in an engagement. Finding a standard user account with either of these flags is a critical finding that often leads directly to Domain Admin.

---

## 🛡️ Defensive Perspective

| Attack / Misconfiguration | Detection | Mitigation |
|---|---|---|
| LDAP Attribute Scanning | SIEM alerts on high-volume LDAP searches for specific attributes like `adminCount` or `msDS-GroupManagedServiceAccount`. | Restrict LDAP query permissions. Monitor for anomalous directory reads from non-privileged accounts. |
| gMSA Password Extraction | Event ID 4662 showing non-standard accounts accessing the `msDS-ManagedPassword` attribute. | Strictly limit `PrincipalsAllowedToRetrieveManagedPassword` to dedicated, monitored service accounts only. |
| RDP NLA Disabled | Network scans detecting RDP (3389) without NLA negotiation. | Enforce "Require user authentication for remote connections by using Network Level Authentication" via GPO. |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. LDAP commands **require an FQDN**, not an IP address.
> 2. `--password-not-required` finds accounts that bypass password complexity rules.
> 3. `--trusted-for-delegation` identifies targets for Kerberos Unconstrained Delegation attacks.
> 4. `--admin-count` reveals accounts protected by `AdminSDHolder` (highly privileged).
> 5. The `--gmsa` flag can extract the NTLM hash of a Group Managed Service Account if your user has read permissions.
> 6. RDP `--nla-screenshot` works without credentials if NLA is disabled; `--screenshot` requires valid credentials.

---

## 🔗 Related Topics

- [[Active Directory: Kerberos Unconstrained Delegation]]
- [[Active Directory: AdminSDHolder & SDProp]]
- [[Active Directory: Group Managed Service Accounts (gMSA)]]
- [[Post-Exploitation: RDP Hijacking & Screenshotting]]

---

## 🧪 Practice

- [ ] Add a target DC's FQDN to your `/etc/hosts` file.
- [ ] Run `--admin-count` and `--trusted-for-delegation` to identify high-value targets.
- [ ] Attempt to extract gMSA passwords using the `--gmsa` flag.
- [ ] Use `--nla-screenshot` on a target with NLA disabled, then use `--screenshot` with valid credentials and a custom `--res`.
```

Let me know if you are ready to move on to the **Command Execution** section, or if you want to dive deeper into how Kerberos Unconstrained Delegation works!