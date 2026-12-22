# Injection Attacks in GraphQL (SQLi & XSS)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WEB_HUB]]

***


> [!TLDR] 
> **GraphQL is just a translator, not a security boundary.** If the backend database or HTML renderer is vulnerable to traditional injection attacks (like SQLi or XSS), GraphQL will happily pass your malicious payloads through its arguments. Your goal is to find arguments that take user input, confirm they are mishandled, and exploit them using standard injection techniques adapted for GraphQL's structure.

---

## Mission Control (Core Concepts)

> [!INFO] **The Translation Layer**
> A GraphQL query like `{ user(username: "admin'--") }` is received by the GraphQL engine, which then translates it into a backend SQL query like `SELECT * FROM users WHERE username = 'admin'--'`. If the backend doesn't use parameterized queries, the SQL injection executes exactly as it would in a traditional REST API.

---

## Step-by-Step Breakdown: Enumeration & Exploitation

### 1. Enumerating Injection Points
Not all queries take arguments. You must find the ones that do.
> [!NOTE] **Finding Required Arguments**
> Send a query *without* its expected argument. The backend will throw a helpful error telling you exactly what it needs.
> *Request:* `{ postByAuthor { id title } }`
> *Response Error:* `"postByAuthor" argument "author" of type "String" is required but not provided.`

### 2. Confirming SQL Injection (SQLi)
Once you have an argument (e.g., `username`), test it with standard SQLi probes.
> [!EXAMPLE] **Testing for SQLi**
> - **Comment bypass:** `username: "htb-stdnt --"` (If it returns the user, the query logic was altered).
> - **Breaker payload:** `username: "htb-stdnt'"` (If it returns a raw SQL syntax error, you have confirmed SQLi).

### 3. Exploiting UNION-Based SQLi in GraphQL
To extract data, you must craft a `UNION SELECT` payload. GraphQL imposes two specific constraints you must work around:
1. **Column Count Matching:** The number of columns in your `UNION SELECT` *must* match the number of fields defined in the GraphQL object. If `UserObject` has 6 fields (`uuid`, `id`, `username`, `password`, `role`, `msg`), your payload needs 6 columns.
2. **Single-Row Return:** GraphQL often only renders the *first* row of a database result. 

> [!WARNING] **The `GROUP_CONCAT` Bypass**
> Because GraphQL might only show the first row, a standard `UNION SELECT table_name FROM information_schema.tables` will only reveal *one* table. You must use `GROUP_CONCAT` to smash all results into a single string, which GraphQL will then display in your chosen field.

> [!EXAMPLE] **Advanced SQLi Payload**
> Injecting into the `username` argument to dump all database tables into the `username` response field:
> ```graphql
> {
>   user(username: "x' UNION SELECT 1, 2, GROUP_CONCAT(table_name), 4, 5, 6 FROM information_schema.tables WHERE table_schema=database()-- -") {
>     username
>   }
> }
> ```
> *Result:* `{"data": {"user": {"username": "user,secret,post"}}}`

### 4. Identifying Cross-Site Scripting (XSS)
XSS in GraphQL can happen in two places:
1. **Data Reflection:** The database contains a malicious script, and the GraphQL query returns it unsanitized.
2. **Error Message Reflection:** You send an invalid data type (e.g., a string `<script>alert(1)</script>` to an `Int` argument), and the backend reflects your payload *inside the JSON error message*.

> [!ATTENTION] **JSON Reflection ≠ DOM XSS**
> Just because your payload appears in the Burp Suite JSON response (like an error message) does **not** mean it will execute in the browser. For it to be a true XSS vulnerability, the frontend application must take that JSON error and render it directly into the HTML DOM without encoding. Always verify by triggering the payload via the actual web URL (e.g., `/post?id=<script>alert(1)</script>`). If the page just breaks, it's not an exploitable XSS.

---

## OSCP Master Checklist: GraphQL Injection

> [!CHECK] **Add these to your Web/API Exploitation Checklist:**
> - [ ] **Identify Arguments:** Query endpoints without arguments to force the server to reveal required parameter names and types.
> - [ ] **Test SQLi Probes:** Inject `'`, `"`, and `--` into string arguments. Look for raw SQL syntax errors in the GraphQL response.
> - [ ] **Map Object Fields:** Use introspection (`__type`) to count the exact number of fields in the target object (e.g., `UserObject` has 6 fields).
> - [ ] **Craft UNION Payload:** Ensure your `UNION SELECT` has the exact same number of columns as the GraphQL object fields.
> - [ ] **Use GROUP_CONCAT:** Always wrap your exfiltration target in `GROUP_CONCAT()` to bypass GraphQL's tendency to only return the first row of a result set.
> - [ ] **Test XSS in Errors:** Send type-mismatched payloads (e.g., strings to Int fields) to check if the error message reflects the input.
> - [ ] **Verify DOM Execution:** Do not report XSS based solely on JSON response reflection. Prove it executes in the browser via the frontend application.

> [!SUCCESS] **Pro Tip for Reporting**
> When documenting a GraphQL SQLi in your HTB/OSCP report, explicitly mention how you used introspection to determine the column count and how `GROUP_CONCAT` was required to bypass the single-row return limitation. This demonstrates deep understanding of the GraphQL architecture.

> [!DONE] **Lecture Complete**
> You now know how to bridge traditional injection techniques (SQLi, XSS) with GraphQL's unique structure, specifically leveraging introspection and `GROUP_CONCAT` to maximize data exfiltration.



***

# Automating GraphQL SQL Injection with SQLMap

