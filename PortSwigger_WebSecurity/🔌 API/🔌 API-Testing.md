# 🔌 API Testing (REST)
> 🏛️ [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]

> [!TLDR]
> **WHEN:** The app exposes a REST/JSON API — the richest modern attack surface, often less hardened than the UI.
>
> **FLOW:** DISCOVER ENDPOINTS → MAP METHODS/PARAMS → TEST AUTHZ (BOLA/BFLA) → MASS ASSIGNMENT → INJECT
>
> **PRIMARY CHECKS:** object-ID swaps (BOLA) · method tampering · hidden/extra JSON fields · version/docs leaks
>
> **GOAL:** Unauthorized data/actions via the OWASP API Top 10 — especially broken object/function authorization.

---

## 🎯 OBJECTIVE

APIs expose structured CRUD over objects, and their #1 weakness is **authorization**: they check *who you are* but not *whether this object/function is yours* (BOLA/BFLA). Add **mass assignment**, excessive data exposure, and the classic injections flowing through JSON, and APIs become the highest-yield target.

---

# 🔎 01 — DISCOVERY & MAPPING

> [!CHECK]
> Find and map before attacking:
> ```text
> /api  /api/v1  /api/v2   /swagger.json  /openapi.json  /graphql  /actuator
> ```
> - Pull endpoints/params from the JS, mobile app, or Swagger/OpenAPI docs.
> - For each endpoint, enumerate methods: `GET POST PUT PATCH DELETE OPTIONS`.
> - Note object identifiers in paths/bodies — those are your BOLA targets.

---

# 💥 02 — EXPLOITATION (OWASP API Top 10)

## BOLA / IDOR (API1 — the big one)
```http
GET /api/v1/users/1001/orders        → change to 1002, 1003...
PUT /api/v1/accounts/{uuid}           → swap another user's UUID
```

## Broken Function-Level Authz (API5)
```http
# admin function reachable as a normal user
DELETE /api/v1/users/5
POST   /api/v1/admin/promote {"user":"me"}
# method tampering: GET blocked, try POST/PUT; or add X-HTTP-Method-Override
```

## Mass assignment (API6)
> [!WHEN]
> The API binds JSON straight to a model — send fields you shouldn't control.
```json
PATCH /api/v1/users/me
{"email":"me@x.com","role":"admin","isVerified":true,"balance":99999}
```

## Excessive data exposure (API3)
```text
A /me response returns passwordHash, other users' PII, internal flags —
the UI hides them but the API sends everything. Read the raw JSON.
```

## Injection & more
```text
- SQLi/NoSQLi/cmdi through JSON values and query params
- Content-Type swap (json ↔ xml ↔ form) to dodge validation / reach XXE
- Missing rate limits (API4) → brute force / enumeration
- JWT/OAuth flaws on the API's auth (see those notes)
```

---

# 🧪 03 — VERIFICATION

> [!SUCCESS]
> You read/modify another user's object (BOLA), invoke an admin function as a normal user (BFLA), set a privileged field via mass assignment, or the API returns data the UI never shows. Prove cross-account with two tokens.

---

# 🛡️ 04 — DEFENSE

| Control | Why |
|---|---|
| Object-level authz everywhere | Verify the caller owns each referenced object |
| Function-level authz | Enforce roles per endpoint + method |
| Explicit field allowlists | Bind only intended fields (kills mass assignment) |
| Return minimal data | Don't over-serialize models |
| Rate limiting + schema validation | Throttle; reject unexpected input |

---

# ⚡ 05 — QUICK REFERENCE

| OWASP | Test |
|---|---|
| API1 BOLA | swap object IDs/UUIDs |
| API5 BFLA | admin endpoints + method tamper |
| API6 Mass assign | add `role`/`isAdmin`/`balance` to JSON |
| API3 Exposure | read raw JSON for hidden fields |
| Recon | `/swagger.json`, JS, `/api/vN` |

---

# 🧠 06 — MUST REMEMBER

> [!ABSTRACT]
> **APIs break on authorization first.** The signature move is **BOLA**: change an object ID and see someone else's data — test it on *every* endpoint that references an object. Then mass assignment (send `role`/`isAdmin` and see if it sticks), function-level gaps (admin routes as a user), and over-exposed JSON. The UI's restrictions mean nothing; talk to the API directly.

---

# 🧰 OPERATOR ARSENAL

### Discover + map
```bash
# endpoints from docs / JS
curl -s https://target/swagger.json | jq '.paths|keys'
ffuf -w api-wordlist.txt -u https://target/api/v1/FUZZ
# methods per endpoint
ffuf -w methods.txt:M -u https://target/api/v1/users/1 -X M
```
### BOLA / mass-assignment (Autorize for authz diffing)
```http
GET /api/v1/users/1001/orders         → iterate 1002,1003 with LOW-priv token
PATCH /api/v1/users/me  {"role":"admin","isVerified":true,"balance":99999}
# method/override tricks
X-HTTP-Method-Override: DELETE        _method=PUT
# content-type swap to dodge validation / reach XXE
Content-Type: application/xml
```

# ✅ ENGAGEMENT CHECKLIST
> [!CHECK]
> - [ ] Enumerated endpoints (swagger/JS/mobile) + methods per endpoint
> - [ ] BOLA: swapped object IDs with a low-priv token on EVERY endpoint
> - [ ] BFLA: admin functions + method tampering as normal user
> - [ ] Mass assignment: injected role/isAdmin/balance fields
> - [ ] Excessive exposure: read raw JSON for hidden fields; checked rate limits

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]
