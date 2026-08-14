---
tags:
  - cpts
  - penetration-testing
  - osTicket
date: "{{DATE}}"
status: complete
difficulty: intermediate

---
---

---

# 🎫 osTicket Attacks

> [!ABSTRACT] Objective
> Exploit osTicket support system for information disclosure and credential harvesting through ticket data access and social engineering vectors.

> [!INFO] Overview
> osTicket is an open-source PHP-based support ticketing system with a MySQL backend. Often exposed externally, it can provide valuable intelligence including **user credentials**, **email addresses**, and **internal system information** through ticket conversations. It is a prime target for **Business Logic Abuse** and **OSINT**.

---

## 🧪 HTB Academy Lab Solution

> [!SUCCESS] Lab: Credential Extraction from Support Tickets
> **Question:** "Find your way into the osTicket instance and submit the password sent from the Customer Support Agent to the customer Charles Smithson."
> 
> **Target:** `support.inlanefreight.local`

> [!EXAMPLE] Step 1: Setup vHost Resolution
> ```bash
> # Add target to hosts file
> echo "10.129.201.88 support.inlanefreight.local" >> /etc/hosts
> ```

> [!EXAMPLE] Step 2: Access osTicket Interface
> ```bash
> # Navigate to the staff control panel login page
> # URL: http://support.inlanefreight.local/scp/login.php
> ```

> [!CHECK] Step 3: Credential Testing
> Based on discovered credentials from OSINT/data breaches (e.g., DeHashed):
> - **Email:** `kevin@inlanefreight.local`
> - **Password:** `Fish1ng_s3ason!`
> 
> *Note: osTicket often accepts full email addresses as usernames for staff logins.*

> [!ATTENTION] Step 4: Ticket Investigation (The "Closed Tickets" Gotcha)
> 1. **Access ticket queue** (The main dashboard may show *no open tickets*).
> 2. **CRITICAL:** You must check **Closed Tickets** to find historical sensitive information.
> 3. Search for the customer **Charles Smithson**.
> 4. Review the agent-customer communication thread.

> [!SUCCESS] Step 5: Password Extraction
> In the ticket conversation between:
> - **Customer:** Charles Smithson (Reporting a VPN lockout issue).
> - **Agent:** Kevin Grimes (Performing a password reset).
> 
> The agent commits a security violation and sends the new password directly in the ticket reply.
> 
> **HTB Answer:** `[PASSWORD_FROM_TICKET]` *(Extract the exact string from the agent's message in the lab environment).*

---

## ⚔️ Attack Vectors

> [!ATTENTION] 1. Information Disclosure (Staff Portal)
> If you can authenticate to the Staff Portal (`/scp/login.php`), you gain access to the company's IT support history.
> - **Email harvesting** from internal address books.
> - **Credential exposure** in ticket conversations (agents pasting plaintext passwords).
> - **Internal system details** (server names, IP addresses, software versions) from support communications.
> - **Employee names/usernames** for building OSINT and password spraying lists.

> [!CAUTION] 2. Email Address Generation (The "Delivery" Method)
> This is a powerful **Business Logic Abuse** technique to bypass corporate email restrictions on internal apps (like GitLab, Mattermost, or Slack).
> 1. **Create a support ticket** via the public portal (`/open.php`).
> 2. The system replies with a temporary company email alias (e.g., `123456@inlanefreight.local`).
> 3. **Use this alias** to register for restricted internal services.
> 4. **Email verification bypass:** The internal service sends the verification link to the alias. Because the helpdesk routes all emails sent to that alias into your open ticket, you simply click the link inside the ticket thread to verify your account.

> [!ATTENTION] 3. Social Engineering & Password Spraying
> - **Staff impersonation:** Use knowledge gained from ticket threads to impersonate IT staff.
> - **Standard password discovery:** Agents often reveal the "standard new joiner password" or "default reset password" in tickets.
> - **Password spraying:** Extract the standard password and spray it against the corporate VPN, OWA, or RDP using the usernames harvested from the address book.

---

## 📋 Common Findings & Attack Chain

> [!CHECK] Sensitive Data Found in Tickets
> - 🔑 **Default/temporary passwords** (e.g., `Welcome2024!`, `Companyname123!`)
> - 📧 **Email addresses and usernames** (for building target lists)
> - 🏢 **Internal system information** (infrastructure mapping)
> - 🔐 **Password reset procedures** (understanding the helpdesk workflow)
> - 👥 **Staff contact details** (for targeted phishing/vishing)

> [!EXAMPLE] The osTicket Attack Chain
> 1. **OSINT / Breach Data** → Find leaked credentials for an employee (e.g., via DeHashed).
> 2. **Access osTicket** → Authenticate to the Staff Panel (`/scp/login.php`) using the leaked creds.
> 3. **Ticket mining** → Search *Closed* tickets for "VPN", "Reset", "Password". Extract the default reset password.
> 4. **Lateral movement** → Use the extracted default password to access the corporate VPN or other services.
> 5. **Password spraying** → Spray the default password against all harvested usernames.

---

## 🧠 Key Techniques

> [!INFO] Credential Sources & Reconnaissance
> - **Data breach dumps:** Tools like DeHashed or HIBP to find initial foothold credentials.
> - **Password reuse:** Employees frequently reuse breached passwords for corporate helpdesk portals.
> - **Default credentials:** Always test `admin:admin` or `support:support` on the staff portal.
> - **Subdomain enumeration:** Look for `support.`, `helpdesk.`, or `tickets.` during external recon.

> [!TLDR] Pro Tip
> Support systems often contain the most sensitive internal communications in the entire organization. **Always check closed tickets.** IT support agents are trained to solve problems quickly, not enforce security policies. Somewhere in the ticket history, an agent has almost certainly bypassed a security control to help a locked-out user.