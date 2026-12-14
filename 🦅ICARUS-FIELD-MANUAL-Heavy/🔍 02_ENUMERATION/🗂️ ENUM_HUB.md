# 🔍 ENUMERATION — HUB

> [!TLDR] The job
> **Squeeze every open port for creds, versions, and footholds before you touch a single exploit.** Enumeration *is* the exploit, most of the time.
>
> 🔄 Flow → [[🔄 Enum_flow]]  ·  📜 Checklist → [[📜 Enum-Checklist]]  ·  🏠 [[README]]

---

## 🚀 FIRST MOVES

> [!example]
> 1. 🛠️ Confirm versions: `nmap -sC -sV -p<ports> <ip>` — a version number is often a CVE.
> 2. 📓 Open the note for **each** open service below and run its checklist.
> 3. 🔑 Log every username, share, path, and banner into [[🎯 02_Target_Tracking]] — they feed [[🗂️ CREDS_HUB]] and [[🗂️ AD_HUB]].

---

## 🚪 PORT → NOTE (jump table)

> [!question]- Which port is open? (expand)
>
> | Port(s) | Service | Note |
> | :--- | :--- | :--- |
> | 21 | FTP | [[📁 01_FTP]] |
> | 22 | SSH | [[🔐 02_SSH]] |
> | 25/465/587 | SMTP | [[📧 03_SMTP]] |
> | 161/udp | SNMP | [[📊 04_SNMP]] |
> | 111/2049 | NFS | [[🗄️ 05_NFS]] |
> | 623/udp | IPMI | [[🖥️ 06_IPMI]] |
> | 139/445 | SMB | [[📂 07_SMB]] |
> | 135/593 | RPC | [[📞 08_RPC]] |
> | 389/636/3268 | LDAP | [[📖 09_LDAP]] |
> | 1433 | MSSQL | [[🛢️ 10_MSSQL]] |
> | 3306 | MySQL | [[🐬 11_MySQL]] |
> | 1521 | Oracle | [[🔴 12_Oracle]] |
> | 3389 | RDP | [[🖥️ 13_RDP]] |
> | 5985/5986 | WinRM | [[💻 14_WinRM]] |
> | 80/443/8080 | HTTP(S) | [[🌐 15_HTTP]] → [[🗂️ WEB_HUB]] |
> | 6379 | Redis | [[🛢️ Redis]] |

---

## ⚡ HIGH-VALUE REFLEXES

> [!danger] See it → do it
> - 📂 **SMB (445)** → null/guest session, list shares, spider for creds. Loudest free win on the box.
> - 📖 **LDAP (389)** → anonymous bind → dump users/groups → feed [[🗂️ AD_HUB]].
> - 🗄️ **NFS (2049)** → `showmount -e`; `no_root_squash` = privesc later.
> - 🛢️ **MSSQL (1433)** → try `sa`; sysadmin → `xp_cmdshell` RCE.
> - 📊 **SNMP (161)** → community `public` → walk for creds, processes, routes.
> - 📧 **SMTP (25)** → `VRFY`/`RCPT` user enumeration → username list for roasting.

---

> [!tip] Don't skip UDP
> SNMP and IPMI live on UDP and hand out creds for free. If TCP is thin, `nmap -sU --top-ports 100` before you declare the box empty. See [[🌊 04_UDP]] in Recon.
