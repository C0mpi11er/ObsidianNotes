# 🌪️ 18Web_Application_Attacks_Fuff
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WEB_HUB]]

> [!TLDR]
> **WHEN:** Rapid discovery of hidden directories, virtual hosts, parameters, or specific input values is required.
>
> **FLOW:** DEFINE TARGET → SELECT WORDLIST → CONFIGURE MATCH/FILTER (`-mc`, `-fs`) → EXECUTE & ANALYZE
>
> **PRIMARY CHECKS:** `-w` (wordlist), `-u` (URL), `-H` (Headers), `-d` (Data), `-fs` (Filter Size), `-recursion`
>
> **GOAL:** Efficiently map the web application's attack surface by discovering hidden endpoints, subdomains, and injection points with high performance and precise output filtering.

---

## 🎯 OBJECTIVE

Leverage `ffuf` as the primary, high-performance web fuzzer. Unlike older tools, `ffuf` excels at concurrent requests, flexible matching/filtering (by status code, size, words, lines, or regex), and recursive discovery, making it indispensable for modern web reconnaissance.

---

# 🔎 01 — DISCOVERY

## Wordlist Locations (HTB/SecLists)

```bash
# Directories & Pages
/opt/useful/seclists/Discovery/Web-Content/directory-list-2.3-small.txt
/opt/useful/seclists/Discovery/Web-Content/common.txt

# Extensions
/opt/useful/seclists/Discovery/Web-Content/web-extensions.txt

# Subdomains / VHosts
/opt/useful/seclists/Discovery/DNS/subdomains-top1million-5000.txt

# Parameters (GET/POST)
/opt/useful/seclists/Discovery/Web-Content/burp-parameter-names.txt
```

## Manual Baseline Check

```bash
# Before fuzzing, check the baseline response of the target
curl -s -o /dev/null -w "%{http_code} %{size_download}" http://target.com/
# Use this size to set up your `-fs` (Filter Size) flag to ignore default pages.
```

---

# 🧭 02 — DECISION TREE

```text
                     WEB RECON PHASE
                          │
                          ▼
                 What are we looking for?
                    │
        ┌───────────┼───────────┬───────────┐
        ▼           ▼           ▼           ▼
   Hidden Dirs   Subdomains   Parameters   Specific Values
   / Extensions  (VHosts)     (GET/POST)   (e.g., IDs)
        │           │           │           │
        ▼           ▼           ▼           ▼
   -w dirs.txt   -w subs.txt  -w params.txt -w ids.txt
   -u /FUZZ      -H Host:FUZZ -d FUZZ=test  -d id=FUZZ
        │           │           │           │
        ▼           ▼           ▼           ▼
   Add -recursion Add -fs     Add -mc 200  Add -fs to 
   if needed      to filter   to filter    filter noise
        │           │           │           │
        └───────────┴─────┬─────┴───────────┘
                          ▼
                 Analyze Output & Verify with curl
```

---

# 💥 03 — EXPLOITATION (FUZZING VECTORS)

## Attack Vector 1 — Directory & Extension Fuzzing

> [!WHEN]  
> Mapping the application structure to find hidden admin panels, backup files, or API endpoints.

### EXPLOIT
```bash
# Basic Directory Fuzzing
ffuf -w /opt/useful/seclists/Discovery/Web-Content/directory-list-2.3-small.txt:FUZZ \
     -u http://SERVER_IP:PORT/FUZZ

# Extension Fuzzing (Append extensions to wordlist items)
ffuf -w /opt/useful/seclists/Discovery/Web-Content/directory-list-2.3-small.txt:FUZZ \
     -u http://SERVER_IP:PORT/FUZZ -e .php,.txt,.bak

# Recursive Fuzzing (Deep discovery)
ffuf -w /opt/useful/seclists/Discovery/Web-Content/directory-list-2.3-small.txt:FUZZ \
     -u http://SERVER_IP:PORT/blog/FUZZ \
     -recursion -recursion-depth 2 -e .php -v
```

---

## Attack Vector 2 — Virtual Host (VHost) Discovery

> [!WHEN]  
> The target IP hosts multiple websites, and you need to discover hidden subdomains that resolve to the same IP.

### EXPLOIT
```bash
# Fuzz the Host header
ffuf -w /opt/useful/seclists/Discovery/DNS/subdomains-top1million-5000.txt:FUZZ \
     -u http://SERVER_IP:PORT/ \
     -H "Host: FUZZ.hackthebox.eu"

# Filter out the default vhost response by size (-fs)
ffuf -w subdomains.txt:FUZZ \
     -u http://academy.htb:PORT/ \
     -H "Host: FUZZ.academy.htb" \
     -fs <baseline_size>
```

---

## Attack Vector 3 — Parameter Discovery (GET & POST)

> [!WHEN]  
> Looking for hidden input fields that might be vulnerable to SQLi, XSS, or Command Injection.

### EXPLOIT
```bash
# GET Parameter Fuzzing
ffuf -w /opt/useful/seclists/Discovery/Web-Content/burp-parameter-names.txt:FUZZ \
     -u "http://admin.academy.htb:PORT/admin/admin.php?FUZZ=key" \
     -fs <baseline_size>

# POST Parameter Fuzzing
ffuf -w /opt/useful/seclists/Discovery/Web-Content/burp-parameter-names.txt:FUZZ \
     -u "http://admin.academy.htb:PORT/admin/admin.php" \
     -X POST \
     -d "FUZZ=key" \
     -H "Content-Type: application/x-www-form-urlencoded" \
     -fs <baseline_size>
```

