# 20 — Active Directory Password Attacks (Hub)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ CREDS_HUB]]

> [!TLDR]
> **WHEN:** You have any foothold in an AD environment — a cracked hash, a single valid credential, SYSTEM on a host, or just network access to a DC — and need to turn it into more/better credentials.
>
> **FLOW:** GET A FOOTHOLD CRED → REUSE IT (PtH/PtT/PtC) → HARVEST MORE (roasting, NTDS, LSASS) → SPRAY & CRACK → ESCALATE
>
> **PRIMARY CHECKS:** `nxc smb 172.16.5.5` · `GetUserSPNs.py` · `GetNPUsers.py` · `secretsdump.py` · `hashcat`
>
> **GOAL:** Pick the right credential attack for what you currently hold, and know which Icarus note has the hands-on commands.

---

## 🎯 OBJECTIVE

This is a routing note. AD credential attacks split into two families: **acquiring** new credentials (roasting, dumping, capturing) and **reusing** material you already have (passing the hash/ticket/certificate). Match your current position to the right technique below, then jump to the detailed note.

---

# 🧭 01 — DECISION TREE

```text
WHAT DO I HAVE?
│
├── A username list (no creds)
│     ├── AS-REP roastable users?  → ASREP Roasting      → [[🍖 10_ASREP_Roasting]]
│     └── Spray a common password  → Password Spraying   → [[💦 09_Password_Spraying]]
│
├── One valid domain credential
│     ├── SPNs in the domain?      → Kerberoasting       → [[🍖 11_Kerberoasting]]
│     ├── Reuse across hosts       → Pass the Hash       → [[🧂 13_Pass_The_Hash]]
│     └── Reuse a TGT/TGS          → Pass the Ticket     → [[🎟️ 14_Pass_The_Ticket]]
│
├── Admin/SYSTEM on a host
│     ├── Local secrets (SAM/LSA)  → Windows Credentials → [[🪟 06_Windows_Credentials]]
│     └── LSASS / cached logons    → Windows Credentials → [[🪟 06_Windows_Credentials]]
│
├── DA / DCSync rights
│     ├── Replicate all hashes     → DCSync              → [[🔄 20_DCSync]]
│     └── Dump the DB offline      → NTDS.dit            → [[🏰 12_NTDS]]
│
└── A certificate / PFX
      └── Auth with the cert       → Pass the Certificate → [[📜 15_Pass_The_Certificate]]
```

---

# 💥 02 — TECHNIQUE MAP

| I have… | I want… | Technique | Detailed note |
|---|---|---|---|
| User list | Valid creds | AS-REP Roasting | [[🍖 10_ASREP_Roasting]] |
| User list | Valid creds | Password Spraying | [[💦 09_Password_Spraying]] |
| 1 valid cred | Service-account hash | Kerberoasting | [[🍖 11_Kerberoasting]] |
| NT hash | Lateral movement | Pass the Hash | [[🧂 13_Pass_The_Hash]] |
| TGT/TGS | Impersonate user | Pass the Ticket | [[🎟️ 14_Pass_The_Ticket]] |
| Certificate | Auth as user | Pass the Certificate | [[📜 15_Pass_The_Certificate]] |
| Admin on host | Local & cached creds | LSASS/SAM dump | [[🪟 06_Windows_Credentials]] |
| DCSync rights | krbtgt + all hashes | DCSync | [[🔄 20_DCSync]] |
| DC access/backup | Full hash DB | NTDS.dit extraction | [[🏰 12_NTDS]] |
| Any hash | Plaintext | Cracking | [[🐈 04_Hash_Cracking(HASHCAT)]] |

---

# ⚡ 03 — QUICK REFERENCE

```bash
# AS-REP roast (no creds needed, just users)
GetNPUsers.py inlanefreight.local/ -usersfile users.txt -no-pass -dc-ip 172.16.5.5

# Kerberoast (one valid cred)
GetUserSPNs.py inlanefreight.local/forend:Klmcargo2 -dc-ip 172.16.5.5 -request

# Password spray (NetExec, lockout-aware — one password, many users)
nxc smb 172.16.5.5 -u users.txt -p 'Welcome1!' --continue-on-success

# Dump domain hashes (DCSync)
secretsdump.py inlanefreight.local/forend@172.16.5.5 -just-dc

# Crack NTLM
hashcat -m 1000 hashes.txt rockyou.txt
```

> [!WARNING]
> **Spraying = lockout risk.** Always enumerate the password policy first ([[📜 04_Pass-Pol_Enumeration]]) and spray **one password across all users**, never many passwords against one user.

---

# 🧠 04 — MUST REMEMBER

> [!ABSTRACT]
> AD credential attacks are a ladder: a single weak or roastable credential becomes lateral movement (PtH/PtT), which becomes host-admin and LSASS loot, which becomes DCSync and the `krbtgt` hash — at which point the domain is yours. Always ask "what do I hold *right now*?" and let that pick the technique, not the other way around.

> [!TLDR]
> **Have a list → roast/spray. Have a cred → kerberoast/pass-it. Have admin → dump it. Have DCSync → take everything.**

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ CREDS_HUB]]  ·  Manual home → [[README]]

