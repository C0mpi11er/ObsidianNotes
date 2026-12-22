# Phase 1 – Reconnaissance & Footprinting
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ RECON_HUB]]

> [!ABSTRACT] Goal
> Gather as much information as possible about the target without triggering alerts. **Passive first, then active.** Build a comprehensive map of the attack surface before sending a single intrusive packet.

> [!CAUTION] Rule
> **⚠️ Always verify scope.** Passive recon (OSINT) is generally safe, but active recon (port scanning, subdomain brute-forcing) generates traffic and may trigger IDS/IPS alerts or violate scope if performed on out-of-scope third-party infrastructure.

---

## 📋 Overview

Reconnaissance is the critical first step in any penetration test. It is divided into **Passive Reconnaissance** (gathering intelligence without interacting directly with the target's servers) and **Active Reconnaissance** (interacting with the target to map live hosts and services). The quality of your recon directly dictates the success of your exploitation phase.

---

## 🕵️‍♂️ Phase 1: Passive Reconnaissance (OSINT)

> [!INFO] OSINT – Domain & Organisation
> Passive gathering of intelligence regarding the target's infrastructure, employees, and digital footprint without sending direct traffic to their servers.

### WHOIS, DNS & Certificate Transparency
```bash
# WHOIS lookup – reveals registrar, admin contacts, registration dates, and sometimes physical addresses
whois inlanefreight.local

# DNS lookup – reveals A, MX, NS, TXT records
dig inlanefreight.local ANY +noall +answer
nslookup -type=ANY inlanefreight.local

# Discover subdomains passively using certificate transparency logs (No traffic to target!)
curl -s "https://crt.sh/?q=%25.inlanefreight.local&output=json" | jq '.[].name_value' | sort -u
```

### Google Dorking & Shodan
```text
# Google dork for sensitive files and hidden portals
site:target.com filetype:pdf OR filetype:docx OR filetype:xlsx
site:target.com inurl:admin OR inurl:login OR inurl:config OR inurl:dev
site:target.com ext:env OR ext:bak OR ext:sql OR ext:old
```
```bash
# Shodan – find internet-facing assets, open ports, banners (no traffic to target servers)
shodan search hostname:inlanefreight.local
shodan host 172.16.5.25
```

### Harvesting & Breach Checks
```bash
# theHarvester – aggregate emails, subdomains, IPs from public sources
theHarvester -d inlanefreight.local -b google,bing,crtsh,dnsdumpster -l 500
```
> [!TIP] Breach Checks: Always cross-reference the corporate domain against **Have I Been Pwned (HIBP)** or breach databases (like DeHashed) to find leaked employee credentials and password patterns.

---

## 🌐 Phase 2: DNS Enumeration

> [!INFO] DNS Enumeration Techniques
> Identifying subdomains, mail servers, and potential misconfigurations like zone transfers. This bridges passive and active recon.

### Zone Transfers & Subdomain Brute Forcing
```bash
# Zone transfer attempt – if misconfigured, dumps ALL internal DNS records (Critical Finding)
dig axfr @<ns1.target.com> inlanefreight.local
dnsrecon -d inlanefreight.local -t axfr

# Subdomain brute force (Active – sends DNS queries to target nameservers)
dnsrecon -d inlanefreight.local -D /usr/share/wordlists/dnsmap.txt -t brt
dnsx -d inlanefreight.local -w /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt
```

### Mail & SPF Records
```bash
# Identify mail servers and SPF/DMARC records (Crucial for phishing/spoofing assessments)
dig inlanefreight.local MX
dig inlanefreight.local TXT
```
> [!CHECK] Look for: Missing or weak SPF (`~all` instead of `-all`), missing DMARC records, and MX records pointing to third-party services (like Mimecast or Proofpoint) which might have specific bypasses.

---

## 🕸️ Phase 3: Web Footprinting (Passive)

> [!INFO] Web Footprinting
> Identifying the technology stack and historical endpoints without sending custom or intrusive requests.

### Tech Stack & Historical Data
```bash
# Identify technology stack without sending custom requests
whatweb inlanefreight.local                  # Fingerprint CMS, server, frameworks
# Wappalyzer browser extension – visual fingerprinting while browsing
```
> [!TIP] Wayback Machine: Check `https://web.archive.org/web/*/inlanefreight.local` for old pages, exposed endpoints, deprecated APIs, and old developer comments that reveal internal IP ranges or legacy software versions.

### Robots & Sitemaps
```bash
# Check robots.txt and sitemap.xml manually for hidden directories
curl http://inlanefreight.local/robots.txt
curl http://inlanefreight.local/sitemap.xml
```

---

## 📡 Phase 4: Active Reconnaissance (Host Discovery)

> [!ATTENTION] Host Discovery
> Transitioning to active scanning to identify live hosts on the network. This generates traffic and may trigger IDS/IPS alerts.

### ICMP & ARP Scanning
```bash
# Ping sweep to find live hosts (requires root for ICMP)
sudo nmap -sn 192.168.1.0/24 -oN host_discovery.txt

# ARP scan (LAN only – very reliable, bypasses firewall ICMP filtering)
sudo arp-scan -l
netdiscover -r 192.168.1.0/24
```

### TCP SYN Ping (When ICMP is blocked)
```bash
# When ICMP is blocked by firewalls, use TCP SYN ping on common ports
sudo nmap -sn -PS22,80,443,445 192.168.1.0/24
```

---

## 💥 Phase 5: Leveraging Recon Findings (The Pivot to Exploitation)

*Recon data is useless unless you know how to weaponize it. Here is how to pivot your findings into attacks.*

### 1. Weaponizing OSINT Emails & Breaches
- **Password Spraying:** Take the list of valid emails harvested via `theHarvester` and HIBP, and perform a low-and-slow password spray against OWA (Port 443) or VPN portals using known breach passwords.
- **Phishing/Spoofing:** If DNS TXT records show a weak SPF (`v=spf1 include:... ~all`) and no DMARC, set up a spoofed domain to send internal phishing emails.

### 2. Weaponizing Subdomains & Web Footprinting
- **Subdomain Takeover:** Check the CNAME records of discovered subdomains. If a CNAME points to an unclaimed service (e.g., an unconfigured AWS S3 bucket, GitHub Pages, or Zendesk), you can claim it and host malicious content on the target's domain.
- **Hidden API Exploitation:** Take URLs found in the Wayback Machine (e.g., `/api/v1/users_dev`) and fuzz them for IDOR, SQLi, or mass assignment vulnerabilities. Legacy endpoints often lack the WAF rules applied to the main production site.

---

## 🧠 Phase 6: Post-Recon Triage & Cleanup

### Organizing OSINT Loot
Before moving to port scanning, organize your data to build targeted wordlists.
```bash
# Create a structured recon directory
mkdir -p recon/{osint,dns,web,hosts}

# Extract clean subdomains from crt.sh and dnsx
cat crt_sh_output.txt | sed 's/\*\.//g' | sort -u > recon/dns/subdomains.txt

# Extract clean emails for password spraying
cat theharvester.xml | grep -oE '\b[A-Za-z0-9._%+-]+@target.com\b' | sort -u > recon/osint/emails.txt
```

### Probing Subdomains (The Bridge to Web Enum)
Once you have a massive list of subdomains, you need to know which ones are running web servers.
```bash
# Use httpx to quickly probe subdomains for live HTTP/HTTPS services
cat recon/dns/subdomains.txt | httpx -silent -status-code -title -o recon/web/live_web_subs.txt
```

---

## 🗺️ Exam Mental Model

```text
Reconnaissance Flow
 ├── Passive OSINT ➔ WHOIS, crt.sh, Shodan, HIBP, Google Dorks
 ├── DNS Enum ➔ AXFR (Zone Transfer) ➔ Subdomain Brute Force ➔ MX/TXT (SPF/DMARC)
 ├── Web Footprinting ➔ whatweb, Wayback Machine, robots.txt
 └── Active Host Discovery ➔ ARP (Local) ➔ ICMP/TCP SYN (Remote) ➔ Nmap Full Scan
```

---

## 🛡️ Defensive Perspective

| Attack Vector | Detection (Network/Logs) | Mitigation |
|---|---|---|
| **DNS Zone Transfers** | DNS server logs showing AXFR requests from unauthorized IPs. | Restrict zone transfers in DNS server config to specific secondary DNS IPs only. |
| **Subdomain Brute Forcing** | High volume of NXDOMAIN responses in DNS logs. | Implement DNS rate limiting, use DNS firewalls, monitor for anomalous query volumes. |
| **Shodan/Censys Scanning** | N/A (Scans happen from distributed Shodan nodes). | Reduce internet-facing attack surface. Close unnecessary ports. Use Geo-blocking if applicable. |
| **Weak SPF/DMARC** | N/A (Passive DNS lookup). | Enforce strict SPF (`-all`), implement DMARC with `p=reject`, and configure DKIM. |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. **Passive Before Active:** Always exhaust OSINT (crt.sh, Shodan, Wayback) before sending active scans. It's quieter and often reveals assets that active scanners miss.
> 2. **Wayback Machine is Gold:** Developers frequently leave old, unpatched API endpoints or debug parameters in historical web archives. Always check it.
> 3. **DNS is the Map:** A successful Zone Transfer (AXFR) is an instant win that hands you the entire internal network map. Always try it first.
> 4. **OSINT = Wordlists:** The emails and usernames you find during passive recon are the exact wordlists you will use for password spraying and brute-forcing later.

---

## 🔗 Related Topics
- [[🔄 Enum_flow]]
- [[🛠️ 03_Service_Enumeration]]
- [[⚔️ 20_Active Directory Password Attacks]]
- [[🔄 00_WEB_FLOW]]

---

## 🧪 Practice
- [ ] Use `crt.sh` and `jq` to extract all historical subdomains for a bug bounty target (e.g., `tesla.com` or `yahoo.com`).
- [ ] Perform a DNS zone transfer (`dig axfr`) against a deliberately vulnerable target (like HTB "Sneaky" or "Inlanefreight" labs).
- [ ] Use the Wayback Machine to find an old, hidden parameter on a web application and test it for SQLi.
- [ ] Run `theHarvester` against a scope domain and format the output into a clean `.txt` file for Hydra or NetExec.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ RECON_HUB]]  ·  Manual home → [[README]]

