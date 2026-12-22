# 06 — OSINT (Open Source Intelligence)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ RECON_HUB]]

> [!TLDR]
> **WHEN:** Starting an engagement with a domain name, email address, or company name.
>
> **FLOW:** DOMAIN INFO → SUBDOMAINS → EMPLOYEE DATA → TECH STACK → LEAKED CREDS
>
> **PRIMARY CHECKS:** `whois`, `theHarvester`, `shodan`, `github`
>
> **GOAL:** Gather external information to identify attack vectors without touching the target infrastructure directly.

---

## 🎯 OBJECTIVE

Build a profile of the target organization using publicly available data. This helps in crafting phishing campaigns, guessing passwords, and identifying external-facing assets that may be forgotten or misconfigured.

---

# 🔎 01 — DISCOVERY

## Automated

```bash
# Comprehensive Email/Subdomain Harvesting
theHarvester -d inlanefreight.local -b all -f harvester_output.html

# Subdomain Enumeration (Passive)
subfinder -d inlanefreight.local -silent

# Tech Stack Identification
whatweb inlanefreight.local
builtwith inlanefreight.local
```

## Manual

### Domain Registration

```bash
# Whois Lookup
whois inlanefreight.local

# DNS History
securitytrails.com (Web)
viewdns.info (Web)
```

> [!CHECK]  
> **Look for:**
> - Registrar info (may reveal other domains).
> - Name servers (may reveal hosting provider).
> - Creation date (older domains may have legacy tech).

---

# 🧭 02 — DECISION TREE

```text
                     TARGET DOMAIN
                          │
                          ▼
                 Whois/Registration?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Check Admin     Skip to DNS
              Contact Info    │
                    │         ▼
                    ▼     Subdomain Enum
              Employee Search     │
              (LinkedIn)          ▼
                    │       Tech Stack Check
                    ▼             │
                    ▼       Cloud Assets?
              Password Guessing   │
              Patterns           YES
                    │             │
                    ▼             ▼
              Leaked Creds    S3/Bucket Enum
              (DeHashed)            │
                                    ▼
                              External Web App
```

---

# 💥 03 — EXECUTION

## Vector 1 — Employee & Email Enumeration

> [!WHEN]  
> You need valid usernames for brute-forcing or phishing.

### CHECK
```bash
# Harvest emails
theHarvester -d inlanefreight.local -b linkedin,google,bing

# Generate username patterns
# Common: first.last, flast, firstl
```

### EXPLOIT
Use tools like `namemash.py` to generate lists based on found names.

```python
# Example pattern generation
john.doe -> jdoe, john.d, doe.j
```

### NEXT
Use these lists for **Password Spraying** later.

---

## Vector 2 — Technology & Cloud Discovery

> [!WHEN]  
> Identifying the underlying infrastructure.

### CHECK
```bash
# Identify CMS/Framework
whatweb inlanefreight.local

# Check for exposed buckets
awscli s3 ls s3://inlanefreight.local-backup --no-sign-request
```

### EXPLOIT
- If **WordPress**: Check `wp-login.php`, use `wpscan`.
- If **AWS**: Check for S3 buckets, EC2 instances via Shodan.

```bash
# Shodan Search
shodan search "org:<COMPANY_NAME>"
```

---

## Vector 3 — Leaked Credentials

> [!WHEN]  
> Checking if employees have reused passwords from past breaches.

### CHECK
```bash
# Search DeHashed or HaveIBeenPwned (API)
curl -s https://haveibeenpwned.com/api/v3/breachedaccount/<EMAIL>
```

### EXPLOIT
If emails are found in breaches, try those passwords against the target's login portal (with caution).

---

# 🧪 04 — VERIFICATION

After collection:

```bash
# Verify subdomains resolve
cat subdomains.txt | httpx -silent -status-code

# Verify emails format
grep "@inlanefreight.local" harvester_output.txt | sort -u
```

> [!SUCCESS]  
> You have a list of valid subdomains, employee names, and potential tech stacks.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> OSINT is passive, but active verification (like visiting URLs) leaves logs.

### Action
- Store results in `~/CPTS/Notes/OSINT/`.
- Do not interact with discovered assets unless they are in scope.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
OSINT
│
├── Whois (Domain Info)
├── Subdomains (Passive)
├── Employees (LinkedIn/Harvester)
├── Tech Stack (WhatWeb/Shodan)
└── Leaked Creds (DeHashed)
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command/Tool|
|---|---|
|Email Harvest|`theHarvester -d <DOM> -b all`|
|Subdomains|`subfinder -d <DOM>`|
|Tech Stack|`whatweb <URL>`|
|Cloud Assets|`shodan search "org:<NAME>"`|
|Usernames|`namemash.py`|
|Leaks|`dehashed.com`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Risk|Mitigation|
|---|---|
|Exposed Emails|Use generic contact forms|
|Leaked Creds|Mandatory MFA|
|Subdomain Takeover|Monitor dangling DNS records|
|Tech Disclosure|Hide server headers|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **The target is often their own worst enemy.** Employees post tech details on LinkedIn; devs leave keys in GitHub. Look where they aren't defending.

> [!TLDR]  
> **1. Domain Info → 2. Subdomains → 3. People → 4. Tech → 5. Leaks.**

---

Next: **07_Attack_Surface**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ RECON_HUB]]  ·  Manual home → [[README]]

