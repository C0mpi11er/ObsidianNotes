---
cssclasses:
  - icarus
---

# 🗺️ ICARUS // MASTER INDEX
> 🏛️ [[🏛️ HOME]]  ·  📖 [[🦅ICARUS-FIELD-MANUAL-Heavy/README|Field Manual]]  ·  🕸️ [[PortSwigger_WebSecurity/README|Web Security]]  ·  🛠️ [[🗂️ UTILS_HUB]]

> [!icarus] The whole arsenal, on one page.
> Every hub and every high-value note, grouped by the kill chain. This is the fast-find index — `Ctrl/Cmd+F` this note, or bookmark the star ⭐ links. New in the latest update: ✨.

> [!oracle] "I have X, where do I go?"
> | I have / need… | Jump to |
> | :--- | :--- |
> | A plan / where to start | [[🗂️ START_HUB]] · [[🗺️ 00_Exam_Workflow]] |
> | An IP, nothing else | [[🗂️ RECON_HUB]] → [[🗂️ ENUM_HUB]] |
> | An open port/service | [[📜 Enum-Checklist]] |
> | A web app | [[🗂️ WEB_HUB]] · [[PortSwigger_WebSecurity/README\|PortSwigger]] |
> | A known product (WordPress, Jenkins…) | [[🗂️ APPS_HUB]] |
> | Creds to crack / spray | [[🗂️ CREDS_HUB]] |
> | A shell to catch/upgrade | [[🗂️ SHELLS_HUB]] ✨ |
> | Local root / SYSTEM | [[🗂️ LINPE_HUB]] · [[🗂️ WINPE_HUB]] |
> | A domain (AD) | [[🗂️ AD_HUB]] |
> | A second subnet (pivot) | [[🗂️ PIVOT_HUB]] ✨ |
> | To move file on/off target | [[🗂️ FT_HUB]] |
> | To write the report | [[🗂️ REPORT_HUB]] |
> | I'm stuck | [[🆘 05_WHEN_STUCK]] |

---

## 🏁 00 · START HERE
> [!abstract]- Expand
> ⭐ [[🗂️ START_HUB]] · [[🗺️ 00_Exam_Workflow]] · [[⚔️ 01_Attack_Methodology]] · [[🎯 02_Target_Tracking]] · [[03_Time_Management]] · [[📸 04_Evidence_Collection]] · [[🆘 05_WHEN_STUCK]] · [[📖 06_Glossary]]

## 🛰️ 01 · RECON
> [!abstract]- Expand
> ⭐ [[🗂️ RECON_HUB]] · [[🔄 Recon_flow]] · [[📡 01_Host_Discovery]] · [[🚪 02_Port_Discovery]] · [[🛠️ 03_Service_Enumeration]] · [[🌊 04_UDP]] · [[📇 05_DNS]] · [[🌐 06_OSINT]] · [[🗺️ 07_Attack_Surface]] · [[⚙️ Enum-Automation]]

## 🔍 02 · ENUMERATION (per-service)
> [!abstract]- Expand
> ⭐ [[🗂️ ENUM_HUB]] · [[🔄 Enum_flow]] · [[📜 Enum-Checklist]]
> **Services:** [[📁 01_FTP]] · [[🔐 02_SSH]] · [[📧 03_SMTP]] · [[📊 04_SNMP]] · [[🗄️ 05_NFS]] · [[🖥️ 06_IPMI]] · [[📂 07_SMB]] · [[📞 08_RPC]] · [[📖 09_LDAP]] · [[🛢️ 10_MSSQL]] · [[🐬 11_MySQL]] · [[🔴 12_Oracle]] · [[🖥️ 13_RDP]] · [[💻 14_WinRM]] · [[🌐 15_HTTP]] · [[🐘 PostgreSQL — 5432 -5433]] · [[🛢️ Redis]] · [[🗃️ SQLite3]]

