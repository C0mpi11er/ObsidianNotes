# AD Enumeration Toolkit
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

```bash
# ==========================================
# ACTIVE DIRECTORY ENUMERATION TOOLKIT
# ==========================================

# THE CORE CONCEPT:
# AD enumeration is about mapping relationships (Users, Groups, Computers, ACLs) 
# to find the misconfigurations that lead to Domain Admin. 

# ==========================================
# VISUALIZATION & MAPPING
# ==========================================
# BloodHound / BloodHound.py
# Purpose: Visually maps AD relationships to reveal hidden attack paths.
# Usage: Run SharpHound (C#) or BloodHound.py to collect data, import into Neo4j GUI.

# ==========================================
# COMMAND-LINE SITUATIONAL AWARENESS (Quick Wins)
# ==========================================
# PowerView (PowerShell) / SharpView (.NET)
# Purpose: Replaces built-in 'net *' commands. Gathers detailed AD data.
# Usage: Find Kerberoastable users, check current user permissions, query specific OUs.

# CrackMapExec (CME)
# Purpose: The "Swiss Army Knife" for network-wide enumeration and attacks.
# Usage: Spray passwords, dump SAM/LSA, execute commands over SMB/WMI/WinRM across the domain.

# ==========================================
# SPECIALIZED HUNTERS
# ==========================================
# Snaffler
# Purpose: Crawls the network for accessible file shares containing credentials/secrets.
# Usage: Run from a domain-joined machine to find "password", "id_rsa", ".conf" in shares.

# Group3r
# Purpose: Audits Group Policy Objects (GPOs) for security misconfigurations.
# Usage: Find GPOs that might be pushing local admin passwords or weak registry settings.

# MailSniper
# Purpose: Searches Microsoft Exchange mailboxes for sensitive keywords.
# Usage: Search for "password", "credential", or perform password spraying against OWA/EWS.

# PowerUpSQL
# Purpose: Discovers and exploits misconfigured SQL Server instances in the AD environment.
# Usage: Find SQL servers, check for sysadmin privileges, execute OS commands via SQL.

# ==========================================
# AUDITING & REPORTING
# ==========================================
# PingCastle
# Purpose: Audits AD security posture based on a risk/maturity framework.
# Usage: Generates a quick report highlighting the most critical AD misconfigurations.

# ADRecon
# Purpose: Extracts various AD data points and outputs them into an organized Excel report.
# Usage: Get a high-level summary of the domain's security state.

# ==========================================
# DEEP DIVE & CUSTOM QUERIES
# ==========================================
# windapsearch
# Purpose: Python script for automating custom LDAP queries from a non-Windows attack box.
# Usage: Enumerate users, groups, and computers with highly specific LDAP filters.

# Active Directory Explorer (AD Explorer)
# Purpose: GUI viewer and editor for the AD database.
# Usage: Navigate AD objects, take offline snapshots, and compare two snapshots to find changes.

# ==========================================
# MODULE SETUP (INLANEFREIGHT.LOCAL)
# ==========================================
# Connect to target hosts via RDP from Pwnbox:
xfreerdp /v:172.16.5.25 /u:htb-student /p:Klmcargo2

# All required tools for the exercises are pre-installed in:
C:\tools\
```

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

