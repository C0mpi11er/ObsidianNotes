You are absolutely right. **SecLists** is the undisputed king of wordlists for penetration testing. It is meticulously maintained and categorized, making it infinitely better than relying on scattered, outdated text files.

However, SecLists is **massive**. The biggest "gotcha" for pentesters is staring at a folder with 5,000 files and not knowing which one to use, or trying to feed a 20-million-line CSV directly into Hydra and crashing their machine.

Here is your **Ultimate SecLists Credential & Brute-Force Cheat Sheet**, organized exactly by attack phase and application type.

---

```markdown
---
tags:
  - cpts
  - seclists
  - brute-force
  - password-spraying
  - cheat-sheet
date: "2026-08-13"
status: complete
---

# 📚 The Ultimate SecLists Credential Arsenal

> **🎯 Objective:** Leverage the SecLists repository to execute targeted default credential checks, password spraying, and brute-force attacks against enterprise applications without triggering account lockouts.

> [!TIP] Finding SecLists on Your System
> On Kali Linux, SecLists is located at: `/usr/share/seclists/`
> On Parrot/Garuda/Custom builds, it might be at: `/usr/share/wordlists/seclists/`
> *Pro-Tip:* If you ever lose it, just type `locate seclists` or `find / -name "SecLists" -type d 2>/dev/null`.

---

## 🏆 1. The "Holy Grail" Default Credentials
Before brute-forcing, **always** check default credentials. Many enterprise apps (Tomcat, PRTG, Jenkins, routers) are shipped with hardcoded defaults that admins forget to change.

### The Master CSV (The Ultimate Database)
This single file contains thousands of default vendor credentials. **Do not feed this directly into Hydra.** It's a CSV and Hydra will choke on the formatting.
* **Path:** `/usr/share/seclists/Passwords/Default-Credentials/default-passwords.csv`

**How to use it like a pro:** Use `grep` and `awk` to extract *only* the passwords for the specific app you are attacking.
```bash
# Search for Tomcat defaults and extract just the passwords
grep -i "tomcat" /usr/share/seclists/Passwords/Default-Credentials/default-passwords.csv | cut -d ',' -f 3 > tomcat_pass.txt

# Search for Jenkins defaults
grep -i "jenkins" /usr/share/seclists/Passwords/Default-Credentials/default-passwords.csv | cut -d ',' -f 3 > jenkins_pass.txt
```

### Protocol-Specific Default Lists
If you are attacking a specific protocol, SecLists has pre-cleaned lists:
| Protocol | SecLists Path |
|---|---|
| **SSH** | `Passwords/Default-Credentials/ssh-betterdefaultpasslist.txt` |
| **FTP** | `Passwords/Default-Credentials/ftp-betterdefaultpasslist.txt` |
| **Telnet** | `Passwords/Default-Credentials/telnet-betterdefaultpasslist.txt` |
| **MySQL/MSSQL** | `Passwords/Default-Credentials/mysql-betterdefaultpasslist.txt` |
| **Oracle DB** | `Passwords/Default-Credentials/oracle-betterdefaultpasslist.txt` |

---

## 🎯 2. Password Spraying (The Anti-Lockout Method)
> [!WARNING] CPTS Exam Survival Rule
> **NEVER** brute-force a single username with a massive wordlist against an enterprise app (like OWA, Jira, or Active Directory). You *will* trigger an account lockout policy and fail the exam.
> **Instead, use Password Spraying:** Test *one* common password against *many* usernames.

### The Best "Spray" Passwords (Real-World Common Passwords)
These are the most commonly used passwords in corporate environments.
| List Name | SecLists Path | Use Case |
|---|---|---|
| **Top 100** | `Passwords/Common-Credentials/10-million-password-list-top-100.txt` | Quick sanity check / initial spray. |
| **Top 500** | `Passwords/Common-Credentials/10-million-password-list-top-500.txt` | Standard corporate spray. |
| **Top 10,000** | `Passwords/Common-Credentials/10-million-password-list-top-10000.txt` | Deep spray (use carefully). |
| **2023/2024 Trends** | `Passwords/Common-Credentials/ten-thousand-rockyou.txt` | Modern variations (e.g., `Summer2024!`). |

### Seasonal & Corporate Patterns
Admins often force password rotations, resulting in predictable patterns.
* **Path:** `Passwords/Common-Credentials/` (Look for files like `cirt-default-passwords.txt` or custom seasonal lists).
* *Pro-Tip:* Generate your own seasonal list using `crunch` or `hashcat` rules (e.g., `Spring2024!`, `Companyname123!`).

---

## 👥 3. Username Enumeration & Harvesting
You can't spray passwords if you don't have a good user list. 

### Standard Admin & Service Accounts
Use these to find default administrative or service accounts on web apps and databases.
| List Name | SecLists Path | Use Case |
|---|---|---|
| **Top Admin Usernames** | `Usernames/top-usernames-shortlist.txt` | Quick check for `admin`, `root`, `sysadmin`, `test`. |
| **Top 1000 Users** | `Usernames/xato-net-10-million-usernames-dup.txt` | Broad enumeration for web apps. |
| **Service Accounts** | `Usernames/Names/names.txt` | Finding `svc_sql`, `backup_admin`, `jenkins_svc`. |

### Active Directory / Corporate Names
If you are attacking an internal corporate network (CPTS focus), you need real human names, not just "admin".
* **Path:** `Usernames/Names/names.txt` (First names)
* **Path:** `Usernames/Names/famnames.txt` (Last names)
* *Pro-Tip:* Use a tool like `username-anarchy` or `smuggler` combined with LinkedIn scraping to generate `firstname.lastname` formats, then spray those against SMB/Exchange.

---

## 💥 4. Brute-Forcing (When You Have a Specific Target)
If you have a specific, non-lockout-prone target (like a local MySQL database, a standalone Tomcat server, or an FTP server), you can use heavier lists.

### The "Heavy Hitters"
| List Name | SecLists Path | Size | Use Case |
|---|---|---|---|
| **RockYou** | `Passwords/Leaked-Databases/rockyou.txt` | 14M | The classic. Good for old hashes and standalone apps. |
| **10 Million** | `Passwords/Common-Credentials/10-million-password-list.txt` | 10M | Modern replacement for RockYou. |
| **Probable-Wordlists** | `Passwords/probable-wordlists/` | Varies | Grouped by length and probability. Incredible for targeted attacks. |

### Leaked Databases (The "Gotcha" Goldmine)
Sometimes the target app was breached years ago, and the admins reused the passwords. SecLists includes actual leaked databases.
* **Adobe 100k:** `Passwords/Leaked-Databases/adobe100k.txt`
* **PHPBB:** `Passwords/Leaked-Databases/phpbb.txt`
* **LinkedIn:** `Passwords/Leaked-Databases/linkedin.txt`

---

## 🛠️ 5. Execution: Command Cheat Sheet

### Hydra (Web Apps & Basic Auth)
```bash
# Spraying Top 100 passwords against a list of users on a Web App (e.g., Jenkins)
hydra -L /usr/share/seclists/Usernames/top-usernames-shortlist.txt \
      -P /usr/share/seclists/Passwords/Common-Credentials/10-million-password-list-top-100.txt \
      target.com http-post-form "/login:j_username=^USER^&j_password=^PASS^:F=Invalid"

