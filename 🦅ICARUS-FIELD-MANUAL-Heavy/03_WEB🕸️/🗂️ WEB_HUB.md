# 🕸️ WEB — HUB

> [!TLDR] The job
> **Turn a web app into a shell.** Map it, find the class of bug, weaponize to RCE or creds.
>
> 🔄 Flow → [[🔄 00_WEB_FLOW]]  ·  🕵️ Recon → [[🕵️ 01_Information_Gathering]]  ·  🏠 [[README]]

---

## 🚀 FIRST MOVES

> [!example]
> 1. 🕵️ Fingerprint — tech stack, headers, `/robots.txt`, favicon hash → [[🕵️ 01_Information_Gathering]]
> 2. 🏢 **Known app?** (WordPress, Jenkins, GitLab…) → jump to [[🗂️ APPS_HUB]] for the canned RCE.
> 3. 🌪️ **Custom app?** Fuzz content + params → [[🌪️ 18Web_Application_Attacks_Fuff]]
> 4. 🎯 Map inputs to bug classes below, exploit the highest-impact one first.

---

## 💥 BUG CLASS → NOTE

> [!question]- What can I reach? (expand)
>
> | Symptom / sink | Attack | Note |
> | :--- | :--- | :--- |
> | File param, `?page=`, `include` | LFI/RFI → RCE | [[📂 09_File_Inclusion]] |
> | Upload form | Web shell | [[📤 08_File_Upload]] |
> | Input hits a shell/OS | Command injection | [[💻 10_Command_Injection]] |
> | Input hits a DB | SQLi → dump / RCE | [[💉 11_SQL_Injection]] |
> | Input reflected in page | XSS | [[🎭 12_XSS]] |
> | XML parsed server-side | XXE → file read/SSRF | [[📄 13_XXE]] |
> | `id=` in URL, object refs | IDOR | [[🔢 14_IDOR]] |
> | Auth only blocks GET/POST | Verb tampering | [[🔄 17_HTTP_Verb_Tampering]] |
> | `/graphql` endpoint | Introspection → abuse | `GraphQl/` folder |

---

## ⚡ HIGH-VALUE REFLEXES

> [!danger] The fast lanes to a shell
> - 📂 **LFI** → try `php://filter` / log poisoning / `/proc/self/environ` → RCE.
> - 📤 **Upload** → bypass filter (double ext, magic bytes, `.phtml`) → drop [[🕸️ 03_Web_Shells]].
> - 💉 **SQLi** → `--os-shell` (MSSQL/MySQL stacked) or dump creds → reuse everywhere.
> - 💻 **Cmd injection** → straight to [[🔄 00_Shell_Workflow]].

---

## 🗺️ ALL WEB NOTES

> [!note]- Expand
> [[🔄 00_WEB_FLOW]] · [[🕵️ 01_Information_Gathering]] · [[📤 08_File_Upload]] · [[📂 09_File_Inclusion]] · [[💻 10_Command_Injection]] · [[💉 11_SQL_Injection]] · [[🎭 12_XSS]] · [[📄 13_XXE]] · [[🔢 14_IDOR]] · [[🔄 17_HTTP_Verb_Tampering]] · [[🌪️ 18Web_Application_Attacks_Fuff]]
> **GraphQL:** Discovery · IDOR & Broken Auth · Mutations & PrivEsc · Injection (SQLi/XSS) · DoS & Batching · Hardening (in `GraphQl/`)

> [!tip] Always get the shell, then stop touching the web
> Once you're at [[🔄 00_Shell_Workflow]], the web app has done its job. Stabilize, then head to [[🗂️ LINPE_HUB]] / [[🗂️ WINPE_HUB]].
