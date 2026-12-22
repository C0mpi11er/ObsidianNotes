# 08 — Kerberos (AD Auth & Attack Surface)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR]
> **WHEN:** You're in an AD domain and need to understand the ticket system before roasting, forging, or passing tickets.
>
> **FLOW:** AS-REQ → TGT → TGS-REQ → TGS → SERVICE — every arrow is an abuse primitive.
>
> **PRIMARY CHECKS:** port 88 · users with SPNs · users with `DONT_REQ_PREAUTH` · your clock vs the DC
>
> **GOAL:** Map which Kerberos abuse fits what you currently hold.

## WHEN
Port **88/tcp** answers on a DC (`172.16.5.5`), or you already hold a domain foothold (`forend:Klmcargo2`) and want to move via Kerberos instead of NTLM.

## CHECK
- `DONT_REQ_PREAUTH` set on a user → **AS-REP roastable** → [[🍖 10_ASREP_Roasting]]
- An **SPN** on a user account → **Kerberoastable** → [[🍖 11_Kerberoasting]]
- A TGT/TGS in memory or a `.ccache`/`.kirbi` → **Pass the Ticket** → [[🎟️ 14_Pass_The_Ticket]]
- The `krbtgt` hash → **Golden Ticket** → [[🪙 Golden-Ticket]]
- A service-account hash → **Silver Ticket** → [[🥈 Silver Ticket]]

## COMMAND
```powershell
# Enumerate SPNs natively (no tooling) on a domain host
setspn.exe -T INLANEFREIGHT.LOCAL -Q */*
```
```bash
# From Linux with one cred — find roastable & no-preauth accounts
GetUserSPNs.py INLANEFREIGHT.LOCAL/forend:Klmcargo2 -dc-ip 172.16.5.5          # Kerberoastable
GetNPUsers.py  INLANEFREIGHT.LOCAL/ -usersfile users.txt -no-pass -dc-ip 172.16.5.5   # AS-REP roastable

# Sync your clock to the DC FIRST — Kerberos dies on >5 min skew
sudo ntpdate 172.16.5.5      # or: sudo rdate -n 172.16.5.5
```

## OUTPUT
The AS exchange returns a **TGT** encrypted with the `krbtgt` key; the TGS exchange returns a **service ticket** encrypted with the *service account's* key. That second fact is exactly why Kerberoasting works — you crack the service account's key offline.

## NEXT
- Roastable hash → crack → [[🐈 04_Hash_Cracking(HASHCAT)]]
- Have `krbtgt` → domain persistence → [[🪙 Golden-Ticket]]
- Command works locally but fails one hop further → [[🚧 _Kerberos_double_hop_issue]]

## ALTERNATIVE
> [!WARNING]
> **Clock skew is the #1 silent failure.** `KRB_AP_ERR_SKEW` means sync to the DC and retry. On Linux, always target the **FQDN** (`ACADEMY-EA-DC01.INLANEFREIGHT.LOCAL`), never the IP — Kerberos validates names, and `export KRB5CCNAME=ticket.ccache` must point at your ticket before impacket `-k` calls.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

