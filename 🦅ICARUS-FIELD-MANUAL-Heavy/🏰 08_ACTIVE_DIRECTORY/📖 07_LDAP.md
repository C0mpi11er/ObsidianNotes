# 07 — LDAP (Domain Context)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR]
> **WHEN:** You hold a domain cred and want to query the directory directly for users, SPNs, ACLs, and juicy attributes.
>
> **FLOW:** BIND → DUMP OBJECTS → FILTER FOR TARGETS → FEED ATTACKS
>
> **PRIMARY CHECKS:** `ldapsearch` · `windapsearch` · `ldapdomaindump` · `bloodhound-python`
>
> **GOAL:** Extract roastable users, descriptions with passwords, and privileged members without touching every host.

> [!INFO]
> Generic LDAP is in [[📖 09_LDAP]]. This is the **domain-credentialed** workflow.

## WHEN
Port **389/636** (LDAP/LDAPS) or **3268/3269** (Global Catalog) on `172.16.5.5`, with `forend:Klmcargo2`.

## CHECK
- `description` / `info` fields holding passwords (classic win)
- `servicePrincipalName` set → Kerberoastable
- `userAccountControl` flag `DONT_REQ_PREAUTH` (bit `4194304`) → AS-REP roastable
- Members of `Domain Admins`, `Enterprise Admins`, `Protected Users`

## COMMAND
```bash
# Full directory dump to HTML/JSON for fast triage
ldapdomaindump -u 'INLANEFREIGHT\forend' -p 'Klmcargo2' 172.16.5.5 -o ldapdump/

# Kerberoastable accounts (SPN set)
ldapsearch -x -H ldap://172.16.5.5 -D 'forend@inlanefreight.local' -w 'Klmcargo2' \
  -b "DC=INLANEFREIGHT,DC=LOCAL" "(&(objectClass=user)(servicePrincipalName=*))" sAMAccountName servicePrincipalName

# AS-REP roastable (no preauth bit)
ldapsearch -x -H ldap://172.16.5.5 -D 'forend@inlanefreight.local' -w 'Klmcargo2' \
  -b "DC=INLANEFREIGHT,DC=LOCAL" "(userAccountControl:1.2.840.113556.1.4.803:=4194304)" sAMAccountName

# Passwords hiding in description fields
ldapsearch -x -H ldap://172.16.5.5 -D 'forend@inlanefreight.local' -w 'Klmcargo2' \
  -b "DC=INLANEFREIGHT,DC=LOCAL" "(objectClass=user)" sAMAccountName description | grep -iE 'descr|pass'
```

## OUTPUT
HTML/JSON of every object plus targeted lists (SPN users, no-preauth users, admins) ready to feed GetUserSPNs / GetNPUsers / BloodHound.

## NEXT
- SPN users → [[🍖 11_Kerberoasting]]
- No-preauth users → [[🍖 10_ASREP_Roasting]]
- Want the attack graph → ingest into [[🩸 12_BloodHound]]

## ALTERNATIVE
```bash
# windapsearch — quick privileged queries
windapsearch -d inlanefreight.local -u forend -p Klmcargo2 --da              # Domain Admins
windapsearch -d inlanefreight.local -u forend -p Klmcargo2 --privileged-users
# GSSAPI/Kerberos bind when simple bind is refused
ldapsearch -Y GSS-SPNEGO -H ldap://ACADEMY-EA-DC01.INLANEFREIGHT.LOCAL ...
```

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

