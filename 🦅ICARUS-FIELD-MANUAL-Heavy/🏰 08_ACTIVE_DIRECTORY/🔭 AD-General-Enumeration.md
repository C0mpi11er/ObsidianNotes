# 🔍 Enumeration
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR] Mission Control
> Systematically discover live hosts, map the Active Directory structure, and enumerate domain objects to identify attack paths. Always document findings and save outputs in multiple formats.

---

## 1.1 Network & Host Discovery

> [!CHECK] **1.1.1 Nmap Ping Sweeps**
> - [ ] Execute ping sweeps to discover live hosts before port scanning.
> 
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -sn <IP_Range/CIDR>                     # Ping sweep only: discovers live hosts via ICMP/ARP without port scanning
> > nmap -PE -PS445 -PA80 -PP -sn 172.16.5.0/23         # Thorough host discovery: ICMP echo, TCP SYN to 445, TCP ACK to 80, IP Protocol Ping
> > nmap -sP <IP_Range/CIDR> -oN live_hosts.txt  # Legacy ping sweep syntax, saves output to live_hosts.txt
> > ```

> [!CHECK] **1.1.2 Nmap Basic TCP Scanning**
> - [ ] Perform TCP scans based on privilege level and speed requirements.
> 
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -sT 172.16.5.25                         # TCP Connect Scan: completes full handshake, reliable but noisy
> > nmap -sS 172.16.5.25                         # TCP SYN "half-open" scan: stealthier, requires root/admin, default if privileged
> > nmap -F 172.16.5.25                          # Fast scan: checks only the top 100 most common ports
> > nmap -p 80,443,3389 172.16.5.25              # Scan specific ports (comma-separated)
> > nmap -p- 172.16.5.25                         # Scan all 65535 TCP ports (can be slow)
> > nmap --top-ports 1000 172.16.5.25            # Scan the top 1000 most common TCP ports
> > nmap -r 172.16.5.25                          # Scan ports sequentially instead of randomized order
> > ```

> [!CHECK] **1.1.3 Nmap UDP Scanning**
> - [ ] Scan for UDP services.
> 
> > [!WARNING] Performance Note
> > UDP scanning is significantly slower and less reliable than TCP. Use `--top-ports` to save time unless a comprehensive scan is explicitly required.
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -sU 172.16.5.25                         # Scan common UDP ports (slow and less reliable)
> > nmap -sU --top-ports 20 172.16.5.25          # Scan top 20 most common UDP ports
> > nmap -sU --top-ports 100 -oN udp.txt 172.16.5.25    # Scan top 100 UDP ports and save to file
> > ```

> [!CHECK] **1.1.4 Nmap Version & OS Detection**
> - [ ] Identify service versions and operating systems.
> 
> > [!DANGER] Privilege Requirement
> > OS detection (`-O`) and SYN scans (`-sS`) require root/admin privileges. OS detection also requires at least one open and one closed port.
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -sV 172.16.5.25                         # Attempt to determine service versions on open ports
> > nmap -sV --version-intensity 9 172.16.5.25   # Maximum version detection intensity (0-9, default is 7)
> > nmap -O 172.16.5.25                          # Attempt OS detection (requires root)
> > nmap -A 172.16.5.25                          # Aggressive scan: enables OS (-O), version (-sV), default scripts (-sC), and traceroute
> > ```

> [!CHECK] **1.1.5 Nmap Comprehensive Initial Scan**
> - [ ] Execute a full, structured initial scan and save outputs.
> 
> > [!SUCCESS] Pro Tip
> > Always use `-oA` to save all output formats (`.nmap`, `.gnmap`, `.xml`) simultaneously for flexible reporting and tool chaining.
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -sS -sV -O -sC -T4 -p- -oA nmap_tcp_initial_$(date +%Y%m%d)_Target 172.16.5.25
> > ```

> [!CHECK] **1.1.6 Nmap Scripting Engine (NSE)**
> - [ ] Leverage NSE for deeper enumeration and vulnerability checks.
> 
> > [!WARNING] Caution with Vuln Scripts
> > Scripts like `vuln` can be noisy or potentially disruptive. Use with caution in production environments.
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -sC 172.16.5.25                         # Run default set of "safe" NSE scripts
> > nmap --script vuln 172.16.5.25               # Run scripts that check for known vulnerabilities (use with caution)
> > nmap --script "smb-*" 172.16.5.25            # Run all SMB-related enumeration and vulnerability scripts
> > nmap --script "ldap-*" 172.16.5.25           # Run all LDAP-related enumeration scripts
> > nmap --script http-shellshock -p 80,443 --script-args uri=/cgi-bin/test.cgi 172.16.5.25 # Run specific script with custom arguments
> > ```

