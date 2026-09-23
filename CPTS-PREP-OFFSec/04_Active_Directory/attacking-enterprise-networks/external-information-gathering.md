---
tags:
  - cpts
  - external-recon
  - enumeration
  - dns
  - vhost
  - nmap
date: "2026-08-14"
status: complete
difficulty: intermediate
---

# 🌍 External Information Gathering

> [!ABSTRACT] Overview
> **External Information Gathering** is the critical first phase of enterprise network attacks. This process involves **systematic reconnaissance** to map the attack surface, identify services, discover subdomains, and gather intelligence for targeted exploitation against external-facing infrastructure.

---

## 🔍 Initial Network Reconnaissance

> [!EXAMPLE] Quick Port Discovery
> ```bash
> # Initial top 1000 ports scan
> sudo nmap --open -oA target_tcp_1k -iL scope
> ```
> 
> **Key findings analysis:**
> ```text
> PORT     STATE SERVICE
> 21/tcp   open  ftp
> 22/tcp   open  ssh
> 25/tcp   open  smtp
> 53/tcp   open  domain
> 80/tcp   open  http
> 110/tcp  open  pop3
> 143/tcp  open  imap
> 993/tcp  open  imaps
> 995/tcp  open  pop3s
> 8080/tcp open  http-proxy
> ```
> **Service categories identified:** Web services, Email services, File transfer, Remote access, DNS services.

> [!EXAMPLE] Comprehensive Service Enumeration
> ```bash
> # Full port aggressive scan
> sudo nmap --open -p- -A -oA target_tcp_all_svc -iL scope
> ```
> 
> **Key service discoveries:**
> ```text
> 21/tcp   open  ftp      vsftpd 3.0.3
> 22/tcp   open  ssh      OpenSSH 8.2p1 Ubuntu 4ubuntu0.5
> 25/tcp   open  smtp     Postfix smtpd
> 53/tcp   open  domain   (unknown banner: 1337_HTB_DNS)
> 80/tcp   open  http     Apache httpd 2.4.41 ((Ubuntu))
> 8080/tcp open  http     Apache httpd 2.4.41 ((Ubuntu))
> 
> # Anonymous FTP access discovered:
> | ftp-anon: Anonymous FTP login allowed (FTP code 230)
> |_-rw-r--r--    1 0        0              38 May 30 17:16 flag.txt
> ```

> [!INFO] Service Analysis with Nmap Grep
> Extract service information efficiently from `.gnmap` output:
> ```bash
> egrep -v "^#|Status: Up" target_tcp_all_svc.gnmap | cut -d ' ' -f4- | tr ',' '\n' | \
> sed -e 's/^[ \t]*//' | awk -F '/' '{print $7}' | grep -v "^$" | sort | uniq -c | sort -k 1 -nr
> ```
> **Results:**
> ```text
>       2 Dovecot pop3d
>       2 Dovecot imapd (Ubuntu)
>       2 Apache httpd 2.4.41 ((Ubuntu))
>       1 vsftpd 3.0.3
>       1 Postfix smtpd
>       1 OpenSSH 8.2p1 Ubuntu 4ubuntu0.5
> ```

---

## 🌐 DNS Enumeration

> [!ATTENTION] DNS Zone Transfer Attack
> A misconfigured DNS server may allow an AXFR (zone transfer), revealing all internal and external subdomains.
> ```bash
> # Attempt zone transfer for subdomain discovery
> dig axfr inlanefreight.local @TARGET_IP
> ```
> 
> **Successful zone transfer results:**
> ```text
> inlanefreight.local.        86400  IN  SOA   ns1.inlanfreight.local. dnsadmin.inlanefreight.local.
> blog.inlanefreight.local.   86400  IN  A     127.0.0.1
> careers.inlanefreight.local.86400  IN  A     127.0.0.1
> dev.inlanefreight.local.    86400  IN  A     127.0.0.1
> flag.inlanefreight.local.   86400  IN  TXT   "HTB{...}"
> gitlab.inlanefreight.local. 86400  IN  A     127.0.0.1
> # ... (9 additional subdomains + flag in TXT record)
> ```

