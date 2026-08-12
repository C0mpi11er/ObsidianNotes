```markdown
---
tags:
  - cpts
  - penetration-testing
  - xss
date: "2023-11-15"
status: complete
difficulty: beginner
---

# Basic Payloads for XSS

> **🎯 Objective:** Understand and apply basic payloads to identify Cross-Site Scripting (XSS) vulnerabilities.

---

## 📋 Overview

Cross-Site Scripting (XSS) is a common web application vulnerability that allows attackers to inject client-side scripts into web pages viewed by other users. This can be used for various malicious purposes such as stealing session cookies, defacing websites, or redirecting users to phishing sites.

**Key Concepts:**
- Cross-Site Scripting
- Client-Side Injection
- JavaScript Alerts

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
curl -s http://example.com | grep "XSS"
```

### Service-Specific Enumeration
```bash
curl -s http://example.com/search?q=<script>alert(1)</script>
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `creds.txt` / `credentials.xml` | Plaintext credentials |
| `backup.zip` / `*.bak` / `*.old` | Forgotten sensitive data |
| `KeePass (*.kdbx)` | Password database |
| `web.config` / `config.php` | DB connection strings |
| `groups.xml` / `services.xml` | GPP Password (cpassword) |
| `id_rsa` / `id_ed25519` | SSH private keys |
| `database.yml` / `.env` | Framework DB configs |
| `*.vpn` / `*.ovpn` | VPN profiles |
| `unattend.xml` / `sysprep.inf` | Windows unattend creds |
| `NTDS.dit` / `SAM` / `SYSTEM` | Domain hash extraction |

> [!TIP] Keyword Search Strategy
> Always grep for these keywords in downloaded files:
> ```text
> password | passwd | pwd | secret | token | key | credential
> conn | connect | auth | login | admin | root | backup
> ```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Basic XSS payloads work | User session hijacking possible | High |
| JavaScript alerts trigger | Potential for more advanced attacks | Medium |

### Misconfiguration Checklist
- [ ] Unsanitized user input in HTML context
- [ ] Missing Content Security Policy (CSP)
- [ ] Insecure HTTP headers

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Basic XSS Payloads
```bash
curl -s http://example.com/search?q=<script>alert(1)</script>
```

### Attack Vector 2: DOM-Based XSS
```bash
curl -s http://example.com/?q=<img src=x onerror=alert(1)>
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
N/A

### Persistence & Lateral Movement
N/A

---

## 🗺️ Exam Mental Model

```text
XSS -> Basic Payloads -> <script>alert(1)</script> / <img src=x onerror=alert(1)>
```

> [!SUCCESS] XSS Rule of Thumb
> Always test for both reflected and stored XSS vulnerabilities.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Basic XSS payloads work | WAF rules to block common XSS patterns | Sanitize user input, use CSP |
| JavaScript alerts trigger | Monitor client-side logs | Implement strict HTTP headers |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use basic payloads like `<script>alert(1)</script>` and `<img src=x onerror=alert(1)>` to test for XSS.
> 2. Look for unsanitized user input in HTML context.
> 3. Implement Content Security Policy (CSP) and strict HTTP headers.

---

## 🔗 Related Topics

- [[Web Application Vulnerabilities]]
- [[Content Security Policy]]
- [[HTTP Headers]]

---

## 🧪 Practice

- [ ] HTB Room: Basic XSS
- [ ] CTF Challenge: Web Exploitation Basics
- [ ] Reproduce exploit manually without tools
```