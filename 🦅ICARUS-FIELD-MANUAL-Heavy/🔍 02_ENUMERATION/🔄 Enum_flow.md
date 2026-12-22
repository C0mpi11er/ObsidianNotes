---
tags:
  - oscp
  - cpts
  - penetration-testing
  - service-enumeration
  - network-enumeration
type: field-manual
status: reference
difficulty: intermediate
---

# 🧭 Network & Service Enumeration: Master Field Checklist
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ ENUM_HUB]]

> [!TLDR] 🎯 **Mission Control**  
> **Discover → Fingerprint → Enumerate → Correlate → Validate → Record**  
> A port is a *lead*, not a finding. For every reachable service, establish: **what it is, what is exposed, what access is permitted, what evidence supports the conclusion, and what remains unchecked**.

> [!DANGER] 🛑 **Rules of Engagement (ROE)**  
> Use active scans and authentication tests **only** against explicitly authorised targets. Start with low-impact discovery. Avoid broad brute force, password spraying, relay, exploit, file-write, or command-execution tests unless the ROE explicitly permits them.

---

## 📜 0. Golden Rules That Prevent Missed Findings

> [!CHECK] 🕵️ **Universal Enumeration Discipline**  
> - [ ] Keep a **host inventory** and **service inventory**; do not rely on terminal history.  
> - [ ] Scan **all TCP ports** before concluding a host has no other services.  
> - [ ] Scan UDP separately. `open|filtered` is inconclusive; investigate likely services.  
> - [ ] Re-scan every discovered port with service/version detection.  
> - [ ] Test both **IP address and hostname** for web/TLS services when relevant.  
> - [ ] Record redirects, TLS certificate names, virtual hosts, alternate ports, and related hosts.  
> - [ ] Check unauthenticated/anonymous access *before* authenticated enumeration.  
> - [ ] If credentials are discovered, record their source and validate *only* against in-scope services.  
> - [ ] Distinguish **observed**, **inferred**, and **confirmed**. A banner alone is not proof of a vulnerability.  
> - [ ] Revisit every service marked `unknown`, `filtered`, `unverified`, or `not checked`.

> [!INFO] 💡 **Placeholder Convention**  
> `172.16.5.25` = Target IP | `172.16.5.25` = Hostname | `inlanefreight.local` = Domain | `<PORTS>` = Discovered comma-separated ports | `forend` = Authorised username. *Replace placeholders before running commands.*

---

## 🔍 1. Phase A: Discover Hosts and Ports

> [!ABSTRACT] 🌐 **Phase Objective**  
> Map the attack surface comprehensively. Speed is secondary to completeness. If a scan is suspiciously empty, check routing/VPN, target reachability, and firewall filtering before assuming no ports are open.

#make cherry tree structuer
```
cat > ~/Pentest-Campaign.txt <<'EOF'
00 - Engagement & Scope
01 - Reconnaissance
 Domains & Subdomains
 DNS & WHOIS
 OSINT
 IP Addresses
02 - Enumeration
 Hosts & Ports
 Services
 Web Applications
 Directories & Endpoints
 Technologies
03 - Credentials & Secrets
 User Credentials
 Hashes & Tokens
 API Keys & Secrets
 Service Accounts
04 - Vulnerabilities
 Critical
 High
 Medium
 Low
 Informational
05 - Exploitation
 Initial Access
 Privilege Escalation
 Lateral Movement
 Impact Validation
06 - Attack Chains
 Attack Path 01
 Attack Path 02
 Business Impact
07 - Evidence
 Screenshots
 Requests & Responses
 Tool Output
 Evidence Index
08 - Findings & Remediation
 Finding Register
 Root Cause
 Recommendations
09 - Report
 Executive Summary
 Technical Findings
 Conclusion
10 - Retesting
 Fixed
 Unresolved
 Retest Evidence
EOF
```