> [!CHECK] **1.1.7 Nmap Timing & Evasion**
> - [ ] Adjust timing and apply evasion techniques to bypass basic security controls.
> 
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -T4 172.16.5.25                         # Timing template: T0 (paranoid/slowest) to T5 (insane/fastest). T3/T4 are standard.
> > nmap -f 172.16.5.25                          # Fragment packets into 8-byte chunks to evade simple IDS
> > nmap -D RND:5 172.16.5.25                    # Decoy scan: generate 5 random decoy IPs to hide your real IP
> > nmap -sI <zombie_ip>:<port> 172.16.5.25      # Idle zombie scan: completely blind scan using a third-party host
> > nmap --source-port 53 172.16.5.25            # Spoof source port (e.g., 53 for DNS) to bypass naive firewall rules
> > nmap --spoof-mac 0 172.16.5.25               # Randomize MAC address (local Ethernet segment only)
> > ```

> [!CHECK] **1.1.8 Nmap Advanced Scan Types**
> - [ ] Utilize specialized TCP/IP scans for firewall mapping and stealth.
> 
> > [!ATTENTION] Windows Behavior
> > Modern Windows hosts typically drop NULL, FIN, and Xmas scans, making them ineffective against Windows but occasionally useful for legacy or Unix systems.
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -sN 172.16.5.25                         # TCP NULL scan: no flags set
> > nmap -sF 172.16.5.25                         # TCP FIN scan: only FIN flag set
> > nmap -sX 172.16.5.25                         # Xmas scan: FIN, PSH, and URG flags set
> > nmap -sA 172.16.5.25                         # TCP ACK scan: maps firewall rulesets (filtered vs unfiltered)
> > nmap -sO 172.16.5.25                         # IP Protocol scan: discovers supported IP protocols (ICMP, TCP, UDP, etc.)
> > ```

> [!CHECK] **1.1.9 Nmap Output Formats**
> - [ ] Save scan results in appropriate formats for reporting and tool chaining.
> 
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -oN normal.txt 172.16.5.25                     # Save output in normal, human-readable format
> > nmap -oG grepable.gnmap 172.16.5.25                 # Save output in grepable format for easy bash parsing
> > nmap -oX xml.xml 172.16.5.25                        # Save output in XML format (ideal for importing into other tools)
> > nmap -oA basename 172.16.5.25                       # Save output in All formats (.nmap, .gnmap, .xml) simultaneously
> > ```

> [!CHECK] **1.1.10 Nmap AD-Specific Ports**
> - [ ] Target core Active Directory ports for focused enumeration.
> 
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nmap -p 53,88,135,137,139,389,445,464,593,636,1433,3268,3269,5985,5986,9389,49152-65535 172.16.5.5
> > ```

> [!CHECK] **1.1.11 Alternative Host Discovery**
> - [ ] Use alternative tools for fast scanning, ARP discovery, or passive sniffing.
> 
> > [!EXAMPLE] Bash Commands
> > ```bash
> > masscan 172.16.5.0/23 -p80,443,445 --rate 100000    # Extremely fast asynchronous TCP port scanner (use high rates with caution)
> > fping -a -g 172.16.5.0/23 2>/dev/null               # Ping a range, suppress errors, and show only alive (-a) hosts
> > sudo netdiscover -r 172.16.5.0/23 -i eth0           # Active ARP reconnaissance to discover hosts on the local subnet
> > sudo tcpdump -i eth0 -w capture.pcap         # Passive network sniffing to capture ARP, MDNS, NBT-NS, DHCP, DNS traffic
> > searchsploit "apache 2.4.51"                 # Search local exploit database for specific software versions
> > searchsploit 50768 -m /tmp/                  # Copy (-m) a specific exploit by its EDB-ID to a local directory
> > ```

---

## 1.2 Mapping AD Structure & Finding Services

