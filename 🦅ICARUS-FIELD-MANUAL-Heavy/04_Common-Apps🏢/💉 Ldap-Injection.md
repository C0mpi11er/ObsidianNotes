# LDAP Injection — Quick Field Guide
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ APPS_HUB]]

> [!TLDR]  
> **FLOW:** Identify LDAP input → Test filter manipulation → Verify unauthorized results or authentication bypass.
> 
> **KEY:** `*` `(` `)` `&` `|` `!` `\`
> 
> **RULE:** Wildcard matching ≠ authentication bypass.

## 01 — DISCOVERY

```
nmap -Pn -sV -p 389,636,3268,3269 172.16.5.25
```

Look for LDAP-backed login, user search, password reset, or account lookup features.

> [!CHECK]
> 
> - Establish baseline with valid-looking and nonexistent inputs.
>     
> - Record status code, response, redirects, and session changes.
>     
> - Confirm LDAP is actually involved; an open port alone proves nothing.
>     

## 02 — TEST FILTER MANIPULATION

|Test input|Purpose|
|---|---|
|`*`|Test wildcard handling|
|`admin*`|Test prefix matching|
|`(` or `)`|Test filter syntax handling|
|`&` `\|` `!`|Test logical operator handling|
|`\`|Test escaping behavior|

Example vulnerable filter:

```
(&(objectClass=person)(uid=USER_INPUT))
```

If input is concatenated directly, unescaped filter syntax may change the query's meaning.

> [!WARNING]  
> Characters being accepted, a changed error, or wildcard results alone do **not** prove injection. Confirm that user input changes filter logic.

## 03 — FOLLOW THE IMPACT

```
Input changes filter?
├── NO  → Check escaping, encoding and input context
└── YES → Identify the affected query
          ├── Search → Verify unauthorized entries/attributes
          ├── Login  → Verify session and authenticated identity
          └── Blind  → Compare reliable true/false responses
```

> [!DANGER]  
> A successful LDAP search does not necessarily authenticate a user. Applications may perform a separate LDAP bind, password check, or authorization check.

## 04 — LDAP ENUMERATION

```
# Discover Root DSE metadata
ldapsearch -x -H ldap://<LDAP_HOST> \
  -s base -b "" "(objectClass=*)" namingContexts

# Search with authorized credentials
ldapsearch -x -H ldap://<LDAP_HOST> \
  -D '<BIND_DN>' -W \
  -b '<BASE_DN>' '(uid=<TEST_USER>)' uid cn mail
```

`ldapsearch` queries the directory; it does not automatically detect injection in a web application.

## 05 — VERIFICATION

> [!SUCCESS]  
> Confirm at least one concrete impact:
> 
> - Unauthorized directory entries or attributes returned.
>     
> - An unintended identity selected by the application.
>     
> - A session established without the required authentication.
>     
> - Sensitive information inferred through a reliable blind response.
>     

Document the input, baseline, changed behavior, and evidence.

## 06 — QUICK REFERENCE

|Item|Meaning|
|---|---|
|`389` / `636`|LDAP / LDAPS|
|`3268` / `3269`|AD Global Catalog / TLS|
|`&` / `\|` / `!`|AND / OR / NOT|
|`*`|Wildcard in applicable filter values|
|Root cause|Unsafe LDAP filter construction|
|Fix|Correct filter-value escaping and safe query construction|

> [!ABSTRACT]  
> **Exam sequence:** Discover → Baseline → Test metacharacters → Confirm filter manipulation → Verify impact. Do not confuse LDAP injection with a proven authentication bypass.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ APPS_HUB]]  ·  Manual home → [[README]]

