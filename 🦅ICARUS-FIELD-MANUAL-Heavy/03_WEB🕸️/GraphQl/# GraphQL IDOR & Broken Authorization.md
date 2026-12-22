# # GraphQL IDOR & Broken Authorization
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WEB_HUB]]

***

# GraphQL IDOR & Broken Authorization

> [!TLDR] 
> **IDOR (Insecure Direct Object Reference)** in GraphQL occurs when the API allows a user to request data belonging to another user by simply changing an argument (like `username` or `id`), without the backend verifying if the requester's session token actually has permission to view that specific data. Because GraphQL lets clients request *any* field, finding an IDOR often means you can dump highly sensitive data (like password hashes) in a single request.

---

## Mission Control (Core Concepts)

> [!INFO] **The GraphQL Authorization Gap**
> In traditional REST, you might have `/api/users/1` and `/api/users/2`. In GraphQL, you have one endpoint, and the query dictates the target: `user(username: "htb-stdnt")`. 
> Developers often build the frontend to only query the logged-in user's data, but **forget to add backend logic** to enforce that the session cookie matches the requested username. GraphQL doesn't magically fix authorization; it just changes how the request is formatted.

---

## Step-by-Step Breakdown: Identification & Exploitation

### 1. Identifying the Attack Vector
First, observe how the application normally fetches your own data. Look for queries that take an identifier (like `username` or `id`) as an argument.

> [!EXAMPLE] **Normal Legitimate Query**
> The frontend queries your own profile.
> ```graphql
> {
>   user(username: "htb-stdnt") {
>     id
>     username
>     msg
>     role
>   }
> }
> ```

### 2. Testing for Broken Authorization (The IDOR Check)
Modify the argument to target a different, known user (e.g., `test`). 

> [!WARNING] **JSON Escaping Reminder**
> When sending this via Burp Suite or `curl`, remember that the entire GraphQL query is a JSON string. You must escape inner double quotes: `\"test\"`.
> ```json
> {"query": "{ user(username: \"test\") { id username msg role } }"}
> ```
> **Success Indicator:** If the server responds with `HTTP 200 OK` and returns the data for "test", you have confirmed an IDOR vulnerability. The backend blindly trusted the input.

### 3. Exploiting for Maximum Impact
Now that you can access other users' records, you need to know *what* sensitive data you can pull from them. This is where Introspection becomes your best friend.

> [!EXAMPLE] **Step A: Enumerate the Target Type**
> Query the schema to find all fields available on the `UserObject`.
> ```graphql
> {
>   __type(name: "UserObject") {
>     name
>     fields {
>       name
>       type { name kind }
>     }
>   }
> }
> ```
> **Result:** The response reveals hidden fields like `password`, `email`, or `api_token` that the normal frontend query didn't ask for.

> [!EXAMPLE] **Step B: Craft the Exploit Query**
> Combine the IDOR argument with the newly discovered sensitive field.
> ```graphql
> {
>   user(username: "test") {
>     username
>     password
>   }
> }
> ```
> **Result:** The server returns the target user's password hash, successfully escalating the impact of the IDOR from minor information disclosure to full account compromise (via hash cracking or reuse).

---

## Security Implications (Why Pentesters Care)

> [!ATTENTION] **The "Client-Side Trust" Fallacy**
> Just because the web application's frontend *only* displays your own data does not mean the backend enforces it. Attackers bypass the frontend entirely. Always test the raw API endpoint directly.

> [!DANGER] **Mass Assignment / Bulk Extraction Risk**
> If an IDOR exists on a query that returns a *list* of objects (e.g., `users { username password }` without any filtering argument), it's not just an IDOR; it's a full database dump vulnerability. Always check if the query can be run without arguments to retrieve *all* records.

---

## OSCP Master Checklist: GraphQL IDOR Exploitation

> [!CHECK] **Add these to your Web/API Exploitation Checklist:**
> - [ ] **Map Normal Behavior:** Identify queries in proxy history that fetch user-specific data using an argument (e.g., `id`, `username`, `email`).
> - [ ] **Perform the Swap:** Change the argument value to a different known user (e.g., `admin`, `test`, `user2`).
> - [ ] **Verify Authorization Bypass:** Confirm the response contains the *other* user's data with a `200 OK` status.
> - [ ] **Introspect the Type:** Use `__type(name: "UserObject")` (or the relevant object name) to list all available fields.
> - [ ] **Escalate the Payload:** Add sensitive fields (`password`, `token`, `secret`) to your IDOR query.
> - [ ] **Test Bulk Extraction:** Remove the argument entirely (e.g., `{ users { username password } }`) to check if you can dump the entire table at once.
> - [ ] **Document Proof:** Capture the request and the response showing the unauthorized data access for your report.

> [!DONE] **Lecture Complete**
> You now understand how to identify IDORs in GraphQL, leverage introspection to find hidden sensitive fields, and craft exploit queries to extract unauthorized data, directly mapping to real-world HTB and OSCP scenarios.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WEB_HUB]]  ·  Manual home → [[README]]

