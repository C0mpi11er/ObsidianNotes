# 🎫 osTicket Attacks
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ APPS_HUB]]

> [!TLDR]
> **WHEN:** An external or internal osTicket support portal is discovered during reconnaissance.
>
> **FLOW:** ENUMERATE SUBDOMAINS → TEST LEAKED/DEFAULT CREDS → MINE CLOSED TICKETS → EXTRACT CREDENTIALS → LATERAL MOVEMENT
>
> **PRIMARY CHECKS:** `/scp/login.php`, OSINT for staff emails, closed/archived tickets, password reset conversations.
>
> **GOAL:** Harvest plaintext credentials, internal system details, and employee usernames from support tickets to facilitate lateral movement or password spraying attacks.

---

## 🎯 OBJECTIVE

Exploit the inherent trust and communication nature of helpdesk systems. osTicket portals frequently contain highly sensitive internal communications, including temporary passwords, network topology details, and password reset procedures, making them prime targets for intelligence gathering and initial access.

---

# 🔎 01 — DISCOVERY

## Automated

```bash
# Subdomain enumeration for support portals
amass enum -d inlanefreight.local | grep -i "support\|helpdesk\|ticket"
ffuf -w /opt/useful/seclists/Discovery/DNS/subdomains-top1million-5000.txt:FUZZ \
     -u "http://FUZZ.inlanefreight.local" -mc 200

# Directory brute-forcing (if vHost is known)
ffuf -w /opt/useful/seclists/Discovery/Web-Content/directory-list-2.3-small.txt:FUZZ \
     -u "http://support.inlanefreight.local/FUZZ" -mc 200,302
```

## Manual

### Portal Identification
```bash
# Check for osTicket specific paths
curl -I http://support.inlanefreight.local/scp/login.php
curl -I http://support.inlanefreight.local/open.php

# Look for osTicket signatures in HTML source
curl -s http://support.inlanefreight.local/ | grep -i "osticket\|support ticket"
```

> [!CHECK]  
> **Look for:**
> - The `/scp/` (Staff Control Panel) directory.
> - Public-facing "Open a New Ticket" forms that might leak valid email formats.
> - OSINT data breaches (e.g., DeHashed, HaveIBeenPwned) matching discovered staff emails.

---

# 🧭 02 — DECISION TREE

```text
                     OSTICKET PORTAL IDENTIFIED
                          │
                          ▼
                 Is Staff Panel (/scp/) Exposed?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Test Credentials  Abuse Public "Open Ticket" Form
              (Leaked/Default)        │
                    │                 ▼
                    ▼           Generate temporary company email
              Access Granted?         │
                    │                 ▼
                   YES          Register for external services 
                    │           (Slack, GitLab, etc.)
                    ▼                 │
              Mine Ticket History ◄───┘
                    │
                    ▼
              Check CLOSED/Archived Tickets
                    │
                    ▼
              Extract Sensitive Data:
              - Plaintext passwords
              - Internal IPs/Hostnames
              - Standard password formats
                    │
                    ▼
              Lateral Movement / Password Spraying
```

---

# 💥 03 — EXPLOITATION

## Attack Vector 1 — Staff Panel Access & Ticket Mining

> [!WHEN]  
> You have obtained valid staff credentials via OSINT, data breaches, or default credential testing.

### EXPLOIT
1. **Access Staff Panel:** Navigate to `http://support.inlanefreight.local/scp/login.php`.
2. **Authenticate:** Use discovered credentials (e.g., `kevin@inlanefreight.local` : `Fish1ng_s3ason!`).
3. **Navigate to Closed Tickets:** Attackers often focus on *open* tickets, but *closed* tickets frequently contain the resolution, including plaintext passwords sent by agents to customers.
4. **Search Keywords:** Use the internal search for: `password`, `temp`, `reset`, `vpn`, `wifi`, `credential`.

### HTB ACADEMY LAB EXAMPLE
- **Target:** `support.inlanefreight.local`
- **Action:** Log in as `kevin@inlanefreight.local`.
- **Discovery:** Locate the closed ticket from "Charles Smithson" regarding a VPN lockout.
- **Extraction:** The agent's reply contains the temporary VPN password.

---

## Attack Vector 2 — Email Address Generation

