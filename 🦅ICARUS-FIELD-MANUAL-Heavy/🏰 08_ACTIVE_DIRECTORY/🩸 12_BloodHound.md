# 🩸 BloodHound Collection
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR]
> **WHEN:** You have any valid domain credential (or SYSTEM on a domain host) and want to map attack paths — who can reach Domain Admin, and how.
>
> **FLOW:** CHOOSE COLLECTOR → COLLECT (`-c All` / `DCOnly`) → ZIP → INGEST INTO GUI → RUN QUERIES (Shortest Paths to DA)
>
> **PRIMARY CHECKS:** `SharpHound.exe -c All` (Windows) · `bloodhound-python -c All` (Linux) · `--CollectionMethod DCOnly` (stealth)
>
> **GOAL:** Turn raw AD relationship data into an attack graph so you stop guessing and start following the shortest path to privilege.

---

> [!CHECK] **BloodHound Collection**
> - [ ] Gather AD relationship data for pathfinding and attack graph analysis.
> 
> > [!WARNING] Detection Risk
> > Full BloodHound collection is highly noisy. Use `DCOnly` or stealthier methods in monitored environments.
> > [!EXAMPLE] PowerShell Commands
> > ```powershell
> > SharpHound.exe -c All --NoSaveCache          # Default collection: gather all data, do not save cache to disk
> > SharpHound.exe --CollectionMethod DCOnly     # Stealthier collection: only query the Domain Controller, no host contact
> > SharpHound.exe --CollectionMethods All,GPOLocalGroup,CARegistry,DCRegistry,CertServices --EncryptZip --RandomizeFileNames # Comprehensive, evasive collection
> > ```
> > [!EXAMPLE] Bash Commands
> > ```bash
> > bloodhound-python -u user -p pass -d corp.local -ns 10.10.10.10 -c All --zip # Python collector: gather all data and output a ready-to-import ZIP
> > certipy find 'corp.local/user:pass@10.10.10.10' -bloodhound # Certipy: Collect AD CS data and format it for BloodHound ingestion
> > ```

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

> [!NOTE] 🔗 Related
> [[📜 13_ACL_Abuse]] · [[🤝 14_Delegation]] · [[🍖 11_Kerberoasting]]
