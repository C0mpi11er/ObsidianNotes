# 15 — HTTP / HTTPS Enumeration
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ ENUM_HUB]]

> [!TLDR]
> **WHEN:** Port 80/443/8080/8443 (or any web port) is open and you need to map the app before attacking it.
>
> **FLOW:** FINGERPRINT → VHOSTS → DIRS/FILES → PARAMS → TECH-SPECIFIC ATTACK
>
> **PRIMARY CHECKS:** `whatweb` · `ffuf` · `nuclei` · `/robots.txt` · page source
>
> **GOAL:** Identify the stack and surface (paths, params, vhosts) so you can pick the right web attack.

## WHEN
Any HTTP(S) service found by [[🚪 02_Port_Discovery]] / [[🛠️ 03_Service_Enumeration]].

## CHECK
- Server/framework/CMS (headers, `whatweb`, favicon hash)
- Virtual hosts (same IP, different `Host:`)
- Hidden dirs/files, backups (`.bak`, `.old`, `.git`), `robots.txt`, `sitemap.xml`
- Default creds on any admin panel

## COMMAND
```bash
# Fingerprint
whatweb -a3 http://172.16.5.25
curl -sI http://172.16.5.25            # headers
nuclei -u http://172.16.5.25 -t http/technologies

# Virtual host discovery
ffuf -u http://172.16.5.25/ -H "Host: FUZZ.inlanefreight.local" -w <vhosts.txt> -fs <baseline-size>

# Content discovery
feroxbuster -u http://172.16.5.25 -w /usr/share/seclists/Discovery/Web-Content/raccoon-default.txt -x php,txt,html,bak
gobuster dir -u http://172.16.5.25 -w /usr/share/wordlists/rockyou.txt -x php,txt,bak -t 50

# Params & quick vuln sweep
ffuf -u 'http://172.16.5.25/page?FUZZ=1' -w <params.txt> -fs <baseline>
nuclei -u http://172.16.5.25
```

## OUTPUT
A tech fingerprint + a list of paths, vhosts, and parameters. Default panels/creds often give the fastest win.

## NEXT
- CMS identified (WordPress/Joomla/Drupal/etc.) → [[📦 Other-Wild-Apps]] / the matching app note in `04_Common-Apps`
- Input/params found → [[🔄 00_WEB_FLOW]] → SQLi/XSS/LFI/etc.
- Login panel → default creds, then [[💉 11_SQL_Injection]] auth bypass

## ALTERNATIVE
> [!TIP]
> Always check the **favicon hash** and HTML comments/JS source first — they frequently reveal the exact product+version and sometimes credentials, saving a long fuzz.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ ENUM_HUB]]  ·  Manual home → [[README]]

