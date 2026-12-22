# GraphQL DoS & Batching Attacks
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WEB_HUB]]

***

# 

> [!TLDR] 
> GraphQL's flexibility is a double-edged sword. **DoS attacks** exploit deeply nested, circular relationships (e.g., User → Posts → Author → Posts) to force the server into exponential processing loops. **Batching attacks** abuse the ability to send an array of queries in a single HTTP request, effectively bypassing rate limits and enabling high-speed brute-force attacks.

---

## Mission Control (Core Concepts)

> [!INFO] **The Architecture Flaw**
> Unlike REST, where the server dictates the response size, GraphQL lets the *client* dictate the response size. If the backend lacks protections (like Query Depth Limits or Query Cost Analysis), a tiny, cleverly crafted request can force the server to do massive amounts of work.

---

## Step-by-Step Breakdown: Enumeration & Exploitation

### 1. Identifying DoS Vectors (Circular Relationships)
To execute a DoS attack, you must find a circular relationship in the schema. 
> [!NOTE] **Using GraphQL Voyager**
> Look at your visualized schema. A classic DoS loop looks like this:
> `UserObject` has a `posts` field ➔ `PostObject` has an `author` field ➔ `author` points back to `UserObject`.

### 2. Exploiting DoS via Deep Nesting
Once a loop is identified, you can nest the query infinitely. Each level of nesting multiplies the amount of data the backend must fetch and format.

> [!EXAMPLE] **The Exponential Growth Query**
> Instead of fetching a post and its author, you fetch the post, its author, the author's posts, those posts' authors, and so on.
> ```graphql
> {
>   posts {
>     author {
>       posts {
>         edges {
>           node {
>             author {
>               posts {
>                 # ... repeat this nesting 10, 20, or 50+ times
>                 edges {
>                   node {
>                     author {
>                       username
>                     }
>                   }
>                 }
>               }
>             }
>           }
>         }
>       }
>     }
>   }
> }
> ```
> **Result:** The server's CPU and memory spike as it attempts to resolve the massive tree. In severe cases, this will crash the GraphiQL interface or the backend server entirely (HTTP 500 or Connection Reset).

### 3. Identifying & Exploiting Batching Attacks
Batching allows you to send a JSON *array* of queries instead of a single query object. This is an intended feature, but it destroys traditional per-request rate limiting.

> [!WARNING] **The Rate Limit Bypass**
> If a login endpoint is rate-limited to 5 requests per second, sending 5 separate HTTP requests gets you 5 guesses. Sending **one** HTTP request containing an array of 100 login queries counts as **one** request to the WAF, but yields 100 guesses to the database.

> [!EXAMPLE] **Batched Brute-Force Payload**
> Notice the outer `[` and `]` brackets, turning the payload into a JSON array.
> ```json
> [
>   {
>     "query": "{ login(username: \"admin\", password: \"password1\") { token } }"
>   },
>   {
>     "query": "{ login(username: \"admin\", password: \"password2\") { token } }"
>   },
>   {
>     "query": "{ login(username: \"admin\", password: \"password3\") { token } }"
>   }
>   // ... add hundreds more
> ]
> ```
> **Result:** The server processes all queries sequentially in a single HTTP transaction and returns an array of responses, completely bypassing per-request rate limits.

---

## Security Implications (Why Pentesters Care)

> [!DANGER] **Availability Impact (DoS)**
> On an OSCP or HTB exam, crashing a service might disrupt your own access or the exam environment. Use DoS queries cautiously. The *proof of concept* is often just showing a significantly delayed response time or a minor error, rather than fully crashing the box.

> [!ATTENTION] **Batching is Not Always Enabled**
> Some GraphQL implementations (like newer versions of Apollo Server) disable batching by default to mitigate this exact risk. If you send a JSON array and get a `400 Bad Request` or a parsing error, batching is likely disabled.

---

## OSCP Master Checklist: GraphQL DoS & Batching

> [!CHECK] **Add these to your Web/API Exploitation Checklist:**
> - [ ] **Map Relationships:** Use GraphQL Voyager or introspection to identify circular relationships (e.g., `User` ↔ `Post`).
> - [ ] **Test Query Depth:** Craft a deeply nested query (10+ levels) targeting the circular relationship.
> - [ ] **Monitor Response:** Observe the response time. A massive delay or a `500 Internal Server Error` indicates a lack of Query Depth Limiting (DoS vulnerability).
> - [ ] **Test Batching Support:** Wrap a valid, single GraphQL query in a JSON array `[ { "query": "..." } ]` and send it. 
> - [ ] **Verify Batching Execution:** If the server returns an array of responses `[ { "data": {...} }, { "data": {...} } ]`, batching is enabled.
> - [ ] **Exploit Rate Limits:** If batching is enabled and a login/auth endpoint exists, script a batched brute-force attack to bypass per-request rate limiting.
> - [ ] **Document Safely:** For DoS, document the *potential* for resource exhaustion and provide a moderate-depth query as proof, rather than a server-crashing payload.

> [!SUCCESS] **Pro Tip for Reporting**
> When reporting a Batching vulnerability, explicitly state: *"Batching is an intended GraphQL feature, but its presence on authentication endpoints nullifies the application's per-request rate limiting, enabling high-velocity brute-force attacks."*

> [!DONE] **Lecture Complete**
> You now understand how to weaponize GraphQL's nested querying for DoS attacks and how to leverage JSON array batching to bypass security rate limits, rounding out your core GraphQL exploitation methodology.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WEB_HUB]]  ·  Manual home → [[README]]

