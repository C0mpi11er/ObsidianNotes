# 🦅 ICARUS FIELD MANUAL
> 🏛️ [[🏛️ HOME]]  ·  [[README|Field Manual]]

> [!TLDR] The whole war in one line
> **Recon → Enumerate → Exploit → Foothold → Loot Creds → PrivEsc → Lateral → Pivot → ↺ Repeat → Own the Domain → Report**
>
> 🧭 New / brain blank? → [[🗺️ 00_Exam_Workflow]]  ·  🆘 Hard stuck? → [[🆘 05_WHEN_STUCK]]  ·  ⚡ Just need syntax? → [[💣 Popular-Exploits]]

> [!info] 🗂️ Every section has a **HUB** page — your cockpit for that phase
> [[🗂️ START_HUB]] · [[🗂️ RECON_HUB]] · [[🗂️ ENUM_HUB]] · [[🗂️ WEB_HUB]] · [[🗂️ APPS_HUB]] · [[🗂️ CREDS_HUB]] · [[🗂️ LINPE_HUB]] · [[🗂️ WINPE_HUB]] · [[🗂️ AD_HUB]] · [[🗂️ LATERAL_HUB]] · [[🗂️ PIVOT_HUB]] · [[🗂️ FT_HUB]] · [[🗂️ SHELLS_HUB]] · [[🗂️ POSTEX_HUB]] · [[🗂️ QREF_HUB]] · [[🗂️ REPORT_HUB]]

---

> [!abstract]- 📖 How to read this manual (click to expand)
> - Every command is a **real worked example** against the HTB Academy *Inlanefreight* lab — not `<placeholders>`. Learn the *shape*, then swap your values in.
> - 🔗 `[[Links]]` jump to the deep note. This page is the **map**; the HUBs are the **control rooms**; the leaf notes are the **territory**.
> - 🏷️ Icons are a language: 🔄 workflow · 📜 checklist · ⚡ quickstart · 💣 raw syntax · 🩸 high-impact · 📸 evidence · 🗂️ section hub.

---

## ⏱️ THE FIRST 10 MINUTES (cold-start ritual)

> [!example] Do these in order, every box, before you think hard about anything
> 1. 🎯 **Log the target.** New row in [[🎯 02_Target_Tracking]] — IP, nickname, start time.
> 2. 🚪 **Fire full TCP.** `nmap -p- --min-rate 2000 <ip>` in one tab…
> 3. 🛠️ **…while you eyeball top ports.** `nmap -sC -sV -p<top> <ip>` in another. Never sit idle.
> 4. 🧠 **Name the box out loud.** "Web + SMB + Kerberos = AD member with a web front." Shapes the whole game.
> 5. 📓 **Open the loudest service's HUB** and start working it.
>
> 🔁 Recon never ends — every new credential and host restarts this loop.

---

## 🧪 LAB TOKENS (swap for your target)

| Token | Means | Worked value |
| :--- | :--- | :--- |
| 🌐 Domain | AD realm | `INLANEFREIGHT.LOCAL` → `DC=INLANEFREIGHT,DC=LOCAL` |
| 🆔 Domain SID | ticket forging | `S-1-5-21-3842939050-3880317879-2865463114` |
| 🖧 DC | domain controller | `ACADEMY-EA-DC01` @ `172.16.5.5` |
| 🌲 Trusts | cross-domain labs | `LOGISTICS.INLANEFREIGHT.LOCAL` · `FREIGHTLOGISTICS.LOCAL` |
| 👤 Foothold user | your creds | `forend : Klmcargo2` |
| 🎯 Spray/roast targets | other users | `wley`, `backupadm`, `svc_*` |
| 💻 Member host | lateral target | `172.16.5.25` |

> [!tip]
> See `forend` / `172.16.5.5` / `inlanefreight.local`? Read it as **"my user / my DC / my domain."** Substitute at run time and keep moving.

---

## 🧯 PANIC JUMP — symptom → destination

> [!question]- "I have X, now what?" (click to expand)
>
> | 🩹 Symptom | 🎯 Go to |
> | :--- | :--- |
> | No plan, blank screen | [[🗺️ 00_Exam_Workflow]] · [[⚔️ 01_Attack_Methodology]] |
> | Hard stuck 30+ min | [[🆘 05_WHEN_STUCK]] |
> | Port open, unknown service | [[🗂️ ENUM_HUB]] |
> | Web app in front of me | [[🗂️ WEB_HUB]] |
> | Need a reverse shell | [[🔄 00_Shell_Workflow]] |
> | Got creds, want to spread | [[🍘 CrackMapExec-Flow]] |
> | Low-priv on Linux | [[🗂️ LINPE_HUB]] |
> | Low-priv on Windows | [[🗂️ WINPE_HUB]] |
> | I'm in a domain | [[🗂️ AD_HUB]] |
> | Hit a new subnet | [[🗂️ PIVOT_HUB]] |
> | Need to move a file | [[🔄 _FT_Flow00]] |
> | Capturing proof | [[📸 04_Evidence_Collection]] · [[06_Proof]] |
> | Just need the one-liner | [[💣 Popular-Exploits]] · [[Gotchas !!]] |

