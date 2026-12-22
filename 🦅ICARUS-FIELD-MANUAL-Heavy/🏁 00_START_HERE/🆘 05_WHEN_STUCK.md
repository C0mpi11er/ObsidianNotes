# 🆘 05_WHEN_STUCK
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ START_HUB]]

> [!TLDR]
> **WHEN:** Progress halts, enumeration yields no results, or exploits fail.
>
> **FLOW:** PAUSE → RE-EVALUATE → RE-ENUMERATE → PIVOT
>
> **PRIMARY CHECKS:** Typos, Service Versions, Hidden Ports, Alternative Vectors
>
> **GOAL:** Break mental fixation and identify missed opportunities without wasting time.

---

## 🎯 OBJECTIVE

Systematically troubleshoot stagnation by verifying basics, re-examining data, and shifting perspective to uncover overlooked attack surfaces.

---

# 🔎 01 — DISCOVERY

## The "Stuck" Checklist

1.  **Basics:** Did I miss a port? Is the service version different than assumed?
2.  **Typos:** Is the URL correct? Are credentials copied exactly?
3.  **Permissions:** Am I trying to access a resource I don't have rights for yet?
4.  **Rabbit Hole:** Am I focusing on a dead end while ignoring obvious paths?

> [!CHECK]  
> **Ask:**
> - Have I verified the service version manually (banner grabbing)?
> - Have I checked for hidden directories/files?
> - Have I tried default credentials?

---

# 🧭 02 — DECISION TREE

```text
                     STUCK
                          │
                          ▼
                 Take a Break?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Reset Mindset   Re-Check Basics
                    │           │
                    ▼           ▼
              Return Fresh   Verify Ports/Services
                    │           │
                    ▼           ▼
              Re-Enumerate   Check for Typos
                    │           │
                    ▼           ▼
              Try Alt Vector  Switch Target
```

---

# 💥 03 — EXECUTION

## Step 1 — The "Fresh Eyes" Protocol

> [!WHEN]  
> Frustration is high; logic is failing.

### ACTION
- **Stop.** Step away for 10-15 minutes.
- **Hydrate.**
- **Return.** Read your notes from the beginning as if you are a new tester.

---

## Step 2 — Re-Enumeration

> [!WHEN]  
> Suspect missed details.

### ACTION
```bash
# Re-scan with different flags
nmap -sC -sV -p- -T4 --script=vuln 172.16.5.25

# Check for hidden web content
ffuf -u http://172.16.5.25/FUZZ -w /usr/share/seclists/Discovery/Web-Content/big.txt

# Check all UDP ports
nmap -sU -p- 172.16.5.25
```

---

## Step 3 — Alternative Vectors

> [!WHEN]  
> Primary exploit failed.

### ACTION
- **Web:** Try IDOR, SSTI, or XXE instead of SQLi.
- **Windows:** Check Registry, Scheduled Tasks, or Unquoted Paths instead of Services.
- **Linux:** Check Capabilities, Cron Jobs, or SUID binaries instead of Sudo.

---

# 🧪 04 — VERIFICATION

After trying a new vector:

```bash
# Did it work?
whoami

# If not, did it give an error message?
# Analyze the error: It often reveals the next step.
```

> [!SUCCESS]  
> A new path is identified, or the old path is confirmed dead (allowing you to move on).

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Don't leave messy test files.

### Action
- Remove failed exploit binaries.
- Clear temporary directories.
- Update notes with "Dead End" status to avoid revisiting.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
UNSTUCKING
│
├── Pause & Reset
├── Verify Basics (Ports/Typos)
├── Re-Enumerate (Deeper)
├── Try Alternate Vector
└── Switch Target if Needed
```

---

# ⚡ 07 — QUICK REFERENCE

|Action|Command/Tool|
|---|---|
|Re-Scan|`nmap -sC -sV -p- 172.16.5.25`|
|Web Deep Dive|`ffuf`/`gobuster` with big wordlists|
|Service Check|`nc -nv 172.16.5.25 <PORT>`|
|Error Analysis|Read stderr/stdout carefully|
|Mental Reset|15-min break|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Risk|Mitigation|
|---|---|
|Fixation|Force a context switch|
|Time Waste|Set a hard limit for re-attempts|
|Missed Details|Use automated tools (PEAS)|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Being stuck is part of the process.** It usually means you need more information, not a better exploit.

> [!TLDR]  
> **1. Pause → 2. Verify Basics → 3. Re-Enum → 4. Pivot → 5. Move On.**

---

This completes the **00_START_HERE** section.

Would you like to proceed to **01_RECON**, starting with **01_Host_Discovery**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ START_HUB]]  ·  Manual home → [[README]]

