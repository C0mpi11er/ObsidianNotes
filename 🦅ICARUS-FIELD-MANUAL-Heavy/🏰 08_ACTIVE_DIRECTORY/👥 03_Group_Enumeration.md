# 03 — Group Enumeration
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR]
> **WHEN:** You hold a domain cred and need to find which groups grant power and who's in them.
>
> **FLOW:** LIST GROUPS → READ PRIVILEGED MEMBERS → RECURSE NESTING → PICK TARGETS
>
> **PRIMARY CHECKS:** `Get-DomainGroup` · `net group /domain` · `nxc --groups`
>
> **GOAL:** Find the shortest membership path to Domain Admin and spot non-default privileged groups.

## WHEN
Any authenticated foothold (`forend:Klmcargo2`), before or alongside [[🩸 12_BloodHound]].

## CHECK
- Members of `Domain Admins`, `Enterprise Admins`, `Administrators`, `Backup Operators`, `Server Operators`, `Account Operators`, `DnsAdmins`
- **Nested** groups (a group inside a privileged group)
- Non-default groups whose names hint at access (`Help Desk`, `SQL Admins`, `Tier 1 Admins`)

## COMMAND
```powershell
# PowerView (on a domain host)
Get-DomainGroup | select samaccountname
Get-DomainGroupMember -Identity "Domain Admins" -Recurse
Get-DomainGroup -AdminCount | select samaccountname      # AdminSDHolder-protected groups

# Native (no tooling / OpSec-friendly)
net group /domain
net group "Domain Admins" /domain
```
```bash
# From Linux
nxc smb 172.16.5.5 -u forend -p Klmcargo2 --groups
pywerview get-netgroupmember -u forend -p Klmcargo2 -d inlanefreight.local --groupname "Domain Admins"
```

## OUTPUT
A membership map. `-Recurse` matters — a user can be effectively DA through two layers of nesting that flat `net group` output hides.

## NEXT
- Your user (or a reachable one) sits in a privileged group → plan the hop → [[🍘 CrackMapExec-Flow]]
- Want it visual → [[🩸 12_BloodHound]] → "Shortest Paths to Domain Admins"

## ALTERNATIVE
> [!TIP]
> `AdminCount=1` flags accounts/groups that are (or recently were) privileged — a fast way to spot high-value targets even after membership was cleaned up.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

