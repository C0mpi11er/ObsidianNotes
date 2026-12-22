---
tags:
  - cpts
  - penetration-testing
  - "Active Directory"
  - "AD Trusts"
date: "2026-09-01"
status: complete
difficulty: intermediate
---

# Active Directory Trust Enumeration & Abuse
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

> **🎯 Objective:** Map domain/forest trust relationships and leverage misconfigurations to pivot from a compromised low-security domain into a high-value target domain.

---

## 📋 Overview

Active Directory Trusts allow authentication and resource access across domain or forest boundaries. While useful for Mergers & Acquisitions (M&A) or Managed Service Providers (MSPs), trusts often introduce massive attack surfaces. A compromise in a weak, trusted domain can lead to a full compromise of the target forest.

**Key Concepts:**
- Trust Direction (One-way vs. Bidirectional)
- Trust Transitivity (Does the trust chain extend to other domains?)
- SID History Abuse & ExtraSids (Injecting high-privilege SIDs)
- Cross-Domain Credential Reuse & Foreign Group Membership

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Trust Mapping (PowerView)
```powershell
# Check trusts for the current domain
Get-DomainTrust

# Recursively map ALL reachable trusts (Current domain -> Trusted domains -> Their trusted domains)
Get-DomainTrustMapping
```

### Built-in Enumeration (No Tools Required)
```cmd
# View trusted domains using native Windows tools
nltest /domain_trusts

# View detailed trust information
nltest /domain_trusts /all_trusts /v
```

### High-Value Trust Indicators

| Indicator | Why It Matters |
|---|---|
| `TrustDirection: Bidirectional` | Authentication flows both ways; easier to pivot back and forth. |
| `TrustAttributes: WITHIN_FOREST` | Parent-Child trust. Often lacks SID Filtering, making **ExtraSids** attacks viable. |
| `TrustAttributes: FOREST_TRANSITIVE` | Forest-to-Forest trust. Check if SID Filtering is disabled (misconfiguration). |
| Dev/Test/Acquired Domains | Typically have weaker security controls, making them ideal pivot points. |

> [!TIP] BloodHound Visualization
> Always run BloodHound (`SharpHound.exe -c All`). Use the search query: `MATCH (n)-[:TrustedBy]->(m) RETURN n,m` to visually map the trust boundaries and identify the weakest entry point.

---

## 💥 Phase 2: Vulnerability Identification

### Common Trust Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Parent-Child Trust (Within Forest) | Child domain compromise can lead to Parent domain compromise via ExtraSids. | Critical |
| Foreign User in High-Privilege Group | User from Domain A is a member of Domain B's "Domain Admins". | Critical |
| Disabled SID Filtering on Forest Trust | Allows SID History injection across forest boundaries. | High |
| Password Reuse Across Trusts | Compromising an account in Domain A grants immediate access to Domain B. | High |

### Trust Enumeration Checklist
- [ ] Identify all trusted domains and forests.
- [ ] Determine trust direction (can I authenticate *to* the target?).
- [ ] Determine trust type (Parent-Child vs. External/Forest).
- [ ] Check for foreign users/groups (`Get-DomainForeignUser`, `Get-DomainForeignGroupMember`).
- [ ] Identify weak domains (Dev, Acquired, MSP) to use as a staging ground.

---

## ⚔️ Phase 3: Exploitation (Conceptual Paths)

*Note: Specific exploit execution (e.g., Mimikatz SID injection) is covered in advanced modules, but the workflow is as follows:*

### Attack Vector 1: SID History Abuse / ExtraSids (Parent-Child)
1. Compromise a user in the Child Domain.
2. Use Mimikatz to inject the `Enterprise Admins` SID (from the Parent Domain) into the user's `sidHistory` attribute.
3. Request a TGT for the user. The Parent Domain respects the `sidHistory` (due to lack of SID filtering) and grants Enterprise Admin access.

### Attack Vector 2: Cross-Trust Roasting
1. From the compromised trusted domain, target the high-value domain.
2. Run Kerberoasting or ASREPRoasting against the *target* domain's users, leveraging the trust to request tickets.

### Attack Vector 3: Password Reuse & Foreign Groups
```powershell
# Find users from OTHER domains who are members of groups in the CURRENT domain
Get-DomainForeignGroupMember -Domain <Target_Domain>

# Find users in the CURRENT domain who have rights in OTHER domains
Get-DomainForeignUser -Domain <Target_Domain>
```

---

## 🧠 Phase 4: Post-Exploitation

### Lateral Movement Across the Trust
Once you have valid credentials or a forged token for the target domain:
```bash
# Verify access to the target domain
crackmapexec smb <TARGET_DOMAIN_DC_IP> -u forend -p 'Klmcargo2' -d <TARGET_DOMAIN>

# Perform DCSync from the trusted domain against the target domain
secretsdump.py <TARGET_DOMAIN>/forend:Klmcargo2@<TARGET_DOMAIN_DC_IP>
```

---

## 🗺️ Exam Mental Model

```text
Identify Trusts -> Find Weakest Linked Domain -> Compromise Weak Domain -> 
Check for SID Filtering / Foreign Groups / Password Reuse -> Pivot to Target Domain -> DCSync / Full Forest Compromise
```

> [!SUCCESS] AD Trust Rule of Thumb
> Always attack the *weakest* domain in a trust relationship first. Do not attack the heavily fortified target domain directly if you can walk through the back door of their poorly secured partner domain.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| SID History Abuse | Event ID 4769 (Kerberos TGT requested with SID History), Mimikatz artifacts | Enable **SID Filtering** on all external/forest trusts (Enabled by default on external, often missing on misconfigured forest trusts). |
| Foreign Group Abuse | Event ID 4728/4732 (Member added to security-enabled global/universal group) | Regular audits of cross-domain group memberships; Principle of Least Privilege. |
| Cross-Domain Roasting | Unusual Kerberos TGS requests (Event ID 4769) from external SIDs | Enforce strong passwords, disable RC4, require Kerberos pre-authentication for all users. |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. **Direction of Trust ≠ Direction of Access:** In a one-way trust where A trusts B, users in B can access A. 
> 2. **ExtraSids** is primarily effective against Parent-Child trusts because SID filtering is intentionally disabled to allow seamless administration within the same forest.
> 3. Always check for **Foreign Users/Groups**. Admins often lazily add a user from Domain A to Domain B's admin groups to "fix a quick issue," creating a permanent backdoor.

---

## 🔗 Related Topics

- [[🍖 11_Kerberoasting]] · [[🍖 10_ASREP_Roasting]]
- [[🌲 _Xross_Forest_Abuse]]
- [[🪟 06_Windows_Credentials]]
- [[🩸 12_BloodHound]]

---

## 🧪 Practice

- [ ] HTB Academy: Active Directory Attacks (Trusts Module)
- [ ] HTB Machine: Forest / Active (Practice cross-domain enumeration)
- [ ] Map a multi-domain lab environment using `Get-DomainTrustMapping`
- [ ] Practice identifying Foreign Group Members in PowerView

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

