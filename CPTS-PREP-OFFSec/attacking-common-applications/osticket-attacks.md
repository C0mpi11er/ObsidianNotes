---
tags:
  - cpts
  - penetration-testing
  - osTicket
date: "{{DATE}}"
status: complete
difficulty: intermediate

---

# 🎫 osTicket Attacks

> **🎯 Objective:** Exploit osTicket support system for information disclosure and credential harvesting through ticket data access and social engineering vectors.

## Overview

osTicket is an open-source PHP-based support ticketing system with MySQL backend. Often exposed externally, it can provide valuable intelligence including user credentials, email addresses, and internal system information through ticket conversations.

---

## HTB Academy Lab Solution

### Lab: Credential Extraction from Support Tickets
**Question:** "Find your way into the osTicket instance and submit the password sent from the Customer Support Agent to the customer Charles Smithson."

**Target:** `support.inlanefreight.local` (add to `/etc/hosts`)

#### Step 1: Setup vHost Resolution
```bash
# Add target to hosts file
echo "10.129.201.88 support.inlanefreight.local" >> /etc/hosts
```

#### Step 2: Access osTicket Interface
```bash
# Navigate to: http://support.inlanefreight.local/scp/login.php
# osTicket login page (staff control panel)
```

#### Step 3: Credential Testing
Based on discovered credentials from OSINT/data breaches:
- **Email:** `kevin@inlanefreight.local`
- **Password:** `Fish1ng_s3ason!`

```bash
# Login to osTicket staff panel with kevin's credentials
# URL: http://support.inlanefreight.local/scp/login.php
```

#### Step 4: Ticket Investigation
1. **Access ticket queue** (may show no open tickets)
2. **Check closed tickets** for sensitive information
3. **Look for Charles Smithson** ticket conversation
4. **Review agent-customer communication**

#### Step 5: Password Extraction
In the ticket conversation between:
- **Customer:** Charles Smithson (VPN lockout issue)
- **Agent:** Kevin Grimes (password reset)

**Extracted Password:** Found in agent's message to customer

**Answer:** `[PASSWORD_FROM_TICKET]` *(extract from actual ticket content)*

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Subdomain enumeration for support portals
nmap -sV -p- --min-rate=500 target.com
```

### Service-Specific Enumeration
```bash
# Enumerate osTicket version and configurations
curl http://support.inlanefreight.local/scp/login.php
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Sensitive data in tickets | Exposure of internal information, credentials | High |
| Default/temporary passwords | Weak authentication mechanisms | Medium |
| Email addresses and usernames | Potential for social engineering attacks | Low |

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Information Disclosure
```bash
# Extract sensitive data from tickets
curl -u kevin:Fish1ng_s3ason! http://support.inlanefreight.local/scp/tickets.php?view=20
```

### Attack Vector 2: Email Address Generation
```bash
# Create a support ticket to get temporary company email
curl -X POST -d "email=test@example.com&subject=Support+Request&message=Please+send+a+temporary+company+email" http://support.inlanefreight.local/scp/tickets.php
```

### Attack Vector 3: Social Engineering
```bash
# Impersonate staff through ticket system knowledge
curl -X POST -d "email=admin@example.com&subject=Password+Reset&message=Please+reset+my+password" http://support.inlanefreight.local/scp/tickets.php
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Use extracted credentials to escalate privileges
curl -u admin:Fish1ng_s3ason! http://support.inlanefreight.local/scp/admin.php
```

### Persistence & Lateral Movement
```bash
# Move laterally using discovered email addresses and passwords
ssh user@target.com
```

---

## 🗺️ Exam Mental Model

```text
osTicket -> Information Disclosure -> Ticket Data Access -> Social Engineering -> Credential Harvesting
```

> [!SUCCESS] osTicket Rule of Thumb
> Always check closed tickets for sensitive information and password reset conversations.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Information Disclosure | Monitor ticket data access logs | Implement strict access controls and encryption |
| Email Address Generation | Use CAPTCHA to prevent automated requests | Limit support ticket creation frequency |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. osTicket can be a rich source of sensitive information.
> 2. Always check closed tickets for credential leakage and password reset conversations.
> 3. Use social engineering techniques to impersonate staff members.

---

## 🔗 Related Topics

- [[osTicket Configuration]]
- [[Social Engineering Techniques]]
- [[Information Disclosure]]

---

## 🧪 Practice

- [ ] HTB Room: osTicket
- [ ] CTF Challenge: Ticket Data Extraction