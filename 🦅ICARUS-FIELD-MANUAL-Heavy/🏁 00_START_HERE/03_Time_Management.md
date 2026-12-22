# 03 — Time Management
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ START_HUB]]

> [!TLDR]
> **WHEN:** Managing the limited exam window (48 hours).
>
> **FLOW:** PRIORITIZE → TIMEBOX → DOCUMENT → MOVE ON
>
> **PRIMARY CHECKS:** Clock, Progress, Energy Levels
>
> **GOAL:** Maximize points per hour by avoiding rabbit holes and ensuring rest.

---

## 🎯 OBJECTIVE

Prevent burnout and "rabbit hole" fixation by enforcing strict time limits on enumeration and exploitation attempts, ensuring steady progress across all targets.

---

# 🔎 01 — DISCOVERY

## The 48-Hour Breakdown

| Phase | Duration | Focus |
| :--- | :--- | :--- |
| **Start** | Hours 0-2 | Recon, Setup, Easy Wins |
| **Mid** | Hours 2-24 | Core Exploitation, Privesc |
| **Deep** | Hours 24-40 | AD, Complex Chains, Pivoting |
| **End** | Hours 40-48 | Cleanup, Reporting, Final Checks |

> [!CHECK]  
> **Ask every 2 hours:**
> - Am I making progress?
> - Is this target worth more time?
> - Have I documented what I've done so far?

---

# 🧭 02 — DECISION TREE

```text
                     STUCK ON TARGET?
                          │
                          ▼
                 Timebox Expired?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Document &      Try One More
              Move On         Vector
                    │           │
                    ▼           ▼
              Switch Target   Success?
                    │           │
                    ▼           ▼
              Fresh Eyes      YES → Continue
                    │           NO
                    ▼           ▼
              Return Later    Document & Move On
```

---

# 💥 03 — EXECUTION

## Strategy 1 — The "Low-Hanging Fruit" First

> [!WHEN]  
> First 4 hours of the exam.

### ACTION
- Scan all targets.
- Identify easiest exploits (default creds, simple web vulns).
- Secure initial footholds on multiple machines to build momentum.

---

## Strategy 2 — The 45-Minute Rule

> [!WHEN]  
> Stuck on a specific enumeration or exploit step.

### ACTION
- Set a timer for 45 minutes.
- If no breakthrough, **stop**.
- Document current findings.
- Move to a different target or take a break.

---

## Strategy 3 — Mandatory Rest

> [!WHEN]  
> Every 6-8 hours.

### ACTION
- Step away from the screen for 30-60 minutes.
- Sleep for at least 6 hours in the 48-hour window.
- **Fatigue leads to mistakes and missed details.**

---

# 🧪 04 — VERIFICATION

Check your progress against the clock:

```bash
# Check current time
date

# Review completed targets
grep "COMPLETE" ~/CPTS/Notes/02_Target_Tracking.md
```

> [!SUCCESS]  
> You have secured at least one foothold and are actively working on a second.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Don't leave half-finished notes.

### Action
- Even if moving on, write a "Current Status" summary in the target note.
- Example: *"Tried SQLi on login page, failed. Next: Check for IDOR."*

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
TIME MANAGEMENT
│
├── Prioritize Easy Targets
├── Timebox Hard Problems (45m)
├── Document Before Switching
├── Rest to Reset Focus
└── Leave Buffer for Reporting
```

---

# ⚡ 07 — QUICK REFERENCE

|Rule|Action|
|---|---|
|45-Min Rule|Stuck? Stop and switch.|
|Low-Hanging Fruit|Do easy targets first.|
|Mandatory Rest|Sleep 6+ hours.|
|Documentation|Log before leaving a target.|
|Final Hour|Stop hacking, start writing.|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Risk|Mitigation|
|---|---|
|Burnout|Scheduled breaks/sleep|
|Rabbit Holes|Strict timeboxing|
|Panic|Trust the methodology|
|Running Out of Time|Prioritize high-point targets|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **The exam is a marathon, not a sprint.** Consistency beats intensity.

> [!TLDR]  
> **1. Easy First → 2. Timebox Struggles → 3. Rest → 4. Document → 5. Keep Moving.**

---

Next: **04_Evidence_Collection**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ START_HUB]]  ·  Manual home → [[README]]