> [!CHECK] **1.2.1 DNS Digging**
> - [ ] Enumerate DNS records to identify AD services, domain controllers, and potential zone transfer vulnerabilities.
> 
> > [!EXAMPLE] Bash & Windows Commands
> > ```bash
> > dnsrecon -d corp.local -t srv                # Enumerate DNS SRV records to find AD services (LDAP, Kerberos, GC)
> > dnsrecon -d corp.local -a                    # Attempt a full DNS zone transfer (AXFR)
> > nslookup -type=SRV _ldap._tcp.dc._msdcs.corp.local  # Query DNS specifically for LDAP Domain Controller SRV records
> > nltest /dclist:corp.local                    # Windows built-in: List all Domain Controllers for the specified domain
> > nltest /domain_trusts                        # Windows built-in: Show domain trust relationships for the current domain
> > dig @10.10.10.10 corp.local AXFR +nocookie   # Linux DNS tool: Attempt a DNS zone transfer from a specific nameserver
> > adidnsdump -u corp\user -p 'Pass123' ldap://10.10.10.10 -r # Dump AD Integrated DNS records, resolving unknown records (-r)
> > ```

> [!CHECK] **1.2.2 SMB/NetBIOS Snooping**
> - [ ] Enumerate SMB shares, users, groups, and password policies.
> 
> > [!EXAMPLE] Bash Commands
> > ```bash
> > enum4linux-ng -A 10.10.10.10                 # Comprehensive SMB enumeration: users, groups, shares, OS info, password policy
> > enum4linux-ng -U 10.10.10.10                 # Enumerate users via SMB/RPC
> > nbtscan -r 10.10.10.0/24                     # Scan an entire IP range for NetBIOS name information
> > nxc smb 10.10.10.0/24                        # Basic NetExec SMB enum: OS, null sessions, SMB signing status
> > nxc smb 10.10.10.0/24 --shares               # Enumerate accessible SMB shares across the range
> > nxc smb 10.10.10.10 -u '' -p '' --users      # Attempt to enumerate users via SMB null session
> > nxc smb 10.10.10.10 -u user -p pass --rid-brute 50000 # Bruteforce RIDs to enumerate users (up to RID 50000)
> > smbmap -H 10.10.10.10                        # List SMB shares anonymously
> > smbmap -u user -p pass -d corp -H 10.10.10.10 -R 'C$' --dir-only # Recursive directory listing of a specific share
> > ```

> [!CHECK] **1.2.3 LDAP Interrogation**
> - [ ] Query LDAP for RootDSE, users, computers, and groups (anonymous or authenticated).
> 
> > [!EXAMPLE] Bash Commands
> > ```bash
> > # Anonymous RootDSE query: Gets naming contexts (base DNs) and server capabilities
> > ldapsearch -x -H ldap://10.10.10.10 -s base -b "" "(objectClass=*)" namingContexts defaultNamingContext supportedSASLMechanisms +
> > 
> > # Anonymous user enumeration: Grabs key attributes for all user objects
> > ldapsearch -x -H ldap://10.10.10.10 -b "DC=corp,DC=local" "(&(objectClass=user)(objectCategory=person))" sAMAccountName description pwdLastSet lastLogon userAccountControl
> > 
> > # Anonymous computer enumeration: Grabs OS, SPNs, and delegation settings
> > ldapsearch -x -H ldap://10.10.10.10 -b "DC=corp,DC=local" "(objectClass=computer)" dNSHostName operatingSystem servicePrincipalName msDS-AllowedToDelegateTo userAccountControl
> > 
> > # Authenticated LDAP query
> > ldapsearch -x -H ldap://10.10.10.10 -D "corp\user" -w "Password123" -b "DC=corp,DC=local" "(objectClass=group)" member
> > ```

> [!CHECK] **1.2.4 PowerShell / Python AD Enumeration**
> - [ ] Use specialized AD enumeration tools for deep policy and object inspection.
> 
> > [!EXAMPLE] PowerShell Commands
> > ```powershell
> > Get-NetDomain                                # PowerView: Get current domain object
> > Get-DomainPolicy                             # PowerView: Get default domain policy (password, lockout, kerberos settings)
> > (Get-DomainPolicy)."systemaccess"            # PowerView: Extract specific password and lockout policy settings
> > Get-ADDomainController -Discover -Service PrimaryDC # ADModule: Find the PDC Emulator
> > ```
> > [!EXAMPLE] Python Commands
> > ```bash
> > windapsearch.py --dc-ip 10.10.10.10 -u user -p pass --da # Python: Find all Domain Admins
> > ldapdomaindump ldap://10.10.10.10 -u corp\user -p 'Pass' -o /tmp/dump # Python: Dump entire domain info to HTML/JSON for offline review
> > ```

