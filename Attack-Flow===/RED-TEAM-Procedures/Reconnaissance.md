---
tags:
  - cpts
  - methodology
  - reconnaissance
  - osint
  - dns
  - nmap
date: "2026-08-16"
status: complete
difficulty: intermediate
---

# 🕵️ Phase 1 – Reconnaissance

> [!ABSTRACT] Goal
> Gather as much information as possible about the target without triggering alerts. **Passive first, then active.**

---

## 🕵️‍♂️ 3.1 Passive Reconnaissance

> [!INFO] OSINT – Domain & Organisation
> Passive gathering of intelligence regarding the target's infrastructure, employees, and digital footprint without sending direct traffic to their servers.

> [!EXAMPLE] WHOIS, DNS & Certificate Transparency
> ```bash
> # WHOIS lookup – reveals registrar, admin contacts, registration dates
> whois <target.com>
> 
> # DNS lookup – reveals A, MX, NS, TXT records
> dig <target.com> ANY +noall +answer
> nslookup -type=ANY <target.com>
> 
> # Discover subdomains passively using certificate transparency logs
> # No traffic to target
> curl "https://crt.sh/?q=%25.<target.com>&output=json" | jq '.[].name_value' | sort -u
> ```

> [!EXAMPLE] Google Dorking & Shodan
> ```text
> # Google dork for sensitive files
> site:target.com filetype:pdf OR filetype:docx OR filetype:xlsx
> site:target.com inurl:admin OR inurl:login OR inurl:config
> site:target.com ext:env OR ext:bak OR ext:sql
> ```
> ```bash
> # Shodan – find internet-facing assets, open ports, banners (no traffic to target)
> shodan search hostname:<target.com>
> shodan host <IP>
> ```

> [!EXAMPLE] Harvesting & Breach Checks
> ```bash
> # theHarvester – aggregate emails, subdomains, IPs from public sources
> theHarvester -d <target.com> -b google,bing,crtsh,dnsdumpster -l 500
> ```
> ```text
> # Check for data breaches
> # https://haveibeenpwned.com – manual check for corporate email exposure
> ```

---

## 🌐 DNS Enumeration

> [!INFO] DNS Enumeration Techniques
> Identifying subdomains, mail servers, and potential misconfigurations like zone transfers.

> [!EXAMPLE] Zone Transfers & Subdomain Brute Forcing
> ```bash
> # Zone transfer attempt – if misconfigured, dumps all DNS records
> dig axfr @<ns1.target.com> <target.com>
> dnsrecon -d <target.com> -t axfr
> 
> # Subdomain brute force (active – sends DNS queries)
> dnsrecon -d <target.com> -D /usr/share/wordlists/dnsmap.txt -t brt
> dnsx -d <target.com> -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt
> ```

> [!EXAMPLE] Mail & SPF Records
> ```bash
> # Identify mail servers, SPF records (useful for phishing simulation)
> dig <target.com> MX
> dig <target.com> TXT
> ```

---

## 🕸️ Web Footprinting (Passive)

> [!INFO] Web Footprinting
> Identifying the technology stack and historical endpoints without sending custom or intrusive requests.

> [!EXAMPLE] Tech Stack & Historical Data
> ```bash
> # Identify technology stack without sending custom requests
> whatweb <target.com>                  # Fingerprint CMS, server, frameworks
> # Wappalyzer browser extension – visual fingerprinting
> ```
> ```text
> # Check Wayback Machine for old pages / exposed endpoints
> # https://web.archive.org/web/*/<target.com>
> ```

> [!EXAMPLE] Robots & Sitemaps
> ```bash
> # Check robots.txt and sitemap.xml manually
> curl http://<target.com>/robots.txt
> curl http://<target.com>/sitemap.xml
> ```

---

## 📡 3.2 Active Reconnaissance

> [!ATTENTION] Host Discovery
> Transitioning to active scanning to identify live hosts on the network. This generates traffic and may trigger IDS/IPS alerts.

> [!EXAMPLE] ICMP & ARP Scanning
> ```bash
> # Ping sweep to find live hosts (requires root for ICMP)
> sudo nmap -sn 192.168.1.0/24 -oN host_discovery.txt
> 
> # ARP scan (LAN only – very reliable, bypasses firewall filtering)
> sudo arp-scan -l
> netdiscover -r 192.168.1.0/24
> ```

> [!EXAMPLE] TCP SYN Ping (When ICMP is blocked)
> ```bash
> # When ICMP is blocked, use TCP SYN ping
> sudo nmap -sn -PS22,80,443,445 192.168.1.0/24
> ```