> [!EXAMPLE] 🛠️ **Host Discovery & Full TCP Scan**
> ```bash
> # 0. make dir to make things org
>  mkdir -p {scans,loot,web,creds,exploits,screenshots,notes}
> 
> # 1. Discover live hosts on an authorised lab subnet
> sudo nmap -sn 172.16.5.0/23 -oA scans/discovery
> 
> # 2. Full TCP scan: all 65,535 ports (Use -T3 for stability)
> sudo nmap -Pn -p- --reason -T3 172.16.5.25 -oA scans/tcp_full 
> # faster check for labs 
> nmap -p- --min-rate 1000 -T4 -Pn 172.16.5.25 -oA scans/tcp_all
> 
> # 3. Extract ports into a variable for targeted scanning
> ports=$(cat scans/tcp_full.nmap | grep '^[0-9]' | cut -d '/' -f 1 | tr '\n' ',' | sed 's/,$//')
> 
> # 4. Targeted service/version scan on discovered ports ONLY
> sudo nmap -Pn -sC -sV --reason -p $ports 172.16.5.25 -oA scans/tcp_services
> 
> # 5. Common UDP ports (expand if clues justify it)
> sudo nmap -Pn -sU --top-ports 100 -sV --reason 172.16.5.25 -oA scans/udp_top100
> 
> # 6. Summarise open ports from grepable output
> grep -E '/open/' scans/tcp_full.gnmap
> ```

> [!CHECK] ✅ **Phase A Completion Gate**  
> - [ ] Full TCP scan completed and saved (`-oA` preserves normal, XML, and grepable).  
> - [ ] UDP top ports checked; additional UDP ports investigated when indicated.  
> - [ ] Every open port received service/version detection (`-sV -sC`).  
> - [ ] Filtered/ambiguous results reviewed rather than silently ignored.  

---

## 🏗️ 2. Phase B: Build the Host and Service Picture

> [!CHECK] 🕵️ **When to Check:** Immediately after initial port discovery, before deep web/service probing.  
> [!CHECK] 🕵️ **What to Check:** Hostnames, domains, OS clues, certificate SANs, redirects, server headers, and service relationships.

> [!EXAMPLE] 🛠️ **Name, DNS, TLS, and Web Clues**
> ```bash
> # Reverse lookup and common DNS records
> dig -x 172.16.5.25
> dig @172.16.5.5 inlanefreight.local A
> dig @172.16.5.5 inlanefreight.local MX
> dig @172.16.5.5 inlanefreight.local TXT
> dig @172.16.5.5 _ldap._tcp.dc._msdcs.inlanefreight.local SRV
> 
> # TLS certificate and supported ciphers
> nmap -p 443 --script ssl-cert,ssl-enum-ciphers 172.16.5.25
> openssl s_client -connect 172.16.5.25:443 -servername 172.16.5.25 -showcerts </dev/null
> 
> # HTTP headers, redirects, and technology clues
> curl -sS -D headers.txt -o page.html -L http://172.16.5.25/
> whatweb http://172.16.5.25/
> httpx -u http://172.16.5.25/ -status-code -title -tech-detect -follow-redirects
> ```
> - [ ] Add discovered hostnames to local name resolution (`/etc/hosts`) only when needed and authorised.  
> - [ ] Check web services on **all discovered HTTP(S) ports**, not only 80/443.  
> - [ ] Track relationships: *web app ↔ API ↔ database ↔ file share ↔ identity service*.

---

## 🌐 3. Phase C: Web Application Enumeration

> [!CHECK] 🕵️ **When to Check:** Upon identifying any HTTP/HTTPS service.  
> [!CHECK] 🕵️ **What to Check (In Order):**  
> 1. [ ] Browse manually first: map pages, forms, roles, cookies, redirects, and authentication.  
> 2. [ ] Fingerprint framework/CMS, server, language, API patterns, and client-side bundles.  
> 3. [ ] Enumerate directories **and files**; tune extensions to the stack.  
> 4. [ ] Check virtual hosts and hostname-based routing.  
> 5. [ ] Inspect `robots.txt`, `sitemap.xml`, `security.txt`, JS, source maps, comments, backups, and exposed repo metadata.  
> 6. [ ] Identify parameters in query strings, forms, JSON bodies, headers, and cookies.  
> 7. [ ] Compare anonymous vs authenticated behaviour and different user roles.  
> 8. [ ] Check access control/IDOR, path traversal, injection, upload handling, SSRF, and business logic manually in a proxy.  
> 9. [ ] Verify apparent discoveries: `200 OK` may be a soft-404; compare body, size, and content.  
> 10. [ ] Record endpoints and parameters even when no issue is found.

