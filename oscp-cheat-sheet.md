-
# 🛡️ OSCP MASTER CHECKLIST — Field Manual

> [!TLDR] Mission Control  
> **Core Loop:** `Recon → Enumerate → Exploit → Stabilize → PrivEsc → Loot → Pivot → Repeat → Proof → Report`
> 
> **Golden Rule:** Never exploit blindly. Identify the attack surface, verify the prerequisite, execute the smallest viable test, and document the result.
> 
> **Universal Workflow:**
> 
> 1. Confirm scope, targets, VPN, and exam constraints.
>     
> 2. Enumerate all reachable hosts and services.
>     
> 3. Start long-running scans while investigating high-value services.
>     
> 4. Identify initial-access opportunities.
>     
> 5. Obtain a shell and enumerate the host locally.
>     
> 6. Escalate privileges and identify reusable credentials.
>     
> 7. Test credentials against in-scope services.
>     
> 8. Pivot when the next target is unreachable directly.
>     
> 9. Capture proof and record the reproducible attack path.
>     
> 10. Verify cleanup and prepare the report.
>     

> [!WARNING] Exam Rules & Version Control  
> Exam scoring, machine structure, allowed tooling, and Metasploit restrictions can change. Confirm the current official OffSec exam guide before relying on any historical scoring table or rule.
> 
> Treat this note as a technical workflow reference, not a substitute for the current exam instructions or the engagement's rules of engagement.

---

## 🧭 Phase 0 — Exam Strategy & Workspace

### [ ] Establish the workspace

> [!EXAMPLE] Create an organized directory structure
> 
> ```
> mkdir -p ~/exam/{ad,box1,box2,box3}/{scans,loot,exploits,screenshots,notes}
> ```
> 
> Maintain separate directories for each target. Save raw scan output before filtering or modifying it.

### [ ] Create a target inventory

> [!EXAMPLE] Target tracking template
> 
> ```
> TARGET:
> IP / HOSTNAME:
> OS / ROLE:
> OPEN PORTS:
> INITIAL ACCESS:
> CURRENT USER:
> PRIVILEGE LEVEL:
> CREDENTIALS FOUND:
> INTERNAL NETWORKS:
> PROOF COLLECTED:
> NEXT ACTION:
> ```

### [ ] Prioritize by evidence, not emotion

> [!CHECK] When choosing the next task
> 
> - Is a scan revealing an immediately exploitable service?
>     
> - Are credentials available that can be tested elsewhere?
>     
> - Is there a clear privilege-escalation lead?
>     
> - Is the current machine blocking access to another target?
>     
> - Have I spent too long on a path without new evidence?
>     
> 
> [!WARNING] Avoid rabbit holes  
> A potential CVE, an interesting banner, or an unusual file is not proof of exploitability. Set a time limit for low-confidence paths and return to enumeration when progress stalls.

### [ ] Metasploit and tooling constraints

> [!CHECK] Before using restricted tools
> 
> - Verify the current exam's permitted usage.
>     
> - Track which targets have used restricted tooling, if applicable.
>     
> - Prefer understanding and reproducing the underlying vulnerability over blindly running an exploit.
>     
> - Keep the commands and results needed to reproduce each successful step.
>     

---

## 🌐 Phase 1 — Universal Reconnaissance

### [ ] Initial port scan

> [!EXAMPLE] Fast TCP discovery
> 
> ```
> nmap -sV --open -T4 <TARGET_IP> -oN quick.txt
> ```
> 
> [!EXAMPLE] Full TCP port scan
> 
> ```
> nmap -p- --open -T4 <TARGET_IP> -oN all_tcp.txt
> ```
> 
> [!EXAMPLE] Detailed scan of discovered ports
> 
> ```
> nmap -sC -sV -p <PORTS> <TARGET_IP> -oN detailed.txt
> ```
> 
> [!EXAMPLE] Top UDP ports
> 
> ```
> sudo nmap -sU --top-ports 20 <TARGET_IP> -oN udp_top20.txt
> ```
> 
> [!NOTE] Scan strategy  
> Start discovery early. Run detailed scans against discovered ports while manually investigating services. UDP scanning can be slow; prioritize it based on target behavior and available time.

### [ ] Build the port-to-action map

|Port|Service|Immediate action|
|---|---|---|
|21|FTP|Anonymous access, permissions, files, version|
|22|SSH|Version, discovered usernames, private keys|
|25|SMTP|Commands, user enumeration where permitted|
|53|DNS|Records, zone transfer, hostname discovery|
|80/443|HTTP/S|Web enumeration and application testing|
|88|Kerberos|AD identification, user enumeration|
|111/2049|RPC/NFS|Export discovery and mount permissions|
|135|MSRPC|Windows RPC enumeration|
|139/445|SMB|Shares, signing, users, authentication|
|161/UDP|SNMP|Community strings and system information|
|389/636|LDAP/LDAPS|Directory enumeration|
|1433|MSSQL|Database authentication and permissions|
|3306|MySQL|Authentication and database enumeration|
|3389|RDP|Authentication and service configuration|
|5985/5986|WinRM|Test authorized credentials|
|8080/8443|Alternate web|Admin panels, application servers, vhosts|
|Other|Unknown|Identify protocol, banner, and application|

> [!CHECK] After every scan
> 
> - Save the raw output.
>     
> - Record open ports and versions.
>     
> - Identify services requiring credentials.
>     
> - Check for web services on nonstandard ports.
>     
> - Revisit unusual services after obtaining credentials.
>     

---

## 🌍 Phase 2 — Web Enumeration

### [ ] Fingerprint the application