# Brute-forcing Tomcat Manager (Basic Auth)
hydra -L /usr/share/seclists/Passwords/Default-Credentials/tomcat_users.txt \
      -P /usr/share/seclists/Passwords/Default-Credentials/tomcat_pass.txt \
      target.com http-get /manager/html
```

### NetExec / CrackMapExec (SMB / Active Directory)
```bash
# Password Spraying SMB (Crucial for CPTS)
netexec smb target.com \
        -u /usr/share/seclists/Usernames/names.txt \
        -p /usr/share/seclists/Passwords/Common-Credentials/10-million-password-list-top-100.txt \
        --continue-on-success
```

### Kerbrute (Active Directory User Enumeration)
```bash
# Enumerate valid AD users without triggering lockouts
kerbrute userenum -d inlanefreight.local \
                  /usr/share/seclists/Usernames/xato-net-10-million-usernames-dup.txt \
                  --dc 10.129.201.50
```

### FFUF (Web Directory & Parameter Fuzzing)
```bash
# Fuzzing for hidden API endpoints or admin panels
ffuf -u "http://target.com/FUZZ" \
     -w /usr/share/seclists/Discovery/Web-Content/common.txt \
     -mc 200,301,302,403
```

---

## 🧠 The "Gotchas" of Using SecLists

1. **The `rockyou.txt` Gotcha:** On Kali, `rockyou.txt` is shipped as a `.txt.gz` archive. If Hydra gives you an error, you forgot to extract it!
   * **Fix:** `sudo gzip -d /usr/share/wordlists/rockyou.txt.gz`
2. **The CSV Gotcha:** Never feed `default-passwords.csv` directly into a tool that expects a flat text file. The commas and quotes will break the HTTP requests. Always `grep` and `cut` it first.
3. **The Encoding Gotcha:** Some SecLists files contain weird characters or trailing spaces. If Hydra is failing mysteriously, clean your wordlist first:
   * **Fix:** `cat wordlist.txt | tr -d '[:space:]' | sort -u > clean_wordlist.txt`
4. **The "Too Fast" Gotcha:** If you use the `10-million` list with 50 threads against a web app, the WAF (Web Application Firewall) will block your IP after 10 seconds. 
   * **Fix:** Use the `Top 100` or `Top 500` list first. If you must use a big list, add a delay (e.g., `-W 1` in Hydra or `--threads 2` in NetExec).
```

### 💡 How to use this during the exam:
When you identify a service (e.g., an exposed Jenkins server on 8080), **do not immediately launch `rockyou.txt`**. 

1. Go to **Section 1**, `grep` the master CSV for "Jenkins", and try those 5-10 specific default passwords.
2. If that fails, go to **Section 2**, grab the `Top-100` list, and do a quick password spray against `admin`, `root`, and `jenkins`.
3. Only if both of those fail do you move to a heavy brute-force list.

This methodology will save you hours of waiting for Hydra to finish, and more importantly, it will keep you from locking out the domain admin account on the CPTS exam!