> [!EXAMPLE] Alternative DNS Enumeration
> If the zone transfer fails, use passive and active methods:
> - **Passive:** DNSDumpster.com, Certificate Transparency logs (crt.sh), Search engine dorking.
> - **Active (Brute Forcing):**
>   ```bash
>   ffuf -w /opt/useful/SecLists/Discovery/DNS/subdomains-top1million-5000.txt -u http://FUZZ.inlanefreight.local -H "Host: FUZZ.inlanefreight.local"
>   ```

---

## 🏗️ Virtual Host (VHost) Discovery

> [!EXAMPLE] VHost Enumeration Process (ffuf)
> Virtual hosting allows multiple domains to share a single IP address. We must fuzz the `Host` header to find hidden applications.
> 
> **Step 1: Determine invalid vhost response size**
> ```bash
> curl -s -I http://TARGET_IP -H "HOST: defnotvalid.inlanefreight.local" | grep "Content-Length:"
> # Result: Content-Length: 15157
> ```
> 
> **Step 2: Fuzz vhosts filtering invalid responses (`-fs`)**
> ```bash
> ffuf -w /opt/useful/SecLists/Discovery/DNS/namelist.txt -u http://TARGET_IP/ \
>      -H 'Host: FUZZ.inlanefreight.local' -fs 15157
> ```
> 
> **Results discovered:**
> ```text
> blog        [Status: 200, Size: 8708]
> careers     [Status: 200, Size: 51810]
> dev         [Status: 200, Size: 2048]
> gitlab      [Status: 302, Size: 113]
> monitoring  [Status: 200, Size: 56]    # ← Additional vhost not in DNS!
> ```

> [!INFO] Alternative VHost Tools
> ```bash
> # Gobuster vhost enumeration
> gobuster vhost -u http://TARGET_IP -w /opt/useful/SecLists/Discovery/DNS/subdomains-top1million-5000.txt --domain inlanefreight.local
> 
> # Wfuzz vhost discovery
> wfuzz -c -f sub-fighter -w /opt/useful/SecLists/Discovery/DNS/namelist.txt \
>       -u "http://TARGET_IP" -H "Host: FUZZ.inlanefreight.local" --hh 15157
> ```

---

## 📝 Host File Configuration

> [!EXAMPLE] Adding Discovered Hosts
> Once subdomains and VHosts are identified, add them to your local `/etc/hosts` file so your browser and tools can resolve them correctly.
> ```bash
> sudo tee -a /etc/hosts > /dev/null <<EOT
> 
> ## inlanefreight hosts 
> TARGET_IP inlanefreight.local blog.inlanefreight.local careers.inlanefreight.local dev.inlanefreight.local gitlab.inlanefreight.local ir.inlanefreight.local status.inlanefreight.local support.inlanefreight.local tracking.inlanefreight.local vpn.inlanefreight.local monitoring.inlanefreight.local
> EOT
> ```

---

## 🎯 HTB Academy Lab Solutions

> [!SUCCESS] Question 1: Banner Grab Non-Standard Service
> **Task:** Identify the custom banner on the DNS service.
> ```bash
> sudo nmap -sC -sV inlanefreight.local
> # 53/tcp open domain (unknown banner: 1337_HTB_DNS)
> ```
> **✅ Answer:** `1337_HTB_DNS`

> [!SUCCESS] Question 2: DNS Zone Transfer Flag
> **Task:** Perform a zone transfer and find the flag in the TXT record.
> ```bash
> dig AXFR inlanefreight.local @TARGET_IP
> # flag.inlanefreight.local. 86400 IN TXT "HTB{DNs_ZOn3_Tr@nsf3r}"
> ```
> **✅ Answer:** `HTB{DNs_ZOn3_Tr@nsf3r}`

