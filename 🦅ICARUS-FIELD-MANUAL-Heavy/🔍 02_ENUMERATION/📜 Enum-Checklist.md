# 🔍 01 — RECONNAISSANCE & UNIVERSAL ENUMERATION
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ ENUM_HUB]]

> [!TLDR]\
> **MISSION:** Establish scope → Discover assets → Identify attack surfaces → Enumerate services → Identify weaknesses → Validate attack paths → Document evidence.
>
> **CORE RULE:** Enumeration is not port scanning. Every discovered service is a new investigation path. Identify its purpose, configuration, accessible resources, authentication mechanisms, trust relationships and potential weaknesses.
>
> **METHODOLOGY:**
>
> 1. SCOPE & PREPARATION
> 2. HOST DISCOVERY
> 3. TCP / UDP PORT DISCOVERY
> 4. SERVICE IDENTIFICATION
> 5. SERVICE-SPECIFIC ENUMERATION
> 6. WEB APPLICATION ENUMERATION
> 7. IDENTITY & CREDENTIAL ENUMERATION
> 8. VULNERABILITY VALIDATION
> 9. PIVOTING & ATTACK-PATH ANALYSIS
> 10. DOCUMENTATION & REASSESSMENT

---

# PHASE 0 — SCOPE & PREPARATION

> [!CHECK]
>
> - Identify authorized targets, IP ranges, domains and exclusions.
> - Determine whether the engagement is external, internal, black-box or assumed-breach.
> - Identify permitted testing techniques and prohibited actions.
> - Record VPN connectivity, routing and available interfaces.
> - Identify your attacking machine IP and network interface.
> - Create a structured directory for evidence and scan results.
> - Establish a command log and target inventory.

> [!EXAMPLE] Directory Structure
>
> ```
> mkdir -p ~/pentest/{scans,loot,web,creds,exploits,screenshots,notes}
> cd ~/pentest
>
> ip -br a
> ip route
> ip neigh
> ```

> [!WARNING]\
> Do not assume every discovered IP, hostname, subdomain or adjacent network is in scope. Discovery does not grant authorization to test it.

# PHASE 1 — PASSIVE RECONNAISSANCE & OSINT

**WHEN:** External assessments involving domains, organizations, public infrastructure or exposed repositories.

> [!CHECK]
>
> - Domain registration and DNS intelligence.
> - Public subdomains and associated IP addresses.
> - Historical DNS records and archived web content.
> - Publicly exposed repositories and source code.
> - Employee usernames, email formats and public account names.
> - Public technology and infrastructure disclosures.
> - Leaked credentials and exposed secrets, where authorized.
> - Certificate Transparency records.

> [!EXAMPLE] Domain Intelligence
>
> ```
> whois inlanefreight.local
> dig any inlanefreight.local
> dig NS inlanefreight.local
> dig MX inlanefreight.local
> dig TXT inlanefreight.local
> ```
>
> [!EXAMPLE] Subdomain Enumeration
>
> ```
> subfinder -d inlanefreight.local -all -o subfinder.txt
> amass enum -passive -d inlanefreight.local -o amass.txt
>
> cat subfinder.txt amass.txt | sort -u > subdomains.txt
> ```
>
> [!EXAMPLE] Certificate Transparency
>
> ```
> curl -s "https://crt.sh/?q=%25.inlanefreight.local&output=json" \
> | jq -r '.[].name_value' | sort -u
> ```
>
> [!EXAMPLE] Technology Identification
>
> ```
> whatweb <url>
> ```
>
> [!EXAMPLE] Public Repository Secret Hunting
>
> ```
> trufflehog github --repo <repository_url>
> gitleaks git <repository_path>
> ```

> [!ABSTRACT]\
> Passive reconnaissance is primarily useful for external engagements. Do not waste OSCP lab time performing extensive public OSINT against an isolated machine when direct enumeration is available.

---

# PHASE 2 — HOST DISCOVERY

**OBJECTIVE:** Identify every reachable host before investigating individual services.

> [!CHECK]
>
> - Identify your local subnet and routing table.
> - Identify the network gateway and neighboring devices.
> - Perform ARP discovery on directly connected networks.
> - Perform ICMP discovery across authorized ranges.
> - Test alternative discovery probes when ICMP is filtered.
> - Record discovered IPs, MAC addresses and hostnames.
> - Identify potentially filtered or unresponsive hosts.

> [!EXAMPLE] Identify Network
>
> ```
> ip -br a
> ip route
> ```
>
> [!EXAMPLE] Local Network Discovery
>
> ```
> sudo arp-scan -l
> sudo netdiscover -r 172.16.5.0/23
> ```
>
> [!EXAMPLE] Nmap Host Discovery
>
> ```
> nmap -sn 172.16.5.0/23
>
> # Alternative discovery probes
> nmap -sn -PE -PP -PM 172.16.5.0/23
> nmap -sn -PS22,80,443,445 172.16.5.0/23
> nmap -sn -PA80,443,445 172.16.5.0/23
> ```
>
> [!EXAMPLE] Save Live Hosts
>
> ```
> nmap -sn 172.16.5.0/23 -oA scans/host_discovery
> ```

> [!WARNING]\
> A failed ping does not mean a host is offline. ICMP may be blocked, filtered or deprioritized. For a known target, use `-Pn` to skip host discovery.

