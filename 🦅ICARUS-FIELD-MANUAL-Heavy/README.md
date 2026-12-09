# 🦅 Icarus Field Manual

> [!TLDR]
> **Identify → Enumerate → Exploit → Foothold → PrivEsc → Credentials → Lateral → Pivot → Repeat**
>
> This is the home page. Lost? Start at [[🗺️ 00_Exam_Workflow]]. Stuck? → [[🆘 05_WHEN_STUCK]].

---

## 🧪 LAB CONVENTIONS (swap for your target)

Commands in this manual are written as **real worked examples**, not `<placeholders>`. They use the standard HTB Academy *Inlanefreight* lab so you can copy-paste and learn the shape, then substitute your own target.

| Token in commands | Means | Example value used |
| :--- | :--- | :--- |
| Domain | AD domain / realm | `INLANEFREIGHT.LOCAL` (DN `DC=INLANEFREIGHT,DC=LOCAL`) |
| Domain SID | for ticket forging | `S-1-5-21-3842939050-3880317879-2865463114` |
| DC | domain controller | `ACADEMY-EA-DC01` @ `172.16.5.5` |
| Child / forest trust | trust labs | `LOGISTICS.INLANEFREIGHT.LOCAL` · `FREIGHTLOGISTICS.LOCAL` |
| Low-priv user | your foothold creds | `forend : Klmcargo2` |
| Other users | spray / roast targets | `wley`, `backupadm`, `svc_*` |
| Member host | lateral-movement target | `172.16.5.25` |

> [!TIP]
> When you see `forend`, `172.16.5.5`, or `inlanefreight.local`, read it as **"my user / my DC / my domain."** Swap in your real values at run time.

---

## 🧯 PANIC JUMP (brain is hot)

| I need… | Go to |
| :--- | :--- |
| A plan / where to start | [[🗺️ 00_Exam_Workflow]] · [[⚔️ 01_Attack_Methodology]] |
| I'm stuck on a box | [[🆘 05_WHEN_STUCK]] |
| A port is open, what now | [[🔄 Enum_flow]] → service note in `02_ENUMERATION` |
| Got a web app | [[🔄 00_WEB_FLOW]] |
| Need a reverse shell | [[🔄 00_Shell_Workflow]] |
| Got creds, spread them | [[🍘 CrackMapExec-Flow]] |
| Low-priv on Linux | [[📜  Linux Privilege Escalation Checklist]] → [[🔝LinPeas-Flow]] |
| Low-priv on Windows | [[📜 Windows Privilege Escalation Checklist]] → [[🔝WinPeas_Flow]] |
| In a domain | [[🔄 00-AD-Flow]] → [[📜 AD-Checklist]] |
| Reached a new subnet | [[🔄 00_PIVOT_WORKFLOW]] |
| Need to move a file | [[🔄 _FT_Flow00]] |
| Capturing proof | [[📸 04_Evidence_Collection]] · [[06_Proof]] |
| Fast syntax lookup | [[💣 Popular-Exploits]] · `16_QUICK_REFERENCE` |

---

## 🗺️ THE KILL CHAIN (section by section)

### 🏁 00 — Start Here
Exam workflow, attack methodology, time management, target tracking, evidence, when stuck.
→ [[🗺️ 00_Exam_Workflow]] · [[⚔️ 01_Attack_Methodology]] · [[🎯 02_Target_Tracking]] · [[📸 04_Evidence_Collection]] · [[🆘 05_WHEN_STUCK]]

### 🛰️ 01 — Recon
Host discovery, ports, services, UDP, DNS, OSINT, attack surface.
→ [[🔄 Recon_flow]] · [[📡 01_Host_Discovery]] · [[🚪 02_Port_Discovery]] · [[🛠️ 03_Service_Enumeration]]

