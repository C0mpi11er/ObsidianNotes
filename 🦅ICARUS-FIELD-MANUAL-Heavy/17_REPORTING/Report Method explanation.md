# Report Method explanation
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ REPORT_HUB]]

```
theta@htb[/htb]$ tree
.
└── Inlanefreight Penetration Test
    ├── Admin
    ├── Deliverables
    ├── Evidence
    │   ├── Findings
    │   │   ├── H1 - Kerberoasting.md
    │   │   ├── H2 - ASREPRoasting.md
    │   │   ├── H3 - LLMNR&NBT-NS Response Spoofing.md
    │   │   └── H4 - Tomcat Manager Weak Credentials.md
    │   ├── Logging output
    │   ├── Misc files
    │   ├── Notes
    │   │   ├── 10. AD Enumeration Research.md
    │   │   ├── 11. Attack Path.md
    │   │   ├── 12. Findings.md
    │   │   ├── 1. Administrative Information.md
    │   │   ├── 2. Scoping Information.md
    │   │   ├── 3. Activity Log.md
    │   │   ├── 4. Payload Log.md
    │   │   ├── 5. OSINT Data.md
    │   │   ├── 6. Credentials.md
    │   │   ├── 7. Web Application Research.md
    │   │   ├── 8. Vulnerability Scan Research.md
    │   │   └── 9. Service Enumeration Research.md
    │   ├── OSINT
    │   ├── Scans
    │   │   ├── AD Enumeration
    │   │   ├── Service
    │   │   ├── Vuln
    │   │   └── Web
    │   └── Wireless
    └── Retest
```

> [!TLDR] Mission Control: The Detective's Filing Cabinet
> This `tree` output is a map of the **perfect, professional folder structure** for a penetration test. Instead of having hundreds of messy, unnamed files on your desktop, this structure organizes *everything* into logical, labeled boxes. It is designed to work perfectly with note-taking apps like Obsidian, making it incredibly easy to find evidence and write your final report.

Let’s break down exactly what is going on in this map, step-by-step.

---

### 📂 Enumeration: The Top-Level Folders
These are the main "drawers" in your filing cabinet, sitting directly inside your main project folder (`Inlanefreight Penetration Test`).

> [!CHECK] Top-Level Breakdown
> - [ ] **`Admin`**: The "Rulebook". This is where you keep the Scope of Work (SoW), client contacts, and kickoff meeting notes.
> - [ ] **`Deliverables`**: The "Final Product". This is where your finished reports, PowerPoint slides, and executive summaries go.
> - [ ] **`Evidence`**: The "Proof". This is the most important folder. It holds all your screenshots, logs, and vulnerability proofs. (We will break this down next).
> - [ ] **`Retest`**: The "Check-up". An empty folder waiting for you to put new evidence in *after* the client claims they fixed the bugs and wants you to verify it.

---

### 🔍 Execution: Inside the `Evidence` Folder
This is where the actual hacking proof lives. The lecture breaks this down into highly specific sub-folders so you never lose a piece of data.

> [!EXAMPLE] Evidence Sub-Folders Explained
> - [ ] **`Findings`**: Contains a separate file for *each specific vulnerability* you plan to put in the report. 
>   - *Example from your tree:* `H1 - Kerberoasting.md`, `H2 - ASREPRoasting.md`. The "H" stands for "Finding" or "High/Medium/Low". Keeping them separate makes copying them into your final report a breeze.
> - [ ] **`Scans`**: The "Raw Data". Broken down further into:
>   - `AD Enumeration`: BloodHound JSONs, PowerView CSVs.
>   - `Service`: Nmap or Masscan text outputs.
>   - `Vuln`: Nessus or OpenVAS export files.
>   - `Web`: Burp Suite state files, Aquatone/EyeWitness screenshots.
> - [ ] **`Logging output`**: The "Body Camera". This is where your Tmux logs and Metasploit logs are saved automatically.
> - [ ] **`Misc files`**: The "Toolkit". Custom scripts, web shells, or payloads you created or downloaded during the test.
> - [ ] **`OSINT`** & **`Wireless`**: Dedicated spots for Open Source Intelligence data or Wi-Fi cracking outputs (if applicable).

---

### 📝 Proof Collection: The Magic of the `Notes` Folder
Look closely at the `Notes` section in your tree. You will see numbered `.md` (Markdown) files. This is the secret sauce for tools like **Obsidian**.

> [!SUCCESS] The Numbered Note-Taking Workflow
> By numbering these files, they will always stay in this exact order in your note-taking app sidebar, creating a perfect, step-by-step workflow:
> 1. **`1. Administrative Information.md`**: Client contacts and project goals.
> 2. **`2. Scoping Information.md`**: The exact IPs and rules you are allowed to test.
> 3. **`3. Activity Log.md`**: A daily diary of what you did (e.g., "Day 1: Ran Nmap on 10.10.10.x").
> 4. **`4. Payload Log.md`**: A record of every custom payload you used and where you put it.
> 5. **`5. OSINT Data.md`**: Notes on emails, domains, or employees found online.
> 6. **`6. Credentials.md`**: A master list of every username/password/hash you find.
> 7. **`7. Web Application Research.md`**: Notes on interesting websites, directories, or default logins you tried.
> 8. **`8. Vulnerability Scan Research.md`**: Notes on what you tried based on automated scanner results.
> 9. **`9. Service Enumeration Research.md`**: Notes on specific ports (like SSH, SMB, RDP) and what you tried against them.
> 10. **`10. AD Enumeration Research.md`**: Step-by-step notes on Active Directory attacks (users, groups, trusts).
> 11. **`11. Attack Path.md`**: The "Story". A draft of the step-by-step chain of how you got from zero to Domain Admin.
> 12. **`12. Findings.md`**: A high-level summary list of all vulnerabilities to be written up.

---

### ⚠️ Active Directory & Pivoting Context
> [!ATTENTION] Why This Matters for AD and Pivoting
> When you are deep inside an Active Directory environment or pivoting through multiple machines, things get chaotic fast. 
> - If you find a password in `6. Credentials.md`, you know exactly where to look.
> - If you run a massive BloodHound scan, you know it goes straight into `Evidence/Scans/AD Enumeration`, keeping your main `Notes` folder clean and fast.
> - If you need to prove *how* you moved from Machine A to Machine B, you open `11. Attack Path.md` and paste your Tmux log from `Logging output`.

---

### 🎓 Final Exam Check

> [!QUESTION] Self-Test: Do you understand the map?
> 1. If you need to show your boss the raw Nmap scan you ran on Day 1, which folder do you open? *(Answer: `Evidence/Scans/Service`)*
> 2. If you want to write down the steps of how you cracked the Administrator password, which numbered note do you update? *(Answer: `11. Attack Path.md` or `12. Findings.md`)*
> 3. Why are the files in the `Notes` folder numbered (1, 2, 3...)? *(Answer: To force the note-taking app to keep them in a logical, step-by-step order, acting as a guided workflow).*

> [!DONE] Action Item
> - [ ] Open your terminal.
> - [ ] Copy and paste this exact command to create this structure on your own machine right now:
>   ```bash
>   mkdir -p Practice_Test/{Admin,Deliverables,Evidence/{Findings,Scans/{Vuln,Service,Web,'AD Enumeration'},Notes,OSINT,Wireless,'Logging output','Misc Files'},Retest}
>   ```
> - [ ] Run `tree Practice_Test` to see your own beautiful, organized filing cabinet come to life!

Does this breakdown make the folder structure and the `.md` files make sense now? Let me know if any specific folder still feels confusing!

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ REPORT_HUB]]  ·  Manual home → [[README]]