---

# PHASE 3 — PORT DISCOVERY & SERVICE IDENTIFICATION

**OBJECTIVE:** Find exposed TCP and UDP services without prematurely narrowing your attack surface.

## 3.1 TCP Enumeration

> [!CHECK]
>
> - Perform a full TCP port scan (1–65535).
> - Identify open, closed and filtered ports.
> - Identify service versions and banners.
> - Identify default scripts and service configurations.
> - Investigate unexpected and high-numbered ports.
> - Rescan discovered ports individually where necessary.

> [!EXAMPLE] Fast TCP Discovery
>
> ```
> nmap -p- --min-rate 1000 -T4 -Pn 172.16.5.25 -oA scans/tcp_all
> ```
>
> [!EXAMPLE] Service Enumeration
>
> ```
> nmap -sC -sV -p <ports> -Pn 172.16.5.25 -oA scans/tcp_services
> ```
>
> [!EXAMPLE] Comprehensive TCP Scan
>
> ```
> nmap -p- -sC -sV -Pn 172.16.5.25 -oA scans/tcp_full
> ```
>
> [!EXAMPLE] Alternative Port Discovery
>
> ```
> rustscan -a 172.16.5.25 --ulimit 5000 -- -sV -sC -Pn
> ```
>
> [!EXAMPLE] Masscan (Large Authorized Ranges)
>
> ```
> sudo masscan 172.16.5.0/23 -p1-65535 --rate 1000 -oL scans/masscan.txt
> ```

## 3.2 UDP Enumeration

UDP is frequently overlooked. DNS, SNMP, TFTP, NTP and other services may expose information unavailable over TCP.

> [!CHECK]
>
> - Scan common UDP ports.
> - Investigate `open|filtered` results.
> - Identify service-specific responses.
> - Expand the scan when the environment suggests additional UDP services.

> [!EXAMPLE] UDP Discovery
>
> ```
> sudo nmap -sU --top-ports 100 -Pn 172.16.5.25 -oA scans/udp_top100
>
> # Targeted UDP investigation
> sudo nmap -sU -sV -p <ports> -Pn 172.16.5.25 -oA scans/udp_services
>
> # Extended UDP scan
> sudo nmap -sU --top-ports 1000 -Pn 172.16.5.25 -oA scans/udp_top1000
> ```

## 3.3 Nmap Follow-up & Verification

> [!CHECK]
>
> - Confirm every discovered port.
> - Identify the actual service rather than relying solely on port numbers.
> - Investigate unexpected banners and non-standard ports.
> - Use targeted NSE scripts where appropriate.
> - Investigate filtered ports using alternative probes if justified.

> [!EXAMPLE] NSE Enumeration
>
> ```
> nmap -sC -sV -p <ports> 172.16.5.25
>
> # Targeted vulnerability checks
> nmap --script vuln -p <ports> 172.16.5.25
>
> # Service-specific script discovery
> nmap --script-help "smb-*"
> nmap --script-help "http-*"
> ```

> [!WARNING]\
> `--min-rate`, `-T4` and aggressive scanning can cause packet loss or missed results on unstable networks. Increase speed only when the environment can handle it. UDP `open|filtered` is not proof of an open service.
>
> `--script vuln` is not a substitute for manual vulnerability verification. Review individual scripts and their potential impact before executing them.

## 3.4 Output Organization

> [!EXAMPLE]
>
> ```
> # Full output formats
> nmap -p- -sC -sV 172.16.5.25 -oA scans/target_full
>
> # Extract open ports
> grep -E 'Ports:|open' scans/*.gnmap
> ```
>
> **Maintain:**
>
> - `tcp_all`: Full TCP discovery.
> - `tcp_services`: Detailed service information.
> - `udp_top100`: Initial UDP discovery.
> - `udp_services`: Targeted UDP investigation.
> - `live_hosts.txt`: Discovered hosts.
> - `loot/`: Files, credentials and extracted information.

---

# PHASE 4 — SERVICE-SPECIFIC ENUMERATION

**RULE:** Every open port gets investigated. Never stop at identifying the service version.

## 4.1 SMB — 139 / 445

**Investigate:** Null sessions, anonymous access, shares, permissions, users, groups, domain information, signing, SMB dialects and exposed files.

> [!EXAMPLE] Enumeration
>
> ```
> nmap --script smb-protocols,smb-security-mode,smb-os-discovery -p139,445 172.16.5.25
>
> enum4linux-ng -A 172.16.5.25
>
> smbclient -L //172.16.5.25/ -N
>
> nxc smb 172.16.5.25
> nxc smb 172.16.5.25 -u '' -p ''
> nxc smb 172.16.5.25 -u 'guest' -p ''
> nxc smb 172.16.5.25 -u 'forend' -p 'Klmcargo2' --shares
> ```
>
> [!EXAMPLE] Share Access
>
> ```
> smbclient //172.16.5.25/<share> -N
>
> smbclient //172.16.5.25/<share> -U 'forend'
> ```
>
> [!CHECK]
>
> - Enumerate accessible shares.
> - Check read/write permissions.
> - Search for configuration files, backups and credentials.
> - Inspect scripts, documents and deployment files.
> - Identify domain users and groups.
> - Check SMB signing and protocol versions.
> - Identify sensitive files and potential credential reuse.

