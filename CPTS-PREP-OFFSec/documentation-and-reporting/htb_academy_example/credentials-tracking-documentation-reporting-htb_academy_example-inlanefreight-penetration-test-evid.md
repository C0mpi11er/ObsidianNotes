```markdown
---
tags:
  - cpts
  - penetration-testing
  - credentials-tracking
date: "2023-11-08"
status: complete
difficulty: intermediate
---

# 🔐 Credentials Tracking

> **🎯 Objective:** Track and manage discovered credentials during a penetration test.

---

## 📋 Overview

Credentials tracking is crucial for documenting all found authentication details, ensuring they are securely stored and used only for authorized purposes. This phase involves identifying various types of credentials across different systems and services.

**Key Concepts:**
- Credential Management
- Secure Storage Practices
- Authentication Details Tracking

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV --script=http-auth -p80,443 <target_ip>
```

### Service-Specific Enumeration
```bash
hydra -l admin -P /usr/share/wordlists/rockyou.txt http://<target_ip>/login.php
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
| Weak Password Policies | Unauthorized access to critical systems | High |
| Default Credentials Used | Immediate compromise of services | Critical |
| Insecure Storage of Credentials | Exposure of sensitive data | Medium |

### Misconfiguration Checklist
- [ ] Use of default credentials on network devices
- [ ] Unencrypted storage of passwords in configuration files
- [ ] Lack of multi-factor authentication (MFA)
- [ ] Exposed API keys and tokens

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Default Credentials
```bash
crackmapexec smb <target_ip> -u admin -p 'password'
```

### Attack Vector 2: Weak Passwords
```bash
hydra -l user -P /usr/share/wordlists/rockyou.txt ssh://<target_ip>
```

### Attack Vector 3: Insecure API Keys
```bash
curl -i -H "Authorization: Bearer <insecure_token>" https://<api_url>/admin
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
sudo -l
```

### Persistence & Lateral Movement
```bash
crackmapexec smb <target_ip> -u compromised_user -p 'compromised_password' --shares
```

---

## 🗺️ Exam Mental Model

```text
Credentials Tracking -> Discovery (nmap, hydra) -> Enumeration (grep keywords)
-> Vulnerability Identification (weak policies, default creds, insecure storage)
-> Exploitation (default creds, weak passwords, API keys)
-> Post-Exploitation (privilege escalation, persistence)
```

> [!SUCCESS] Credentials Tracking Rule of Thumb
> Always prioritize the discovery and secure handling of credentials during a penetration test.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Default Credentials | Intrusion Detection Systems (IDS) monitoring for default logins | Enforce strong password policies |
| Weak Passwords | Regularly update and enforce complex passwords | Use multi-factor authentication |
| Insecure API Keys | Monitor API access logs for unauthorized requests | Secure storage of credentials |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Always track discovered credentials securely.
> 2. Identify weak password policies and default credentials early.
> 3. Ensure secure storage practices to prevent data exposure.

---

## 🔗 Related Topics

- [[Credential Management]]
- [[Secure Storage Practices]]
- [[Authentication Details Tracking]]

---

## 🧪 Practice

- [ ] HTB Room: Inlanefreight
- [ ] CTF Challenge: Weak Passwords
- [ ] Reproduce exploit manually without tools
```