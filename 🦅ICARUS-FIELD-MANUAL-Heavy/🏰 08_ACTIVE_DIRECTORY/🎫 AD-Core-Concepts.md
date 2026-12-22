# 🎯 Mission Control
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!ATTENTION] Mindset & Scope
> First of all, there is no write-up or cheat sheet that can contain *everything*. This cheat sheet represents the notes, details, and refined understanding from my journey in Active Directory so far. Use it as a living document, adapt it, and wish you like it!

---

## 1. Core AD Concepts Mastery

> [!CHECK] **1.1 AD Architecture & Hierarchy**
> Understand the logical and physical boundaries of the environment.
> - [ ] **Domain Controllers (DCs)**: Host and replicate the AD database; handle Kerberos KDC and LDAP authentication. Operate on a multi-master replication model.
> - [ ] **Domain**: The main boundary for administration, security, and policies.
> - [ ] **Tree**: Hierarchically linked domains sharing a contiguous DNS namespace (e.g., `corp.example.com` → `europe.corp.example.com`).
> - [ ] **Forest**: The ultimate security boundary. A collection of domain trees sharing a Schema, Configuration, Global Catalog, and transitive trusts.
> - [ ] **Organizational Units (OUs)**: Management folders used for delegating control and applying GPOs. *(Note: OUs are **not** a security boundary).*
> - [ ] **Sites**: Reflect the physical network layout (IP subnets) to optimize authentication and replication traffic.

> [!CHECK] **1.2 Core Data & Storage**
> Know where the data lives and how to access it.
> - [ ] **The Crown Jewels (`ntds.dit`)**: `C:\Windows\NTDS\ntds.dit`. The primary database holding users, groups, computers, GPOs, and NTLM/Kerberos hashes.
> - [ ] **SAM Database**: `C:\Windows\System32\config\SAM`. Stores *local* account NTLM hashes (separate from the domain database).
> - [ ] **SYSVOL**: Replicated shared folder (`\\inlanefreight.local\SYSVOL\inlanefreight.local\Policies`) holding GPO templates and scripts. Readable by all authenticated users by default.
> 
> > [!DANGER] Critical Target
> > Gaining access to `ntds.dit` (via VSS, DCSync, or NTDSUtil) is often the definitive "game over" moment in an AD engagement.

> [!CHECK] **1.3 Authentication & Protocols**
> Master the protocols that govern identity and access.
> - [ ] **Kerberos**: The primary ticket-based network authentication protocol. Understand TGTs (Ticket Granting Ticket) and TGSs (Ticket Granting Service).
> - [ ] **NTLM**: Legacy challenge-response protocol (LM, NTLMv1, NTLMv2) and the on-disk hash format (MD4 of UTF-16LE). Still heavily abused for relaying and cracking.
> - [ ] **LDAP**: Primary query protocol for directory services. TCP 389 (unencrypted) or TCP 636 (LDAPS).
> - [ ] **SAMR**: Legacy SMB-based protocol historically used for user and group enumeration (e.g., via `rpcclient` or `netexec`).

> [!CHECK] **1.4 Security & Policy Enforcement**
> Identify how the environment is hardened and where protections can be bypassed.
> - [ ] **Group Policy Objects (GPOs)**: Rules and configurations for security, software deployment, and scripts. They translate directly to registry changes on endpoints.
> - [ ] **LSASS (`lsass.exe`)**: Local Security Authority Subsystem Service. Handles logins, enforces security policy, and holds credentials in memory. Primary target for dumping (e.g., Mimikatz), but protected by PPL (Protected Process Light) and Credential Guard.
> - [ ] **Trusts**: Relationships between domains/forests. Understand that **SID Filtering** is the primary mechanism preventing privilege escalation across trust boundaries.

> [!CHECK] **1.5 High-Value Integrations**
> Recognize auxiliary systems deeply integrated with AD that offer alternative attack paths.
> - [ ] **PKI & ADCS**: Active Directory Certificate Services. Misconfigurations here lead to severe, domain-compromising vulnerabilities (e.g., ESC1 through ESC11).
> - [ ] **SCCM**: System Center Configuration Manager. High-value management system often holding local admin credentials or offering deployment-based execution.
> - [ ] **MSSQL**: Database systems frequently running as highly privileged service accounts, susceptible to linked server abuse or `xp_cmdshell`.
> - [ ] **Exchange**: Email systems deeply integrated with AD, historically prone to privilege escalation and mailbox access abuses.

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