> [!EXAMPLE] Identify headers and technologies
> 
> ```
> whatweb http://<TARGET_IP>
> curl -i http://<TARGET_IP>/
> ```
> 
> [!EXAMPLE] Run a basic web scan
> 
> ```
> nikto -h http://<TARGET_IP> -output nikto.txt
> ```
> 
> [!CHECK] Manually inspect
> 
> - Page source, comments, JavaScript, and referenced assets.
>     
> - Login pages and password-reset flows.
>     
> - Robots.txt, sitemap, and exposed documentation.
>     
> - Backup files, configuration files, and repository metadata.
>     
> - Cookies, session behavior, authentication controls.
>     
> - Parameters that appear to read files, query databases, or invoke system functions.
>     

### [ ] Directory and file discovery

> [!EXAMPLE] Feroxbuster — primary directory discovery
> 
> ```
> feroxbuster -u http://<TARGET_IP> \
>   -w /usr/share/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt \
>   -x php,html,txt,asp,aspx,jsp \
>   -o ferox.txt
> ```
> 
> [!EXAMPLE] Check common exposed resources
> 
> ```
> for path in robots.txt sitemap.xml .git/HEAD .env backup/; do
>   echo "===== /$path ====="
>   curl -sS -i "http://<TARGET_IP>/$path" | head -30
> done
> ```
> 
> [!WARNING] Interpret responses correctly  
> A `200` response does not automatically mean a file exists or is sensitive; applications sometimes return the same page for nonexistent paths. Compare response length, content, and behavior.

### [ ] Virtual hosts and subdomains

> [!CHECK] If the application references a domain
> 
> - Inspect the TLS certificate and HTTP redirects.
>     
> - Add confirmed hostnames to `/etc/hosts`.
>     
> - Test the application using the correct hostname, not just the IP.
>     
> - Enumerate virtual hosts when the scope and DNS setup support it.
>     
> 
> [!EXAMPLE] Add a confirmed hostname
> 
> ```
> echo '<TARGET_IP> app.corp.local' | sudo tee -a /etc/hosts
> ```

### [ ] CMS and application-specific checks

> [!CHECK] Identify the application before choosing tools
> 
> - WordPress: WPScan, plugins, themes, users, exposed backups.
>     
> - Joomla: version, extensions, administrator interface.
>     
> - Drupal: version, modules, exposed configuration.
>     
> - Tomcat: manager interface, deployment permissions, default credentials.
>     
> - IIS / ASP.NET: WebDAV, upload paths, configuration disclosure.
>     
> - Jenkins or other CI: script consoles, agents, stored credentials.
>     
> 
> [!WARNING] Version matching  
> Validate the installed version, affected configuration, and exploit prerequisites before trying a public exploit.

### [ ] Common web vulnerability decision tree

> [!ABSTRACT] Follow the observed behavior
> 
> - File path parameter → test for path traversal and LFI.
>     
> - Database-backed input → test for SQL injection.
>     
> - Server-side template rendering → test for SSTI.
>     
> - User-controlled system argument → test for command injection.
>     
> - Upload functionality → inspect extension, MIME, content validation, and storage location.
>     
> - Authentication endpoint → inspect logic flaws, session handling, and rate limiting.
>     
> - Exposed repository/config → review for secrets and source disclosure.
>     

> [!CHECK] Before declaring web-based initial access
> 
> - Identify the vulnerable input or configuration.
>     
> - Prove impact with the least intrusive validation.
>     
> - Determine the application's execution context.
>     
> - Record the exact request, response, and prerequisites.
>     
> - Capture the route to a shell or sensitive data only when authorized.
>     

---

## 🗂️ Phase 3 — SMB, SNMP, DNS & Other Services

### [ ] SMB enumeration

> [!EXAMPLE] Anonymous share enumeration
> 
> ```
> smbclient -L //<TARGET_IP> -N
> smbmap -H <TARGET_IP> -u '' -p ''
> nxc smb <TARGET_IP> -u '' -p '' --shares
> ```
> 
> [!EXAMPLE] Authenticated share enumeration
> 
> ```
> nxc smb <TARGET_IP> -u '<USER>' -p '<PASSWORD>' --shares
> smbmap -H <TARGET_IP> -u '<USER>' -p '<PASSWORD>'
> ```
> 
> [!CHECK] Review
> 
> - Null-session and guest access.
>     
> - Read/write share permissions.
>     
> - Backups, scripts, configuration files, and credential artifacts.
>     
> - SMB signing status and supported protocol versions.
>     
> - Domain vs. local account authentication.
>     
> 
> [!WARNING] Do not confuse SMB reachability with authorization  
> An accessible share does not imply that files are readable or writable. Confirm effective permissions before attempting changes.

### [ ] SNMP enumeration

> [!EXAMPLE] Query a known community string
> 
> ```
> snmpwalk -v2c -c '<COMMUNITY>' <TARGET_IP> system
> ```
> 
> [!EXAMPLE] Inspect common Windows information
> 
> ```
> snmpwalk -v2c -c '<COMMUNITY>' <TARGET_IP> 1.3.6.1.2.1.25.4.2.1.2
> ```
> 
> [!CHECK] Search for
> 
> - System and software information.
>     
> - Running processes and installed applications.
>     
> - Usernames, interface addresses, and network routes.
>     
> - Community strings or exposed management information.
>     
> 
> [!NOTE] Version awareness  
> SNMP v1/v2c community strings are not equivalent to SNMPv3 credentials. Use the correct version and authentication parameters for the target.

### [ ] DNS and LDAP

> [!EXAMPLE] Test DNS zone transfer
> 
> ```
> dig axfr @<DNS_IP> <DOMAIN>
> ```
> 
> [!EXAMPLE] Authenticated LDAP query
> 
> ```
> ldapsearch -x -H ldap://<DC_IP> \
>   -D '<USER>@<DOMAIN>' -W \
>   -b 'DC=corp,DC=local' '(objectClass=user)' \
>   sAMAccountName description memberOf
> ```
> 
> [!CHECK] Identify
> 
> - Hostnames and domain naming context.
>     
> - Anonymous or authenticated directory access.
>     
> - User descriptions and group membership.
>     
> - Service accounts, SPNs, and delegation configuration.
>     
> - Password-policy and account-lockout requirements.
>     

