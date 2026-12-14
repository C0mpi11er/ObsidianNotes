# 🐚 SHELLS & PAYLOADS — HUB

> [!TLDR] The job
> **Land a shell, upgrade it to interactive, keep it alive.**
>
> 🔄 Flow → [[🔄 00_Shell_Workflow]]  ·  🏠 [[README]]

---

## 🚀 THE SHELL LADDER

> [!example]
> 1. 🎣 Catch the callback → [[🔄 00_Shell_Workflow]]
> 2. ⬆️ Upgrade dumb → TTY (`python3 -c 'pty'`, `stty raw -echo`, `export TERM=xterm`)
> 3. 🕸️ Can't get reverse? Drop a web shell → [[🕸️ 03_Web_Shells]]
> 4. ➡️ Stable shell → head to [[🗂️ LINPE_HUB]] / [[🗂️ WINPE_HUB]]

---

> [!tip] TTY upgrade one-liner (Linux)
> `python3 -c 'import pty;pty.spawn("/bin/bash")'` → `Ctrl+Z` → `stty raw -echo; fg` → `export TERM=xterm`. Now arrows, tab-complete, and `sudo` prompts work.
