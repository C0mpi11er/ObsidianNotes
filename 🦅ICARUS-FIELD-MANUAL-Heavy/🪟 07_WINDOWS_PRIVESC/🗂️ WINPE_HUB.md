# 🪟 WINDOWS PRIVESC — HUB

> [!TLDR] The job
> **Low-priv → SYSTEM.** Check your token privileges first — they're the fast lane.
>
> 📜 Checklist → [[📜 Windows Privilege Escalation Checklist]]  ·  🔝 Auto → [[🔝WinPeas_Flow]]  ·  🏠 [[README]]

---

## 🚀 FIRST MOVES

> [!example]
> 1. 🎖️ **`whoami /priv`** — this one command often ends the box. Match it to the table below.
> 2. 🧭 Situational awareness — users, patches, processes → [[🧭 Enum(Situation-Aware)]] · [[⚙️ Enum(Process-com)]]
> 3. 🔝 Then WinPEAS to confirm → [[🔝WinPeas_Flow]]
> 4. 💊 Loot as you go → [[💊 Pillaging]] · [[🔑 15_Credentials]]

---

## 🎖️ TOKEN PRIVILEGE → PLAY (check `whoami /priv` first)

> [!danger] The reflex table that wins Windows boxes
> | Privilege | Reflex |
> | :--- | :--- |
> | `SeImpersonate` / `SeAssignPrimaryToken` | 🥔 Potato → SYSTEM — [[🎭 11_SeImpersonate]] |
> | `SeDebugPrivilege` | Dump LSASS / inject — [[🐛 12_SeDebug]] |
> | `SeTakeOwnership` | Seize a protected file — [[📂 13_SeTakeOwnership]] |
> | `SeBackup` / `SeRestore` | Read `SAM`+`SYSTEM` / `NTDS.dit`, or overwrite a SYSTEM binary — [[🗄️ 10_SeBackup_SeRestore]] |
> | `SeLoadDriver` | BYOVD → kernel → SYSTEM — [[🚗 SeLoadDriver]] |
> | `SeManageVolume` | Full write on `C:\` → DLL hijack → SYSTEM — [[💾 SeManageVolume]] |

---

## 🧭 FINDING → LANE

> [!question]- What did enum give me? (expand)
>
> | Finding | Lane |
> | :--- | :--- |
> | Writable service binary/path | [[🔓 08_Weak_Service_Permissions]] · [[⚙️ 04_Services]] |
> | Missing DLL / writable dir | [[💊 09_DLL_Hijacking]] |
> | `AlwaysInstallElevated` / UAC | [[🛡️ 14_UAC]] |
> | Member of a privileged group | [[👑 17_BuiltIn_Groups]] + Group-Priv notes |
> | Creds in files/registry | [[🔑 15_Credentials]] · [[📄 Credentials(other-files)]] · [[🕵️ Credentials(Advanced)]] |
> | Old / unpatched kernel | [[🌽 16_Kernel]] |
> | Legacy / EOL OS | End-Life notes below |
> | Kiosk / Citrix lockdown | [[🏢 19 — Citrix & Kiosk Breakout]] |

---

## 👥 GROUP PRIVILEGES

> [!note]- Expand
> [[👑 17_BuiltIn_Groups]] · [[🗄️ Server-OPs]] · [[🖨️ Print-Ops]] · [[📜 Log-Read]] · [[🌐 Dns-Admins]] · [[HyperV-Admins]]

## 🦖 END-OF-LIFE TARGETS

> [!note]- Expand
> [[🖥️ Windows-Desktop]] · [[🗄️ Windows-Server]] · [[🦖 Legacy-Os]]

---

> [!tip] On a domain-joined box?
> Local SYSTEM is often just the on-ramp. Once you're SYSTEM, pivot straight to [[🗂️ AD_HUB]] — dump machine account, hunt cached creds, run BloodHound as the host.
