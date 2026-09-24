# 00 — Web Exploitation Flow

> [!TLDR]
> **WHEN:** You have identified a web application (Port 80/443) and completed initial enumeration.
>
> **FLOW:** MAP → IDENTIFY TECH → DISCOVER ENDPOINTS → TEST INPUTS → EXPLOIT
>
> **PRIMARY CHECKS:** `Burp Suite`, `View Source`, `robots.txt`, `Wappalyzer`
>
> **GOAL:** Systematically identify attack surfaces, understand application logic, and find vulnerabilities in input handling.

---

## 🎯 OBJECTIVE

Establish a structured methodology for web application penetration testing. Move from passive observation to active exploitation by understanding how the application processes data, handles authentication, and manages sessions.

---

# 🔎 01 — DISCOVERY

## Manual Reconnaissance

```bash
# View Page Source (Ctrl+U)
# Look for: Comments, hidden fields, JS files, API endpoints

# Check robots.txt
curl http://<TARGET_IP>/robots.txt

# Check sitemap.xml
curl http://<TARGET_IP>/sitemap.xml

# Identify Technologies (Browser Extension)
# Wappalyzer / BuiltWith
```

## Automated Mapping

```bash
# Spidering
gospider -s http://<TARGET_IP> -o output/

# Directory Busting (Recap)
ffuf -u http://<TARGET_IP>/FUZZ -w wordlist.txt -mc 200,301,302,403
```

> [!CHECK]  
> **Look for:**
> - Input forms (Login, Search, Contact).
> - URL parameters (`?id=1`, `?page=home`).
> - File upload functionalities.
> - API endpoints (`/api/v1/users`).
> - Technology stack (PHP, Python, Node.js, Java).

---

# 🧭 02 — DECISION TREE

```text
                     WEB APP FOUND
                          │
                          ▼
                 Map Structure?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Identify Inputs   Dir Bust / Spider
              (Forms/Params)      │
                    │             ▼
                    ▼       Found Endpoints?
              Is it Static?       │
                    │           YES
                   YES          NO
                    │           │
                    ▼           ▼
              Check Source    Test Inputs
              (JS/Comments)   (SQLi/XSS/LFI)
                    │           │
                   NO           FAIL
                    │           │
                    ▼           ▼
              Dynamic App?    Check Logic
                    │         (IDOR/AuthZ)
                   YES
                    │
                    ▼
              Intercept Traffic
              (Burp Suite)
                    │
                    ▼
              Fuzz Parameters
```

---

# 💥 03 — EXECUTION PHASES

## Phase 1 — Technology Identification

> [!WHEN]  
> First contact with the application.

### ACTION
- Use **Wappalyzer** or `whatweb`.
- Check HTTP Headers (`Server`, `X-Powered-By`).
- Look at file extensions (`.php`, `.aspx`, `.jsp`).
- Identify CMS (WordPress, Joomla) → Use specific scanners (`wpscan`).

---

## Phase 2 — Content Discovery

> [!WHEN]  
> Mapping the attack surface.

### ACTION
- **Directory Busting:** Find hidden admin panels, backups, config files.
- **VHost Enumeration:** Find subdomains hosted on the same IP.
- **Source Code Review:** Check HTML/JS for hardcoded credentials or API keys.

```bash
# Check for Git exposure
curl http://<TARGET_IP>/.git/HEAD
```

---

## Phase 3 — Input Testing (The Core)

> [!WHEN]  
> You have identified input vectors (forms, URLs, headers).

### ACTION
1.  **SQL Injection:** Test database-backed inputs.
2.  **XSS:** Test reflected/stored output.
3.  **LFI/RFI:** Test file inclusion parameters.
4.  **Command Injection:** Test system-level interactions.
5.  **File Upload:** Test restriction bypasses.

> [!WARNING]  
> Always use **Burp Suite Repeater** to manually test each parameter. Do not rely solely on automated scanners.

---

## Phase 4 — Authentication & Session Management

> [!WHEN]  
> Login portals or authenticated areas are found.

### ACTION
- Test for **Default Credentials**.
- Test for **SQLi in Login Form** (`admin' OR 1=1--`).
- Analyze **Cookies** (Are they signed? Encrypted?).
- Test for **Session Fixation** or **IDOR** (Change ID in URL).

---

# 🧪 04 — VERIFICATION

After finding a potential vulnerability:

```bash
# Verify SQLi
curl "http://<TARGET_IP>/page.php?id=1'" 
# Look for DB error

# Verify XSS
curl "http://<TARGET_IP>/search?q=<script>alert(1)</script>"
# Check source code for reflection
```

> [!SUCCESS]  
> Confirm the vulnerability is real and exploitable, not just a false positive.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Web exploits can leave traces in logs.

### Action
- Delete any uploaded files if possible.
- Remove created user accounts.
- Clear browser history/cache if testing manually.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
WEB FLOW
│
├── Map (Spider/DirBust)
├── Identify Tech (Wappalyzer)
├── Find Inputs (Forms/Params)
├── Test Vulnerabilities (SQLi/XSS/LFI)
├── Check Auth/Session
└── Escalate (RCE/Shell)
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Tool/Command|
|---|---|
|Fingerprint|`whatweb`, `Wappalyzer`|
|Map|`gospider`, `ffuf`|
|Intercept|`Burp Suite Proxy`|
|Test SQLi|`sqlmap`, Manual `' OR 1=1--`|
|Test XSS|`<script>alert(1)</script>`|
|Test LFI|`?file=../../../../etc/passwd`|
|Check Git|`curl /.git/HEAD`|
|CMS Scan|`wpscan`, `joomscan`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Attack Vector|Detection|Mitigation|
|---|---|---|
|Dir Busting|404 Spikes|Custom 404 Pages; WAF|
|SQLi|DB Errors in Logs|Prepared Statements|
|XSS|Script Tags in Input|Output Encoding; CSP|
|LFI|Path Traversal in Logs|Chroot; Whitelist Files|
|Upload|Malicious Files|Validate Type; Rename Files|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **The web app is just a interface for a backend.** Your goal is to confuse the backend into doing something it shouldn't. Always ask: *"What happens if I send unexpected data here?"*

> [!TLDR]  
> **1. Map → 2. Identify Tech → 3. Find Inputs → 4. Fuzz/Test → 5. Exploit.**

---

Next: **01_Information_Gathering**?