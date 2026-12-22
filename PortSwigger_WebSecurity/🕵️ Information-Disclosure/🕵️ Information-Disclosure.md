# 🕵️ Information Disclosure
> 🏛️ [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]

> [!TLDR]
> **WHEN:** The app leaks data useful to an attacker — errors, debug pages, backups, source, comments, versions — through content or behaviour.
>
> **FLOW:** CRAWL + FUZZ COMMON PATHS → READ ERRORS/HEADERS/COMMENTS → HARVEST SECRETS → FEED OTHER ATTACKS
>
> **PRIMARY CHECKS:** `/robots.txt` · `.git/` · backups · verbose errors · version headers · JS source
>
> **GOAL:** Collect credentials, keys, paths, and version info that unlock deeper attacks.

---

## 🎯 OBJECTIVE

Information disclosure is rarely the final exploit — it's the **fuel**. Leaked versions pick your CVE, leaked paths/params feed your fuzzing, and leaked keys/creds are an instant win. Gather methodically from predictable locations, error conditions, and the client-side.

---

# 🔎 01 — WHERE IT LEAKS

> [!CHECK]
> **Predictable files & endpoints**
> ```text
> /robots.txt   /sitemap.xml   /.git/   /.svn/   /.env   /.DS_Store
> /backup/  *.bak *.old *.zip *.sql    /phpinfo.php   /server-status
> /api/   /swagger.json   /graphql   /actuator/   /debug   /.well-known/
> ```
> **Error conditions** — send bad types/values to force stack traces, SQL errors, debug pages (`?debug=true`, invalid params, wrong method).
> **Headers** — `Server`, `X-Powered-By`, `X-AspNet-Version` reveal stack & version.
> **Client-side** — HTML comments, JS source maps (`.js.map`), API keys/endpoints in JS, hidden fields.

---

# 💥 02 — EXPLOITATION / HARVEST

## Content discovery
```bash
feroxbuster -u https://target -w /usr/share/seclists/Discovery/Web-Content/raccoon-default.txt -x bak,old,zip,sql,txt,json
gobuster dir -u https://target -w common.txt -x bak,old,zip,git
```

## Exposed VCS / source
```bash
# /.git exposed → reconstruct the whole source
git-dumper https://target/.git/ ./loot
```

## Force informative errors
```text
?id[]=1            (array where int expected → type error)
Accept: ../../      TRACE method      invalid JSON      huge values
→ stack traces leak paths, framework, DB, sometimes queries
```

## Mine client-side & secrets
```bash
# pull endpoints/keys from JS
curl -s https://target/main.js | grep -oE '(api[_-]?key|token|secret|/api/[a-z/]+)'
# source maps rebuild original source
curl -s https://target/main.js.map
```

> [!WARNING]
> Found an API key, AWS creds, or DB string? Treat it as live but **don't use third-party creds beyond scope** — report, and only exercise what your engagement authorizes.

---

# 🧪 03 — VERIFICATION

> [!SUCCESS]
> You recover something that advances the attack: source via `.git`, a version that maps to a known CVE, an API key/credential, internal paths/params, or a debug endpoint. Note exactly where each item leaked.

---

# 🛡️ 04 — DEFENSE

| Control | Why |
|---|---|
| Generic errors in prod | No stack traces/debug to users |
| Remove dev artifacts | No `.git`, backups, `phpinfo`, swagger in prod |
| Strip identifying headers | Hide `Server`/`X-Powered-By` versions |
| No secrets client-side | Keep keys server-side; disable source maps in prod |

---

# ⚡ 05 — QUICK REFERENCE

| Source | Check |
|---|---|
| Files | `/robots.txt`, `/.git/`, backups, `.env` |
| Errors | bad types/methods → stack traces |
| Headers | `Server`, `X-Powered-By` |
| Client | HTML comments, JS, `.js.map` |
| Tools | feroxbuster, git-dumper, Param Miner |

---

# 🧠 06 — MUST REMEMBER

> [!ABSTRACT]
> **Disclosure is the setup, not the punchline.** Hoover up versions, paths, params, source, and secrets, then convert them: a version → a CVE, a leaked param → an injection point, a `.git` → full source review, a key → direct access. Always force a few deliberate errors — verbose stack traces are one of the richest, easiest leaks.

---

# 🧰 OPERATOR ARSENAL

### Content discovery + leaks
```bash
feroxbuster -u https://target -w raft-medium-words.txt -x bak,old,zip,sql,json,txt,git -C 404
nuclei -u https://target -t http/exposures/ -t http/misconfiguration/
git-dumper https://target/.git/ ./loot && cd loot && git log --all
curl -s https://target/main.js.map | npx source-map-cli         # rebuild source
```
### Force errors / mine client-side
```text
?id[]=1    bad JSON    wrong method (TRACE/PATCH)    huge values    debug=true
grep JS for: api[_-]?key | secret | token | aws_ | /api/ | internal
headers: Server, X-Powered-By, X-AspNet-Version, Via, X-Backend
```

# ✅ ENGAGEMENT CHECKLIST
> [!CHECK]
> - [ ] Hit predictable paths (`robots.txt`, `.git`, backups, `.env`, swagger)
> - [ ] Forced verbose errors (type confusion / bad method)
> - [ ] Mined JS + source maps for keys/endpoints
> - [ ] Read version headers → mapped to CVEs
> - [ ] Converted each leak into a concrete next attack

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]