> [!EXAMPLE] 🛠️ **Core Web Commands**
> ```bash
> # Headers and technology
> curl -sS -D - -o /dev/null -L http://172.16.5.25/
> whatweb http://172.16.5.25/
> 
> # Directory and file discovery (preferred)
> feroxbuster -u http://172.16.5.25/ \
>   -w /usr/share/seclists/Discovery/Web-Content/raft-medium-directories.txt \
>   -x php,asp,aspx,jsp,html,js,json,txt,bak,old,zip,conf \
>   -o web/ferox.txt
> 
> # Virtual-host discovery (adjust wordlist/domain)
> # First find baseline size, then:
> ffuf -u http://172.16.5.25/ -H 'Host: FUZZ.inlanefreight.local' -w <VHOST_WORDLIST> -ac
> 
> # Common metadata and exposed artefacts loop
> for p in robots.txt sitemap.xml .well-known/security.txt .git/HEAD .env backup.zip phpinfo.php; do
>   printf '%-30s ' "$p"
>   curl -s -o /dev/null -w '%{http_code} %{size_download}\n' "http://172.16.5.25/$p"
> done
> ```
> [!WARNING] ⚠️ **Response Codes are Clues, Not Proof:** A `200 OK` does not mean a file is readable or sensitive. Confirm the actual content safely.

### 🧩 Web Platform Branches
> [!NOTE] 📌 **Platform-Specific Focus Areas**  
> - **WordPress:** Identify core/theme/plugin versions. Review exposed REST routes, login, uploads. Use `wpscan --url http://172.16.5.25/ --enumerate p,t --plugins-detection passive`.  
> - **Drupal/Joomla:** Identify version and enabled modules. Check common public metadata paths only as leads.  
> - **Git/SVN Exposure:** Confirm repository metadata is accessible. Inspect history, branches, deleted files, config, and secrets.  
> - **IIS/WebDAV:** Fingerprint methods. Establish whether write permissions exist using an approved harmless test only.  
> - **Tomcat/Jenkins/Java:** Identify manager/admin endpoints, anonymous access, exposed APIs, script consoles. Treat console access as high impact.  
> - **APIs:** Inspect OpenAPI/Swagger artefacts, route names, object IDs, role boundaries, pagination, and auth differences.  
> - **TLS/HTTP:** Note expired/mismatched certificates, legacy protocols/ciphers, missing security headers, and cleartext redirects.

---

## ⚙️ 4. Phase D: Service-by-Service Checks

> [!ABSTRACT] 🔄 **The Service Loop**  
> **Identify → Check anonymous/default access → Enumerate exposed data/features → Check permissions → Correlate version/config → Validate safely → Record evidence.**

### 📁 FTP / TFTP (TCP 21, UDP 69)
> [!CHECK] 🕵️ **What to Check:** Anonymous access, readable directories, backup archives, source code, configs, keys, and FTPS/TLS support.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> nmap -sV -p 21 --script ftp-syst,ftp-anon 172.16.5.25
> nmap -sU -p 69 --script tftp-enum 172.16.5.25
> ftp 172.16.5.25 # or lftp 172.16.5.25
> ```
> [!WARNING] ⚠️ **Pitfall:** FTP is not SFTP and may expose credentials/data in cleartext. Do not infer write access from successful login; confirm effective permissions.

### 🪟 SMB / NetBIOS (TCP 139, 445)
> [!CHECK] 🕵️ **What to Check:** Null/guest access, share read/write rights, SYSVOL/NETLOGON, scripts, deployment files, SMB dialects, and signing status.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> nmap -p 139,445 --script smb-protocols,smb-os-discovery,smb-security-mode 172.16.5.25
> smbclient -L //172.16.5.25/ -N
> smbmap -H 172.16.5.25
> enum4linux-ng -A 172.16.5.25
> netexec smb 172.16.5.25 -u '' -p '' --shares
> netexec smb 172.16.5.25 -u 'forend' -p 'Klmcargo2' --shares --users --groups --pass-pol
> ```
> [!WARNING] ⚠️ **Interpretation:** Signing disabled is not proof that relay is feasible. Confirm target protections separately. A share listing does not prove read/write access.

