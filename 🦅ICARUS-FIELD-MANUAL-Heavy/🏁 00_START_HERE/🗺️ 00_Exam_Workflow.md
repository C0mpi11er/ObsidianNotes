# 🗺️ 00_Exam_Workflow
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ START_HUB]]

> [!TLDR]
> **WHEN:** Starting the CPTS exam.
>
> **FLOW:** ROE → ENV SETUP → LOGGING → RECON
>
> **PRIMARY CHECKS:** VPN, Scope, `script`, Directory Structure
>
> **GOAL:** Stable environment, compliant engagement, full audit trail.

---

## 🎯 OBJECTIVE

Establish a compliant, logged, and organized workspace before interacting with targets to maximize efficiency and ensure evidence collection.

---

# 🔎 01 — DISCOVERY

## Pre-Flight Checks

```bash
# Verify VPN & Connectivity
ping <GATEWAY_IP>

# Verify Tooling
which impacket-getUserSPNs hashcat bloodhound-python
```

## Environment Setup

```bash
# Create Structured Workspace
mkdir -p ~/CPTS/{Notes,Logs,Evidence}/{Recon,Exploit,Privesc,AD}

# Start Terminal Logging (Critical for Reporting)
script -a ~/CPTS/Logs/exam_session.log
```

> [!CHECK]  
> **Verify:**
> - VPN is stable.
> - Disk space > 20GB.
> - `tmux` or `screen` ready for session persistence.

---

# 🧭 02 — DECISION TREE

```text
                     EXAM START
                          │
                          ▼
                 Read RoE / Scope?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Setup Env      STOP & READ
              (VPN/Dirs)     (Avoid DQ)
                    │
                    ▼
              Start Logging?
                    │
                   YES
                    │
                    ▼
              Initial Recon
              (Nmap/Ping)
                    │
                    ▼
              Document Targets
```

---

# 💥 03 — EXECUTION

## Step 1 — Rules of Engagement (RoE)

> [!WHEN]  
> First 5 minutes.

### ACTION
- **Scope:** Note allowed IPs/Subnets.
- **Restrictions:** No DoS, no phishing.
- **Proof:** Identify required flags/files.

---

## Step 2 — Environment Hardening

> [!WHEN]  
> Before scanning.

### ACTION
```bash
# Persistent Session
tmux new-session -s CPTS

# Network Check
ip a | grep inet
```

---

## Step 3 — Initial Recon

> [!WHEN]  
> Environment ready.

### ACTION
```bash
# Host Discovery
nmap -sn <SCOPE_SUBNET>/24 -oN hosts_live.txt

# Targeted Scan
nmap -sC -sV -p- -T4 -oA nmap_full 172.16.5.25
```

---

# 🧪 04 — VERIFICATION

```bash
# Confirm Logging
tail ~/CPTS/Logs/exam_session.log

# Confirm Structure
ls ~/CPTS/Notes/
```

> [!SUCCESS]  
> Logs are recording; directory structure is populated.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Keep workspace clean during exam.

### Maintenance
```bash
# Backup Notes Hourly
cp -r ~/CPTS/Notes ~/CPTS/Notes_BK_$(date +%H)
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
WORKFLOW
│
├── RoE (Scope/Rules)
├── Env (VPN/Tmux/Dirs)
├── Log (script command)
├── Recon (Nmap)
└── Document (Every Step)
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command|
|---|---|
|Start Log|`script -a log.txt`|
|Persistent Term|`tmux new -s CPTS`|
|Host Disc|`nmap -sn 172.16.5.0/23`|
|Full Scan|`nmap -sC -sV -p- 172.16.5.25`|
|Check Space|`df -h`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Risk|Mitigation|
|---|---|
|Out-of-Scope|Double-check IP ranges in RoE|
|Data Loss|Hourly note backups|
|Session Drop|Use `tmux`/`screen`|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Documentation is part of the exam.** If it isn't logged, it didn't happen.

> [!TLDR]  
> **1. RoE → 2. Setup → 3. Log → 4. Scan → 5. Document.**

---

Next: **01_Attack_Methodology**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ START_HUB]]  ·  Manual home → [[README]]