---

## 🐧 Phase 4 — Linux Initial Access

### [ ] Initial foothold decision tree

> [!ABSTRACT] Match the service to the evidence
> 
> - Web service → enumerate application behavior and exposed files.
>     
> - FTP → inspect anonymous access, permissions, and downloaded files.
>     
> - SSH → locate valid credentials or private keys.
>     
> - NFS → inspect exports and access controls.
>     
> - SNMP → enumerate system details and possible credential exposure.
>     
> - Database → inspect authentication, permissions, and application integration.
>     
> - Custom port → fingerprint protocol and investigate its implementation.
>     

### [ ] File inclusion and traversal

> [!CHECK] Test only where input appears to control a file path
> 
> - Determine whether the application normalizes paths.
>     
> - Check whether traversal reaches a harmless known file.
>     
> - Identify the application user and accessible filesystem boundaries.
>     
> - Inspect source/configuration exposure if supported by the observed behavior.
>     
> 
> [!WARNING] LFI is not automatically RCE  
> Remote code execution requires additional conditions, such as an executable inclusion path, controllable content, or a separate vulnerability. Document those prerequisites independently.

### [ ] SQL injection

> [!CHECK] Establish the injection context
> 
> - Identify the parameter and HTTP request.
>     
> - Compare normal and malformed input behavior.
>     
> - Determine the database engine and query context.
>     
> - Check whether the database account has excessive privileges.
>     
> - Validate data access or execution impact within scope.
>     
> 
> [!EXAMPLE] Controlled SQLMap assessment
> 
> ```
> sqlmap -u 'http://<TARGET_IP>/item?id=1' \
>   --batch --level=2 --risk=1
> ```
> 
> [!WARNING] Start conservatively  
> High-risk tests, automated exploitation, file writes, and OS-shell features can change application state. Escalate testing only when authorized and when the initial evidence justifies it.

### [ ] Upload and server-side template flaws

> [!CHECK] Upload assessment
> 
> - Determine accepted extensions and MIME types.
>     
> - Check whether the server validates file content.
>     
> - Identify the storage location and whether files execute.
>     
> - Test path handling and access controls.
>     
> 
> [!CHECK] SSTI assessment
> 
> - Identify fields rendered by a server-side template engine.
>     
> - Use harmless arithmetic probes to confirm template evaluation.
>     
> - Determine the engine and sandbox behavior.
>     
> - Stop at the minimum proof needed to establish impact.
>     
> 
> [!WARNING] Avoid payload cargo-culting  
> A payload that works for one engine or version may fail or cause side effects on another. Identify the engine and context before selecting a test.

---

## 🐧 Phase 5 — Linux Privilege Escalation

### [ ] First five minutes after obtaining a shell

> [!EXAMPLE] Establish local context
> 
> ```
> whoami
> id
> hostname
> uname -a
> cat /etc/os-release
> sudo -l
> ```
> 
> [!EXAMPLE] Inspect network and running services
> 
> ```
> ip addr
> ip route
> ss -tulpn
> ps aux
> ```
> 
> [!CHECK] Record
> 
> - Current user, groups, and effective privileges.
>     
> - Distribution and kernel version.
>     
> - Local services and listening ports.
>     
> - Sudo permissions and special capabilities.
>     
> - Writable scripts, configuration files, and service paths.
>     
> - Potentially sensitive environment variables and history files.
>     

### [ ] Automated enumeration

> [!CHECK] Run a trusted enumeration tool where permitted
> 
> - Transfer the tool using an approved method.
>     
> - Review high-priority findings first.
>     
> - Manually verify every candidate path.
>     
> - Save output in the target's evidence directory.
>     
> 
> [!WARNING] Automated output is a lead, not a conclusion  
> Do not blindly execute every suggested exploit. Validate the privilege boundary, write permissions, and trigger conditions first.

### [ ] Sudo permissions