### 🔍 02 — Enumeration (per service)
FTP · SSH · SMTP · SNMP · NFS · IPMI · SMB · RPC · LDAP · MSSQL · MySQL · Oracle · Redis · RDP · WinRM · HTTP.
→ [[🔄 Enum_flow]] · [[📜 Enum-Checklist]]

### 🕸️ 03 — Web
Info gathering, file upload/inclusion, cmd injection, SQLi, XSS, XXE, IDOR, verb tampering, GraphQL, fuzzing.
→ [[🔄 00_WEB_FLOW]] · [[💉 11_SQL_Injection]] · [[🎭 12_XSS]] · [[📂 09_File_Inclusion]]

### 🏢 04 — Common Apps
WordPress · Joomla · Drupal · Tomcat · Jenkins · GitLab · Splunk · PRTG · osTicket · ColdFusion · LDAP-Injection · Thick clients · IIS tilde.

### 🔑 05 — Credentials
Hash cracking (Hashcat/John), PtH, PtT, PtC, NTDS, DCSync creds, Windows/Linux creds, protected files.
→ [[⚔️ 20_Active Directory Password Attacks]] (hub) · [[🧂 13_Pass_The_Hash]] · [[🎟️ 14_Pass_The_Ticket]]

### 🐧 06 — Linux PrivEsc
SUID, sudo, capabilities, cron, services, PATH, wildcards, Docker/LXD/k8s, kernel & 0-days (Dirty Pipe, Polkit, Netfilter).
→ [[📜  Linux Privilege Escalation Checklist]] · [[⚡ 00_QUICK_ENUM]] · [[🔝LinPeas-Flow]]

### 🪟 07 — Windows PrivEsc
Privileges (SeImpersonate/SeDebug/SeTakeOwnership), services, DLL hijack, UAC, kernel, group privs, cred hunting, pillaging, EOL.
→ [[📜 Windows Privilege Escalation Checklist]] · [[🔝WinPeas_Flow]]

### 🏰 08 — Active Directory
Core concepts, enum (user/group/SMB/RPC/LDAP), Kerberos, roasting, spraying, LLMNR, BloodHound, ACL abuse, delegation, ADCS, trusts, DCSync, tickets, persistence.
→ [[🔄 00-AD-Flow]] · [[⚡ 0_AD_QUICKSTART]] · [[📜 AD-Checklist]] · [[📖 _Trust_primer]]

### 🔀 09 — Lateral Movement
PsExec, WMIexec, RDP, NetExec/NXC, CrackMapExec flow.
→ [[🍘 CrackMapExec-Flow]]

### 🌉 10 — Pivoting
Network discovery, tunnelling workflow (Ligolo-ng / Chisel / SSH).
→ [[🔄 00_PIVOT_WORKFLOW]]

### 📤 11 — File Transfer
Linux/Windows, code-based, LOLBins, protected/encrypted, detection & evasion.
→ [[🔄 _FT_Flow00]]

### 🐚 12 — Shells & Payloads
Shell workflow, web shells.
→ [[🔄 00_Shell_Workflow]]

### 🔭 13 — Post-Exploitation
Local enum, credential hunting, network discovery, internal services, data collection, proof, cleanup.
→ [[01_Local_Enumeration]] · [[02_Credential_Hunting]] · [[06_Proof]] · [[07_Cleanup]]

### ⚡ 16 — Quick Reference
Hashcat, John, PowerView/SharpView, Certipy, Bloody-AD, popular exploits, gotchas, TAR, bash/PowerShell one-liners.
→ [[💣 Popular-Exploits]] · [[Gotchas !!]]

### 📝 17 — Reporting
Finding template, evidence, screenshots, attack path, command log, final report, trigger-based playbook.
→ [[01_Finding_Template]] · [[04_Attack_Path]] · [[06_Final_Report]]

---

> [!WARNING] Scope
> Authorized engagements, labs, and certification study only (OSCP / CPTS / HTB / THM). Use every technique here strictly against systems you own or have **explicit written permission** to test.