### 📂 NFS / RPC (TCP/UDP 111, 2049)
> [!CHECK] 🕵️ **What to Check:** Export paths, client restrictions, read/write access, file ownership, and sensitive files.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> rpcinfo -p 172.16.5.25
> showmount -e 172.16.5.25
> nmap -sV -p 111,2049 --script nfs-showmount,nfs-ls,nfs-statfs 172.16.5.25
> sudo mkdir -p /mnt/nfs
> sudo mount -t nfs -o ro,nolock 172.16.5.25:/<EXPORT> /mnt/nfs
> find /mnt/nfs -maxdepth 4 -type f -ls
> sudo umount /mnt/nfs # CLEANUP
> ```

### 🔄 Rsync (TCP 873)
> [!CHECK] 🕵️ **What to Check:** Module names, anonymous listing, readable paths, backup contents.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> nmap -sV -p 873 --script rsync-list-modules 172.16.5.25
> rsync --list-only rsync://172.16.5.25/<MODULE>/
> rsync -av rsync://172.16.5.25/<MODULE>/ ./rsync_dump/
> ```

### 🌍 DNS (TCP/UDP 53)
> [!CHECK] 🕵️ **What to Check:** A/AAAA, MX, NS, TXT, SRV, reverse DNS, subdomains, zone-transfer exposure, and recursion availability.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> dig @172.16.5.5 inlanefreight.local ANY
> dig @172.16.5.5 _ldap._tcp.dc._msdcs.inlanefreight.local SRV
> dig axfr @172.16.5.5 inlanefreight.local
> ```
> [!INFO] 💡 **Note:** AXFR failure does not mean DNS enumeration is complete. Use certificate names and app references to expand the hostname list.

### 📧 SMTP / POP3 / IMAP (TCP 25, 465, 587, 110, 143, 993, 995)
> [!CHECK] 🕵️ **What to Check:** SMTP capabilities, STARTTLS, certificate, auth mechanisms, relay policy, and mailbox access (with authorised creds).  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> nmap -sV -p 25,587 --script smtp-commands,smtp-ntlm-info 172.16.5.25
> openssl s_client -starttls smtp -connect 172.16.5.25:587 -crlf
> ```

### 📊 SNMP (UDP 161/162)
> [!CHECK] 🕵️ **What to Check:** Version, community-string exposure, system details, interfaces, routes, processes, and users.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> snmpwalk -v2c -c 'public' 172.16.5.25 1.3.6.1.2.1.1
> snmpwalk -v2c -c 'public' 172.16.5.25 1.3.6.1.2.1.25.4.2.1.2
> ```
> [!WARNING] ⚠️ **Pitfall:** Prefer read-only queries. Do not issue SET operations.

### 🏰 LDAP / Active Directory / Kerberos (TCP/UDP 389, 636, 3268, 3269; 88)
> [!CHECK] 🕵️ **What to Check:** Domain/DC names, naming contexts, users, groups, descriptions, SPNs, password policy, delegation, and readable SYSVOL/NETLOGON.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> ldapsearch -x -H ldap://172.16.5.5 -s base namingcontexts defaultNamingContext
> ldapsearch -x -H ldap://172.16.5.25 -b 'DC=inlanefreight.local,DC=<TLD>' '(objectClass=user)' sAMAccountName description
> netexec ldap 172.16.5.5 -u 'forend' -p 'Klmcargo2' --users --groups --pass-pol --trusted-for-delegation
> ```
> [!DANGER] 🚫 **Warning:** Kerberos password testing is policy-sensitive. Do not spray without explicit approval and lockout-policy review.

