---
tags:
  - cpts
  - penetration-testing
  - dictionary-brute-force
  - password-spraying
  - hydra
  - cme
date: "2026-08-14"
status: complete
difficulty: intermediate
---

# ⚔️ Dictionary & Brute Force Attacks

> [!ABSTRACT] Objective
> Understand and execute dictionary and brute force attacks to identify weak credentials across various authentication mechanisms.

> [!INFO] Overview
> Dictionary and brute force attacks are methods used to crack passwords by systematically trying a large number of password candidates. These techniques are commonly employed against authentication mechanisms like SSH, RDP, SMB, and web applications.
> 
> **Key Concepts:**
> - **Dictionary attack:** Using a predefined list of common passwords.
> - **Brute force attack:** Trying every possible character combination.
> - **Credential stuffing:** Using leaked username:password pairs from other breaches.
> - **Password spraying:** Trying one common password against many usernames to avoid lockouts.

---

## 🔍 Phase 1: Discovery & Enumeration

> [!EXAMPLE] Initial Reconnaissance
> ```bash
> # Nmap NSE scripts for brute forcing specific services
> nmap -sV --script=ftp-brute,ssh2-brute,http-brute,https-brute <TARGET_IP>
> ```

> [!EXAMPLE] Service-Specific Enumeration
> ```bash
> # Hydra for SSH
> hydra -L users.txt -P rockyou.txt ssh://<TARGET_IP>:22
> 
> # CrackMapExec (NetExec) for SMB shares
> crackmapexec smb <TARGET_IP> -u users.txt -p passwords.txt --shares
> ```

> [!ATTENTION] High-Value Targets to Search For (Post-Access/Share Access)
> Once you gain access to a share or system, hunt for these files to find more credentials:
> 
> | File/Artifact | Why It Matters |
> |---|---|
> | `creds.txt` / `credentials.xml` | Plaintext credentials |
> | `backup.zip` / `*.bak` / `*.old` | Forgotten sensitive data |
> | `KeePass (*.kdbx)` | Password database |
> | `web.config` / `config.php` | DB connection strings |
> | `groups.xml` / `services.xml` | GPP Password (cpassword) |
> | `id_rsa` / `id_ed25519` | SSH private keys |
> | `database.yml` / `.env` | Framework DB configs |
> | `*.vpn` / `*.ovpn` | VPN profiles |
> | `unattend.xml` / `sysprep.inf` | Windows unattend creds |
> | `NTDS.dit` / `SAM` / `SYSTEM` | Domain hash extraction |

> [!TIP] Keyword Search Strategy
> Always grep for these keywords in downloaded files or mounted shares:
> ```text
> password | passwd | pwd | secret | token | key | credential
> conn | connect | auth | login | admin | root | backup
> ```

---

## 💥 Phase 2: Vulnerability Identification

> [!CHECK] Common Findings Matrix
> | Finding | Impact | Severity |
> |---|---|---|
> | **Weak passwords** | Unauthorized access to systems and services | High |
> | **Default credentials in use** | Immediate compromise of critical systems | Critical |
> | **Insecure password storage** | Exposure of sensitive data (plaintext configs) | Medium |

> [!TODO] Misconfiguration Checklist
> - [ ] Use of default or weak passwords
> - [ ] Lack of account lockout policies
> - [ ] Exposed administrative interfaces without proper authentication

---

## ⚔️ Phase 3: Exploitation

> [!EXAMPLE] Attack Vector 1: SSH Dictionary Attack
> ```bash
> hydra -L users.txt -P rockyou.txt ssh://<TARGET_IP>:22
> ```

> [!EXAMPLE] Attack Vector 2: SMB Brute Force / Password Spraying
> ```bash
> crackmapexec smb <TARGET_IP> -u users.txt -p passwords.txt --shares
> ```

> [!CAUTION] Attack Vector 3: Web Application Password Spraying
> ```bash
> hydra -L users.txt -P rockyou.txt http[s]://<TARGET_IP>/login.php POST /path/to/login=login HTTP/1.0
> ```
> *Note: The syntax above is conceptual. In practice, Hydra's `http-post-form` requires the exact POST body and failure string. Always capture the exact POST request in Burp Suite to format it as `"/login.php:user=^USER^&pass=^PASS^:F=Invalid"`, otherwise Hydra will report false positives.*

---

## 🧠 Phase 4: Post-Exploitation

> [!EXAMPLE] Privilege Escalation Paths
> ```bash
> # Check sudo rights
> sudo -l
> 
> # Find SUID binaries
> find / -type f -perm -4000 -exec ls -ld {} \; 2>/dev/null
> ```

> [!EXAMPLE] Persistence & Lateral Movement
> ```bash
> # Dump hashes via SMB
> crackmapexec smb <TARGET_IP> -u compromised_user -p compromised_password --get-userhashes
> 
> # Kerberoasting via SMB/CME
> crackmapexec smb <TARGET_IP> -d domain.local -u compromised_user -p compromised_password --kerberoast
> ```

---

## 🗺️ Exam Mental Model

> [!INFO] Attack Flow
> ```text
> Dictionary & Brute Force Attacks 
>  ├─ Reconnaissance (Identify Auth Portals)
>  ├─ Enumeration (Gather Usernames)
>  ├─ Vulnerability Identification (Check Lockout Policies)
>  ├─ Exploitation (Spray vs Brute Force)
>  └─ Post-Exploitation (Lateral Movement)
> ```

> [!SUCCESS] Dictionary & Brute Force Rule of Thumb
> **Always start with a dictionary attack (or password spray) before resorting to pure brute force.** Pure brute force is inefficient, noisy, and highly likely to trigger account lockouts or WAF rate limiting.

---

## 🛡️ Defensive Perspective

> [!CHECK] Detection & Mitigation
> | Attack | Detection | Mitigation |
> |---|---|---|
> | **Weak passwords** | IDS/SIEM monitoring for high volumes of failed login attempts | Enforce strong password policies and multi-factor authentication (MFA) |
> | **Default credentials** | Regular audits of system configurations and vendor baselines | Force password change on first login; disable default accounts |

---

## 📚 Key Takeaways

> [!TLDR] Must Remember
> 1. **Dictionary attacks** are more efficient than brute force but require a high-quality, targeted wordlist (e.g., `rockyou.txt`, seasonal lists).
> 2. **Brute force attacks** can be extremely time-consuming and may trigger account lockouts, IP bans, or rate limiting.
> 3. **Password Spraying** is the safest approach against Active Directory and enterprise web apps to avoid locking out users.
> 4. Use tools like **Hydra** (for general protocols/web) and **CrackMapExec/NetExec** (for SMB/WinRM/MSSQL) for automated attacks.

---

## 🔗 Related Topics

> [!INFO] Cross-References
> - [[Authentication Mechanisms]]
> - [[Password Cracking Techniques]]
> - [[Account Lockout Policies]]
> - [[Active Directory Password Spraying]]

---

## 🧪 Practice

> [!TODO] Lab Exercises
> - [ ] HTB Room: Dictionary & Brute Force
> - [ ] CTF Challenge: Password Spraying
> - [ ] Reproduce exploit manually without tools (e.g., write a custom bash/python script to brute force a basic HTTP form)