> [!EXAMPLE] List permitted commands
> 
> ```
> sudo -l
> ```
> 
> [!CHECK] For each permitted binary
> 
> - Is it allowed without a password?
>     
> - Can arguments or environment variables be controlled?
>     
> - Does the binary support file reads, writes, interpreters, or shell escapes?
>     
> - Can it execute with elevated privileges under the current configuration?
>     
> 
> [!INFO] Reference  
> Use GTFOBins to investigate the exact binary and execution context: [https://gtfobins.github.io/](https://gtfobins.github.io/)

### [ ] SUID/SGID and capabilities

> [!EXAMPLE] Find SUID/SGID files
> 
> ```
> find / -type f \( -perm -4000 -o -perm -2000 \) -print 2>/dev/null
> ```
> 
> [!EXAMPLE] Enumerate Linux capabilities
> 
> ```
> getcap -r / 2>/dev/null
> ```
> 
> [!CHECK] Prioritize
> 
> - Unexpected privileged binaries.
>     
> - Custom binaries and scripts.
>     
> - Dangerous capabilities such as `cap_setuid` or `cap_dac_read_search`.
>     
> - Binaries using relative paths or loading writable libraries.
>     
> 
> [!WARNING] A capability is not automatically exploitable  
> Check the exact capability, binary behavior, effective privilege, and operating-system restrictions.

### [ ] Cron jobs and services

> [!EXAMPLE] Inspect scheduled jobs
> 
> ```
> cat /etc/crontab
> ls -la /etc/cron.d /etc/cron.hourly /etc/cron.daily 2>/dev/null
> crontab -l
> ```
> 
> [!EXAMPLE] Inspect services and listeners
> 
> ```
> ps aux
> ss -tulpn
> systemctl list-units --type=service --state=running
> ```
> 
> [!CHECK] Look for
> 
> - Privileged jobs invoking writable scripts.
>     
> - Unsafe wildcard or relative-path usage.
>     
> - Writable service binaries or configuration.
>     
> - Internal-only services running with elevated privileges.
>     
> - Sensitive data exposed through service logs.
>     

### [ ] Writable files and credential artifacts

> [!EXAMPLE] Find writable files while excluding virtual filesystems
> 
> ```
> find / -type f -writable \
>   -not -path '/proc/*' \
>   -not -path '/sys/*' \
>   -not -path '/dev/*' 2>/dev/null
> ```
> 
> [!EXAMPLE] Search common configuration formats
> 
> ```
> find /etc /opt /var/www /home -type f \
>   \( -name '*.conf' -o -name '*.config' -o -name '*.ini' \
>      -o -name '*.xml' -o -name '*.bak' \) 2>/dev/null
> ```
> 
> [!CHECK] Review
> 
> - Web application configuration and database credentials.
>     
> - Shell history and scripts.
>     
> - SSH private keys and authorized keys.
>     
> - Backup archives, database files, and application secrets.
>     
> - Docker or other container-management permissions.
>     
> - NFS export configuration and effective mount permissions.
>     

### [ ] Kernel exploits — last resort

> [!CHECK] Before attempting a kernel exploit
> 
> - Confirm the exact kernel and distribution.
>     
> - Check whether the vulnerability applies to that build.
>     
> - Inspect exploit prerequisites and reliability.
>     
> - Consider the risk of crashing the host.
>     
> - Prefer a safer, configuration-based route if one exists.
>     
> 
> [!WARNING] Do not trust version strings alone  
> Backported patches and vendor-specific changes can make version-only matching unreliable.

---

## 🪟 Phase 6 — Windows Initial Access & Enumeration

### [ ] Identify the Windows service path

> [!ABSTRACT] Initial access decision tree
> 
> - SMB → shares, authentication, signing, accessible files.
>     
> - Web / IIS → application behavior, WebDAV, upload paths, configuration.
>     
> - MSSQL → database permissions and linked servers.
>     
> - WinRM → validate authorized credentials.
>     
> - RDP → verify access and account rights.
>     
> - FTP → anonymous access, files, and upload permissions.
>     
> 
> [!WARNING] Validate service vulnerability before exploitation  
> Legacy vulnerability checks, such as MS17-010 or BlueKeep, do not prove that a host is vulnerable. Confirm OS/build, service configuration, and patch state first.

### [ ] Initial Windows context

> [!EXAMPLE] Basic enumeration
> 
> ```
> whoami /all
> hostname
> systeminfo
> ipconfig /all
> route print
> net user
> net localgroup administrators
> ```
> 
> [!CHECK] Record
> 
> - User, groups, and token privileges.
>     
> - OS edition, build, and installed patches.
>     
> - Local administrators and domain context.
>     
> - Network interfaces, routes, and local listeners.
>     
> - Available PowerShell and .NET versions.
>     
> - Application configuration and credential artifacts.
>     

### [ ] Windows privilege escalation

> [!CHECK] Token privileges  
> Inspect `whoami /priv` for privileges such as:
> 
> - `SeImpersonatePrivilege`
>     
> - `SeAssignPrimaryTokenPrivilege`
>     
> - `SeBackupPrivilege`
>     
> - `SeRestorePrivilege`
>     
> - `SeTakeOwnershipPrivilege`
>     
> - `SeDebugPrivilege`
>     
> 
> [!WARNING] Privileges need context  
> A listed privilege does not automatically grant SYSTEM. Confirm the OS, token context, exploitable service conditions, and applicable mitigation.

### [ ] Service permissions and paths

> [!EXAMPLE] Enumerate services
> 
> ```
> Get-CimInstance Win32_Service |
>   Select-Object Name, StartName, State, PathName
> ```
> 
> [!CHECK] Investigate
> 
> - Unquoted service paths with writable candidate directories.
>     
> - Writable service executables or configuration.
>     
> - Weak service DACLs.
>     
> - Services running as SYSTEM with user-controlled inputs.
>     
> - Scheduled tasks using writable scripts or executables.
>     
> 
> [!WARNING] Service changes are stateful  
> Replacing binaries or changing service configurations can interrupt applications. Capture the original configuration and obtain authorization before modifying it.

### [ ] Registry, stored credentials, and files

> [!EXAMPLE] Check AlwaysInstallElevated policy
> 
> ```
> reg query 'HKLM\SOFTWARE\Policies\Microsoft\Windows\Installer' /v AlwaysInstallElevated
> reg query 'HKCU\SOFTWARE\Policies\Microsoft\Windows\Installer' /v AlwaysInstallElevated
> ```
> 
> [!EXAMPLE] Inspect saved credentials
> 
> ```
> cmdkey /list
> ```
> 
> [!EXAMPLE] Inspect PowerShell history
> 
> ```
> Get-Content "$env:APPDATA\Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt" -ErrorAction SilentlyContinue
> ```
> 
> [!CHECK] Review
> 
> - Application configuration and database connection strings.
>     
> - Unattended installation files.
>     
> - Autologon settings.
>     
> - Scheduled-task actions and run-as accounts.
>     
> - Stored credentials and PowerShell history.
>     
> - Writable directories in privileged execution paths.
>     
> 
> [!WARNING] Credential handling  
> Treat recovered credentials as sensitive. Test them only against authorized targets, and avoid embedding real secrets in persistent notes.

### [ ] Automated Windows enumeration

> [!CHECK] Use an approved enumeration tool
> 
> - Transfer the tool using an allowed channel.
>     
> - Save output to a predictable path.
>     
> - Review token privileges, services, tasks, registry settings, and credentials.
>     
> - Validate each finding manually.
>     
> 
> [!NOTE] Tool limitations  
> Antivirus, EDR, PowerShell restrictions, and platform architecture can affect results. A failed tool execution does not prove that no privilege-escalation path exists.

---

## 🏰 Phase 7 — Active Directory Assumed-Breach Workflow

> [!TLDR] AD Attack Chain  
> `Provided Credentials → Domain Enumeration → Quick Wins → Host Access → Credential Reuse → Lateral Movement → Privilege Escalation → Domain-Level Proof`
> 
> Start by using the credentials supplied for the environment. Establish what they can access before attempting more intrusive techniques.

### [ ] Phase 1 — Validate the domain context

> [!EXAMPLE] Test SMB authentication and enumerate basic information
> 
> ```
> nxc smb <DC_IP> -u '<USER>' -p '<PASSWORD>'
> nxc smb <DC_IP> -u '<USER>' -p '<PASSWORD>' --shares
> ```
> 
> [!EXAMPLE] Collect BloodHound data
> 
> ```
> bloodhound-python -u '<USER>' -p '<PASSWORD>' \
>   -d '<DOMAIN>' -ns <DC_IP> -c All --zip
> ```
> 
> [!CHECK] Review BloodHound for
> 
> - Shortest paths to high-privilege groups.
>     
> - Kerberoastable and AS-REP-roastable users.
>     
> - Unconstrained and constrained delegation.
>     
> - Dangerous ACLs and ownership.
>     
> - DCSync rights and replication permissions.
>     
> - Local administrator relationships and reachable hosts.
>     

### [ ] Phase 2 — Enumerate users, groups, and directory objects

> [!EXAMPLE] Query LDAP with valid credentials
> 
> ```
> ldapsearch -x -H ldap://<DC_IP> \
>   -D '<USER>@<DOMAIN>' -W \
>   -b '<BASE_DN>' '(objectClass=user)' \
>   sAMAccountName description memberOf
> ```
> 
> [!EXAMPLE] NetExec domain enumeration
> 
> ```
> nxc smb <DC_IP> -u '<USER>' -p '<PASSWORD>' --users
> nxc smb <DC_IP> -u '<USER>' -p '<PASSWORD>' --groups
> nxc smb <DC_IP> -u '<USER>' -p '<PASSWORD>' --pass-pol
> ```
> 
> [!CHECK] Look for
> 
> - Service accounts and SPNs.
>     
> - Sensitive descriptions or scripts.
>     
> - Interesting group membership.
>     
> - Accessible SYSVOL and NETLOGON content.
>     
> - Password-policy and lockout constraints.
>     
> - Hostnames, shares, and delegated permissions.
>     

### [ ] Phase 3 — Credential attack opportunities

> [!CHECK] AS-REP roasting
> 
> - Identify accounts without Kerberos pre-authentication.
>     
> - Obtain the relevant AS-REP material only within scope.
>     
> - Attempt offline password recovery where authorized.
>     
> 
> [!EXAMPLE] Enumerate AS-REP-roastable accounts
> 
> ```
> impacket-GetNPUsers '<DOMAIN>/' \
>   -usersfile users.txt -dc-ip <DC_IP> -no-pass
> ```
> 
> [!CHECK] Kerberoasting
> 
> - Identify accounts with service principal names.
>     
> - Determine whether their service-ticket material is available.
>     
> - Assess service-account password strength and privilege.
>     
> 
> [!EXAMPLE] Request service-ticket material with valid credentials
> 
> ```
> impacket-GetUserSPNs '<DOMAIN>/<USER>' \
>   -dc-ip <DC_IP> -request
> ```
> 
> [!CHECK] Password spraying
> 
> - Check the domain lockout policy first.
>     
> - Use only explicitly permitted test candidates.
>     
> - Keep attempts low-volume and track results.
>     
> - Stop immediately if lockout or service-impact risk appears.
>     
> 
> [!WARNING] Password spraying can lock accounts  
> Do not use an arbitrary password list or repeat attempts without understanding the policy. Follow the engagement's rate limits and authorization.

### [ ] Phase 4 — SYSVOL, shares, and configuration secrets

> [!EXAMPLE] Check SYSVOL access
> 
> ```
> smbclient //<DC_IP>/SYSVOL -U '<DOMAIN>/<USER>'
> ```
> 
> [!CHECK] Search authorized accessible content for
> 
> - Scripts containing credentials.
>     
> - Group Policy Preferences artifacts.
>     
> - Deployment and automation configuration.
>     
> - Connection strings and service-account references.
>     
> - Host inventories and application paths.
>     
> 
> [!NOTE] Evidence handling  
> Record the file path, access permissions, and relevant redacted excerpt. Do not copy unrelated personal or business data into the assessment notes.

### [ ] Phase 5 — Analyze privilege relationships

> [!CHECK] If BloodHound reveals an interesting path
> 
> - Identify the source principal.
>     
> - Identify the exact relationship or permission.
>     
> - Identify the affected user, group, computer, or domain object.
>     
> - Determine the action that the permission enables.
>     
> - Validate the path using the least intrusive authorized method.
>     
> - Record the resulting access and cleanup requirements.
>     
> 
> [!INFO] Common relationships to investigate  
> `GenericAll`, `GenericWrite`, `WriteDACL`, `WriteOwner`, `ForceChangePassword`, group membership control, delegation, and replication rights.
> 
> [!WARNING] ACL names are not enough  
> Interpret the target object, inherited permissions, object-specific rights, and effective access. A relationship label alone does not prove that a complete escalation chain is viable.

### [ ] Phase 6 — Lateral movement and ticket use

> [!CHECK] Before accessing another host
> 
> - Confirm the target is in scope.
>     
> - Identify the authentication method and account context.
>     
> - Test the credential against the intended service.
>     
> - Verify whether the account has administrative rights on the target.
>     
> - Record the route and the resulting privilege level.
>     
> 
> [!EXAMPLE] Validate SMB credentials against an authorized host
> 
> ```
> nxc smb <TARGET_IP> -u '<USER>' -p '<PASSWORD>'
> ```
> 
> [!NOTE] Credential types are not interchangeable  
> Passwords, NTLM hashes, Kerberos tickets, and certificate credentials have different requirements and scopes. Record the credential type and the services for which it was validated.

### [ ] Phase 7 — Domain-level privilege validation

> [!CHECK] High-impact paths
> 
> - Replication rights / DCSync.
>     
> - Dangerous ACLs over privileged principals.
>     
> - Delegation misconfiguration.
>     
> - Group Policy permissions.
>     
> - Certificate services and AD CS misconfigurations.
>     
> - Administrative credential exposure.
>     
> 
> [!WARNING] Domain compromise claims need evidence  
> Demonstrate the specific permission or authentication path that yielded domain-level access. Avoid claiming Domain Admin based only on an enumeration result or a theoretically exploitable relationship.

---

## 🗄️ Phase 8 — MSSQL Enumeration & Attack Paths

### [ ] Step 1 — Connect and identify the instance

> [!CHECK] Establish
> 
> - SQL Server version and instance details.
>     
> - Authentication mode.
>     
> - Current login and effective server/database roles.
>     
> - Whether the account is `sysadmin`.
>     
> - Whether linked servers or external data sources exist.
>     

> [!EXAMPLE] Test an authorized SQL connection
> 
> ```
> impacket-mssqlclient '<DOMAIN>/<USER>:<PASSWORD>@<TARGET_IP>' -windows-auth
> ```

### [ ] Step 2 — Enumerate privileges and configuration

> [!EXAMPLE] Read-only SQL context checks
> 
> ```
> SELECT @@VERSION;
> SELECT SYSTEM_USER;
> SELECT IS_SRVROLEMEMBER('sysadmin');
> ```
> 
> [!CHECK] Review
> 
> - Server and database roles.
>     
> - `EXECUTE AS` permissions and impersonation opportunities.
>     
> - `xp_cmdshell` configuration and permissions.
>     
> - Linked-server configuration.
>     
> - File access capabilities and database-level permissions.
>     

### [ ] Step 3 — Identify the viable execution path

> [!ABSTRACT] MSSQL decision tree
> 
> - `sysadmin` access → assess enabled features and permitted execution capability.
>     
> - Impersonation rights → determine which login can be impersonated and its privileges.
>     
> - Linked server → determine authentication mapping and remote permissions.
>     
> - File access → determine effective file permissions and server context.
>     
> - Outbound authentication → assess whether an authorized test can demonstrate credential exposure.
>     
> 
> [!WARNING] Configuration changes require explicit approval  
> Enabling OS command execution or altering server settings can create high-impact changes. Record the baseline, obtain authorization, and restore the original state after validation.

### [ ] Step 4 — Linked-server analysis

> [!EXAMPLE] Enumerate linked servers
> 
> ```
> EXEC sp_linkedservers;
> ```
> 
> [!CHECK] For each link
> 
> - Identify the remote server.
>     
> - Determine the security context used for the connection.
>     
> - Identify the permissions granted to that context.
>     
> - Determine whether the link creates an authorized lateral path.
>     
> 
> [!NOTE] A linked server is not automatically an escalation  
> Remote execution depends on login mapping, server roles, provider settings, and remote configuration.

---

## 🔀 Phase 9 — Pivoting & Tunneling

### [ ] When to pivot

> [!CHECK] Pivot when
> 
> - A discovered host is reachable only from a compromised system.
>     
> - A service listens only on loopback or an internal interface.
>     
> - A second network is visible in routes or interfaces.
>     
> - Valid credentials exist for a host outside your direct reach.
>     
> 
> [!ABSTRACT] Pivot workflow  
> `Compromised Host → Identify Routes → Establish Tunnel → Add Route / SOCKS Proxy → Test Reachability → Enumerate Internal Targets`

### [ ] Ligolo-ng

> [!CHECK] Before setup
> 
> - Obtain the approved proxy and agent binaries.
>     
> - Confirm that the required interface and route are permitted.
>     
> - Record the internal subnet and avoid conflicting routes.
>     
> - Ensure the listener is reachable from the agent.
>     
> 
> [!EXAMPLE] Attacker-side interface setup
> 
> ```
> sudo ip tuntap add user "$(whoami)" mode tun ligolo
> sudo ip link set ligolo up
> ```
> 
> [!EXAMPLE] Start the proxy
> 
> ```
> ./proxy -selfcert -laddr 0.0.0.0:11601
> ```
> 
> [!CHECK] Agent-side workflow
> 
> - Transfer the correct agent to the authorized pivot host.
>     
> - Connect the agent to the proxy.
>     
> - Select the session and inspect its interfaces.
>     
> - Start the tunnel.
>     
> - Add only the required internal route.
>     
> - Validate reachability to an in-scope internal host.
>     
> 
> [!WARNING] TLS and listeners  
> Self-signed certificates and permissive listeners are common lab choices, not ideal production defaults. Do not expose a pivot listener to untrusted networks unnecessarily.

### [ ] Chisel and SSH alternatives

> [!CHECK] Select the tunnel based on access
> 
> - SSH available → consider local, remote, or dynamic forwarding.
>     
> - SOCKS proxy required → confirm proxy-aware tooling is configured correctly.
>     
> - Only a single internal service is required → prefer a narrow port forward.
>     
> - Second pivot required → validate each hop separately.
>     
> 
> [!EXAMPLE] SSH local port forward
> 
> ```
> ssh -N -L 127.0.0.1:13389:<INTERNAL_HOST>:3389 <USER>@<PIVOT_HOST>
> ```
> 
> [!NOTE] Routing checks  
> Verify the route table, tunnel state, and target port independently. A successful tunnel connection does not mean that every internal host or port is reachable.

---

## 🔑 Phase 10 — Password & Hash Handling

### [ ] Identify the credential type

> [!CHECK] Determine whether the material is
> 
> - Plaintext password.
>     
> - NTLM hash.
>     
> - NetNTLM challenge-response capture.
>     
> - Kerberos ticket or ticket-related hash.
>     
> - Unix password hash.
>     
> - Private key, certificate, or application token.
>     
> 
> [!WARNING] Correct identification matters  
> NTLM hashes, NetNTLMv2 challenge-response material, and Unix password hashes are different formats. Select the appropriate recovery or authentication method.

### [ ] Hashcat reference

> [!EXAMPLE] General syntax
> 
> ```
> hashcat -m <MODE> <HASH_FILE> <WORDLIST>
> ```
> 
> [!INFO] Common modes
> 
> |Format|Hashcat mode|
> |---|---|
> |MD5|`0`|
> |NTLM|`1000`|
> |NetNTLMv2|`5600`|
> |md5crypt|`500`|
> |bcrypt|`3200`|
> |SHA-256 crypt|`7400`|
> |SHA-512 crypt|`1800`|
> |Kerberos 5 TGS-REP etype 23|`13100`|
> |Kerberos 5 AS-REP etype 23|`18200`|
> 
> [!WARNING] Confirm the actual format  
> These are common modes, not a guarantee that the supplied material matches the format. Use hash identification and Hashcat's current documentation before launching a long recovery attempt.

### [ ] Credential reuse

> [!CHECK] When a credential is recovered
> 
> - Record its source and credential type.
>     
> - Test it only against authorized targets.
>     
> - Identify the account scope: local, domain, service, or application.
>     
> - Avoid lockout-prone repeated attempts.
>     
> - Update the attack graph with confirmed access.
>     
> - Protect the credential in notes and evidence storage.
>     

---

## 📦 Phase 11 — File Transfer

> [!TLDR] Choose the simplest permitted method  
> `HTTP(S) → SMB → SCP/SFTP → approved tunnel → Base64 for small text artifacts`
> 
> [!CHECK] Before transferring
> 
> - Confirm that the file is required for the test.
>     
> - Use an approved transfer path.
>     
> - Record the source and destination.
>     
> - Verify file size and integrity.
>     
> - Remove temporary copies when no longer needed.
>     

### [ ] Python HTTP server

> [!EXAMPLE] Serve files from the attacker machine
> 
> ```
> python3 -m http.server 8000
> ```
> 
> [!NOTE] Use a dedicated directory  
> Start the server in a folder containing only files intended for transfer. Do not expose your entire home directory or evidence repository.

### [ ] Integrity verification

> [!EXAMPLE] Calculate a SHA-256 hash
> 
> ```
> sha256sum <FILE>
> ```
> 
> Compare the source and destination hashes when possible.

---

## 🐚 Phase 12 — Shells & Session Stability

### [ ] Before upgrading a shell

> [!CHECK] Confirm
> 
> - Which user owns the session.
>     
> - Which host and network interface it belongs to.
>     
> - Whether the shell is interactive or non-interactive.
>     
> - Whether a TTY is required for the next step.
>     
> - Whether a stable listener or port forward is already active.
>     

### [ ] Linux TTY upgrade

> [!EXAMPLE] Check for Python
> 
> ```
> python3 -c 'import pty; pty.spawn("/bin/bash")'
> ```
> 
> [!NOTE] Terminal behavior  
> If interactive job control or terminal settings are broken, stabilize the session using an available TTY method appropriate to the target. Avoid losing a working shell while upgrading it.

### [ ] Listener checklist

> [!CHECK] Before expecting a callback
> 
> - Confirm the listener is bound to the correct interface.
>     
> - Confirm the chosen port is reachable.
>     
> - Confirm the payload architecture matches the target.
>     
> - Confirm the target can reach the callback address.
>     
> - Confirm the egress path and tunnel are active.
>     
> - Keep an alternative session open where possible.
>     

> [!WARNING] Shell failures are often network failures  
> A payload may execute successfully but fail to connect because of the wrong callback IP, blocked egress, NAT, routing, or listener binding. Diagnose the network path before regenerating payloads repeatedly.

---

## 💥 Phase 13 — CVE & Exploit Research

### [ ] Search workflow

> [!EXAMPLE] Search local exploit references
> 
> ```
> searchsploit <PRODUCT> <VERSION>
> ```
> 
> [!EXAMPLE] Review the exploit details
> 
> ```
> searchsploit -x <EXPLOIT_ID>
> ```
> 
> [!CHECK] Validate the candidate
> 
> - Product and version match.
>     
> - Required configuration is present.
>     
> - The exploit targets the correct platform and architecture.
>     
> - Required authentication or privileges are available.
>     
> - Known mitigations and patches are considered.
>     
> - The exploit is safe enough for the authorized environment.
>     
> 
> [!WARNING] Exploit code is untrusted input  
> Read the source before running it. Inspect network behavior, file writes, persistence, callbacks, and cleanup. Do not run an exploit merely because a search result mentions the target version.

---

## 📸 Phase 14 — Proof Collection & Reporting

### [ ] Proof checklist

> [!CHECK] For each Linux target
> 
> - Capture the required low-privilege proof.
>     
> - Capture the required privileged proof.
>     
> - Include `whoami`, hostname, and target context where possible.
>     
> - Keep the screenshot readable and show the proof value clearly.
>     
> 
> [!CHECK] For each Windows target
> 
> - Capture the required low-privilege proof.
>     
> - Capture the required Administrator/SYSTEM proof where applicable.
>     
> - Include `whoami /all` or equivalent context where useful.
>     
> - Show enough host context to distinguish the target.
>     
> 
> [!CHECK] For the AD set
> 
> - Record the initial credentials and starting context.
>     
> - Document each host and lateral-movement step.
>     
> - Capture evidence for each required machine proof.
>     
> - Explain the relationship or permission that enabled each escalation.
>     
> - Record the final domain-level impact with supporting evidence.
>     

### [ ] Per-machine report template

> [!EXAMPLE] Copy for every target
> 
> ```
> # Target: <HOSTNAME> — <IP>
> 
> ## Reconnaissance
> - OS:
> - Open ports:
> - Service versions:
> 
> ## Initial Access
> - Vulnerability / misconfiguration:
> - Preconditions:
> - Reproduction steps:
> - Evidence:
> 
> ## Privilege Escalation
> - Initial user:
> - Root cause:
> - Reproduction steps:
> - Final privilege:
> - Evidence:
> 
> ## Credentials / Pivoting
> - Credential source:
> - Credential type:
> - Validated targets:
> - Routes / tunnels:
> 
> ## Proof
> - Required proof captured:
> - Screenshot paths:
> 
> ## Cleanup
> - Changes restored:
> - Temporary artifacts removed:
> - Outstanding items:
> ```

### [ ] Final report quality check

> [!CHECK] Verify that
> 
> - Every finding has a clear root cause.
>     
> - Reproduction steps are ordered and complete.
>     
> - Evidence supports the claimed impact.
>     
> - Screenshots are readable and attributable to the correct host.
>     
> - Sensitive credentials are redacted where appropriate.
>     
> - Recommendations address the underlying weakness.
>     
> - Cleanup and any unresolved artifacts are documented.
>     

---

## ⏱️ Phase 15 — Stuck? Reset the Methodology

> [!TLDR] The 15-point reset
> 
> 1. Re-read the complete port scan.
>     
> 2. Recheck nonstandard web ports.
>     
> 3. Inspect the application manually.
>     
> 4. Enumerate files, shares, and backups.
>     
> 5. Revisit service versions and configurations.
>     
> 6. Check all credentials already discovered.
>     
> 7. Check local users and groups.
>     
> 8. Review sudo or Windows token privileges.
>     
> 9. Inspect scheduled tasks and services.
>     
> 10. Search configuration files and history.
>     
> 11. Revisit database permissions and linked servers.
>     
> 12. Review AD relationships and delegation.
>     
> 13. Check internal routes and listening services.
>     
> 14. Validate a new hypothesis with a small test.
>     
> 15. If there is no new evidence, switch targets and return later.
>     

> [!WARNING] Stop repeating failed approaches  
> A repeated failure without a changed assumption is not progress. Identify what the previous attempt proved, what it disproved, and which missing prerequisite must be tested next.

---

## ⚡ Phase 16 — Quick Reference

### [ ] NetExec

> [!EXAMPLE] SMB credential validation
> 
> ```
> nxc smb <TARGET_IP> -u '<USER>' -p '<PASSWORD>'
> ```
> 
> [!EXAMPLE] Enumerate shares and policy
> 
> ```
> nxc smb <TARGET_IP> -u '<USER>' -p '<PASSWORD>' --shares
> nxc smb <DC_IP> -u '<USER>' -p '<PASSWORD>' --pass-pol
> ```
> 
> [!EXAMPLE] WinRM authentication test
> 
> ```
> nxc winrm <TARGET_IP> -u '<USER>' -p '<PASSWORD>'
> ```
> 
> [!NOTE] Syntax changes  
> NetExec modules and flags vary by version. Confirm options with `nxc <protocol> -h` and the relevant module help.

### [ ] Impacket

> [!EXAMPLE] Common tool reference
> 
> ```
> impacket-mssqlclient     → MSSQL client
> impacket-GetNPUsers      → AS-REP roasting assessment
> impacket-GetUserSPNs     → Kerberoasting assessment
> impacket-secretsdump     → authorized credential-dump operations
> impacket-psexec          → remote execution using authorized admin access
> impacket-wmiexec         → remote execution over WMI
> impacket-smbclient       → SMB interaction
> ```
> 
> [!NOTE] Use exact installed names  
> Package versions and distributions may expose legacy names or different executable wrappers. Check `command -v <tool>` and the tool's help output.

### [ ] High-value Linux locations

> [!INFO] Files worth inspecting when authorized
> 
> - `/etc/passwd` and `/etc/shadow` — account metadata and password hashes.
>     
> - `/etc/crontab` and `/etc/cron.d/` — scheduled tasks.
>     
> - `/home/*/.bash_history` — command history.
>     
> - `/home/*/.ssh/` — SSH keys and configuration.
>     
> - `/var/www/` — web content and application configuration.
>     
> - `/opt/` — custom applications and scripts.
>     
> - `/proc/` — runtime process information, subject to permissions.
>     

### [ ] High-value Windows locations

> [!INFO] Files worth inspecting when authorized
> 
> - `C:\Windows\System32\config\` — local registry hives, subject to access.
>     
> - `C:\Windows\NTDS\ntds.dit` — Active Directory database on a DC.
>     
> - `C:\inetpub\wwwroot\` — IIS web content and configuration.
>     
> - `C:\ProgramData\` — application configuration and data.
>     
> - `%APPDATA%\Microsoft\Windows\PowerShell\PSReadLine\` — PowerShell history.
>     
> - `C:\Windows\Panther\` — installation-related configuration files.
>     

---

## 🧠 Final Exam Mindset

> [!ABSTRACT] The core methodology  
> `Recon → Enumerate → Hypothesize → Validate → Exploit → Stabilize → Escalate → Loot → Pivot → Prove → Report`
> 
> [!SUCCESS] Verification Rule
> 
> - Every successful exploit must have evidence.
>     
> - Every credential must be tested within scope.
>     
> - Every privilege escalation must identify its root cause.
>     
> - Every pivot must have a documented route.
>     
> - Every required proof must be captured before moving on.
>     
> - Every state change must have a cleanup plan.
>     
> 
> [!TLDR] The rule that prevents wasted time  
> **Enumerate with purpose. Exploit with evidence. Verify every transition. Document as you go.**