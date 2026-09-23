```markdown
---
tags:
  - cpts
  - penetration-testing
  - xss-types
date: "2023-11-09"
status: complete
difficulty: intermediate
---

# XSS Types

> **🎯 Objective:** Understand the different types of Cross-Site Scripting (XSS) attacks.

---

## 📋 Overview

Cross-Site Scripting (XSS) is a web security vulnerability that allows an attacker to inject malicious scripts into web pages viewed by other users. There are three main types of XSS: stored, reflected, and DOM-based.

**Key Concepts:**
- Stored XSS
- Reflected XSS
- DOM-Based XSS

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV --script http-xss-discover <TARGET_IP>
```

### Service-Specific Enumeration
```bash
curl -I "<TARGET_URL>?search=<PAYLOAD>"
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
| Stored XSS | Allows attackers to inject persistent scripts into the web application. | High |
| Reflected XSS | Injects malicious scripts through user inputs that are immediately returned by the server. | Medium |
| DOM-Based XSS | Exploits vulnerabilities in client-side JavaScript code. | Medium |

### Misconfiguration Checklist
- [ ] Unsanitized input handling
- [ ] Lack of output encoding
- [ ] Inadequate HTTPOnly flag for cookies

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Stored XSS
```bash
curl -X POST "<TARGET_URL>?search=<PAYLOAD>" --data "username=admin&password=pw"
```

### Attack Vector 2: Reflected XSS
```bash
curl -I "<TARGET_URL>?search=<PAYLOAD>"
```

### Attack Vector 3: DOM-Based XSS
```javascript
document.write("<script>alert('XSS')</script>");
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
XSS Types:
- Stored XSS: Persistent script injection
- Reflected XSS: Immediate input reflection
- DOM-Based XSS: Client-side JavaScript exploitation
```

> [!SUCCESS] XSS Rule of Thumb
> Always validate and sanitize user inputs to prevent XSS attacks.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Stored XSS | Monitor for unusual script injections in web pages. | Implement input validation and output encoding. |
| Reflected XSS | Analyze HTTP requests for suspicious payloads. | Use Content Security Policy (CSP) to restrict inline scripts. |
| DOM-Based XSS | Inspect client-side JavaScript code for vulnerabilities. | Sanitize user inputs before using them in DOM.

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Stored XSS allows persistent script injection.
> 2. Reflected XSS injects scripts through immediate input reflection.
> 3. DOM-Based XSS exploits client-side JavaScript vulnerabilities.

---

## 🔗 Related Topics

- [[Web Application Security]]
- [[Input Validation and Sanitization]]
- [[Content Security Policy (CSP)]]

---

## 🧪 Practice

- [ ] HTB Room: xss-lab
- [ ] CTF Challenge: XSS-Challenge
- [ ] Reproduce exploit manually without tools
```