> [!CHECK] **1.2.5 RPC & MSSQL / Exchange / ADCS Probing**
> - [ ] Enumerate RPC endpoints, database instances, and certificate templates.
> 
> > [!EXAMPLE] Bash & PowerShell Commands
> > ```bash
> > rpcclient -U "" -N 10.10.10.10               # Attempt null session connection to RPC
> > # Inside rpcclient: srvinfo, enumdomusers, enumdomgroups, queryuser <RID>, lookupsids S-1-5-21-3842939050-3880317879-2865463114
> > rpcdump.py 10.10.10.10                       # Impacket: List available RPC endpoints and their string bindings
> > nmap -p 1433 --script ms-sql-info,ms-sql-xp-cmdshell 172.16.5.25 # Nmap: Enumerate MSSQL and check for xp_cmdshell availability
> > certipy find -u user@corp.local -p 'Pass' -dc-ip 10.10.10.10 -vulnerable # Certipy: Find misconfigured/vulnerable AD CS certificate templates
> > ```
> > ```powershell
> > Get-SQLInstanceDomain -Verbose               # PowerUpSQL: Discover MSSQL instances via SPN enumeration
> > ```

---

## 1.3 Domain Object Enumeration

> [!CHECK] **1.3.1 PowerView User/Group/Computer Hunting**
> - [ ] Identify high-value targets like Kerberoastable users, AS-REP roastable users, and delegation misconfigurations.
> 
> > [!EXAMPLE] PowerShell Commands
> > ```powershell
> > Get-NetUser -SPN                             # Find users with Service Principal Names (Kerberoasting targets)
> > Get-NetUser -PreauthNotRequired              # Find users with Kerberos Pre-Authentication disabled (AS-REP Roasting targets)
> > Get-NetUser -TrustedToAuth                   # Find users/computers trusted for constrained delegation
> > Get-NetUser -Unconstrained                   # Find users/computers with unconstrained delegation enabled
> > Get-NetUser -AdminCount                      # Find users protected by AdminSDHolder (usually privileged)
> > Get-NetGroupMember -GroupName "Domain Admins" -Recurse # List all members of Domain Admins, including nested groups
> > Get-NetComputer -OperatingSystem "*Server*"  # Find all computer objects running a Server OS
> > Find-InterestingDomainAcl -ResolveGUIDs      # Find abnormal ACLs (e.g., GenericAll, WriteDACL) on domain objects
> > Get-NetDomainTrust                           # Map trust relationships to other domains
> > ```

> [!CHECK] **1.3.2 ADModule Native Cmdlets**
> - [ ] Use built-in Windows AD modules for reliable, native enumeration.
> 
> > [!EXAMPLE] PowerShell Commands
> > ```powershell
> > Get-ADUser -Filter {Enabled -eq $true -and PasswordNeverExpires -eq $true} -Properties PasswordNeverExpires, SamAccountName # Find bad password policies
> > Get-ADUser -Filter {(userAccountControl -band 4194304) -and (Enabled -eq $true)} # Find accounts with DONT_REQ_PREAUTH (AS-REP)
> > Get-ADComputer -Filter {userAccountControl -band 524288} # Find computers with Unconstrained Delegation (TRUSTED_FOR_DELEGATION)
> > Get-ADTrust -Filter *                        # List all domain trusts
> > ```


> [!CHECK] **1.3.4 NetExec (nxc) Mass Enumeration**
> - [ ] Perform rapid, credential-based mass enumeration across subnets.
> 
> > [!EXAMPLE] Bash Commands
> > ```bash
> > nxc smb 10.10.10.0/24 -u user -p pass --users --groups --loggedon-users --laps # Enumerate users, groups, active sessions, and LAPS passwords across subnet
> > nxc ldap 10.10.10.10 -u user -p pass --kerberoasting hashes.txt --asreproast asrep.txt # Extract Kerberoast and AS-REP roastable accounts directly via LDAP
> > ```

> [!CHECK] **1.3.5 Living Off The Land (LOLBAS) Enum**
> - [ ] Utilize native Windows binaries for stealthy enumeration when third-party tools are blocked or detected.
> 
> > [!EXAMPLE] Windows CMD Commands
> > ```cmd
> > net user /domain                             # Native: List all domain users
> > net group "Domain Admins" /domain            # Native: List Domain Admin members
> > dsquery user -name admin*                    # Native (RSAT/DC): Query users matching a name pattern
> > wmic useraccount get name,sid                # Native: List local/domain users and their SIDs
> > nltest /domain_trusts                        # Native: List domain trusts
> > whoami /priv                                 # Native: Check current user's enabled privileges (e.g., SeBackupPrivilege)
> > ```

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

