# 📸 04_Evidence_Collection
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ START_HUB]]

> [!TLDR]
> **WHEN:** Gaining access, escalating privileges, or finding flags.
>
> **FLOW:** CAPTURE → SCREENSHOT → LOG COMMAND → VERIFY FORMAT
>
> **PRIMARY CHECKS:** `whoami`, `ipconfig`/`ifconfig`, Flag Content, Timestamps
>
> **GOAL:** Irrefutable proof of compromise that meets OffSec reporting standards.

---

## 🎯 OBJECTIVE

Collect high-quality, verifiable evidence for every successful step to ensure full points during the grading process. Missing or unclear evidence is the most common reason for point deduction.

---

# 🔎 01 — DISCOVERY

## Required Evidence Types

1.  **Shell Access:** Screenshot showing `whoami` and `hostname`.
2.  **Privilege Escalation:** Screenshot showing transition from User to Root/Admin.
3.  **Flags:** The exact content of the flag file (user.txt/root.txt).
4.  **Network Context:** IP configuration of the compromised host.

> [!CHECK]  
> **Verify:**
> - Is the username clearly visible?
> - Is the hostname/IP visible?
> - Is the flag content complete (no truncation)?
> - Is the timestamp visible in the terminal?

---

# 🧭 02 — DECISION TREE

```text
                     ACCESS GAINED
                          │
                          ▼
                 Take Screenshot?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Verify Content   STOP & RETRY
              (Whoami/Flag)    │
                    │         ▼
                    ▼     Clear Screen
              Log Command     Retake Shot
              in Notes
                    │
                    ▼
              Store in Evidence/
                    │
                    ▼
              Next Step
```

---

# 💥 03 — EXECUTION

## Step 1 — Shell Proof

> [!WHEN]  
> Immediately after getting a reverse shell.

### ACTION
```bash
# Linux
whoami; hostname; ip a

# Windows
whoami /all; hostname; ipconfig
```
**Screenshot:** Capture the entire terminal window showing the command and output.

---

## Step 2 — Flag Collection

> [!WHEN]  
> After finding `user.txt` or `root.txt`.

### ACTION
```bash
# Linux
cat /home/user/user.txt
cat /root/root.txt

# Windows
type C:\Users\Administrator\Desktop\root.txt
```
**Screenshot:** Ensure the full flag string is visible. Do not crop.

---

## Step 3 -- Command Logging

> [!WHEN]  
> Every significant action.

### ACTION
- Use `script` to log all terminal output.
- Manually copy-paste critical commands into your notes.

```bash
# Example Note Entry
## 10.10.10.5 - DC01
- **Command:** `impacket-secretsdump DOMAIN/admin@10.10.10.5`
- **Result:** Dumped NTDS.dit, found Admin hash.
- **Evidence:** `evidence/dc01_dump.png`
```

---

# 🧪 04 — VERIFICATION

Before closing a target:

```bash
# Check evidence folder
ls -l ~/CPTS/Evidence/

# Verify screenshot readability
open ~/CPTS/Evidence/latest_screenshot.png
```

> [!SUCCESS]  
> Every flag has a corresponding screenshot and log entry.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Organize evidence as you go. Do not wait until the end.

### Structure
```text
~/CPTS/Evidence/
├── DC01/
│   ├── shell_user.png
│   ├── shell_root.png
│   └── flag_root.txt
├── WEB01/
│   └── ...
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
EVIDENCE
│
├── Shell → Whoami + Hostname
├── Privesc → Before/After Whoami
├── Flag → Cat/Type + Screenshot
└── Log → Command + Output
```

---

# ⚡ 07 — QUICK REFERENCE

|Proof Type|Command|
|---|---|
|Linux Identity|`whoami; id; hostname`|
|Windows Identity|`whoami /all; hostname`|
|Linux Network|`ip a`|
|Windows Network|`ipconfig /all`|
|Read Flag (Lin)|`cat /root/root.txt`|
|Read Flag (Win)|`type C:\Users\Admin\Desktop\root.txt`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Risk|Mitigation|
|---|---|
|Blurry Screenshots|Use high-res terminal font|
|Missing Context|Always show hostname/IP|
|Lost Files|Backup evidence folder hourly|
|Truncated Flags|Scroll terminal to show full string|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **No evidence = No points.** Graders cannot guess what you did.

> [!TLDR]  
> **1. Get Shell → 2. Screenshot Whoami → 3. Get Flag → 4. Screenshot Flag → 5. Log It.**

---

Next: **05_WHEN_STUCK**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ START_HUB]]  ·  Manual home → [[README]]

