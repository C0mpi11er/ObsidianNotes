# 🏰 ACTIVE DIRECTORY — HUB

> [!TLDR] The job
> **Any domain user → Domain Admin → whole forest.** Enumerate, let BloodHound draw the line, walk it.
>
> ⚡ Start → [[⚡ 0_AD_QUICKSTART]]  ·  🔄 Full flow → [[🔄 00-AD-Flow]]  ·  📜 Checklist → [[📜 AD-Checklist]]  ·  🏠 [[README]]

---

## 🚀 FIRST MOVES (got a domain foothold)

> [!example] In order
> 1. 🔧 **Set your vars** — target, DC IP, domain, creds → [[⚡ 0_AD_QUICKSTART]]
> 2. ✅ **Validate creds** — `nxc smb DC -u user -p pass` (look for `[+]` / `(Pwn3d!)`)
> 3. 🩸 **BloodHound now** — collect *before* you get distracted → [[🩸 12_BloodHound]]
> 4. 🍖 **Bank the free kills** — [[🍖 11_Kerberoasting]] + [[🍖 10_ASREP_Roasting]] run in seconds
> 5. 🗺️ **Mark owned in BH, read shortest path to DA**, then walk the edges below.

---

## 🧭 THE AD DECISION TREE

> [!question]- Where am I in the domain? (expand)
>
> | Situation | Go to |
> | :--- | :--- |
> | No creds at all | [[🕸️ 16_LLMNR_NBTNS]] (poison) · [[💦 09_Password_Spraying]] (guessable) |
> | Got a username list, no pass | [[🍖 10_ASREP_Roasting]] · [[💦 09_Password_Spraying]] |
> | Got any valid creds | [[🩸 12_BloodHound]] · [[🍖 11_Kerberoasting]] |
> | BloodHound shows an ACL edge | [[📜 13_ACL_Abuse]] |
> | Delegation flagged | [[🤝 14_Delegation]] |
> | Cert Authority present (ADCS) | [[📜 15_ADCS]] |
> | I have replication rights | [[🔄 20_DCSync]] → [[🏰 12_NTDS]] |
> | I am DA, need forest | [[🌳 19_Trusts]] · [[🌲 _Xross_Forest_Abuse]] |
> | I am DA, need to stay | [[🪙 Golden-Ticket]] · [[🔏 Persistence]] |

---

## ⚡ HIGH-VALUE EDGES (reflex table)

> [!danger] See the edge → run the play
> | You own | Reflex |
> | :--- | :--- |
> | `GenericAll`/`GenericWrite` on **user** | Targeted Kerberoast / shadow creds — [[📜 13_ACL_Abuse]] |
> | `ForceChangePassword` | Reset their password — [[📜 13_ACL_Abuse]] |
> | `GenericAll` on **group** | Add yourself in — [[📜 13_ACL_Abuse]] |
> | `WriteDACL` on domain | Grant yourself DCSync → [[🔄 20_DCSync]] |
> | `GenericWrite` on **computer** | RBCD / shadow creds — [[🤝 14_Delegation]] |
> | `ReadGMSAPassword` | Read the gMSA secret — [[📜 13_ACL_Abuse]] |
> | Unconstrained delegation + coerce | Capture a DC TGT — [[🤝 14_Delegation]] |
> | Vulnerable cert template (ESC1/8) | `certipy` — [[📜 15_ADCS]] · [[🎫  Certipy Quick Ref]] |
> | Kerberoastable (SPN set) | Request TGS, crack offline — [[🍖 11_Kerberoasting]] |
> | No Kerberos pre-auth | AS-REP roast — [[🍖 10_ASREP_Roasting]] |

---

## 🗺️ ALL AD NOTES

> [!note]- Enumeration (expand)
> [[🔭 AD-General-Enumeration]] · [[👥 02_User_Enumeration]] · [[👥 03_Group_Enumeration]] · [[📜 04_Pass-Pol_Enumeration]] · [[📂 05_SMB]] · [[📞 06_RPC]] · [[📖 07_LDAP]] · [[🩸 12_BloodHound]] · [[🎫 AD-Core-Concepts]] · [[🐧 _Crediatialed_enum_linux]] · [[🪟 _Credentialed_Enum_Windows]] · [[🛡️ _Security_clt_enum]]

> [!note]- Attacks (expand)
> [[🎫 08_Kerberos]] · [[🍖 10_ASREP_Roasting]] · [[🍖 11_Kerberoasting]] · [[💦 09_Password_Spraying]] · [[🕸️ 16_LLMNR_NBTNS]] · [[📜 13_ACL_Abuse]] · [[🤝 14_Delegation]] · [[📜 15_ADCS]] · [[💯 Core-AD-Attacks]] · [[🩸 _Bleeding_Edge_Vuln]]

> [!note]- Domain dominance & persistence (expand)
> [[🔄 20_DCSync]] · [[🏰 12_NTDS]] · [[🪙 Golden-Ticket]] · [[🥈 Silver Ticket]] · [[🔏 Persistence]] · [[🚶‍♂️➡️🚶‍♀️Pivoting]] · [[🚧 _Kerberos_double_hop_issue]]

> [!note]- Trusts & forest (expand)
> [[📖 _Trust_primer]] · [[🌳 19_Trusts]] · [[🌳 19_Trusts Linux]] · [[🌲 _Xross_Forest_Abuse]] · [[🌲 _Xross_Forest_Abuse Linux]] · [[🌿 _living_of_land]]

---

> [!tip] 🐧 Attacking from Linux vs 🪟 Windows
> Many notes ship both flavours (e.g. [[🍖 11_Kerberoasting]] / [[🍖 11_Kerberoasting Linux]]). Pick the one matching your attack host. Double-hop biting you? → [[🚧 _Kerberos_double_hop_issue]].
