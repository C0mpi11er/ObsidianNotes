# 🕸️ PortSwigger Web Security — Field Manual
> 🏛️ [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]

> 🏛️ Part of the [[🏛️ HOME|ICARUS vault]]  ·  Methodology → [[🦅ICARUS-FIELD-MANUAL-Heavy/README|Field Manual]]  ·  Tools → [[🗂️ UTILS_HUB]]

> [!TLDR]
> One note per vulnerability class, in the Icarus format: **TLDR → OBJECTIVE → DETECTION → EXPLOITATION → VERIFICATION → DEFENSE → QUICK REFERENCE → MUST REMEMBER**. Built for the PortSwigger Web Security Academy and real web assessments.

---

## 🧭 PICK YOUR BUG

### 💉 Injection
- [[💉 SQL-Injection]] · [[🍃 NoSQL-Injection]]
- [[🎯 XSS]] · [[🌳 DOM-Based-Vulnerabilities]]
- [[💻 Command-Injection]] · [[🖨️ SSTI]]
- [[📄 XXE]] · [[📂 Path-Traversal]] · [[📤 File-Upload]]

### 🔑 Access & Identity
- [[🚪 Access-Control-&-IDOR]] · [[🔑 Authentication]]
- [[🎫 JWT]] · [[🔓 OAuth]]
- [[🎭 CSRF]] · [[🖱️ Clickjacking]] · [[🧠 Business-Logic]]

### 🖥️ Server-Side
- [[🛰️ SSRF]] · [[🏠 HTTP-Host-Header-Attacks]]
- [[🚬 HTTP-Request-Smuggling]] · [[🧬 Insecure-Deserialization]]
- [[☠️ Web-Cache-Poisoning]] · [[🎣 Web-Cache-Deception]]

### 🌐 Client, API & Misc
- [[🌐 CORS]] · [[🧦 WebSockets]] · [[🧪 Prototype-Pollution]]
- [[🏁 Race-Conditions]] · [[🕵️ Information-Disclosure]]
- [[📊 GraphQL]] · [[🔌 API-Testing]]

---

## 🗺️ GENERIC WEB METHODOLOGY

```text
RECON            → map tech, vhosts, dirs, params, JS   (🕵️ Information-Disclosure)
MAP INPUTS       → every param, header, cookie, JSON field, path segment
PER INPUT        → ask: reflected? in a query? a URL fetch? a template? a file path?
    │
    ├── reflected to browser      → 🎯 XSS / 🌳 DOM
    ├── into a DB query           → 💉 SQLi / 🍃 NoSQLi
    ├── into an OS command        → 💻 Command Injection
    ├── into a template           → 🖨️ SSTI
    ├── into a file path/include  → 📂 Path Traversal
    ├── a URL the server fetches  → 🛰️ SSRF / 📄 XXE
    └── an object ID / role       → 🚪 Access Control / 🔌 API (BOLA)
CHAIN            → combine (e.g. XXE→SSRF→metadata→cloud creds)
PROVE IMPACT     → session theft, data read, privilege, RCE — not just alert(1)
```

> [!TIP]
> **Tooling you'll live in:** Burp Suite (Repeater, Intruder, Comparer, Collaborator), Param Miner, DOM Invader, Turbo Intruder, plus `sqlmap`, `jwt_tool`, `ffuf`/`feroxbuster`.

---

> [!WARNING] Scope
> For authorized testing, PortSwigger labs, and certification study only. Test only targets you own or have explicit written permission to assess.

---

> [!NOTE] Also here
> [[⚔️ OSCP_Master_Checklist]] — a tactical OSCP exam HUD that lived in this folder; kept and renamed for reference.

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]
