

---

### 📋 Part 2: The Cheat Sheet

---
tags:
  - cpts
  - penetration-testing
  - "Active Directory"
  - "Enumeration"
date: "2026-09-03"
status: complete
difficulty: intermediate
---

# Working with CrackMapExec Modules

> **🎯 Objective:** Master the discovery, execution, and customization of CME modules to automate complex Active Directory enumeration tasks.

---

## 📋 Overview

CrackMapExec modules are Python scripts that extend the base functionality of a protocol. They automate common post-exploitation and enumeration tasks (like finding LAPS passwords, checking Machine Account Quotas, or hunting for credentials in user descriptions).

**Key Concepts:**
- Module Discovery (`-L`) and Option Checking (`--options`)
- The `-M` (Module) and `-o` (Option) flags
- Reading source code to understand default behaviors
- Installing custom/community modules

---

## 🔍 Phase 1: Discovery & Preparation

### 1. List Available Modules
```bash
# View all modules available for a specific protocol (e.g., LDAP)
crackmapexec ldap -L
```

### 2. Check Module Options
```bash
# Check if a module accepts custom parameters (e.g., user-desc)
crackmapexec ldap -M user-desc --options

# Check a module with no options (e.g., MAQ)
crackmapexec ldap -M MAQ --options
```

> [!WARNING] LDAP FQDN Requirement
> LDAP modules **will fail** if you use an IP address. You must resolve the domain name. Add it to `/etc/hosts` if necessary:
> `echo "10.129.203.121 dc01.inlanefreight.htb" | sudo tee -a /etc/hosts`

---

## 💥 Phase 2: Execution & Customization

### Example: The `user-desc` Module
This module queries Active Directory for user descriptions, searching for potential leaked credentials.

#### Step A: Run with Default Settings
```bash
crackmapexec ldap dc01.inlanefreight.htb -u grace -p 'Inlanefreight01!' -M user-desc
```
*Note: The console will only display matches, but ALL descriptions are saved to `~/.cme/logs/UserDesc-<IP>-<Timestamp>.log`.*

#### Step B: Find Default Keywords (Source Code Trick)
If you don't know what the module is filtering for, check the source code:
```bash
cat cme/modules/user_description.py | grep -i "self.keywords"
# Output reveals defaults: {'pass', 'creds', 'creden', 'key', 'secret', 'default'}
```

#### Step C: Override Defaults with Custom Options (`-o`)
Use Metasploit-style `KEY=value` syntax to change the module's behavior.
```bash
# Search specifically for 'pwd' and 'admin' instead of the defaults
crackmapexec ldap dc01.inlanefreight.htb -u grace -p 'Inlanefreight01!' -M user-desc -o KEYWORDS=pwd,admin
```

---

## ⚔️ Phase 3: Using Custom / Community Modules

If a useful module isn't in the default `-L` list, you can manually add it.

### 1. Download the Module
```bash
cd /path/to/CrackMapExec/cme/modules/
wget https://raw.githubusercontent.com/Porchetta-Industries/CrackMapExec/master/cme/modules/groupmembership.py
```

### 2. Execute the Custom Module
```bash
# Query which groups a specific user belongs to
crackmapexec ldap dc01.inlanefreight.htb -u grace -p 'Inlanefreight01!' -M groupmembership -o USER=julio
```
*Output Example: `User: julio is member of following groups: Server Operators, Domain Admins, Domain Users`*

---

## 🗺️ Exam Mental Model

```text
Identify Goal -> List Modules (-L) -> Check Options (--options) -> Execute (-M) -> Customize if needed (-o KEY=value) -> Review Console & Log Files.
```

> [!SUCCESS] Module Rule of Thumb
> Always check the `~/.cme/logs/` directory after running an enumeration module. The console output is often filtered for readability, but the log file contains the raw, unfiltered data you need.

---

## 🛡️ Defensive Perspective

| Attack / Activity | Detection | Mitigation |
|---|---|---|
| Mass LDAP Description Queries | SIEM alerts on high-volume LDAP search requests targeting the `description` attribute. | Remove sensitive data from AD description fields; implement strict LDAP query logging. |
| Custom Module Execution | Unusual process execution chains (e.g., `python3` spawning unexpected network connections to port 389). | Restrict execution of unauthorized Python scripts on pentest machines; monitor for known CME module artifacts. |
| Privilege Discovery | Alerts on low-privileged accounts querying high-value group memberships (e.g., Domain Admins). | Implement Just-In-Time (JIT) administration and restrict delegation. |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `-L` to list modules and `--options` to see how to configure them.
> 2. The `-M` flag specifies the module, and the `-o` flag passes `KEY=value` arguments to it.
> 3. If a module's default behavior is a mystery, `grep` the Python source code in the `cme/modules/` directory.
> 4. CME console output is often filtered; the `~/.cme/logs/` directory holds the complete, unfiltered results.
> 5. You can manually drop `.py` files into the `cme/modules/` folder to add community or custom modules.

---

## 🔗 Related Topics

- [[Active Directory: LAPS Enumeration]]
- [[Active Directory: Machine Account Quota (MAQ)]]
- [[CrackMapExec: Custom Module Development]]
- [[Post-Exploitation: BloodHound Data Collection]]

---

## 🧪 Practice

- [ ] List all available modules for the SMB and LDAP protocols.
- [ ] Run the `user-desc` module, then manually inspect the generated log file in `~/.cme/logs/`.
- [ ] Use the `-o` flag to change the `KEYWORDS` parameter to search for a specific term (e.g., `backup`).
- [ ] Download the `groupmembership.py` module and use it to check if a target user is a member of "Domain Admins".
```

Let me know if you are ready for the next section, or if you want to explore how to write your own simple CME module from scratch!