> [!WHEN]  
> The portal allows unauthenticated users to open new tickets, and you need a valid `@company.com` email address to register for other internal or external services.

### EXPLOIT
1. Navigate to the public "Open a New Ticket" page.
2. Submit a ticket using a burner email, but request a follow-up to a newly generated `@company.com` address (if the system allows modifying the contact email, or by social engineering the agent to CC a specific address).
3. *Alternative:* Use the ticket system's auto-responder or "check status" feature to validate if a guessed email format (e.g., `first.last@company.com`) is registered in the system.

---

## Attack Vector 3 — Social Engineering & Password Spraying

> [!WHEN]  
> You have extracted a list of employee names, standard password formats, or temporary password patterns from ticket histories.

### EXPLOIT
```bash
# 1. Build a username list from extracted ticket authors/agents
echo "csmithson" >> users.txt
echo "kgrimes" >> users.txt

# 2. Build a password list from extracted patterns
# e.g., if tickets show passwords like "Summer2023!", "Winter2024!"
echo "Spring2024!" >> passwords.txt

# 3. Execute Password Spraying against internal services (e.g., OWA, VPN)
netexec smb 10.10.10.0/24 -u users.txt -p passwords.txt --no-bruteforce
```

---

# 🧪 04 — VERIFICATION

After exploitation:

```bash
# Verify extracted credentials against internal services
netexec rdp 10.10.10.50 -u csmithson -p 'ExtractedPassword123!'

# Verify generated email access
# Check if the temporary email received a verification link for an external service
```

> [!SUCCESS]  
> Extracted credentials successfully authenticate to a secondary internal system, or a valid corporate email address is confirmed and utilized.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Do not delete or modify legitimate support tickets, as this will disrupt business operations and alert the IT staff.

### Action
- Log out of the staff panel securely.
- If a test ticket was created for email validation, mark it as "Spam" or "Closed" with a benign note if required by engagement rules, or leave it for the client to clean up.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
OSTICKET ATTACK CHAIN
│
├── 1. Enumerate: Find support/helpdesk subdomains
├── 2. Access: Test leaked/OSINT credentials on /scp/login.php
├── 3. Mine: Search CLOSED tickets for "password", "reset", "vpn"
├── 4. Extract: Harvest plaintext credentials and internal info
├── 5. Pivot: Use credentials for lateral movement or password spraying
└── 6. (Optional) Abuse: Use public forms to generate valid corporate emails
```

---

# ⚡ 07 — QUICK REFERENCE

| Goal | Command / Path |
|---|---|
| Staff Login Path | `/scp/login.php` |
| Public Ticket Path | `/open.php` |
| Common Default Creds | `admin:admin`, `osticket:osticket` |
| Search Keywords | `password`, `temp`, `reset`, `vpn`, `wifi`, `credential` |
| Password Spraying | `netexec smb 172.16.5.25 -u users.txt -p passwords.txt --no-bruteforce` |
| Subdomain Enum | `amass enum -d target.com \| grep -i "support"` |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection | Mitigation |
|---|---|---|
| Credential Stuffing | Multiple failed logins to `/scp/login.php` from single IP | Enforce MFA for all staff accounts; Implement account lockout policies. |
| Data Exposure in Tickets | DLP (Data Loss Prevention) alerts on "password" in ticket body | Train staff to **never** send plaintext passwords via ticketing systems; use secure password reset portals. |
| Email Generation Abuse | Spike in new ticket creations from external domains | Implement CAPTCHA on public forms; require email domain verification. |
| Lateral Movement | Successful logins to internal services from new IPs | Monitor for anomalous authentication patterns; enforce Conditional Access. |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Helpdesk systems are the crown jewels of social engineering and credential harvesting.** Employees and IT staff routinely communicate sensitive information under the assumption that the ticketing system is a "safe" internal channel. Always prioritize searching **closed** or **archived** tickets, as the initial panic of an open ticket often leads to insecure workarounds (like texting a password) that are later documented in the resolution notes.

> [!TLDR]  
> **1. Find Portal → 2. Gain Staff Access (OSINT/Defaults) → 3. Search Closed Tickets → 4. Extract Credentials → 5. Pivot to Internal Network.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ APPS_HUB]]  ·  Manual home → [[README]]

