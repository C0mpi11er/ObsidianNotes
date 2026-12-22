# 02 — Target Tracking
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ START_HUB]]

> [!TLDR]
> **WHEN:** Managing multiple targets during an engagement.
>
> **FLOW:** IDENTIFY → LOG → STATUS UPDATE → PIVOT
>
> **PRIMARY CHECKS:** IP, Hostname, OS, Open Ports, Current Access Level
>
> **GOAL:** Maintain a real-time, centralized view of all assets and their compromise status.

---

## 🎯 OBJECTIVE

Prevent context switching errors and ensure no target is forgotten by maintaining a structured "Target Dashboard" in your notes.

---

# 🔎 01 — DISCOVERY

## The Tracker Structure

Create a master table in your main note or a dedicated `02_Target_Tracking.md`.

| IP Address | Hostname | OS | Key Ports | Status | Notes |
| :--- | :--- | :--- | :--- | :--- | :--- |
| 10.10.10.5 | DC01 | Windows 2019 | 53, 88, 445 | **DOMAIN ADMIN** | DCSync complete |
| 10.10.10.12 | WEB01 | Ubuntu 20.04 | 22, 80, 443 | **ROOT** | Kernel exploit used |
| 10.10.10.15 | DB01 | Windows 2016 | 1433, 445 | **USER** | MSSQL access |

> [!CHECK]  
> **Update immediately when:**
> - A new host is discovered.
> - Access level changes (User → Admin).
> - A critical vulnerability is found.

---

# 🧭 02 — DECISION TREE

```text
                     NEW HOST FOUND
                          │
                          ▼
                 Add to Tracker?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Assign Status   Ignore (Out of Scope)
              (Untested)      │
                    │         ▼
                    ▼     Document Reason
              Enumerate?
                    │
                   YES
                    │
                    ▼
              Update Ports/OS
                    │
                    ▼
              Exploit?
                    │
                   YES
                    │
                    ▼
              Update Status
              (User/Root/Admin)
```

---

# 💥 03 — EXECUTION

## Step 1 — Initial Entry

> [!WHEN]  
> Host discovered via Nmap/Ping.

### ACTION
- Add IP and Hostname to tracker.
- Set Status to `UNTESTED`.
- Link to specific enumeration notes.

---

## Step 2 — Progression Updates

> [!WHEN]  
> Access gained or privilege escalated.

### ACTION
- Change Status to `USER`, `ADMIN`, or `ROOT`.
- Record the method used (e.g., "CVE-2021-1675").
- Note any credentials found for lateral movement.

```markdown
## 10.10.10.12 (WEB01)
- **Status:** ROOT
- **Access Method:** PHP File Upload → Reverse Shell → SUID Binary
- **Creds Found:** `db_admin:Summer2023!` (Used on DB01)
```

---

## Step 3 — Pivoting Links

> [!WHEN]  
> A target provides access to a new network segment.

### ACTION
- Mark the host as a `PIVOT POINT`.
- List newly discovered subnets.
- Update scanning strategy to route through this host.

---

# 🧪 04 — VERIFICATION

Before moving to a new target:

```bash
# Verify current tracker state
cat ~/CPTS/Notes/02_Target_Tracking.md

# Ensure all "In Progress" targets have active notes
ls ~/CPTS/Notes/Targets/
```

> [!SUCCESS]  
> Every live IP has a corresponding entry and status.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Keep the tracker concise. Move detailed logs to individual target files.

### Maintenance
- Archive completed targets if the list grows too long.
- Remove out-of-scope IPs to avoid confusion.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
TARGET TRACKING
│
├── New Host → Add to Table
├── Enum → Update Ports/OS
├── Exploit → Update Status (User)
├── Privesc → Update Status (Root/Admin)
└── Pivot → Mark as Gateway
```

---

# ⚡ 07 — QUICK REFERENCE

|Status|Meaning|
|---|---|
|`UNTESTED`|Host found, no enum yet|
|`ENUMERATING`|Ports/Services identified|
|`USER`|Low-privilege shell obtained|
|`ADMIN/ROOT`|High-privilege access obtained|
|`PIVOT`|Can reach new networks from here|
|`COMPLETE`|All flags/proofs collected|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Risk|Mitigation|
|---|---|
|Losing Track|Use a central markdown table|
|Context Switching|Link tracker to detailed notes|
|Missed Hosts|Cross-reference with Nmap output|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Your memory is fallible under pressure.** The tracker is your single source of truth.

> [!TLDR]  
> **1. Log IP → 2. Update Status → 3. Link Notes → 4. Review Regularly.**

---

Next: **03_Time_Management**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ START_HUB]]  ·  Manual home → [[README]]