### 🔐 SSH (TCP 22+)
> [!CHECK] 🕵️ **What to Check:** Version, supported algorithms, host keys, auth methods, and exposed private keys/backups.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> nmap -sV -p 22 --script ssh-hostkey,ssh2-enum-algos 172.16.5.25
> ssh -vvv forend@172.16.5.25
> ```

### 🖥️ RDP / WinRM / VNC / Telnet (TCP 3389, 5985/5986, 5900+, 23)
> [!CHECK] 🕵️ **What to Check:** RDP NLA, TLS/certificate, WinRM HTTP vs HTTPS, VNC auth, and cleartext protocol risks.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> nmap -sV -p 3389 --script rdp-enum-encryption,rdp-ntlm-info 172.16.5.25
> nmap -sV -p 5985,5986 172.16.5.25
> ```

### 🗄️ Databases (MSSQL 1433, MySQL 3306, PostgreSQL 5432, Oracle 1521)
> [!CHECK] 🕵️ **What to Check:** Version, auth mode, TLS, default/anonymous access, current identity, roles/grants, and accessible schemas.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> nmap -sV -p 1433 --script ms-sql-info,ms-sql-ntlm-info 172.16.5.25
> impacket-mssqlclient 'inlanefreight.local/forend:Klmcargo2@172.16.5.25' -windows-auth
> ```
> [!WARNING] ⚠️ **Pitfall:** RCE and file read/write require specific privileges. Do not assume they are enabled just because the port is open.

### 🗃️ NoSQL / Cache (Redis 6379, MongoDB 27017, Memcached 11211, Elasticsearch 9200)
> [!CHECK] 🕵️ **What to Check:** Authentication, network exposure, version, data/index names, and effective read/write permissions.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> redis-cli -h 172.16.5.25 PING
> redis-cli -h 172.16.5.25 INFO server
> curl -sS 'http://172.16.5.25:9200/_cat/indices?v'
> ```
> [!DANGER] 🚫 **Warning:** Do not change Redis config, write SSH keys, or modify DB contents as an enumeration step. Sample only minimum data.

### 🛰️ Commonly Missed Services (IPMI, Docker, K8s, MQTT, RMI, SIP)
> [!CHECK] 🕵️ **When to Check:** When ports 623, 2375, 6443, 1883, 1099, or 5060 are discovered.  
> [!EXAMPLE] 🛠️ **Commands**
> ```bash
> nmap -sU -p 623 --script ipmi-version,ipmi-cipher-zero 172.16.5.25
> curl -sS -i http://172.16.5.25:2375/version # Docker
> curl -k -i https://172.16.5.25:6443/version # K8s
> nmap -sV -p 1099 --script rmi-dumpregistry 172.16.5.25
> ```

---

## 🔑 5. Credentials and Collected-File Review

> [!CHECK] 🕵️ **When to Check:** Continuously during enumeration and immediately upon finding a secret.  
> [!CHECK] 🕵️ **What to Check:**  
> - [ ] Record where it came from, when found, and the associated host/app.  
> - [ ] Identify likely owner, type, scope, and whether it may be expired/decoy.  
> - [ ] Validate *only* against authorised in-scope services; avoid broad spraying.  
> - [ ] Record each successful service/account pair separately.  
> - [ ] Protect raw secrets; redact them from notes and final reports.

> [!EXAMPLE] 🛠️ **Organise and Search Authorised Loot**
> ```bash
> mkdir -p loot/172.16.5.25/{scans,web,smb,ftp,nfs,ldap,db,creds,notes,evidence}
> 
> # Search collected files for likely secret indicators
> grep -RniE 'password|passwd|secret|token|api[_-]?key|private key|cpassword|connectionString' \
>   loot/172.16.5.25/ > loot/172.16.5.25/notes/secret-hits.txt
> 
> # Hash evidence files for integrity
> find loot/172.16.5.25/evidence -type f -print0 | sort -z | xargs -0 -r sha256sum > loot/172.16.5.25/evidence/SHA256SUMS.txt
> ```