> [!TLDR] 
> Yes, `sqlmap` can exploit GraphQL SQL injections. The trick is to save the raw HTTP request to a text file and place an asterisk (`*`) inside the GraphQL argument value where you want the injection to occur. `sqlmap` will replace the `*` with its payloads while attempting to keep the surrounding JSON and GraphQL syntax valid.

---

## Step-by-Step: How to Run SQLMap on GraphQL

### 1. Capture and Save the Request
First, use Burp Suite to capture a working GraphQL request that you suspect is vulnerable. Save this entire raw HTTP request to a file (e.g., `req.txt`).

> [!EXAMPLE] **`req.txt` Example**
> Notice the `*` placed right after `htb-stdnt`. This is the **injection marker**. `sqlmap` will replace this `*` with its payloads.
> ```http
> POST /graphql HTTP/1.1
> Host: 154.57.164.67:43652
> Content-Type: application/json
> Content-Length: 60
> Cookie: session=eyJyb2xlIjoidXNlciIsInVzZXIiOiJodGItc3RkbnQifQ...
> 
> {"query": "{ user(username: \"htb-stdnt*\") { username role } }"}
> ```

### 2. Execute SQLMap
Run `sqlmap` against the saved request file. Because GraphQL injections can be finicky, it is often helpful to increase the `--level` and `--risk` to ensure `sqlmap` tries a wider variety of payloads (including time-based and UNION-based).

> [!EXAMPLE] **SQLMap Command**
> ```bash
> sqlmap -r req.txt --level=3 --risk=2 --batch --dbms=MySQL
> ```
> *(Note: Change `--dbms` if you know the backend is PostgreSQL, MSSQL, etc.)*

### 3. Exfiltrating Data (The `sqlmap` Way)
Once `sqlmap` confirms the injection, you can use standard `sqlmap` flags to dump data. `sqlmap` will automatically handle the complex `UNION SELECT` and `GROUP_CONCAT` logic behind the scenes!

> [!EXAMPLE] **Dumping the Database**
> ```bash
> # List databases
> sqlmap -r req.txt --dbs
 
> # List tables in a specific database
> sqlmap -r req.txt -D <database_name> --tables
 
> # Dump a specific table
> sqlmap -r req.txt -D <database_name> -T users --dump
> ```

---

## Common Pitfalls & Solutions

> [!WARNING] **Pitfall 1: Breaking the JSON Syntax**
> If `sqlmap` injects a payload with unescaped double quotes (e.g., `"username": "admin" OR "1"="1"`), it will break the JSON structure, resulting in a `400 Bad Request` before the GraphQL engine even sees it.
> **Solution:** `sqlmap` is generally smart enough to escape payloads in JSON, but if it fails, use the `--prefix` and `--suffix` flags to manually control how the payload is wrapped, or try adding `--skip-urlencode`.

> [!WARNING] **Pitfall 2: GraphQL Error vs. SQL Error**
> `sqlmap` relies on detecting errors or time delays. If the GraphQL engine catches a syntax error and returns a generic `{"errors": [{"message": "Syntax Error"}]}`, `sqlmap` might miss the SQL injection.
> **Solution:** Ensure your base query (with the `*`) is *already valid* and returns a `200 OK`. `sqlmap` will then append its SQLi payload (like `' OR 1=1--`) to that valid base, which is more likely to trigger a backend SQL error or a logical change in the response.

> [!ATTENTION] **Pitfall 3: WAF / Rate Limiting**
> GraphQL endpoints are often protected by WAFs. If `sqlmap` gets blocked, use the `--tamper` flag (e.g., `--tamper=space2comment,between`) and slow down the requests with `--delay=1` or `--random-agent`.

---

## Alternative Tools (When SQLMap Struggles)

While `sqlmap` is the king of SQLi, sometimes its JSON handling can be clunky. If `sqlmap` fails, consider these alternatives:

1. **Inql (Burp Suite Extension):** Excellent for GraphQL enumeration and can generate boilerplate queries, making manual SQLi testing much faster.
2. **GQLSmap / GraphQL-map:** Community-built Python scripts specifically designed to wrap `sqlmap` logic for GraphQL JSON structures, handling the escaping automatically.
3. **Manual Exploitation:** As shown in the lecture, sometimes crafting the `UNION SELECT` with `GROUP_CONCAT` manually is faster and more reliable than fighting `sqlmap`'s JSON escaping.

---

## OSCP Master Checklist: SQLMap + GraphQL

> [!CHECK] **Add these to your Exploitation Checklist:**
> - [ ] **Validate Base Query:** Ensure the GraphQL query works and returns `200 OK` *before* adding the `sqlmap` marker.
> - [ ] **Insert Marker:** Place the `*` inside the target argument's string value in the raw HTTP request (e.g., `"username": "test*"`).
> - [ ] **Save Request:** Save the full raw HTTP request (headers + body) to a `.txt` file.
> - [ ] **Run SQLMap:** Execute `sqlmap -r req.txt --level=3 --risk=2`.
> - [ ] **Monitor for JSON Errors:** If you see constant `400 Bad Request` errors, `sqlmap` is breaking the JSON. Try adjusting `--prefix`/`--suffix` or switch to manual exploitation.
> - [ ] **Escalate:** Once confirmed, use `--dbs`, `--tables`, and `--dump` to extract the data.

> [!DONE] **Pro Tip**
> On the OSCP exam, if you find a GraphQL SQLi, **manual exploitation using `GROUP_CONCAT` is often faster and more reliable** than configuring `sqlmap` to play nicely with JSON. Keep `sqlmap` as a backup for massive data dumps once you've confirmed the injection works manually.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WEB_HUB]]  ·  Manual home → [[README]]

