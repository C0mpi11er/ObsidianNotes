# 07 — Attack Surface
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ RECON_HUB]]

> [!TLDR]
> **WHEN:** Reconnaissance and Enumeration are complete; ready to synthesize findings into actionable targets.
>
> **FLOW:** CONSOLIDATE → PRIORITIZE → MAP VECTORS → SELECT ENTRY POINT
>
> **PRIMARY CHECKS:** Port/Service Matrix, CVE Database, Misconfiguration List
>
> **GOAL:** Define the complete set of potential entry points and prioritize them based on likelihood of success and impact.

---

## 🎯 OBJECTIVE

Transform raw data (IPs, ports, versions) into a structured attack plan. Identify the "Low-Hanging Fruit" and the "High-Value Targets" to optimize time management during the exploitation phase.

---

# 🔎 01 — DISCOVERY

## The Attack Surface Matrix

Create a summary table in your notes combining all previous findings.

| IP | Hostname | OS | Ports | Services | Versions | Potential Vectors |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 10.10.10.5 | DC01 | Win 2019 | 53,88,445 | DNS, Kerberos, SMB | MS AD 2019 | Kerberoasting, SMB Relay |
| 10.10.10.12 | WEB01 | Ubuntu 20 | 80,443 | Apache, PHP | 2.4.41, 7.4 | LFI, SQLi, CVE-2021-41773 |
| 10.10.10.15 | DB01 | Win 2016 | 1433,445 | MSSQL, SMB | 2016 SP2 | SQLi, PtH |

> [!CHECK]  
> **Ask:**
> - Which services have known CVEs?
> - Which services allow anonymous access?
> - Which ports are non-standard?

---

# 🧭 02 — DECISION TREE

```text
                     ALL DATA COLLECTED
                          │
                          ▼
                 Any Default Creds?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Try Login       Any Known CVEs?
                    │           │
                   FAIL         YES
                    │           │
                    ▼           ▼
              Web Vulns?      Try Exploit
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              SQLi/LFI/Upload  Misconfigurations?
                    │           │
                   FAIL         YES
                    │           │
                    ▼           ▼
              Brute Force     Exploit Config
              (Last Resort)         │
                                    ▼
                              Stuck? → Re-Enum
```

---

# 💥 03 — EXECUTION

## Step 1 — Prioritization

> [!WHEN]  
> Planning the initial attack.

### ACTION
1.  **Critical:** Public-facing web apps with input fields (SQLi, Upload).
2.  **High:** Services with known public exploits (Searchsploit).
3.  **Medium:** Standard services with potential misconfigs (SMB, FTP).
4.  **Low:** Brute-force targets (SSH, RDP) due to time cost.

---

## Step 2 — Vector Mapping

> [!WHEN]  
> Assigning specific techniques to targets.

### ACTION
- **WEB01:** Check for LFI (`/etc/passwd`) and SQLi (`' OR 1=1--`).
- **DC01:** Check for Anonymous SMB access and Kerberoasting opportunities.
- **DB01:** Check for MSSQL `xp_cmdshell` execution.

```bash
# Example: Mapping CVEs
searchsploit apache 2.4.41
searchsploit php 7.4
```

---

## Step 3 — Initial Probe

> [!WHEN]  
> Testing the highest-priority vector.

### ACTION
```bash
# Web Probe
curl -k https://172.16.5.25/login.php --data "user=admin&pass=test"

# SMB Probe
smbclient -L //172.16.5.25 -N
```

---

# 🧪 04 — VERIFICATION

Before full exploitation:

```bash
# Verify service responsiveness
nc -nv 172.16.5.25 <PORT>

# Verify exploit availability
ls /usr/share/exploits/<CVE>
```

> [!SUCCESS]  
> You have a ranked list of 3-5 primary attack vectors to attempt first.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Keep the attack surface document updated.

### Action
- Mark vectors as `TESTED` or `FAILED` in your notes.
- Remove out-of-scope assets from the matrix.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
ATTACK SURFACE
│
├── Consolidate Data
├── Identify CVEs
├── Check Misconfigs
├── Prioritize by Ease/Impact
└── Select Primary Vector
```

---

# ⚡ 07 — QUICK REFERENCE

|Action|Tool/Command|
|---|---|
|Find CVEs|`searchsploit <Service> <Version>`|
|Check Web|`curl`, `burp suite`|
|Check SMB|`smbclient -L 172.16.5.25`|
|Check SSH|`ssh -v user@172.16.5.25`|
|Prioritize|High: Web/CVE → Low: Brute Force|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Risk|Mitigation|
|---|---|
|Exposed CVEs|Patch Management|
|Misconfigs|Hardening Guides|
|Default Creds|Policy Enforcement|
|Large Surface|Reduce Attack Surface (Close Ports)|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **You cannot hack what you do not understand.** The attack surface is your map. Do not wander off it without a reason.

> [!TLDR]  
> **1. Map → 2. Prioritize → 3. Probe → 4. Exploit → 5. Update.**

---

This completes the **01_RECON** section.

Would you like to proceed to **02_ENUMERATION**, starting with **01_FTP**?

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ RECON_HUB]]  ·  Manual home → [[README]]

