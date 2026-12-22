---

> [!TLDR] Mission Control: The Core Philosophy
> Your notes are the raw ingredients for your final report. If it isn't documented, it didn't happen. Thorough, organized notes save time, protect you from false blame, and allow teammates to seamlessly cover for you. 

> [!SUCCESS] Core Objective
> Develop a repeatable, personalized, and highly organized notetaking and logging workflow *before* you start any assessment, lab, or exam.

---

# 06_Final_Report
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ REPORT_HUB]]

### 🔍 Enumeration: Notetaking Structure & Tools

> [!CHECK] Essential Note Categories
> Ensure your note-taking app (e.g., Obsidian) has dedicated sections or files for:
> - [ ] **Attack Path:** Step-by-step chain of compromise with commands/screenshots.
> - [ ] **Credentials:** Centralized, secure list of all found usernames/passwords/hashes.
> - [ ] **Findings:** One dedicated subfolder/note per vulnerability, containing narrative + evidence.
> - [ ] **Scoping Information:** In-scope IPs/CIDRs, URLs, provided credentials, and strict out-of-scope items.
> - [ ] **Administrative Info:** Client POCs, Rules of Engagement (RoE) flags, and a running "to-do" list.
> - [ ] **Activity & Payload Logs:** High-level diary of actions taken and exact payloads deployed (with file hashes).
> - [ ] **Research Sections:** Dedicated areas for Vuln Scan, Service Enum, Web App, AD Enum, and OSINT to avoid repeating work.

> [!ATTENTION] Tool Selection Rules
> - [ ] **Real Engagements:** Use **Local Storage** (e.g., Obsidian, Standard Notes) to comply with client data privacy policies.
> - [ ] **Training/CTFs:** Cloud solutions (Notion, Evernote) are acceptable.
> - [ ] **Format:** Prefer tools that export/import cleanly to **Markdown**.

---

### ⚙️ Execution: Folder Structure & Logging

> [!EXAMPLE] Baseline Directory Structure
> Run this once at the start of every project to stay organized:
> ```bash
> mkdir -p Project_Name/{Admin,Deliverables,Evidence/{Findings,Scans/{Vuln,Service,Web,'AD Enumeration'},Notes,OSINT,Wireless,'Logging output','Misc Files'},Retest}
> ```
> - [ ] **Admin:** Scope of Work, kickoff notes.
> - [ ] **Evidence/Findings:** Isolated proof per vulnerability.
> - [ ] **Evidence/Scans:** Raw outputs from Nmap, Burp, BloodHound, etc.
> - [ ] **Evidence/Logging output:** Tmux and tool-specific logs.

> [!CHECK] Tmux Logging Essentials
> - [ ] Install `tmux-logging` plugin via `tpm` in `~/.tmux.conf`.
> - [ ] Increase history limit: `set -g history-limit 50000` in `~/.tmux.conf`.
> - [ ] **Start/Stop Logging:** `Ctrl+B`, then `Shift+P`.
> - [ ] **Retroactive Logging (Panic Button):** `Ctrl+B`, then `Alt+Shift+P` (saves current pane buffer).
> - [ ] **Clean Pane Capture:** `Ctrl+B`, then `Alt+P` (saves pane to file, avoiding messy copy/paste from split screens).
> - [ ] **Clear Pane:** `Ctrl+B`, then `Alt+C`.

> [!WARNING] Artifacts & System Modifications
> - [ ] **Payloads:** Log target IP, file path, file hash, and cleanup status.
> - [ ] **Modifications:** Log IP, timestamp, description, location, and account details of any change.
> - [ ] **Rule:** NEVER make system changes or disruptive tests without **written client approval**.

---

### 📸 Proof Collection: Evidence & Redaction

> [!DANGER] The Golden Rule of Redaction
> - [ ] **NEVER** use blur or pixelation (tools like `Unredacter` can reverse this).
> - [ ] **ALWAYS** use solid black bars/shapes edited *directly into the image file* (not just layered in MS Word).

> [!CHECK] Evidence Best Practices
> - [ ] **Text > Screenshots:** Prefer copying raw terminal text. It’s cleaner, smaller, and easier for clients to reproduce.
> - [ ] **Sanitize Text:** Strip hidden formatting before pasting into Word to avoid broken UTF-8 characters (smart quotes).
> - [ ] **Highlighting:** Color-code terminal pastes (e.g., command in blue, successful output in red) for readability.
> - [ ] **Truncation:** Use `<SNIP>` to remove long, irrelevant output. Never alter the actual command or result.
> - [ ] **Redaction Placeholders:** Replace cleartext passwords with `<REDACTED>` or `<PASSWORD REDACTED>`. For hashes, show first/last 3-4 chars only.

> [!WARNING] What NOT to Archive (Do No Harm)
> - [ ] **Do NOT download** actual PII, financial data, or sensitive files.
> - [ ] **DO** screenshot the *directory listing* or file names to prove exposure without violating GDPR/compliance laws.
> - [ ] **Do NOT** change passwords or make difficult-to-reverse config changes without explicit permission.

---

### 🎓 Final Exam Check

> [!QUESTION] Self-Test: Can you answer these?
> 1. Why is local storage (Obsidian) preferred over cloud storage for real engagements? *(Answer: Client data privacy and contractual obligations).*
> 2. What is the correct way to redact a password in a screenshot? *(Answer: Solid black bar edited directly into the image, never blur).*
> 3. If you forget to start Tmux logging, what key combo saves the current pane buffer retroactively? *(Answer: `Ctrl+B`, `Alt+Shift+P`).*
> 4. Why should you screenshot a sensitive folder's contents rather than downloading the files? *(Answer: To prove the vulnerability exists without taking possession of PII, avoiding legal/GDPR liability).*

> [!DONE] Action Item
> - [ ] Download the sample Obsidian vault from the module resources.
> - [ ] Open it in your local Obsidian app (`Open folder as vault`).
> - [ ] Practice navigating the pre-populated structure to build muscle memory before your next lab or exam.
> - [ ]

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ REPORT_HUB]]  ·  Manual home → [[README]]

