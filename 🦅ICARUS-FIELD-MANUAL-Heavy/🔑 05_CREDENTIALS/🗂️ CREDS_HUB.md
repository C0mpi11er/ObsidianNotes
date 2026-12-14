# 🔑 CREDENTIALS — HUB

> [!TLDR] The job
> **Creds are the real exploit.** Crack what you grab, then pass it to every host and service until something opens.
>
> ⚔️ Hub note → [[⚔️ 20_Active Directory Password Attacks]]  ·  🏠 [[README]]

---

## 🚀 FIRST MOVES (just grabbed a secret)

> [!example]
> 1. 🧪 **Identify it.** Hash? Ticket? Cert? Protected file? The type decides the attack.
> 2. 🔨 **Crack if hash** → [[🐈 04_Hash_Cracking(HASHCAT)]] / [[🗝️ 04_Hash_Cracking(John)]]
> 3. 📡 **Spread if plaintext/NTLM** → [[🧂 13_Pass_The_Hash]] → [[🍘 CrackMapExec-Flow]]
> 4. 📓 Log every cred + where it worked in [[🎯 02_Target_Tracking]].

---

## 🧭 SECRET TYPE → ATTACK

> [!question]- What did I loot? (expand)
>
> | I have… | Do this |
> | :--- | :--- |
> | A hash to crack | [[🐈 04_Hash_Cracking(HASHCAT)]] · [[🗝️ 04_Hash_Cracking(John)]] |
> | NTLM hash (not cracking) | Pass-the-Hash → [[🧂 13_Pass_The_Hash]] |
> | A Kerberos ticket (.kirbi/.ccache) | Pass-the-Ticket → [[🎟️ 14_Pass_The_Ticket]] / [[🎫 14_Pass_The_Ticket_Linux]] |
> | A certificate (.pfx) | Pass-the-Cert → [[📜 15_Pass_The_Certificate]] |
> | Access to the DC | DCSync / NTDS → [[🏰 12_NTDS]] |
> | An encrypted/zip/doc file | [[🔓 18_Cracking_Protected-Files]] |
> | Windows host creds (SAM/LSA) | [[🪟 06_Windows_Credentials]] · [[🪟 19_Windows-PAsswords]] |
> | Linux host creds (shadow) | [[🐧 05_Linux_Credentials]] |
> | Network captures/shares | [[🌐 16_Network_Credentials]] · [[📂 17_Share_Credentials]] |

---

## ⚡ REFLEXES

> [!danger] Spread fast
> - 🧂 **One NTLM hash** → PtH across the subnet with [[🍘 CrackMapExec-Flow]] / [[🛜 NXC]] before you even crack it.
> - 🔑 **Cracked a password** → spray it domain-wide ([[💦 09_Password_Spraying]]) — people reuse.
> - 🏰 **On the DC** → straight to [[🔄 20_DCSync]] → [[🏰 12_NTDS]], game over.
> - 📚 Wordlists & rules → [[📚 21_common_world_list]]

---

> [!tip] Cracking workflow
> Hashcat mode matters: NTLM `1000`, NetNTLMv2 `5600`, Kerberoast `13100`, AS-REP `18200`, KeePass `13400`. Full ref → [[🐈 09_Hashcat]] · [[🕵️ John]].