## 4.2 FTP — 21

**Investigate:** Anonymous access, writable directories, exposed files, credentials and cleartext transfer.

> [!EXAMPLE]
>
> ```
> nmap -sV -sC -p21 172.16.5.25
>
> ftp 172.16.5.25
> ```
>
> ```
> Name: anonymous
> Password: anonymous
> ```
>
> [!CHECK]
>
> - Test anonymous authentication.
> - Enumerate accessible directories.
> - Check download and upload permissions.
> - Search for backups, credentials and configuration files.
> - Identify FTP mode and transfer restrictions.
> - Investigate version-specific vulnerabilities.

## 4.3 SSH — 22

**Investigate:** Authentication methods, usernames, supported algorithms, version, keys and configuration.

> [!EXAMPLE]
>
> ```
> nmap -sV -sC -p22 172.16.5.25
>
> ssh -v forend@172.16.5.25
>
> ssh-audit 172.16.5.25
> ```
>
> [!CHECK]
>
> - Identify SSH version.
> - Identify supported authentication methods.
> - Inspect supported cryptographic algorithms.
> - Search exposed files for private keys.
> - Check authorized_keys and SSH configuration when host access is available.
> - Check for password reuse using discovered credentials.

## 4.4 DNS — 53 TCP/UDP

**Investigate:** Zone transfers, records, subdomains, internal hostnames and misconfigured DNS.

> [!EXAMPLE]
>
> ```
> dig @172.16.5.25 inlanefreight.local A
> dig @172.16.5.25 inlanefreight.local MX
> dig @172.16.5.25 inlanefreight.local NS
> dig @172.16.5.25 inlanefreight.local TXT
> dig axfr @172.16.5.25 inlanefreight.local
>
> dnsrecon -d inlanefreight.local -n 172.16.5.25
>
> gobuster dns -d inlanefreight.local -w /usr/share/wordlists/rockyou.txt -r 172.16.5.25
> ```
>
> [!CHECK]
>
> - Identify DNS records.
> - Attempt authorized zone transfers.
> - Enumerate subdomains.
> - Identify internal hostnames and IP mappings.
> - Identify TXT records and exposed service information.

## 4.5 SNMP — 161 UDP

**Investigate:** Community strings, system information, network interfaces, running processes, installed software and configuration details.

> [!EXAMPLE]
>
> ```
> onesixtyone -c <community_wordlist> 172.16.5.25
>
> snmpwalk -v2c -c public 172.16.5.25
>
> snmpwalk -v2c -c <community> 172.16.5.25 1.3.6.1.2.1
> ```
>
> [!CHECK]
>
> - Identify SNMP version.
> - Test common community strings.
> - Enumerate system descriptions and interfaces.
> - Identify processes, software and network information.
> - Investigate exposed configuration and sensitive information.

## 4.6 RPC / NFS — 111 / 2049

> [!EXAMPLE]
>
> ```
> rpcinfo -p 172.16.5.25
>
> showmount -e 172.16.5.25
>
> sudo mount -t nfs 172.16.5.25:/<export> /mnt/nfs
> ```
>
> [!CHECK]
>
> - Enumerate RPC services.
> - Identify NFS exports.
> - Inspect export permissions.
> - Check for `no_root_squash`.
> - Investigate exposed files and credentials.
> - Check whether files are writable or sensitive.

## 4.7 SMTP — 25 / 465 / 587

> [!EXAMPLE]
>
> ```
> nmap -sV -sC -p25,465,587 172.16.5.25
>
> nc -nv 172.16.5.25 25
>
> telnet 172.16.5.25 25
>
> smtp-user-enum -M VRFY -U <users.txt> -t 172.16.5.25
> ```
>
> [!CHECK]
>
> - Identify mail server software.
> - Enumerate supported SMTP commands.
> - Check VRFY / EXPN behavior.
> - Identify supported authentication mechanisms.
> - Investigate open relay misconfigurations.
> - Identify usernames and email formats.

## 4.8 LDAP / LDAPS — 389 / 636

> [!EXAMPLE]
>
> ```
> nmap -sV -sC -p389,636 172.16.5.25
>
> ldapsearch -x -H ldap://172.16.5.25 -s base
>
> ldapsearch -x -H ldap://172.16.5.25 -b '<base_DN>'
> ```
>
> [!CHECK]
>
> - Identify LDAP naming contexts.
> - Identify domain and base DN.
> - Test anonymous bind.
> - Enumerate users, groups and computers where permitted.
> - Identify exposed attributes and descriptions.
> - Check for sensitive information and misconfigured access controls.

## 4.9 Kerberos — 88

**WHEN:** Windows Active Directory environment.

> [!EXAMPLE]
>
> ```
> nmap -sV -p88 172.16.5.25
>
> nxc smb 172.16.5.25 --users
>
> impacket-GetNPUsers inlanefreight.local/ -dc-ip 172.16.5.25 -usersfile <users.txt> -no-pass
> ```
>
> [!CHECK]
>
> - Identify domain and Domain Controller.
> - Identify valid usernames.
> - Check for AS-REP roastable accounts.
> - Investigate SPNs and service accounts.
> - Identify Kerberos authentication weaknesses.
> - Record time synchronization issues.

## 4.10 MSSQL — 1433 / 1434

