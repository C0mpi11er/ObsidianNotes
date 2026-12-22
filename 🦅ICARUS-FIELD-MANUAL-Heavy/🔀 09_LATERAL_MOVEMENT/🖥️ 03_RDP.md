# 03 — RDP
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ LATERAL_HUB]]

> [!TLDR]
> **WHEN:** You have valid creds for a host with RDP (3389) and want an interactive desktop, clipboard, and file transfer via a mapped drive.
>
> **FLOW:** CONFIRM RDP ACCESS → CONNECT (xfreerdp/rdesktop) → MAP DRIVE FOR TRANSFER
>
> **PRIMARY CHECKS:** `nxc rdp 172.16.5.25 -u .. -p ..` → access · port 3389 open
>
> **GOAL:** Get a GUI session and a built-in file-transfer channel onto the target.

## WHEN
Port **3389** open and your user is allowed RDP (member of `Remote Desktop Users` or admin). Confirm:
```bash
nxc rdp 172.16.5.25 -u forend -p Klmcargo2      # or -H 2b576acbe6bcfda7294d6bd18041b8fe for Restricted Admin PtH
```

## CHECK
- Is NLA required? (hash-only PtH needs "Restricted Admin mode" enabled on target)
- Mapping `/tmp` as a drive gives you instant file transfer both ways.

## COMMAND
```bash
# xfreerdp3 — clipboard + mapped drive + sizing (preferred)
xfreerdp3 /u:forend /p:'Klmcargo2' /v:172.16.5.25 /cert:ignore +clipboard \
  /drive:share,/tmp /w:1920 /h:1080 /smart-sizing /floatbar

# Pass-the-Hash (Restricted Admin mode)
xfreerdp3 /u:forend /pth:2b576acbe6bcfda7294d6bd18041b8fe /v:172.16.5.25 /cert:ignore
```

## OUTPUT
A full interactive desktop. The mapped drive appears under `\\tsclient\share` on the target.

## NEXT
- On the box → run [[🔝WinPeas_Flow]] / [[🪟 06_Windows_Credentials]]
- Transfer tools via the mapped drive → [[🔄 _FT_Flow00]]

## ALTERNATIVE
```bash
# rdesktop (older client, simple disk redirection)
rdesktop -u forend -p 'Klmcargo2' -g 1280x720 -r disk:share=/tmp 172.16.5.25
```
> [!WARNING]
> Interactive RDP logons are high-visibility (Event ID 4624 type 10) and can disconnect a logged-in user. Prefer a shell-based exec unless you specifically need the GUI.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ LATERAL_HUB]]  ·  Manual home → [[README]]

