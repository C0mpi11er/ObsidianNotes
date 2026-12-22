# 00 — Web Application Information Gathering
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WEB_HUB]]

> [!TLDR]
> **WHEN:** Starting any web application assessment or bug bounty engagement.
>
> **FLOW:** WHOIS → SUBDOMAIN ENUMERATION → TECH IDENTIFICATION → DIR/PARAM ENUMERATION → WEB ARCHIVES
>
> **PRIMARY CHECKS:** `whois`, `amass`, `subfinder`, `whatweb`, `ffuf`, `waybackurls`
>
> **GOAL:** Map the complete external attack surface, identify hidden assets, uncover the technology stack, and discover historical endpoints to guide targeted vulnerability testing.

---

## 🎯 OBJECTIVE

Systematically gather intelligence about a target's web infrastructure. Unlike network port scanning, this phase focuses on the application layer to discover subdomains, underlying frameworks, hidden directories, API endpoints, and legacy content that may expose vulnerabilities.

---

# 🔎 01 — DISCOVERY

## Passive Intelligence

```bash
# WHOIS Lookup (Registration details, name servers, age)
whois example.com | grep -E "(Registrar|Creation Date|Name Server)"

# Passive Subdomain Enumeration (No direct target interaction)
subfinder -d example.com
assetfinder example.com
```

## Active Intelligence

```bash
# Active Subdomain Brute-forcing & Discovery
amass enum -active -d example.com -brute
puredns bruteforce <wordlist.txt> example.com

# Technology Stack Identification
whatweb https://example.com
curl -I https://example.com
```

> [!CHECK]  
> **Look for:**
> - Expired domains or recent registrar changes.
> - Subdomains pointing to third-party services (e.g., AWS S3, GitHub Pages) for potential takeover.
> - Specific framework versions (e.g., `WordPress 5.8`, `Apache 2.4.41`) to cross-reference with CVE databases.

---

# 🧭 02 — DECISION TREE

```text
                     WEB TARGET IDENTIFIED
                          │
                          ▼
                 Passive Recon (WHOIS, Subfinder)
                          │
                          ▼
                 Active DNS Enum (Amass, Puredns)
                          │
                          ▼
                 Resolve & Filter Valid Subdomains
                          │
                          ▼
                 Technology Identification (WhatWeb)
                          │
                          ▼
                 CMS-Specific Scan? (WPScan, JoomScan)
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Run CMS Scanner  Directory/Param Enum
                    │          (FFUF, Gobuster, Arjun)
                    │           │
                    ▼           ▼
              Analyze Plugins  Check Web Archives
              & Themes         (Waybackurls, GAU)
                    │           │
                    └─────┬─────┘
                          ▼
                 Map Attack Surface & Plan Exploitation
```

---

# 💥 03 — RECONNAISSANCE VECTORS

## Vector 1 — Subdomain & DNS Discovery
> [!WHEN]  
> Expanding the target scope beyond the root domain.

```bash
# High-performance brute-forcing with wildcard filtering
puredns bruteforce /usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt example.com

# Comprehensive enumeration with 30+ data sources
amass enum -d example.com -active
```

## Vector 2 — Technology Stack Identification
> [!WHEN]  
> Determining what the application is built with to tailor further attacks.

```bash
# Deep technology profiling
whatweb -a 3 https://example.com

# Check for WAF presence
wafw00f https://example.com
```

## Vector 3 — Directory & File Enumeration
> [!WHEN]  
> Hunting for hidden admin panels, backup files, or development endpoints.

```bash
# Fast directory discovery with extension fuzzing
ffuf -u https://example.com/FUZZ -w /usr/share/seclists/Discovery/Web-Content/raft-medium-directories.txt -e .php,.bak,.txt -mc 200,301,302,403

# Alternative: Gobuster
gobuster dir -u https://example.com -w /usr/share/seclists/Discovery/Web-Content/common.txt -x php,html,txt,bak
```

## Vector 4 — Parameter & API Discovery
> [!WHEN]  
> The application uses dynamic content, and you need to find hidden input vectors for SQLi, XSS, or IDOR.