> [!EXAMPLE]
>
> ```
> nmap -sV -sC -p1433,1434 172.16.5.25
>
> nxc mssql 172.16.5.25
> ```
>
> [!CHECK]
>
> - Identify SQL Server version.
> - Check accessible databases.
> - Investigate authentication mechanisms.
> - Check for default or exposed credentials.
> - Identify excessive privileges.
> - Investigate linked servers and configuration weaknesses.
> - Check whether command execution features are exposed.

## 4.11 RDP — 3389

> [!EXAMPLE]
>
> ```
> nmap -sV -sC -p3389 172.16.5.25
>
> nxc rdp 172.16.5.25
>
> xfreerdp /v:172.16.5.25 /u:forend /p:'Klmcargo2'
> ```
>
> [!CHECK]
>
> - Identify RDP service and version.
> - Check Network Level Authentication.
> - Identify exposed authentication mechanisms.
> - Check for valid credentials.
> - Investigate accessible desktop sessions.
> - Check for privilege and session weaknesses after access.

## 4.12 Other Common Services

> [!CHECK]
>
> - **TFTP (69/UDP):** Check accessible files, configuration backups and boot files.
> - **TFTP:** `tftp 172.16.5.25` and investigate supported operations.
> - **POP3 (110/995):** Identify authentication, mailboxes and exposed messages.
> - **IMAP (143/993):** Investigate mail access and authentication.
> - **NTP (123/UDP):** Identify time service and information disclosure.
> - **Redis (6379):** Check unauthenticated access, exposed keys and configuration.
> - **Memcached (11211):** Investigate exposed cache information.
> - **VNC (5900+):** Check authentication and exposed remote desktops.
> - **Docker (2375/2376):** Investigate exposed Docker API and container privileges.
> - **WinRM (5985/5986):** Identify authentication and remote management access.
> - **IPMI (623/UDP):** Identify exposed management interfaces.
> - **Elasticsearch (9200):** Check accessible indices and unauthenticated APIs.
> - **MongoDB (27017):** Investigate authentication and exposed databases.
> - **Java RMI (1099):** Identify exposed registry and remote objects.
> - **Tomcat (8080):** Investigate manager interfaces, application deployments and credentials.
> - **Git (9418):** Identify exposed repository services.

---

# PHASE 5 — WEB APPLICATION ENUMERATION

**WHEN:** Any HTTP/HTTPS service, regardless of its port.

> [!TLDR]\
> **FLOW:** Identify application → Fingerprint technology → Map endpoints → Discover content → Identify parameters → Analyze JavaScript → Test authentication → Investigate vulnerabilities.

## 5.1 Web Fingerprinting

> [!EXAMPLE]
>
> ```
> whatweb <url>
>
> httpx -u <url> -title -tech-detect -status-code -web-server
>
> curl -i <url>
> curl -i <url>/robots.txt
> curl -i <url>/sitemap.xml
> ```
>
> [!CHECK]
>
> - Identify HTTP/HTTPS and server software.
> - Identify framework, CMS and application technologies.
> - Record response codes, redirects and headers.
> - Inspect TLS certificates and configuration.
> - Inspect cookies and session attributes.
> - Identify authentication and registration endpoints.
> - Inspect page source and client-side JavaScript.
> - Identify API routes and application functionality.

## 5.2 Content & Directory Discovery

> [!EXAMPLE] Feroxbuster
>
> ```
> feroxbuster -u <url> -w /usr/share/wordlists/rockyou.txt -o scans/ferox.txt
> ```
>
> [!EXAMPLE] FFUF
>
> ```
> # Directories
> ffuf -u <url>/FUZZ -w /usr/share/wordlists/rockyou.txt -ac
>
> # Files
> ffuf -u <url>/FUZZ -w <file_wordlist> \
> -e .php,.asp,.aspx,.jsp,.html,.txt,.bak,.zip,.old -ac
>
> # Virtual hosts
> ffuf -u http://172.16.5.25/ -H 'Host: FUZZ.inlanefreight.local' \
> -w <subdomains.txt> -ac
> ```
>
> [!EXAMPLE] Feroxbuster Extensions
>
> ```
> feroxbuster -u <url> -w /usr/share/wordlists/rockyou.txt \
> -x php,txt,bak,zip,old,conf
> ```
>
> [!CHECK]
>
> - Enumerate directories and files.
> - Identify hidden administrative interfaces.
> - Investigate backup and temporary files.
> - Discover API endpoints.
> - Identify virtual hosts.
> - Investigate `403`, `401`, `301` and unusual responses.
> - Test alternate extensions and case sensitivity where relevant.

## 5.3 Important Web Files

> [!CHECK]
>
> - `/robots.txt`
> - `/sitemap.xml`
> - `/.well-known/`
> - `/.git/`
> - `/.svn/`
> - `/.env`
> - `/server-status`
> - `/phpinfo.php`
> - `/backup/`
> - `/uploads/`
> - `/admin/`
> - `/api/`
> - `/swagger/`
> - `/openapi.json`
> - `/graphql`
> - `/crossdomain.xml`
> - `/security.txt`

> [!WARNING]\
> A discovered path does not automatically mean the resource is accessible. Confirm the response, content and security impact.

## 5.4 Parameter & Input Discovery

