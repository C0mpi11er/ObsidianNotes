---

> [!TLDR] Mission Control: The "Meat" of the Report
> The Findings section is where you prove your value. It must be highly detailed so the client’s technical team can independently reproduce the issue, validate the fix, and understand the exact business risk. Never rely on generic "stock" findings; always tailor them to the client's specific environment.

---

# 01_Finding_Template
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ REPORT_HUB]]

### 🔍 Enumeration: Anatomy of a Finding

> [!CHECK] Mandatory Fields (The 6 Pillars)
> Every single finding must include these core elements:
> - [ ] **Description:** What is the vulnerability and what specific platform/system does it affect?
> - [ ] **Impact:** What is the worst-case business/technical consequence if left unresolved?
> - [ ] **Affected Assets:** Exact IPs, hostnames, or applications impacted.
> - [ ] **Steps to Reproduce & Evidence:** Clear, step-by-step proof of the exploit.
> - [ ] **Remediation:** Actionable, specific instructions on how to fix it.
> - [ ] **References:** Links to external, reputable guides for further reading.

> [!SUCCESS] Optional but Highly Recommended Fields
> - [ ] CVSS Score (or similar severity metric)
> - [ ] CVE, OWASP, or MITRE ATT&CK IDs
> - [ ] Ease of exploitation and probability of attack

---

### ⚙️ Execution: Presenting Evidence & Reproduction

> [!ATTENTION] The "Don't Make Me Think" Rule for Evidence
> Assume the reader is a sysadmin, not a penetration tester. Make it foolproof:
> - [ ] **One Step per Figure:** Do not cram multiple actions into a single screenshot.
> - [ ] **Show the Setup:** Capture the tool configuration *before* running the exploit, then show the successful output in a separate figure.
> - [ ] **Narrative Between Figures:** Write 1-2 sentences explaining *what* you are doing and *why* between screenshots. Do not rely solely on image captions.
> - [ ] **Text > Screenshots:** For web payloads or terminal commands, provide the raw text so the client can copy/paste it to test the fix. 
> - [ ] **Offer Alternatives:** Mention 1-2 alternative tools the client could use to validate the finding (with links), especially if your primary tool is Linux-only and they are a Windows shop.

> [!WARNING] Defensible Evidence Rules
> - [ ] **Prove Ownership:** Always include the URL/address bar in browser screenshots, or run `ipconfig`/`hostname` in terminal screenshots to prove it is the *client's* machine, not a random internet image.
> - [ ] **Clean Environment:** Disable unprofessional browser extensions and hide the bookmarks bar before taking web screenshots.
> - [ ] **Redact Secrets:** Always use solid black boxes to redact real passwords, hashes, or sensitive PII in all evidence.

---

### 📸 Proof Collection: Remediation & References

> [!EXAMPLE] Remediation: Trusted Advisor vs. Lazy Hacker
> - [ ] **BAD (Lazy):** "Reconfigure your registry settings to harden against X." *(Forces the client to do hours of research).*
> - [ ] **GOOD (Advisor):** "Update the following registry hive to [Specific Value]. *Note: Changing the registry carries risks; please test on a single machine before large-scale deployment.*" *(Provides the exact fix and a safety warning).*
> - [ ] **BAD (Salesman):** "Purchase [Expensive Commercial Tool] to address this."
> - [ ] **GOOD (Realist):** "The vendor has published a free workaround (linked below). Alternatively, commercial tools exist to disable this functionality, though they may be cost-prohibitive."

> [!CHECK] Criteria for Quality References
> - [ ] **Vendor-Agnostic:** Prefer general educational resources over vendor sales pages (unless it's a specific product bug).
> - [ ] **No Paywalls:** Links must be freely accessible and direct.
> - [ ] **Concise:** Avoid massive, fluffy documents (like full NIST 800-53 PDFs) unless absolutely necessary. Get to the point.
> - [ ] **Clean UI:** Avoid sites with sketchy ads or crypto-miners.
> - [ ] **Bonus:** Link to your own professional blog/writeups if applicable.

---

### 🎓 Final Exam Check

> [!QUESTION] Self-Test: Can you answer these?
> 1. Why is providing raw text for a web payload better than a screenshot? *(Answer: It allows the client to copy/paste the payload to reproduce and test the fix).*
> 2. What two things must be visible in a screenshot to make it "defensible" proof? *(Answer: The target's URL/IP address or a hostname/ipconfig command proving it's their machine).*
> 3. Why should you include a warning when recommending registry or configuration changes? *(Answer: To show you care about their business stability and to protect yourself from liability if an untested change breaks their environment).*

> [!DONE] Action Item
> - [ ] Spawn the provided WriteHat target VM (`https://172.16.5.25`).
> - [ ] Log in with `htb-student` / `HTB_@cademy_stdnt!`.
> - [ ] Practice creating a new finding in the database, filling out all 6 mandatory fields, and generating a sample report to build your muscle memory.

--- 
Let me know if you want to tackle the next section (Reporting Tips/Tricks) or if you need to drill down into any of these checklist items!

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ REPORT_HUB]]  ·  Manual home → [[README]]