---

## 🗺️ THE KILL CHAIN — section by section

> [!info] One-line job per phase. Tap the 🗂️ HUB to enter the control room.

🏁 **00 — START HERE** · plan, track, bank evidence, break out when stuck → [[🗂️ START_HUB]]
🛰️ **01 — RECON** · find what's alive and listening → [[🗂️ RECON_HUB]]
🔍 **02 — ENUMERATION** · squeeze every open port before exploiting → [[🗂️ ENUM_HUB]]
🕸️ **03 — WEB** · the front door of 80% of boxes → [[🗂️ WEB_HUB]]
🏢 **04 — COMMON APPS** · known software = known RCE → [[🗂️ APPS_HUB]]
🔑 **05 — CREDENTIALS** · crack them, pass them everywhere → [[🗂️ CREDS_HUB]]
🐧 **06 — LINUX PRIVESC** · low-priv → root → [[🗂️ LINPE_HUB]]
🪟 **07 — WINDOWS PRIVESC** · token privs are the fast lane → [[🗂️ WINPE_HUB]]
🏰 **08 — ACTIVE DIRECTORY** · domain user → Domain Admin → [[🗂️ AD_HUB]]
🔀 **09 — LATERAL MOVEMENT** · one cred, every host → [[🗂️ LATERAL_HUB]]
🌉 **10 — PIVOTING** · reach the subnets you can't see → [[🗂️ PIVOT_HUB]]
📤 **11 — FILE TRANSFER** · tools in, loot out, quietly → [[🗂️ FT_HUB]]
🐚 **12 — SHELLS & PAYLOADS** · upgrade, stabilize, keep → [[🗂️ SHELLS_HUB]]
🔭 **13 — POST-EXPLOITATION** · loot, map, prove it → [[🗂️ POSTEX_HUB]]
⚡ **16 — QUICK REFERENCE** · syntax on demand → [[🗂️ QREF_HUB]]
📝 **17 — REPORTING** · the part that pays → [[🗂️ REPORT_HUB]]

---

## 🏆 GOLDEN PATHS (end-to-end playbooks)

> [!success]- 🕸️ Web box → root
> 1. [[🗂️ WEB_HUB]] — fingerprint, map, find the bug
> 2. Known app? → [[🗂️ APPS_HUB]] · Custom? → [[💉 11_SQL_Injection]] / [[📂 09_File_Inclusion]] / [[📤 08_File_Upload]]
> 3. [[🔄 00_Shell_Workflow]] — land + stabilize
> 4. [[🗂️ LINPE_HUB]] / [[🗂️ WINPE_HUB]] — pick the privesc lane
> 5. Root → [[06_Proof]] → [[01_Finding_Template]]

> [!success]- 🏰 Domain user → Domain Admin
> 1. [[⚡ 0_AD_QUICKSTART]] — set vars, validate creds
> 2. [[🩸 12_BloodHound]] — collect, mark owned, read shortest path to DA
> 3. [[🍖 11_Kerberoasting]] + [[🍖 10_ASREP_Roasting]] → crack
> 4. Follow the edge: [[📜 13_ACL_Abuse]] / [[🤝 14_Delegation]] / [[📜 15_ADCS]]
> 5. Replication rights → [[🔄 20_DCSync]] → dump [[🏰 12_NTDS]]
> 6. Forest not done? → [[🌲 _Xross_Forest_Abuse]]

> [!success]- 🌉 New subnet appears
> 1. [[🗺️ 01_Network_Discovery]] — what's over there?
> 2. [[🔄 00_PIVOT_WORKFLOW]] — stand up the tunnel
> 3. [[🍘 CrackMapExec-Flow]] — spray known creds
> 4. Loop the kill chain from [[🗂️ ENUM_HUB]]

---

> [!warning] ⚖️ SCOPE & ETHICS
> Authorized engagements, labs, and cert study **only** (OSCP · CPTS · HTB · THM). Every technique is for systems you own or have **explicit written permission** to test. The badge on the door doesn't cover the house next to it.

<p align="center"><em>🦅 Fly high. Don't melt. — Icarus</em></p>

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[README|Field Manual]]
