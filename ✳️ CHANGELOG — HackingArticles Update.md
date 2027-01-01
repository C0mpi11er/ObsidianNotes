---
cssclasses:
  - icarus
---

# ✳️ CHANGELOG — HackingArticles Update
> 🏛️ [[🏛️ HOME]]  ·  🗺️ [[🗺️ MASTER-INDEX]]

> [!icarus] What changed in this pass
> A focused, **non-destructive** expansion: nothing existing was overwritten except two hub notes (extended, not gutted). New material targets the two thinnest areas of the vault — **Pivoting** and **Shells** — plus a vault-wide **Master Index** for fast finding. Grounded in HackingArticles' Tunnelling & Pivoting pillar series.

---

## 🆕 New notes

> [!success] 🌉 Pivoting & Tunnelling — `🦅…/🌉 10_PIVOTING/`
> - [[🔐 02_SSH_Tunneling]] — `-L` / `-R` / `-D` with scenario → check → warning → command
> - [[🦎 03_Ligolo-NG]] — full modern TUN pivot (autoroute, listeners, double-pivot, teardown)
> - [[🧅 04_Chisel]] — reverse port-forward & SOCKS over HTTP/WS
> - [[🧦 05_Proxychains_Socks_Sshuttle]] — the proxy layer + socat relay + msf routing
> - [[📋 06_Port-Forwarding-Cheatsheet]] — one-page **pick-a-tool** matrix + every syntax

> [!success] 🐚 Shells & Payloads — `🦅…/🐚 12_SHELLS_PAYLOADS/`
> - [[🐉 01_Reverse_Shell_Cheatsheet]] — one-liners for every language + "won't connect" triage
> - [[🔧 02_TTY_Upgrade]] — full stabilization (pty → `stty raw` → size/TERM) incl. Windows ConPty
> - [[🪟 04_Windows_Shells]] — PowerShell / `-enc` / Nishang / ConPty / LOLBins + AV triage

> [!success] 🗺️ Navigation
> - [[🗺️ MASTER-INDEX]] — the whole vault on one page, grouped by kill chain, ⭐ = hub, ✨ = new
> - Updated [[🏛️ HOME]] — surfaces the Master Index + new sections
> - Extended [[🗂️ PIVOT_HUB]] and [[🗂️ SHELLS_HUB]] with pick-a-tool tables
> - Refreshed `.obsidian/bookmarks.json` — new notes added into tidy groups

---

## 🎨 House style used (so future notes match)
> [!scroll] The note template
> 1. `# Title — subtitle` + breadcrumb `> 🏛️ [[🏛️ HOME]] · [[🗂️ _HUB]]`
> 2. `> [!TLDR]` with **WHEN / FLOW / PRIMARY CHECKS / GOAL**
> 3. `## 🎯 OBJECTIVE` → `# 🧭 DECISION TREE` → `# 💥 EXPLOITATION`
> 4. **Before every exploit block:** `> [!example] Scenario` → `> [!CHECK] Before you run it` → `> [!WARNING] Gotchas` → **command**
> 5. Custom Greek callouts from your CSS: `[!icarus]` `[!oracle]` `[!forge]` `[!labyrinth]` `[!hubris]` `[!trophy]` `[!scroll]`
> 6. Footer: `## 🔗 Related` + `> [!INFO] 🗂️ Navigation`

> [!oracle] Why only Pivoting + Shells?
> Your PrivEsc (Linux & Windows), Active Directory, Credentials, Web and per-service Enumeration folders are already deep and well-structured — adding there would have duplicated your own work. Pivoting had only a workflow + discovery note, and Shells lacked a one-liner arsenal and Windows depth. Those were the real gaps.

---

## 📥 How to install this update
> [!check] Drop-in
> 1. Unzip at your **vault root** (the folder that contains `🏛️ HOME.md`). Paths line up, so new files land in the right folders and the two hubs + HOME + bookmarks get replaced.
> 2. In Obsidian: the new notes appear immediately. Bookmarks refresh on next launch.
> 3. Commit: `git add -A && git commit -m "notes: HackingArticles pivoting+shells expansion, master index, bookmarks"` then `git push`.

> [!INFO] 🗂️ Navigation
> 🏛️ [[🏛️ HOME]] · 🗺️ [[🗺️ MASTER-INDEX]]
