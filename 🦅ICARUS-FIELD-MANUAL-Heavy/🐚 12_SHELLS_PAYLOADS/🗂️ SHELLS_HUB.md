# 🐚 SHELLS & PAYLOADS — HUB

> [!TLDR] The job
> **Land a shell, upgrade it to interactive, keep it alive.**
>
> 🔄 Flow → [[🔄 00_Shell_Workflow]]  ·  🐉 One-liners → [[🐉 01_Reverse_Shell_Cheatsheet]]  ·  🏠 [[README]]

---

## 🚀 THE SHELL LADDER

> [!example]
> 1. 🎣 Start listener → fire a one-liner → [[🐉 01_Reverse_Shell_Cheatsheet]]
> 2. ⬆️ Upgrade dumb → TTY → [[🔧 02_TTY_Upgrade]]
> 3. 🪟 Windows target / AV in the way → [[🪟 04_Windows_Shells]]
> 4. 🧱 Need a crafted payload (exe/dll/war/msi) or BOF → [[🔄 00_Shell_Workflow]]
> 5. 🕸️ Can't get a reverse? Drop a web shell → [[🕸️ 03_Web_Shells]]
> 6. ➡️ Stable shell → head to [[🗂️ LINPE_HUB]] / [[🗂️ WINPE_HUB]]

---

## 🧭 PICK YOUR SHELL

> [!oracle]- By situation (expand)
> | Situation | Go to |
> | :--- | :--- |
> | One command of RCE, any language | [[🐉 01_Reverse_Shell_Cheatsheet]] |
> | Shell is dumb (no arrows / dies on `su`) | [[🔧 02_TTY_Upgrade]] |
> | Windows + Defender/AMSI | [[🪟 04_Windows_Shells]] |
> | Need exe/dll/war/msi/apk payload | [[🔄 00_Shell_Workflow]] |
> | Only a file upload works | [[🕸️ 03_Web_Shells]] |
> | Won't connect at all | egress → try 443/80/53; triage in [[🐉 01_Reverse_Shell_Cheatsheet]] |

---

## 🗺️ ALL SHELL NOTES
> [!note]- Expand
> [[🔄 00_Shell_Workflow]] · [[🐉 01_Reverse_Shell_Cheatsheet]] · [[🔧 02_TTY_Upgrade]] · [[🕸️ 03_Web_Shells]] · [[🪟 04_Windows_Shells]]

> [!tip] TTY upgrade one-liner (Linux)
> `python3 -c 'import pty;pty.spawn("/bin/bash")'` → `Ctrl+Z` → `stty raw -echo; fg` → `export TERM=xterm`. Full method → [[🔧 02_TTY_Upgrade]].

> [!INFO] 🗂️ Navigation
> 🏛️ [[🏛️ HOME]] · [[🦅ICARUS-FIELD-MANUAL-Heavy/README|Field Manual]] · [[🗺️ MASTER-INDEX]]