---

## ⚖️ 6. Triage: Turn Observations into Defensible Findings

> [!ABSTRACT] 📊 **Analytical Triage Matrix**  
> Use this to challenge your own assumptions before declaring a vulnerability.

| 🔍 Observation | 🕵️ Next Check | 🛑 Do Not Assume |
| :--- | :--- | :--- |
| **Port is open** | Fingerprint service/version; enumerate functionality. | Open port means vulnerable. |
| **Banner matches a CVE** | Verify exact build, configuration, and safe applicability. | Banner alone proves the CVE. |
| **Anonymous login works** | Identify exactly what can be read/written. | Login success means critical impact. |
| **SMB signing disabled** | Assess relay prerequisites and target-side protections. | Relay is automatically possible. |
| **Web path returns 200** | Compare body, size, redirects, and actual content. | 200 means a real, sensitive file. |
| **Database accepts connection** | Identify user, grants, schemas, and accessible data. | Reachability means RCE. |
| **LDAP exposes users** | Check attributes, permissions, policy, and sensitivity. | User enumeration alone is critical. |
| **NFS export is listed** | Verify effective access and permissions. | Listing means writable. |
| **SNMP responds** | Enumerate permitted OIDs and data exposure. | Community access means privileged control. |
| **Secret is found** | Trace provenance and validate minimally. | Secret is valid or reusable everywhere. |
| **Scanner reports vuln** | Reproduce the relevant condition safely. | Tool severity equals demonstrated impact. |

> [!SUCCESS] 🏆 **Minimum Evidence for a Finding**  
> Target + port/URL; timestamp; exact command/request; relevant raw output/screenshot; observed condition; repeatable validation; demonstrated impact; remediation; limitations; and cleanup. *Distinguish confirmed findings from unverified leads.*

---

## 🏁 7. Final "Nothing Missed" Gate

> [!CHECK] ✅ **Discovery Gate**  
> - [ ] All in-scope hosts recorded.  
> - [ ] Full TCP scan saved for every host.  
> - [ ] UDP scan completed and ambiguous results reviewed.  
> - [ ] Every open port fingerprinted; alternate ports reviewed.  
> - [ ] Hostnames, DNS records, TLS names, redirects, and virtual hosts correlated.  

> [!CHECK] ✅ **Services Gate**  
> - [ ] Anonymous/default access checked where relevant.  
> - [ ] Authentication methods and effective permissions recorded.  
> - [ ] Shares, exports, directories, APIs, database schemas, and identity metadata checked.  
> - [ ] Common missed services (SNMP, NFS, rsync, LDAP/GC, IPMI, Docker/K8s, RMI, MQTT, SIP, VNC) considered.  
> - [ ] Versions/CVEs correlated with actual builds and configuration.  

> [!CHECK] ✅ **Web and Identity Gate**  
> - [ ] Manual browsing and proxy capture completed.  
> - [ ] Directories, files, parameters, APIs, JS/source maps, backups, and repo metadata checked.  
> - [ ] Authentication, roles, object-level access, and business logic compared.  
> - [ ] Domain/DC, users/groups, policy, SPNs, delegation, trusts, AD CS/LAPS clues, SYSVOL/NETLOGON considered (if AD is present).  

> [!CHECK] ✅ **Evidence and Closeout Gate**  
> - [ ] Every service has a status: **enumerated**, **not applicable**, **blocked**, or **needs follow-up**.  
> - [ ] All commands/output saved and findings linked to evidence.  
> - [ ] Secrets stored securely and redacted in reporting.  
> - [ ] Temporary files, mounts, listeners, and approved test artefacts cleaned up.  
> - [ ] Unchecked areas and limitations explicitly documented.  

> [!TLDR] 🧠 **Final Field Rule**  
> **Do not move on because you ran a tool.**  
> Move on when you can explain the service, its exposure, its effective permissions, the evidence you collected, and what remains unknown.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ ENUM_HUB]]  ·  Manual home → [[README]]

