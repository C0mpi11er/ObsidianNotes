# 📖 GLOSSARY
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ START_HUB]]

> [!TLDR]
> Plain-English definitions of the terms used across this manual. Each links to the deep note where it lives. Use it when a word shows up and you want the concept in one line before diving in.

---

## 🏰 Active Directory

- **SPN (Service Principal Name)** — an identifier tying a service to an account; the hook that makes an account *Kerberoastable*. → [[🍖 11_Kerberoasting]]
- **Kerberoasting** — requesting a service ticket for an SPN account and cracking it offline to recover that account's password. → [[🍖 11_Kerberoasting]]
- **AS-REP Roasting** — for accounts with Kerberos pre-auth disabled, obtaining a crackable response without any password. → [[🍖 10_ASREP_Roasting]]
- **Pass-the-Hash (PtH)** — authenticating with an NTLM hash instead of a plaintext password. → [[🧂 13_Pass_The_Hash]]
- **Pass-the-Ticket (PtT)** — reusing a stolen Kerberos ticket to act as its owner. → [[🎟️ 14_Pass_The_Ticket]]
- **DCSync** — using domain replication rights to ask a DC for account secrets (e.g. krbtgt). → [[🔄 20_DCSync]]
- **Golden / Silver Ticket** — forged Kerberos tickets (TGT / service ticket) built from a stolen key. → [[🪙 Golden-Ticket]] · [[🥈 Silver Ticket]]
- **ACL / ACE abuse** — exploiting excessive rights (GenericAll, WriteDACL, ForceChangePassword) over AD objects. → [[📜 13_ACL_Abuse]]
- **Delegation (Unconstrained/Constrained/RBCD)** — Kerberos features that, when misconfigured, let one account act as another. → [[🤝 14_Delegation]]
- **ADCS / ESC** — Active Directory Certificate Services misconfigurations (ESC1–ESC8) abused for authentication. → [[📜 15_ADCS]]
- **BloodHound** — graph tool that maps attack paths through AD relationships. → [[🩸 12_BloodHound]]
- **LLMNR/NBT-NS poisoning** — answering broadcast name lookups to capture authentication material. → [[🕸️ 16_LLMNR_NBTNS]]
- **Trust / Cross-forest** — relationships between domains/forests that can carry an attack across a boundary. → [[📖 _Trust_primer]] · [[🌲 _Xross_Forest_Abuse]]

## 🐧🪟 Privilege Escalation

- **SUID / SGID** — Linux binaries that run with the owner's/group's privileges; abusable via GTFOBins. → [[🆔 02_SUID]]
- **Capabilities** — fine-grained Linux root powers on a binary (e.g. `cap_setuid`). → [[🧢 03_Capabilities]]
- **GTFOBins / LOLBAS** — catalogues of "living off the land" binaries abusable for escalation/execution.
- **Token privileges (Se\*)** — Windows rights like `SeImpersonate`/`SeBackup` that enable escalation. → [[🎖️ 03_Privileges]]
- **Unquoted service path / weak service perms** — Windows service misconfigs leading to SYSTEM. → [[🔓 08_Weak_Service_Permissions]]
- **UAC bypass** — moving from a filtered admin token to full elevation. → [[🛡️ 14_UAC]]

## 🕸️ Web

- **LFI/RFI** — including local/remote files into a page, often escalated to code execution. → [[📂 09_File_Inclusion]]
- **SQLi** — injecting SQL to read/alter a database or reach the OS. → [[💉 11_SQL_Injection]]
- **SSRF** — making the server issue requests on your behalf (e.g. to cloud metadata).
- **XXE** — abusing XML parsing to read files or trigger SSRF. → [[📄 13_XXE]]
- **IDOR** — accessing another user's object by changing a reference. → [[🔢 14_IDOR]]

## 🔀 Movement & Access

- **Lateral movement** — using one host's access to reach another. → [[🗂️ LATERAL_HUB]]
- **Pivoting / tunnelling** — routing traffic through a compromised host into a hidden subnet. → [[🔄 00_PIVOT_WORKFLOW]]
- **NTLMv2 / NetNTLM** — challenge-response hashes captured on the wire; crackable or relayable.
- **Hashcat modes** — numeric IDs selecting the hash type (NTLM 1000, NetNTLMv2 5600, Kerberoast 13100, AS-REP 18200). → [[🐈 09_Hashcat]]

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ START_HUB]]  ·  Manual home → [[README]]