> [!EXAMPLE]
>
> ```
> arjun -u <url>
>
> paramspider -d inlanefreight.local
>
> # Inspect parameters manually
> curl -i '<url>/page?id=1'
> ```
>
> [!CHECK]
>
> - Identify GET and POST parameters.
> - Identify hidden form fields.
> - Identify cookies and custom headers.
> - Identify JSON/XML API inputs.
> - Identify file upload functionality.
> - Identify search, filtering and sorting parameters.
> - Identify user-controlled URLs and file paths.
> - Test authentication and authorization boundaries.

## 5.5 JavaScript & Client-Side Analysis

> [!EXAMPLE]
>
> ```
> # Download discovered JavaScript files manually or through a crawler.
> # Analyze them with:
> python3 linkfinder.py -i <javascript_file> -o cli
>
> python3 SecretFinder.py -i <javascript_file> -o cli
> ```
>
> [!CHECK]
>
> - Identify hidden endpoints and API routes.
> - Identify internal hostnames and IPs.
> - Identify hardcoded keys and tokens.
> - Identify authentication and authorization logic.
> - Identify debug functionality.
> - Identify source maps (`.map`).
> - Identify exposed API documentation.

## 5.6 CMS & Framework Enumeration

> [!EXAMPLE]
>
> ```
> # WordPress
> wpscan --url <url> -e u,vp,vt
>
> # Joomla
> joomscan -u <url>
>
> # HTTP technology
> whatweb <url>
> ```
>
> [!CHECK]
>
> - Identify CMS and version.
> - Identify installed plugins and themes.
> - Identify exposed administrative interfaces.
> - Identify outdated components.
> - Investigate known vulnerabilities.
> - Check for exposed configuration and backups.

## 5.7 Authentication & Session Testing

> [!CHECK]
>
> - Identify login, logout and password reset functionality.
> - Identify registration and account recovery.
> - Check default credentials where authorized.
> - Investigate session cookie flags: HttpOnly, Secure and SameSite.
> - Check session expiration and invalidation.
> - Investigate authentication bypass.
> - Test access control and IDOR.
> - Investigate password reset weaknesses.
> - Test role separation and privilege boundaries.
> - Check for exposed sensitive information.

## 5.8 Web Vulnerability Investigation

> [!CHECK]
>
> - SQL Injection (SQLi)
> - Cross-Site Scripting (XSS)
> - Local File Inclusion (LFI)
> - Remote File Inclusion (RFI)
> - Path Traversal
> - Server-Side Request Forgery (SSRF)
> - Server-Side Template Injection (SSTI)
> - XML External Entity (XXE)
> - Command Injection
> - File Upload vulnerabilities
> - Authentication Bypass
> - Broken Access Control / IDOR
> - Insecure Deserialization
> - Information Disclosure
> - Security Misconfiguration
> - Open Redirect
> - CORS Misconfiguration
> - API Authorization and Mass Assignment

> [!WARNING]\
> A vulnerability checklist is a testing guide, not proof that every application is vulnerable. Prioritize based on functionality, input handling, architecture and observed behavior.

## 5.9 HTTP Method & Header Investigation

> [!EXAMPLE]
>
> ```
> curl -i -X OPTIONS <url>
>
> nmap --script http-methods -p <port> 172.16.5.25
>
> curl -i -X TRACE <url>
> ```
>
> [!CHECK]
>
> - Identify supported HTTP methods.
> - Investigate exposed methods.
> - Check security headers.
> - Identify reverse proxies and load balancers.
> - Investigate host-header behavior.
> - Check HTTP/HTTPS redirect behavior.
> - Inspect response differences between endpoints.

> [!ATTENTION]\
> A `403 Forbidden` is an enumeration result, not a dead end. Investigate the resource, authentication requirements, path normalization and application routing. Test alternate methods or headers only when the observed application behavior justifies it. Do not blindly apply header-bypass payloads.

---

# PHASE 6 — WINDOWS & ACTIVE DIRECTORY ENUMERATION

**WHEN:** Windows hosts, domain-joined systems or suspected Active Directory infrastructure.

> [!TLDR]\
> **OBJECTIVE:** Identify the domain → Enumerate users and groups → Map services and privileges → Identify authentication weaknesses → Discover relationships → Build an attack path.

## 6.1 Domain Discovery

> [!CHECK]
>
> - Identify domain name.
> - Identify Domain Controllers.
> - Identify DNS servers.
> - Identify domain functional level where accessible.
> - Identify domain-joined machines.
> - Identify forest and trust relationships.
> - Identify available authentication services.

> [!EXAMPLE]
>
> ```
> nxc smb 172.16.5.25
>
> nmap -p53,88,135,139,389,445,464,636,3268,3269,3389 172.16.5.25
>
> dig @172.16.5.25 _ldap._tcp.dc._msdcs.inlanefreight.local SRV
> ```

## 6.2 User & Group Enumeration

> [!EXAMPLE]
>
> ```
> nxc smb 172.16.5.25 -u 'forend' -p 'Klmcargo2' --users
>
> nxc smb 172.16.5.25 -u 'forend' -p 'Klmcargo2' --groups
>
> nxc smb 172.16.5.25 -u 'forend' -p 'Klmcargo2' --shares
> ```
>
> [!CHECK]
>
> - Enumerate domain users.
> - Enumerate groups and memberships.
> - Identify privileged accounts.
> - Identify service accounts.
> - Identify descriptions containing passwords or operational information.
> - Identify disabled, stale and unusual accounts.
> - Identify interesting group memberships.

