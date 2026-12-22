# 06 — RPC (Domain Context)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR]
> **WHEN:** You want users, groups, and password policy from a DC via MS-RPC, often even with a null/guest bind.
>
> **FLOW:** BIND → ENUMDOMUSERS → QUERYUSER → RID CYCLE → POLICY
>
> **PRIMARY CHECKS:** `rpcclient -U "" -N` · `enumdomusers` · `querydispinfo` · `getdompwinfo`
>
> **GOAL:** Build a user list and read lockout policy — ideally with no credentials.

> [!INFO]
> Generic RPC is in [[📞 08_RPC]]. This is the **domain** angle.

## WHEN
Port **135** and/or **445** on `172.16.5.5`; null session or any cred (`forend:Klmcargo2`).

## CHECK
- Does `rpcclient -U "" -N 172.16.5.5` bind (null session)?
- Can you list users (`enumdomusers`) and groups (`enumdomgroups`)?
- Lockout threshold (`getdompwinfo`)?

## COMMAND
```bash
# Null-session bind
rpcclient -U "" -N 172.16.5.5
```
```text
# ...then inside rpcclient:
enumdomusers            # all users (name + RID)
enumdomgroups           # all groups
querydispinfo           # users WITH descriptions (passwords hide here)
getdompwinfo            # password / lockout policy
queryuser 0x457         # detail on one RID
lookupnames administrator   # name -> SID
```
```bash
# RID cycling when enumdomusers is blocked
for i in $(seq 500 1200); do \
  rpcclient -U "" -N 172.16.5.5 -c "queryuser $i" 2>/dev/null | grep "User Name"; done

# Authenticated, scripted alternatives
nxc smb 172.16.5.5 -u forend -p Klmcargo2 --rid-brute
impacket-samrdump INLANEFREIGHT.LOCAL/forend:Klmcargo2@172.16.5.5
```

## OUTPUT
Domain user/group lists (with RIDs) and the password policy — exactly what [[👥 02_User_Enumeration]] and [[💦 09_Password_Spraying]] consume.

## NEXT
- User list ready → [[💦 09_Password_Spraying]]
- Descriptions had creds → validate → [[🍘 CrackMapExec-Flow]]

## ALTERNATIVE
> [!TIP]
> If null sessions are disabled, modern DCs still usually allow an authenticated low-priv bind — swap `-U "" -N` for `-U 'INLANEFREIGHT/forend%Klmcargo2'`.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

