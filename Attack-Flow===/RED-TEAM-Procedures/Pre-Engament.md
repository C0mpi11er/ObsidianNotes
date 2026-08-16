---
tags:
  - cpts
  - methodology
  - pre-engagement
  - scoping
  - setup
date: "2026-08-16"
status: complete
difficulty: beginner
---

# 📋 1. Pre-Engagement Guidelines

> [!CAUTION] The Golden Rule
> **⚠️ Always have written authorization before testing anything.** 
> *Never begin any reconnaissance, scanning, or exploitation without explicit, signed permission from the system owner.*

---

## 🎯 Scope Definition

> [!CHECK] Scope Definition Checklist
> - [ ] Obtain signed **Rules of Engagement (RoE)** / Statement of Work
> - [ ] Define **IP ranges, domains, and applications** in scope
> - [ ] Identify **out-of-scope systems** (production DBs, third-party services)
> - [ ] Confirm **engagement type**: Black-box / Grey-box / White-box
> - [ ] Agree on **testing windows** (business hours vs. after-hours)
> - [ ] Establish **emergency contact / abort procedure**
> - [ ] Confirm **data handling** and confidentiality terms

---

## 🛠️ Environment Setup

> [!CHECK] Setup Checklist
> - [ ] Set up **isolated attack VM** (Kali Linux / Parrot OS)
> - [ ] Configure **VPN** to client network if needed
> - [ ] Create organised **note-taking structure** (Obsidian / CherryTree / Notion)
> - [ ] Create **folder structure**: `recon/`, `scans/`, `exploits/`, `loot/`, `screenshots/`, `report/`
> - [ ] Start **logging all terminal sessions**: `script -a pentest_$(date +%F).log`
> - [ ] Set up **listener infrastructure** (Metasploit handler, netcat, etc.)