## 6.3 Kerberos Enumeration

> [!CHECK]
>
> - Identify AS-REP roastable accounts.
> - Identify SPNs.
> - Investigate Kerberoasting opportunities.
> - Identify service accounts and associated privileges.
> - Check password policy and account lockout policy.
> - Investigate delegation configurations.
> - Check for unusual Kerberos configurations.

> [!EXAMPLE]
>
> ```
> impacket-GetNPUsers inlanefreight.local/ -dc-ip 172.16.5.5 \
> -usersfile <users.txt> -no-pass
>
> impacket-GetUserSPNs inlanefreight.local/forend:Klmcargo2 \
> -dc-ip 172.16.5.5 -request
> ```

## 6.4 SMB & Remote Management

> [!CHECK]
>
> - Enumerate SMB shares and permissions.
> - Identify accessible administrative shares.
> - Identify SMB signing configuration.
> - Identify valid WinRM access.
> - Identify RDP access.
> - Identify accessible remote management protocols.
> - Identify credential reuse between services.

> [!EXAMPLE]
>
> ```
> nxc smb 172.16.5.25 -u forend -p Klmcargo2
>
> nxc winrm 172.16.5.25 -u forend -p Klmcargo2
>
> nxc rdp 172.16.5.25 -u forend -p Klmcargo2
> ```

## 6.5 BloodHound & Relationship Enumeration

> [!CHECK]
>
> - Collect domain relationship data where authorized.
> - Identify nested group memberships.
> - Identify ACL abuse opportunities.
> - Identify dangerous privileges.
> - Investigate delegation.
> - Identify computer and user relationships.
> - Identify paths to privileged accounts.
> - Identify misconfigured GPOs and permissions.

> [!EXAMPLE]
>
> ```
> # BloodHound Python collector
> bloodhound-python -d inlanefreight.local -u forend -p 'Klmcargo2' \
> -ns 172.16.5.5 -c All
> ```

> [!ABSTRACT]\
> Do not treat Active Directory as a collection of independent services. Think in terms of identities, permissions, relationships, delegation and trust boundaries.

---

# PHASE 7 — CREDENTIAL DISCOVERY & VALIDATION

**OBJECTIVE:** Discover, classify and safely validate credentials across the environment.

> [!CHECK]
>
> - Search accessible shares and directories.
> - Inspect configuration files.
> - Inspect source code and deployment scripts.
> - Inspect backup files and database dumps.
> - Inspect shell history and application logs.
> - Inspect SSH keys and Windows credential stores where authorized.
> - Identify passwords, hashes, tokens and API keys.
> - Identify credential reuse across services.
> - Identify password policy and account lockout behavior.
> - Track credential source and associated account.

> [!EXAMPLE] Common Credential Files
>
> ```
> .env
> config.php
> web.config
> appsettings.json
> database.yml
> settings.py
> wp-config.php
> id_rsa
> authorized_keys
> .bash_history
> ```
>
> [!EXAMPLE] Search Accessible Files
>
> ```
> grep -RniE 'password|passwd|secret|token|api_key|credential' <directory>
> ```
>
> [!EXAMPLE] Credential Validation
>
> ```
> nxc smb 172.16.5.25 -u forend -p 'Klmcargo2'
> nxc ssh 172.16.5.25 -u forend -p 'Klmcargo2'
> ```
>
> [!WARNING]\
> Never spray or brute-force without understanding the applicable lockout policy and engagement rules. In exam environments, use credentials and authentication attempts judiciously. A discovered password is not necessarily valid for every service.

---

# PHASE 8 — HOST-LEVEL ENUMERATION

**WHEN:** Initial access has been obtained.

> [!TLDR]\
> **LINUX:** Identity → Privileges → Processes → Files → Services → Network → Scheduled Tasks → Credentials.
>
> **WINDOWS:** Identity → Privileges → Processes → Services → Tasks → Network → Credentials → Domain Context.

## 8.1 Linux Enumeration

> [!CHECK]
>
> - Current user and group membership.
> - UID/GID and sudo privileges.
> - OS, kernel and architecture.
> - Running processes and services.
> - Listening network ports.
> - SUID/SGID binaries.
> - Linux capabilities.
> - Writable directories and files.
> - Cron jobs and scheduled tasks.
> - Mounted filesystems and NFS.
> - Environment variables.
> - SSH keys and configuration.
> - Application configuration and credentials.
> - Docker/LXC and other container memberships.
> - Installed packages and vulnerable software.
> - Firewall and network configuration.

> [!EXAMPLE]
>
> ```
> id
> whoami
> hostname
> uname -a
> cat /etc/os-release
>
> sudo -l
>
> ps aux
> ss -tulpn
>
> find / -perm -4000 -type f 2>/dev/null
> getcap -r / 2>/dev/null
>
> crontab -l
> ls -la /etc/cron*
>
> find / -writable -type f 2>/dev/null
>
> env
> mount
> ```
>
> [!WARNING]\
> A writable file, SUID binary or unusual process is not automatically exploitable. Establish ownership, permissions, execution context and actual security impact.

## 8.2 Windows Enumeration

