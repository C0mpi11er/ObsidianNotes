
> [!CHECK] **1.3.3 BloodHound Collection**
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

