# Trigger Based Report PlayBook
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ REPORT_HUB]]

	-97642
					iu f s \ m   < O
---

> [!TLDR] Mission Control: The CPTS Exam Goal
> To pass, you must capture **at least 12 out of 14 flags** AND produce a **high-quality, commercial-grade penetration testing report**. Do not leave reporting until the end. Use a **Trigger-Based Methodology**: map specific hacking milestones to specific report sections to keep the document 90%+ complete before the exam ends.

---

### 🛠️ Enumeration: Tools & Setup

> [!SUCCESS] Approved Tooling
> - [ ] **SysReptor:** Use this free, open-source, self-hosted tool with the **official HTB CPTS template**. It handles all formatting/styling; you just fill in the fields.
> - [ ] **ChatGPT / LLM:** Use *only* to rephrase your rough drafts into professional, clear language. **NEVER** use it to generate findings or technical steps from scratch (AI hallucinates).

---

### ⚙️ Execution: The Trigger-Based Playbook
*When a trigger happens, pause hacking, update these specific fields, then resume.*

> [!CHECK] Trigger 1: Exam Starts
> - [ ] **Meta:** Candidate name, title, email.
> - [ ] **Engagement Info:** Document Control, Customer Contacts.
> - [ ] **Network Summary:** Fill out basic assessment overview (leave detailed recommendations for later).

> [!CHECK] Trigger 2: Host, Service, or Subdomain Discovered
> - [ ] **Appendix > Host & Service Discovery:** Add a table (Port, Service/Version, Notes).
> - [ ] **Appendix > Subdomain Discovery:** Add a table (URL, Description, Discovery Method).

> [!CHECK] Trigger 3: Security Finding Discovered (CRITICAL)
> - [ ] **Findings Section:** Create a *new, individual* finding. Fill: Title, CWE, CVSS, Overview, Impact, Affected Components, Recommendations, References, Details (step-by-step with screenshots).
> - [ ] **Remediation Summary:** Copy the finding's recommendations into Short/Medium/Long-term buckets immediately.

> [!CHECK] Trigger 4: Foothold Gained on a Host
> - [ ] **Appendix > Exploited Hosts:** Add table row (Host, Scope [Internal/External], Method, Notes).
> - [ ] **Internal Network Compromise Walkthrough:** Add this step to both the high-level bullet list and the Detailed Walkthrough narrative.

> [!CHECK] Trigger 5: Root / SYSTEM Privilege Escalation Achieved
> - [ ] **Appendix > Changes/Host Cleanup:** Log *every* change made (web shells, uploaded binaries, new users), including MD5 hashes, even if you cleaned them up.
> - [ ] **Walkthrough:** Update the Detailed Walkthrough with the privilege escalation steps.

> [!CHECK] Trigger 6: User Account Compromised
> - [ ] **Appendix > Compromised Users:** Add to table (Username, Method [e.g., Kerberoasting], Notes [e.g., "Local admin on HOST01"]).

> [!CHECK] Trigger 7: Flag Captured
> - [ ] **Appendix > Flags Discovered:** Add to table (Flag #, Host, Exact Flag Value, Flag Location/Path, Method Used).

---

### 📸 Proof Collection: Writing Rules & Standards

> [!ATTENTION] Finding Documentation Standards
> - [ ] **Write in Third Person:** Always refer to yourself as "the tester" (e.g., "The tester performed a DCSync attack...").
> - [ ] **One Finding Per Vulnerability:** Do not group multiple distinct vulnerabilities into a single finding.
> - [ ] **Defensible Evidence:** Every screenshot must prove it is the *client's* machine (include the URL bar, `ipconfig`, or `hostname` in the frame).
> - [ ] **Redaction:** Always use solid black boxes to redact real passwords, hashes, or sensitive PII in screenshots.

> [!EXAMPLE] Affected Components Labeling
> - Single host/service: `HOST01 (SMB / 139,445 TCP)`
> - Specific web app: `app.target.htb`
> - Domain-wide issue: `target.htb Active Directory domain` or `10.0.0.0/8`

---

### 🏁 Final Exam Check: The Last 10% Polish

> [!WARNING] End-of-Engagement Mandatory Reviews
> - [ ] **Executive Summary > Assessment Overview:** Write a plain-English, non-technical narrative of the attack chain. Praise what they did right (e.g., strong password policies). No jargon, no code blocks.
> - [ ] **Remediation Summary:** Add broad, organizational recommendations (e.g., "Implement formal patch management procedures") beyond the specific technical fixes.
> - [ ] **Appendix > Domain Password Review:** If AD was compromised, run `DPAT` on the dumped NTDS.dit and add tables for: Total hashes, unique hashes, % cracked, most common passwords, and length breakdown.
> - [ ] **Final Proofread:** Sleep on it. Read the entire report with fresh eyes to catch typos, broken formatting, or missing redactions.

> [!QUESTION] Self-Test: Rapid Recall
> 1. What tool handles the formatting so you can focus on content? *(Answer: SysReptor with the HTB CPTS template).*
> 2. When you get Root/SYSTEM, what specific appendix must you update with MD5 hashes of dropped files? *(Answer: Changes/Host Cleanup).*
> 3. How should you refer to yourself in the Detailed Walkthrough? *(Answer: "The tester" / third person).*

> [!DONE] Action Item
> - [ ] Install SysReptor locally or on a VPS before the exam.
> - [ ] Load the official HTB CPTS template.
> - [ ] Print or keep this checklist open on a second monitor during the exam to execute the triggers flawlessly.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ REPORT_HUB]]  ·  Manual home → [[README]]

