---
tags:
  - cpts
  - penetration-testing
  - iis-tilde-enumeration

date: "{{DATE}}"
status: complete
difficulty: intermediate

---

# IIS Tilde Enumeration

> **🎯 Objective:** Exploit IIS short filename vulnerability to discover hidden files and directories using 8.3 format enumeration.

---

## 📋 Overview

**IIS Tilde Enumeration** exploits a vulnerability in Microsoft IIS servers where **8.3 short filenames** can be discovered using the **tilde (~) character**. This technique reveals hidden files and directories that may not be accessible through normal browsing.

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Nmap scan to identify IIS
nmap -p- -sV -sC --open TARGET

# Expected result: Microsoft IIS httpd 7.5 on port 80
```

### Service-Specific Enumeration
```bash
# Download IIS-ShortName-Scanner
# https://github.com/lijiejie/IIS_shortname_Scanner

# Run automated tilde enumeration
java -jar iis_shortname_scanner.jar 0 5 http://TARGET/

# Expected findings:
# - ASPNET~1 (directory)
# - UPLOAD~1 (directory)  
# - TRANSF~1.ASP (file)
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `creds.txt` / `credentials.xml` | Plaintext credentials |
| `backup.zip` / `*.bak` / `*.old` | Forgotten sensitive data |
| `KeePass (*.kdbx)` | Password database |
| `web.config` / `config.php` | DB connection strings |
| `groups.xml` / `services.xml` | GPP Password (cpassword) |
| `id_rsa` / `id_ed25519` | SSH private keys |
| `database.yml` / `.env` | Framework DB configs |
| `*.vpn` / `*.ovpn` | VPN profiles |
| `unattend.xml` / `sysprep.inf` | Windows unattend creds |
| `NTDS.dit` / `SAM` / `SYSTEM` | Domain hash extraction |

> [!TIP] Keyword Search Strategy
> Always grep for these keywords in downloaded files:
> ```text
> password | passwd | pwd | secret | token | key | credential
> conn | connect | auth | login | admin | root | backup
> ```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Hidden directories (admin panels, backup folders) | Exposure of sensitive administrative interfaces and data | High |
| Sensitive files (config files, source code) | Unauthorized access to critical system configurations and intellectual property | Critical |
| Development resources (test pages, debug info) | Potential exploitation through development tools and testing environments | Medium |
| Documentation (internal docs, manuals) | Disclosure of internal policies and procedures that could aid in further attacks | Low |

### Misconfiguration Checklist
- [ ] IIS 7.5 or earlier versions are running.
- [ ] 8.3 filename generation is enabled on the server.
- [ ] No restrictions on directory listing.

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Automated Discovery
```bash
# IIS-ShortName-Scanner (Java tool)
java -jar iis_shortname_scanner.jar 0 5 http://target/

# Python alternative
python iis_shortname_scan.py http://target/
```

### Attack Vector 2: Custom Wordlist Creation
```bash
# Generate targeted wordlists based on discovered prefixes
grep -r ^prefix /usr/share/wordlists/* > custom_list.txt
```

### Attack Vector 3: Full Name Brute Force
```bash
# Gobuster with discovered short names
gobuster dir -u http://target/ -w wordlist.txt -x .asp,.aspx

# Dirb alternative
dirb http://target/ wordlist.txt -X .asp,.aspx
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Use discovered credentials or sensitive files for further access
crackmapexec smb TARGET -u username -p password --shares
```

### Persistence & Lateral Movement
```bash
# Establish persistence and move laterally within the network
crackmapexec smb TARGET -u username -p password --priv
```

---

## 🗺️ Exam Mental Model

```text
IIS Tilde Enumeration
├── Service Discovery (nmap)
│   └── Identify IIS version
├── Short Filename Enumeration (java/python tool)
│   ├── Discover short filenames
│   └── Generate custom wordlists
└── Full Name Brute Force (gobuster/dirb)
    ├── Access full filenames
    └── Extract sensitive information
```

> [!SUCCESS] IIS Tilde Enumeration Rule of Thumb
> Always check for 8.3 filename generation and use tilde (~) enumeration to discover hidden resources.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Automated Discovery | Monitor HTTP requests for unusual patterns | Disable 8.3 filename generation |
| Custom Wordlist Creation | Use file integrity monitoring tools | Restrict directory listing and access controls |
| Full Name Brute Force | Implement WAF rules to block suspicious activity | Regularly patch IIS and apply security updates |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Tilde (~) enumeration can reveal hidden files and directories on IIS servers.
> 2. Use automated tools like `iis_shortname_scanner` for initial discovery.
> 3. Generate custom wordlists based on discovered prefixes to find full filenames.

---

## 🔗 Related Topics

- [[IIS Configuration]]
- [[Directory Traversal]]
- [[File Inclusion]]

---

## 🧪 Practice

- [ ] HTB Room: IIS Tilde Enumeration
- [ ] CTF Challenge: Hidden Files Revealed
- [ ] Reproduce exploit manually without tools