> [!CHECK]
>
> - Current user and group memberships.
> - Privileges and integrity level.
> - Operating system and build.
> - Running processes and services.
> - Listening ports and network connections.
> - Installed applications.
> - Unquoted service paths.
> - Weak service permissions.
> - Scheduled tasks.
> - Writable directories and files.
> - Stored credentials.
> - Registry configuration.
> - PowerShell history.
> - Shares and accessible resources.
> - AV/EDR and security configuration.
> - Domain membership and privileges.

> [!EXAMPLE]
>
> ```
> whoami /all
> hostname
> systeminfo
>
> ipconfig /all
> route print
> arp -a
>
> net user
> net localgroup
>
> tasklist /svc
> netstat -ano
>
> sc query
> schtasks /query /fo LIST /v
>
> cmdkey /list
> ```
>
> [!EXAMPLE] PowerShell Follow-up
>
> ```
> Get-Process
> Get-Service
> Get-LocalGroup
> Get-LocalGroupMember Administrators
> Get-ChildItem Env:
> Get-HotFix
> Get-CimInstance Win32_OperatingSystem
> ```
>
> [!CHECK]
>
> - Investigate token privileges.
> - Check service configuration and ACLs.
> - Investigate AlwaysInstallElevated.
> - Check stored credentials and unattended installation files.
> - Inspect PowerShell history.
> - Investigate scheduled task permissions.
> - Check installed security patches.
> - Investigate potential UAC and integrity-level boundaries.

---

# PHASE 9 — VULNERABILITY RESEARCH & VALIDATION

**OBJECTIVE:** Turn enumeration evidence into a verified attack hypothesis.

> [!CHECK]
>
> - Identify exact software and version.
> - Identify operating system and architecture.
> - Identify relevant configuration and exposure.
> - Search vendor advisories and CVE databases.
> - Check exploit prerequisites.
> - Identify authentication requirements.
> - Identify required privileges.
> - Identify whether the vulnerability is remotely exploitable.
> - Validate safely in the authorized environment.
> - Document actual impact and limitations.

> [!EXAMPLE] Research
>
> ```
> searchsploit <service> <version>
>
> searchsploit -w <exploit_id>
>
> nmap --script-help <script_name>
> ```
>
> [!WARNING]\
> A matching version does not prove a vulnerability exists. Vendors backport security fixes, configurations vary, and banners can be misleading. Verify the affected build, prerequisites and exploitability before drawing conclusions.

---

# PHASE 10 — PIVOTING & ATTACK-PATH ANALYSIS

**OBJECTIVE:** Identify reachable systems and relationships that were not accessible from the original attacking position.

> [!CHECK]
>
> - Identify additional network interfaces.
> - Enumerate routing tables.
> - Identify internal subnets.
> - Identify listening services on the compromised host.
> - Identify accessible neighboring hosts.
> - Identify SSH tunnels and proxy opportunities.
> - Identify reused credentials.
> - Identify domain trust relationships.
> - Identify accessible shares and databases.
> - Identify paths to higher privileges or sensitive assets.
> - Update the network map after every pivot.

> [!EXAMPLE] Network Discovery
>
> ```
> ip a
> ip route
> ip neigh
> ss -tulpn
> ```
>
> [!EXAMPLE] SSH Tunneling Reference
>
> ```
> # Local port forwarding
> ssh -L <local_port>:<internal_host>:<remote_port> forend@<pivot>
>
> # Dynamic SOCKS proxy
> ssh -D 1080 forend@<pivot>
> ```
>
> [!ABSTRACT]\
> A compromised host is an information source, not just a shell. Re-enumerate from its network position. Internal services, trust relationships and previously inaccessible systems may become reachable.

---

# PHASE 11 — DOCUMENTATION & EVIDENCE MANAGEMENT

**OBJECTIVE:** Ensure that every discovery can be reproduced, explained and reported.

> [!CHECK]
>
> - Record every target IP and hostname.
> - Record all open TCP and UDP ports.
> - Record service versions and banners.
> - Preserve raw scan outputs.
> - Record commands and relevant output.
> - Record discovered usernames and credentials securely.
> - Record the source of every credential.
> - Record discovered vulnerabilities and verification status.
> - Screenshot critical evidence.
> - Record successful access and privilege level.
> - Update the attack path and network diagram.
> - Record unsuccessful approaches to prevent repetition.

> [!EXAMPLE] Host Inventory
>
> | Host  | IP          | Ports         | OS      | Status         |
> | ----- | ----------- | ------------- | ------- | -------------- |
> | DC01  | 10.10.10.10 | 53,88,389,445 | Windows | Enumerated     |
> | WEB01 | 10.10.10.20 | 22,80,443     | Linux   | Initial access |
>
> [!EXAMPLE] Finding Record
>
> ```
> HOST:
> IP:
> SERVICE:
> VERSION:
> DISCOVERY:
> EVIDENCE:
> POTENTIAL IMPACT:
> VALIDATION:
> ATTACK PATH:
> NEXT ACTION:
> ```
>
> [!SUCCESS]\
> Enumeration is complete only when you can explain:
>
> - What assets exist?
> - What services are exposed?
> - What does each service reveal?
> - What authentication mechanisms exist?
> - What weaknesses have been identified?
> - What has been verified?
> - What attack paths remain unexplored?