> [!SUCCESS] Question 3: Flag Subdomain FQDN
> **Task:** What is the FQDN of the subdomain containing the flag?
> **✅ Answer:** `flag.inlanefreight.local`

> [!SUCCESS] Question 4: Additional VHost Discovery
> **Task:** Find the hidden VHost not listed in the DNS zone transfer.
> ```bash
> # Fuzz with ffuf, filtering out the default size of 15157
> ffuf -s -w /opt/useful/SecLists/Discovery/DNS/namelist.txt -u http://TARGET_IP/ \
>      -H 'Host: FUZZ.inlanefreight.local' -fs 15157
> # Result: monitoring [Status: 200, Size: 56]
> ```
> **✅ Answer:** `monitoring`

---

## 🔄 Information Gathering Workflow

> [!CHECK] Systematic Approach
> 1. **Initial port discovery:** `sudo nmap --open -oA quick_scan -iL scope`
> 2. **Service enumeration:** `sudo nmap --open -p- -A -oA full_scan -iL scope`
> 3. **DNS zone transfer attempt:** `dig axfr DOMAIN @TARGET_IP`
> 4. **Subdomain/VHost discovery:** `ffuf -w wordlist -u http://TARGET/ -H 'Host:FUZZ.domain' -fs INVALID_SIZE`
> 5. **Host file configuration:** Update `/etc/hosts` with all discovered domains.
> 6. **Service-specific enumeration:** Dive deep into FTP, HTTP, SMTP, etc.

> [!INFO] Attack Surface Mapping & Prioritization
> **Service Categorization:**
> - **Web Services:** 80, 443, 8080, 8443
> - **Email Services:** 25, 110, 143, 587, 993, 995
> - **File Transfer:** 21, 22, 69, 873
> - **Database:** 1433, 3306, 5432, 1521
> - **Management:** 161, 623, 8080, 9090
> 
> **Priority Targets:**
> 1. Web applications (immediate attack surface).
> 2. Anonymous/weak authentication services (e.g., Anonymous FTP).
> 3. Known vulnerable service versions (via Nmap/CVE search).
> 4. Management interfaces.
> 5. Email services (for user enumeration via SMTP).

---

## ⚠️ Reconnaissance Best Practices

> [!CAUTION] Stealth Considerations
> If operating in a restricted or monitored environment, adjust your scanning speed and footprint:
> ```bash
> # Timing controls for stealth (slower)
> nmap -T2 --scan-delay 5s TARGET_IP
> 
> # Fragmented packets
> nmap -f TARGET_IP
> 
> # Source port spoofing (blend in with DNS traffic)
> nmap --source-port 53 TARGET_IP
> 
> # Decoy scanning (mask your IP among others)
> nmap -D RND:10 TARGET_IP
> ```

> [!TODO] Documentation Standards
> - Save all scan outputs with timestamps (`-oA` in Nmap).
> - Record service version information for CVE mapping.
> - Document Subdomain/VHost discovery results and update `/etc/hosts`.
> - Note any anonymous access findings or default credentials.
> - Take evidence screenshots for the final penetration testing report.

---

## 🔑 Key Takeaways

> [!TLDR] Summary
> 1. **Systematic enumeration** reveals the complete attack surface; never skip the full port scan.
> 2. **DNS zone transfers (AXFR)** provide massive intelligence if misconfigured; always test this first.
> 3. **VHost discovery** uncovers hidden applications sharing the same IP address (fuzz the `Host` header).
> 4. **Service versioning** enables targeted vulnerability research (CVEs).
> 5. **Anonymous access** (like FTP or SMB) often provides an immediate foothold or sensitive files.
> 6. **Comprehensive documentation** is essential for attack planning and final reporting.
> 7. **Multiple enumeration methods** (Active + Passive) ensure complete coverage of the target's footprint.