```bash
# Discover hidden parameters
arjun -u https://example.com/page

# Spider the site for all linked endpoints
hakrawler -url https://example.com -depth 3
gospider -s https://example.com -o gospider_out/
```

## Vector 5 — Web Archives & OSINT
> [!WHEN]  
> Looking for old, forgotten endpoints, leaked credentials, or removed files that are still accessible.

```bash
# Extract historical URLs from Wayback Machine
echo "example.com" | waybackurls
gau example.com

# Google Dorking for exposed documents
# site:example.com filetype:pdf "confidential"
# site:example.com inurl:admin
```

---

# 🧪 04 — VERIFICATION

After gathering data:

```bash
# Verify subdomain resolution
cat subdomains.txt | httpx -silent -status-code

# Verify directory access
curl -I https://example.com/hidden_admin/
# Look for 200 OK or 403 Forbidden (indicates existence)
```

> [!SUCCESS]  
> You have a validated list of live subdomains, identified technologies, and a map of hidden directories and historical endpoints.

---

# 🧹 05 — CLEANUP & STEALTH

> [!WARNING]  
> While reconnaissance is primarily read-only, aggressive active scanning can trigger WAFs, IDS/IPS, or rate-limiting.

### Stealth Considerations
- **Rate Limiting:** Use `--delay` in `ffuf` or `gobuster` to avoid IP bans.
- **User-Agent Rotation:** Spoof legitimate browser User-Agents to bypass basic bot protection.
- **Passive First:** Always exhaust passive sources (Certificate Transparency, search engines) before active brute-forcing.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
WEB INFO GATHERING
│
├── WHOIS & Passive DNS (Subfinder, Assetfinder)
├── Active DNS (Amass, Puredns)
├── Tech ID (WhatWeb, Wappalyzer, WAFW00F)
├── Content Discovery (FFUF, Gobuster, Arjun)
├── Spidering (Hakrawler, Gospider)
└── Historical Data (Waybackurls, GAU, Google Dorks)
```

---

# ⚡ 07 — QUICK REFERENCE

| Goal | Command / Tool |
|---|---|
| WHOIS Lookup | `whois example.com` |
| Passive Subdomains | `subfinder -d example.com` |
| Active Subdomains | `amass enum -active -d example.com` |
| Tech Identification | `whatweb -a 3 https://example.com` |
| WAF Detection | `wafw00f https://example.com` |
| Directory Fuzzing | `ffuf -u https://example.com/FUZZ -w /usr/share/wordlists/rockyou.txt` |
| Parameter Discovery | `arjun -u https://example.com/page` |
| Web Archiving | `echo "example.com" \| waybackurls` |
| Automated Framework | `./finalrecon.py --full --url https://example.com` |
| WordPress Scan | `wpscan --url https://example.com --enumerate u,vp` |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection | Mitigation |
|---|---|---|
| Subdomain Brute-forcing | High volume of NXDOMAIN DNS queries | Implement DNS rate limiting; Use wildcard DNS carefully |
| Directory Fuzzing | Spike in 404/403 HTTP status codes | Deploy WAF; Implement custom 404 pages; Rate limiting |
| Archive Scraping | Automated scraping patterns | Block known scraper User-Agents; Use `robots.txt` (though not enforced) |
| Tech Fingerprinting | Default server headers, generic error pages | Suppress `Server` and `X-Powered-By` headers; Custom error pages |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Reconnaissance is not a checklist; it's a mindset.** The most critical vulnerabilities are often found in forgotten subdomains, old API versions uncovered in web archives, or misconfigured third-party integrations. Always correlate findings: a subdomain found via `amass` might host an outdated `whatweb`-identified CMS, which `ffuf` can then prove has an exposed `/admin` directory.

> [!TLDR]  
> **1. Passive DNS → 2. Active DNS → 3. Tech ID → 4. Fuzz Directories/Params → 5. Check Archives → 6. Correlate & Plan.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WEB_HUB]]  ·  Manual home → [[README]]