---

## Attack Vector 4 — Value Fuzzing

> [!WHEN]  
> You know the parameter name (e.g., `id`), but need to guess valid values (e.g., user IDs, order numbers).

### EXPLOIT
```bash
# Fuzzing numeric IDs
ffuf -w ids.txt:FUZZ \
     -u "http://admin.academy.htb:PORT/admin/admin.php" \
     -X POST \
     -d "id=FUZZ" \
     -H "Content-Type: application/x-www-form-urlencoded" \
     -fs <baseline_size>
```

---

# 🧪 04 — VERIFICATION

After `ffuf` identifies a potential hit:

```bash
# Manually verify a discovered directory
curl -I http://SERVER_IP:PORT/discovered_dir/

# Manually verify a discovered parameter
curl "http://target.com/page.php?discovered_param=test"

# Manually verify a POST parameter
curl -X POST -d "discovered_param=test" http://target.com/page.php
```

> [!SUCCESS]  
> The manually crafted request yields a different response (e.g., `200 OK`, different content length, or visible data) compared to the baseline.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> `ffuf` is a read-only reconnaissance tool, but aggressive fuzzing can trigger WAF bans or fill up application logs.

### Action
- No local cleanup required for the tool itself.
- If you generated custom wordlists (e.g., via `seq`), remove them if they contain sensitive target data: `rm ids.txt`
- Consider using `-rate` or `-p` (delay) in strict environments to avoid locking out your own IP.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
FFUF WORKFLOW
│
├── 1. Baseline: Check default response size/code
├── 2. Choose Vector: Dir, VHost, Param (GET/POST), or Value
├── 3. Select Wordlist: SecLists (directories, params, subdomains)
├── 4. Configure Filters: -mc (match codes), -fs (filter size)
├── 5. Execute: Add -recursion for dirs, -H for VHosts
└── 6. Verify: Manually test interesting hits with curl
```

---

# ⚡ 07 — QUICK REFERENCE

| Goal               | Command                                                                                                                               |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------- |
| Help Menu          | `ffuf -h`                                                                                                                             |
| Basic Dir Fuzzing  | `ffuf -w wordlist.txt:FUZZ -u http://IP/FUZZ`                                                                                         |
| Extension Fuzzing  | `ffuf -w wordlist.txt:FUZZ -u http://IP/indexFUZZ`                                                                                    |
| Recursive Fuzzing  | `ffuf -w wordlist.txt:FUZZ -u http://IP/blog/FUZZ -recursion -recursion-depth 1 -e .php -v`                                           |
| Subdomain/VHost    | `ffuf -w wordlist.txt:FUZZ -u https://FUZZ.hackthebox.eu/`                                                                            |
| VHost with Filter  | `ffuf -w wordlist.txt:FUZZ -u http://IP/ -H 'Host: FUZZ.domain' -fs xxx`                                                              |
| GET Param Fuzzing  | `ffuf -w params.txt:FUZZ -u "http://IP/admin.php?FUZZ=key" -fs xxx`                                                                   |
| POST Param Fuzzing | `ffuf -w params.txt:FUZZ -u "http://IP/admin.php" -X POST -d 'FUZZ=key' -H 'Content-Type: application/x-www-form-urlencoded' -fs xxx` |
| Value Fuzzing      | `ffuf -w ids.txt:FUZZ -u "http://IP/admin.php" -X POST -d 'id=FUZZ' -H 'Content-Type: ...' -fs xxx`                                   |
| Generate Sequence  | `for i in $(seq 1 1000); do echo $i >> ids.txt; done`                                                                                 |
| Add to /etc/hosts  | `sudo sh -c 'echo "SERVER_IP academy.htb" >> /etc/hosts'`                                                                             |
| Test POST w/ curl  | `curl http://IP/admin.php -X POST -d 'id=key' -H 'Content-Type: application/x-www-form-urlencoded'`                                   |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection | Mitigation |
|---|---|---|
| Directory Fuzzing | High volume of `404 Not Found` responses from a single IP | Implement Rate Limiting; Deploy WAF rules to block rapid sequential requests |
| VHost Fuzzing | Unusual `Host` headers not matching the server's configured domains | Configure default server block to drop unknown hosts; Monitor for `Host` header anomalies |
| Parameter Fuzzing | Spike in requests with varying query strings or POST bodies | Behavioral analysis; Block known fuzzing User-Agents (though `ffuf` defaults are generic) |
| General Fuzzing | Resource exhaustion (CPU/Memory) on the web server | Enforce strict request rate limits per IP; Use CAPTCHAs on sensitive endpoints |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Speed is nothing without precision.** `ffuf`'s true power lies in its filtering capabilities (`-fs`, `-fc`, `-fw`, `-fl`). Always establish a baseline response size or status code first, then filter out the noise. A thousand `404`s are useless; one `200 OK` with a unique content length is a golden ticket.

> [!TLDR]  
> **1. Baseline → 2. Pick Vector (Dir/VHost/Param/Value) → 3. Load SecList → 4. Filter Noise (`-fs`) → 5. Verify Hits.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WEB_HUB]]  ·  Manual home → [[README]]