---

# PHASE 12 — ENUMERATION COMPLETENESS GATE

Before moving away from a host, verify that you have not missed an obvious investigation path.

> [!CHECK] Network
>
> - All TCP ports scanned.
> - Relevant UDP ports investigated.
> - Filtered and unexpected ports assessed.
> - Service versions identified.
> - Hostnames and domain relationships recorded.
>
> [!CHECK] Services
>
> - Every open port has a service-specific investigation.
> - Anonymous and unauthenticated access tested.
> - Accessible resources inspected.
> - Authentication mechanisms investigated.
> - Service-specific misconfigurations checked.
>
> [!CHECK] Web
>
> - All virtual hosts investigated.
> - Directories and files enumerated.
> - Parameters and endpoints identified.
> - JavaScript and API routes reviewed.
> - Authentication and authorization tested.
> - Application-specific vulnerabilities investigated.
>
> [!CHECK] Credentials & Identity
>
> - Exposed secrets investigated.
> - Valid usernames identified.
> - Credential reuse assessed.
> - Domain relationships investigated.
> - Privileged accounts and groups identified.
>
> [!CHECK] After Access
>
> - Local privilege enumeration completed.
> - Processes, services and scheduled tasks reviewed.
> - Network interfaces and routes investigated.
> - Accessible internal services identified.
> - Potential pivot opportunities assessed.
>
> [!DANGER]\
> **Never mark a host fully enumerated simply because you have run Nmap, a directory brute-forcer and a vulnerability scanner.** Enumeration is driven by evidence and investigation, not by the number of tools executed.

---

# GOLDEN RULES — CPTS / OSCP

> [!IMPORTANT]\
> **01 — Enumerate ALL ports.** Never assume the interesting service is in the top 1,000 ports.
>
> **02 — Investigate ALL services.** An open port is an entry point for further intelligence gathering.
>
> **03 — UDP matters.** Do not automatically skip it.
>
> **04 — Enumerate before exploiting.** Understand the service, application and attack surface first.
>
> **05 — Validate findings.** A scanner finding or version match is a hypothesis, not proof.
>
> **06 — Follow credentials.** A username, password, hash or private key may unlock multiple services.
>
> **07 — Think in attack paths.** Identify relationships between users, services, hosts and privileges.
>
> **08 — Re-enumerate after access.** Local privileges and internal network visibility change the attack surface.
>
> **09 — Keep evidence.** Save raw output, screenshots, commands and proof of access.
>
> **10 — Manage time.** Prioritize promising attack paths. Do not spend an hour repeating an unsuccessful scan with identical parameters.
>
> **11 — Never trust a single tool.** Correlate results with manual inspection and independent verification.
>
> **12 — Know when to move on.** If a hypothesis is exhausted, document it and investigate another service.

---

# EXAM EXECUTION MINDSET

> [!ABSTRACT]\
> **CPTS:** Think like an internal penetration tester. Investigate the enterprise, identify identities and relationships, discover misconfigurations, exploit attack paths, pivot and demonstrate impact.
>
> **OSCP:** Think like an efficient operator. Enumerate methodically, identify exploitable weaknesses, obtain access, escalate privileges and manage the exam clock.
>
> **BOTH:** The objective is not to run every available tool. The objective is to discover every relevant opportunity without overlooking an attack path.

> [!SUCCESS]\
> **FINAL STANDARD:** If another tester can reproduce your enumeration, understand your reasoning and follow your evidence to the same attack path, your methodology is working.

## What I deliberately changed

There are a few important improvements beyond adding commands.

| Area                | Original                | Revised                                       |
| ------------------- | ----------------------- | --------------------------------------------- |
| Port scanning       | Primarily TCP           | Full TCP + structured UDP                     |
| Service enumeration | Limited common services | Expanded protocol coverage                    |
| Web                 | Directories and CMS     | APIs, parameters, sessions, authorization, JS |
| Active Directory    | Limited                 | Kerberos, LDAP, SMB, BloodHound, trusts       |
| Credentials         | Basic spraying          | Discovery, validation and reuse               |
| Post-exploitation   | Missing                 | Linux and Windows host enumeration            |
| Pivoting            | Missing                 | Internal network and attack-path analysis     |
| Verification        | Scanner-oriented        | Evidence-driven validation                    |
| Exam workflow       | General tips            | Completeness gates and prioritization         |

## Three things I would add to your Obsidian vault next

I would not keep expanding this universal note indefinitely. That would eventually make it bloated and difficult to use during an exam.

Instead, make it your master index and maintain dedicated, deep-dive notes for:

1. Service Enumeration Master Reference: SMB, LDAP, Kerberos, DNS, SNMP, FTP, SSH, SMTP, MSSQL, NFS, WinRM, etc. Each with its own decision tree and commands.
2. Web Enumeration & Attack Surface Discovery: A dedicated web methodology covering endpoint discovery, authentication, Burp Suite, API testing and vulnerability identification.
3. Post-Exploitation & Privilege Escalation: Separate Linux, Windows and Active Directory methodologies.

The most important principle: your enumeration checklist should tell you what to investigate next, while the individual service cheat sheets tell you exactly how to investigate it.

That separation will make this much more useful under CPTS and OSCP exam pressure.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ ENUM_HUB]]  ·  Manual home → [[README]]