## 🕸️ 03 · WEB (Field Manual)
> [!abstract]- Expand
> ⭐ [[🗂️ WEB_HUB]] · [[🔄 00_WEB_FLOW]] · [[🕵️ 01_Information_Gathering]] · [[📤 08_File_Upload]] · [[📂 09_File_Inclusion]] · [[💻 10_Command_Injection]] · [[💉 11_SQL_Injection]] · [[🎭 12_XSS]] · [[📄 13_XXE]] · [[🔢 14_IDOR]] · [[🔄 17_HTTP_Verb_Tampering]] · [[🌪️ Web-Fuzzing-Cheatsheet]]
> **GraphQL:** [[Discovery]] · [[# GraphQL IDOR & Broken Authorization]] · [[GraphQL Mutations & Privilege Escalation]] · [[Injection Attacks in GraphQL (SQLi & XSS)]] · [[GraphQL DoS & Batching Attacks]]

## 🏢 04 · COMMON APPS
> [!abstract]- Expand
> ⭐ [[🗂️ APPS_HUB]] · [[📝 WordPress]] · [[🟢 Joomla]] · [[💧 Drupal]] · [[🎩 Jenkins]] · [[🦊 GitLab]] · [[🐈 TOmcat]] · [[👻 Splunk]] · [[📈 PRTG]] · [[❄️ Cold-Fusion]] · [[🎫 osTicket Attacks]] · [[💉 Ldap-Injection]] · [[🔠 IIS_Tilde]] · [[🖥️ Thick-Client-Att&Creds]] · [[📦 Other-Wild-Apps]]

## 🔑 05 · CREDENTIALS & CRACKING
> [!abstract]- Expand
> ⭐ [[🗂️ CREDS_HUB]] · [[🐈 04_Hash_Cracking(HASHCAT)]] · [[🗝️ 04_Hash_Cracking(John)]] · [[🐧 05_Linux_Credentials]] · [[🪟 06_Windows_Credentials]] · [[🏰 12_NTDS]] · [[🧂 13_Pass_The_Hash]] · [[🎟️ 14_Pass_The_Ticket]] · [[📜 15_Pass_The_Certificate]] · [[🌐 16_Network_Credentials]] · [[📂 17_Share_Credentials]] · [[🔓 18_Cracking_Protected-Files]] · [[⚔️ 20_Active Directory Password Attacks]]

## 🐧 06 · LINUX PRIVESC
> [!abstract]- Expand
> ⭐ [[🗂️ LINPE_HUB]] · [[🔝LinPeas-Flow]] · [[📜  Linux Privilege Escalation Checklist]]
> **Perms:** [[🆔 02_SUID]] · [[🦸 01_SudoRights Abuse]] · [[🧢 03_Capabilities]] · [[👥 _Groups]]
> **Services:** [[⏰ 04_Cron]] · [[⚙️ 05_Services]] · [[📜 10_Logrotate]] · [[🐳 15_Docker]] · [[📦 16_LXD]] · [[☸️ 17_Kubernetes(k8)]]
> **Env:** [[🛣️ 08_Path_Hijacking]] · [[🃏 11_Wildcards]] · [[⛓️ 18_Restricted_Shells]]
> **Internal/0-day:** [[🌽 14_Kernel]] · [[🐍 09_Py_Library_Hijacking]] · [[👮 13_Polkit]] · [[🚰 _Dirty_Pipe]] · [[_Sudo_CVE]]

## 🪟 07 · WINDOWS PRIVESC
> [!abstract]- Expand
> ⭐ [[🗂️ WINPE_HUB]] · [[🔝WinPeas_Flow]] · [[📜 Windows Privilege Escalation Checklist]] · [[🎖️ 03_Privileges]]
> **OS attacks:** [[⚙️ 04_Services]] · [[🔓 08_Weak_Service_Permissions]] · [[💊 09_DLL_Hijacking]] · [[🛡️ 14_UAC]] · [[🌽 16_Kernel]]
> **Token/User privs:** [[🗄️ 10_SeBackup_SeRestore]] · [[💾 SeManageVolume]] · [[🚗 SeLoadDriver]] · [[Windows Priv (Seimpersonate)]]
> **Group privs:** [[👑 17_BuiltIn_Groups]] · [[🌐 Dns-Admins]] · [[🖨️ Print-Ops]] · [[🗄️ Server-OPs]] · [[HyperV-Admins]]
> **Cred hunt:** [[🔑 15_Credentials]] · [[🕵️ Credentials(Advanced)]] · [[💊 Pillaging]]

## 🏰 08 · ACTIVE DIRECTORY
> [!abstract]- Expand
> ⭐ [[🗂️ AD_HUB]] · [[🔄 00-AD-Flow]] · [[⚡ 0_AD_QUICKSTART]] · [[🎫 AD-Core-Concepts]] · [[📜 AD-Checklist]] · [[💯 Core-AD-Attacks]]
> **Enum:** [[👥 02_User_Enumeration]] · [[👥 03_Group_Enumeration]] · [[📜 04_Pass-Pol_Enumeration]] · [[📂 05_SMB]] · [[📖 07_LDAP]] · [[🩸 12_BloodHound]]
> **Attacks:** [[🕸️ 16_LLMNR_NBTNS]] · [[💦 09_Password_Spraying]] · [[🍖 10_ASREP_Roasting]] · [[🍖 11_Kerberoasting]] · [[📜 13_ACL_Abuse]] · [[🤝 14_Delegation]] · [[📜 15_ADCS]] · [[🌳 19_Trusts]] · [[🔄 20_DCSync]]
> **Tickets/Persist:** [[🪙 Golden-Ticket]] · [[🥈 Silver Ticket]] · [[🔏 Persistence]] · [[🚧 _Kerberos_double_hop_issue]]

## 🔀 09 · LATERAL MOVEMENT
> [!abstract]- Expand
> ⭐ [[🗂️ LATERAL_HUB]] · [[🐧 05_PsExec]] · [[🧙‍♂️ 04_WMIexec]] · [[🖥️ 03_RDP]] · [[🍘 CrackMapExec-Flow]] · [[🛜 NXC]]

## 🌉 10 · PIVOTING & TUNNELLING ✨
> [!abstract]- Expand
> ⭐ [[🗂️ PIVOT_HUB]] · [[🔄 00_PIVOT_WORKFLOW]] · [[🗺️ 01_Network_Discovery]]
> ✨ [[🔐 02_SSH_Tunneling]] · ✨ [[🦎 03_Ligolo-NG]] · ✨ [[🧅 04_Chisel]] · ✨ [[🧦 05_Proxychains_Socks_Sshuttle]] · ✨ [[📋 06_Port-Forwarding-Cheatsheet]]

## 📤 11 · FILE TRANSFER
> [!abstract]- Expand
> ⭐ [[🗂️ FT_HUB]] · [[🔄 _FT_Flow00]] · [[🐧 01_Linux]] · [[🪟 02_Windows]] · [[🥷 08_LOLBins-FT]] · [[🔒 _09_ProtectedFile-Transfer]] · [[🕵️ File Transfer Detection & Evasion]]

## 🐚 12 · SHELLS & PAYLOADS ✨
> [!abstract]- Expand
> ⭐ [[🗂️ SHELLS_HUB]] · [[🔄 00_Shell_Workflow]] · [[🕸️ 03_Web_Shells]]
> ✨ [[🐉 01_Reverse_Shell_Cheatsheet]] · ✨ [[🔧 02_TTY_Upgrade]] · ✨ [[🪟 04_Windows_Shells]]

## 🔭 13 · POST-EXPLOITATION
> [!abstract]- Expand
> ⭐ [[🗂️ POSTEX_HUB]] · [[01_Local_Enumeration]] · [[02_Credential_Hunting]] · [[03_Network_Discovery]] · [[04_Internal_Services]] · [[05_Data_Collection]] · [[06_Proof]] · [[07_Cleanup]]

## ⚡ 16 · QUICK REFERENCE
> [!abstract]- Expand
> ⭐ [[🗂️ QREF_HUB]] · [[💣 Popular-Exploits]] · [[🎯 ATT&CK_Index]] · [[🐧 02_Linux-bash]] · [[🪟 03_Windows-powershell]] · [[🐈 09_Hashcat]] · [[🕵️ John]] · [[🩸 Bloody-AD]] · [[🎫  Certipy Quick Ref]] · [[Gotchas !!]]
> **PowerView:** [[⚡ Power-View-Flow]] · [[Enumerating AD-Users]] · [[Enumerating AD Groups]] · [[Enumerating Computers]] · [[Enumerating Access Control List]] · [[GPO Enums]] · [[Enumarating Trust]]

## 📝 17 · REPORTING
> [!abstract]- Expand
> ⭐ [[🗂️ REPORT_HUB]] · [[01_Finding_Template]] · [[02_Evidence]] · [[03_Screenshots]] · [[04_Attack_Path]] · [[05_Command_Log]] · [[06_Final_Report]]

---

## 🕸️ PORTSWIGGER WEB SECURITY (one note per bug class)
> [!abstract]- Expand
> ⭐ [[PortSwigger_WebSecurity/README|PortSwigger Home]] · [[⚔️ OSCP_Master_Checklist]]
> [[💉 SQL-Injection]] · [[🍃 NoSQL-Injection]] · [[🎯 XSS]] · [[🌳 DOM-Based-Vulnerabilities]] · [[🖨️ SSTI]] · [[📄 XXE]] · [[📂 Path-Traversal]] · [[📤 File-Upload]] · [[💻 Command-Injection]] · [[🛰️ SSRF]] · [[🚪 Access-Control-&-IDOR]] · [[🔑 Authentication]] · [[🎫 JWT]] · [[🔓 OAuth]] · [[🎭 CSRF]] · [[🧬 Insecure-Deserialization]] · [[🚬 HTTP-Request-Smuggling]] · [[☠️ Web-Cache-Poisoning]] · [[🎣 Web-Cache-Deception]] · [[🏠 HTTP-Host-Header-Attacks]] · [[🧠 Business-Logic]] · [[🧦 WebSockets]] · [[🧪 Prototype-Pollution]] · [[🌐 CORS]] · [[📊 GraphQL]] · [[🔌 API-Testing]] · [[🕵️ Information-Disclosure]] · [[🖱️ Clickjacking]] · [[🏁 Race-Conditions]]

## 🛠️ LINUX UTILS / RED TEAM / TRACKERS
> [!abstract]- Expand
> ⭐ [[🗂️ UTILS_HUB]] · [[CallOuts]] · [[CPTS-CheatSheet-Commands]] · [[oscp]] · [[🎯 OSCP PREP — BOX TRACKER]] · [[Ports-ref]]
> **Red Team:** [[RED_Team_Fundamentals]] · [[C2 -> command and control frame work]] · [[OPSEC]] · [[🛡️ Ultimate Anonymity Guide for Covert Pentesting]]

---

> [!hubris] ⚖️ Scope
> Everything indexed here is for authorized engagements, labs, and certification study only. 🦅 Fly high — but only over your own sky.

> [!INFO] 🗂️ Navigation
> 🏛️ [[🏛️ HOME]] · 📖 [[🦅ICARUS-FIELD-MANUAL-Heavy/README|Field Manual]] · 🆕 [[✳️ CHANGELOG — HackingArticles Update]]
