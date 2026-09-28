
## 🔎 UNIVERSAL ENUMERATION FRAMEWORK

> [!ABSTRACT]
> **ENUMERATION LOOP**
> Run broad discovery first, then branch into service-specific enumeration. Never let a single port dictate the whole attack path.
>


### [ ] Initial Recon — Run in Parallel Immediately

> [!EXAMPLE]
> **Initial Recon — Run in Parallel Immediately**
>
```
# Step 0: Setup workspace
mkdir -p ~/exam/{ad,box1,box2,box3}/{scans,loot,exploits,screenshots}
# Add all IPs to /etc/hosts as you discover hostnames

# Parallel quick scans on ALL targets at once:
for ip in <MS01_IP> <MS02_IP> <DC_IP> <BOX1_IP> <BOX2_IP> <BOX3_IP>; do
    nmap -sV --open -T4 $ip -oN ~/exam/scans/quick_$ip.txt &
done
wait

# Full TCP per machine (run while you work):
nmap -p- -sV -sC --open -T4 <TARGET_IP> -oN full_tcp.txt

# UDP top 20 — DON'T SKIP (SNMP/TFTP/DNS often critical):
nmap -sU --top-ports 20 <TARGET_IP> -oN udp.txt

```


### [ ] Port → Action Decision Tree
> [!ABSTRACT]
> **TACTICAL ROUTE**
> Use this as the branch point. Check each applicable path before moving on.
>

> [!EXAMPLE]
> **Port → Action Decision Tree**
>
```
PORT    SERVICE     → IMMEDIATE ACTION
────────────────────────────────────────────────────────────────
21      FTP         → ftp <IP> (try anonymous:anonymous)
                      check banner version → searchsploit
22      SSH         → note version; use creds found later
                      id_rsa files? ssh -i key user@<IP>
23      Telnet      → telnet <IP>; try default creds
25      SMTP        → smtp-user-enum -M VRFY -U users.txt -t <IP>
                      check open relay; sendmail exploits
53      DNS         → dig axfr @<IP> <domain>
                      dnsrecon -d <domain> -t axfr
80/443  HTTP/S      → [SEE WEB ENUMERATION BELOW]
88      Kerberos    → AD confirmed! AS-REP roast immediately
111     RPC/NFS     → showmount -e <IP>; mount + explore
135     MSRPC       → Windows; rpcclient -U "" -N <IP>
139/445 SMB         → [SEE SMB ENUMERATION BELOW]
161     SNMP UDP    → snmpwalk -c public -v1 <IP>
                      onesixtyone -c community.txt <IP>
389/636 LDAP        → ldapsearch anonymous; AD enumeration
1433    MSSQL       → [SEE MSSQL SECTION 6]
3306    MySQL       → mysql -u root -h <IP> (blank/default pass)
3389    RDP         → check ms17-010, bluekeep; use creds later
4444+   Custom      → nc <IP> <PORT>; banner grab; searchsploit
5985    WinRM       → evil-winrm -i <IP> -u user -p pass
8080    Alt-HTTP    → Tomcat? Jenkins? Weblogic? check /manager
8443    Alt-HTTPS   → same as above; check SSL cert for hostnames


```


### [ ] Web Enumeration Workflow
> [!ABSTRACT]
> **TACTICAL ROUTE**
> Use this as the branch point. Check each applicable path before moving on.
>

> [!EXAMPLE]
> **Web Enumeration Workflow**
>
```
# 1. Tech fingerprint + headers
whatweb http://<TARGET_IP> -v
curl -I http://<TARGET_IP>
nikto -h http://<TARGET_IP> -output nikto.txt &

# 2. Directory brute force (run both for coverage)
gobuster dir -u http://<TARGET_IP> \
    -w /usr/share/seclists/Discovery/Web-Content/directory-list-2.3-big.txt \
    -x php,html,txt,asp,aspx,jsp,do,py -t 50 -o gobuster.txt

feroxbuster -u http://<TARGET_IP> \
    -w /usr/share/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt \
    -x php,html,txt,aspx -t 100 --depth 3 -o ferox.txt

# 3. Always manually check:
curl http://<TARGET_IP>/robots.txt
curl http://<TARGET_IP>/.git/HEAD         # Git repo exposed?
curl http://<TARGET_IP>/.env              # Credentials?
curl http://<TARGET_IP>/backup/           # Backup files?
curl http://<TARGET_IP>/config.php        # DB creds?
curl http://<TARGET_IP>/.htaccess
view-source:http://<TARGET_IP>/           # HTML comments with creds!

# 4. VHost/subdomain enumeration (when domain name known):
gobuster vhost -u http://<DOMAIN> \
    -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt \
    --append-domain -t 50 -o vhosts.txt
# Add discovered vhosts to /etc/hosts

# 5. CMS-specific:
wpscan --url http://<TARGET_IP> --enumerate u,p,t,cb,dbe --plugins-detection aggressive
joomscan -u http://<TARGET_IP>
droopescan scan drupal -u http://<TARGET_IP>

# 6. Parameter fuzzing:
ffuf -w /usr/share/seclists/Discovery/Web-Content/burp-parameter-names.txt \
    -u "http://<TARGET_IP>/page.php?FUZZ=test" -fs 0 -mc 200,301,302,500

```


### [ ] SMB Enumeration

> [!EXAMPLE]
> **SMB Enumeration**
>
```
# Unauthenticated checks:
smbclient -L //<TARGET_IP> -N
smbmap -H <TARGET_IP> -u '' -p ''
nxc smb <TARGET_IP> -u '' -p '' --shares
nxc smb <TARGET_IP> -u 'guest' -p '' --shares

# Vulnerability scan:
nmap --script smb-vuln* -p 445 <TARGET_IP>
nmap --script smb-vuln-ms17-010 -p 445 <TARGET_IP>

# Authenticated enumeration:
nxc smb <TARGET_IP> -u user -p pass --shares --users --groups --pass-pol
smbmap -H <TARGET_IP> -u user -p pass -R           # Recursive listing
smbclient //<TARGET_IP>/share -U 'user%pass'

# Download all files recursively:
smbclient //<TARGET_IP>/SHARE -U 'user%pass' -c 'recurse ON; prompt OFF; mget *'

# Spider shares for juicy files:
nxc smb <TARGET_IP> -u user -p pass -M spider_plus

```


### [ ] SNMP Enumeration

> [!EXAMPLE]
> **SNMP Enumeration**
>
```
# Community string brute:
onesixtyone -c /usr/share/seclists/Discovery/SNMP/snmp.txt <TARGET_IP>

# Walk with found community string:
snmpwalk -c public -v1 <TARGET_IP>
snmpwalk -c public -v2c <TARGET_IP> 1.3.6.1.2.1.25.4.2.1.2   # Running processes
snmpwalk -c public -v2c <TARGET_IP> 1.3.6.1.2.1.25.6.3.1.2   # Installed software
snmpwalk -c public -v2c <TARGET_IP> 1.3.6.1.4.1.77.1.2.25    # Windows users

# Parse output nicely:
snmp-check <TARGET_IP> -c public

```


---

