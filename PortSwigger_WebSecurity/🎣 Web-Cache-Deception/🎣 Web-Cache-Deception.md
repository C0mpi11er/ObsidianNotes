# 🎣 Web Cache Deception
> 🏛️ [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]

> [!TLDR]
> **WHEN:** A cache stores responses by file extension/path rules, and you can trick it into caching a **victim's private, dynamic page** as if it were a static file.
>
> **FLOW:** FIND PRIVATE PAGE → APPEND FAKE STATIC PATH/EXT → LURE VICTIM → READ THEIR CACHED PAGE
>
> **PRIMARY CHECKS:** `/account/profile/nonexistent.css` style suffixes · cache `hit` on dynamic content
>
> **GOAL:** Read another user's sensitive data from the shared cache (the opposite of poisoning).

---

## 🎯 OBJECTIVE

Caches often cache "static-looking" URLs (`.css`, `.js`, `.jpg`). If the origin **ignores a trailing path/extension** and still serves the user's private page, but the cache **sees the extension and caches it**, then a victim visiting your crafted URL caches *their own* sensitive page — which you then fetch. Deception **steals** data; poisoning **injects** it.

---

# 🔎 01 — METHODOLOGY

> [!CHECK]
> 1. Find an authenticated, user-specific page (`/my-account`, `/profile`).
> 2. Append a static-looking suffix and confirm the origin **still returns the private page** (ignores the extra path).
> 3. Confirm the cache **stores** it (`X-Cache: hit` on a second request, `Cache-Control` not no-store).
> 4. The delimiter that makes origin-vs-cache disagree is the key (`/`, `;`, `%2f`, `.`).

---

# 💥 02 — EXPLOITATION

## Path-confusion variants
```text
https://target/my-account/nonexistent.css
https://target/my-account%2fnonexistent.css
https://target/my-account;nonexistent.css           # path parameter
https://target/my-account%00nonexistent.css         # null
https://target/my-account/..%2fnonexistent.js
```

## The attack
> [!WHEN]
> Origin serves `/my-account` content for `/my-account/x.css`, and the CDN caches `*.css`.
```text
1. Send the victim: https://target/my-account/attacker.css
2. Victim (logged in) loads it → their private account page is cached under that URL
3. Attacker requests the SAME url (unauthenticated) → served the victim's cached page
```

---

# 🧪 03 — VERIFICATION

> [!SUCCESS]
> You (in a clean/no-session browser) request the crafted URL and receive the **victim's** private content, with `X-Cache: hit`. Confirm the data is the victim's, not a generic page.

---

# 🛡️ 04 — DEFENSE

| Control | Why |
|---|---|
| Cache by content-type, not just extension | Don't cache `text/html` as if static |
| Origin rejects mismatched paths | Return 404 for `/my-account/x.css`, don't serve the page |
| `Cache-Control: no-store` on private pages | Never cache authenticated content |
| Consistent path parsing (origin = cache) | Remove the disagreement that enables it |

---

# ⚡ 05 — QUICK REFERENCE

| Step | Action |
|---|---|
| Target | an authenticated, personal page |
| Suffix | `/x.css`, `;x.css`, `%2fx.css`, `..%2fx.js` |
| Origin check | still returns private page? |
| Cache check | `X-Cache: hit`, cacheable |
| Steal | fetch same URL unauthenticated |

---

# 🧠 06 — MUST REMEMBER

> [!ABSTRACT]
> **Deception reads, poisoning writes.** You exploit a disagreement: the origin ignores the fake `.css` suffix and serves the private page, while the cache sees `.css` and stores it. Lure the victim to the crafted URL, then read their cached page. Confirm with a **session-less** request returning the victim's data and `X-Cache: hit`.

---

# 🧰 OPERATOR ARSENAL

### Path-confusion suffix bank
```text
/my-account/x.css      /my-account/x.js       /my-account/x.ico
/my-account%2fx.css    /my-account%00x.css    /my-account;x.css
/my-account/..%2fx.js  /my-account/%2e%2e/x.css
/api/me/nonexistent.css
```
### Test loop
```text
1. Request /my-account/x.css as the VICTIM session → still private page? (origin ignores suffix)
2. Second request (clean session) same URL → X-Cache: hit + victim's data = win.
```

# ✅ ENGAGEMENT CHECKLIST
> [!CHECK]
> - [ ] Picked an authenticated, user-specific page
> - [ ] Found a suffix the origin ignores but the cache stores
> - [ ] Confirmed the private page is cached (`X-Cache: hit`)
> - [ ] Retrieved the VICTIM's data from a session-less request

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]
