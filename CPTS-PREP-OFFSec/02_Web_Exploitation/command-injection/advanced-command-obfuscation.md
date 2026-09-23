```markdown
---
tags:
  - cpts
  - penetration-testing
  - "command-obfuscation"
date: "{{DATE}}"
status: complete
difficulty: intermediate
---

# Advanced Command Obfuscation

> **🎯 Objective:** Learn advanced techniques to bypass Web Application Firewalls (WAFs) and sophisticated filtering mechanisms.

---

## 📋 Overview

In some instances, we may be dealing with advanced filtering solutions like WAFs, and basic evasion techniques may not work. This section covers more advanced techniques for such occasions:

- Basic obfuscation fails
- WAF detection is sophisticated
- Multiple filter layers are present
- Custom filtering solutions are deployed

**Key Concepts:**
- Case Manipulation
- Reversed Commands
- Encoded Commands
- Wildcard Obfuscation
- Integer Expansion
- Output Redirection
- Environment Variable Exploitation

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV -O <target_ip>
```

### Service-Specific Enumeration
```bash
curl -X GET http://<target_ip>/path/to/service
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
| Basic obfuscation fails | Low impact, but may indicate a need for advanced techniques | Medium |
| WAF detection is sophisticated | High impact, as basic evasion won't work | High |
| Multiple filter layers are present | High impact, requires layered approach to bypass filters | High |
| Custom filtering solutions are deployed | High impact, requires unique obfuscation methods | High |

### Misconfiguration Checklist
- [ ] Basic quote obfuscation fails
- [ ] WAF detection is sophisticated
- [ ] Multiple filter layers are present
- [ ] Custom filtering solutions are deployed

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Case Manipulation
```bash
# Original command
whoami

# Case-manipulated variations (all work)
WHOAMI
WhOaMi
wHoAmI
WhoAMI
```

### Attack Vector 2: Reversed Commands
```bash
# Original: whoami
# Reversed: imaohw
$(rev<<<'imaohw')
```

### Attack Vector 3: Encoded Commands
```bash
# Base64 encoding
echo -n 'whoami' | base64
iA==

# Decoding and executing
bash<<<$(base64 -d <<< iA==)
21y4d
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
whoami && id
sudo -l
```

### Persistence & Lateral Movement
```bash
# Create a backdoor script
echo 'while true; do sleep 3600; done;' > /tmp/backdoor.sh
chmod +x /tmp/backdoor.sh
nohup /tmp/backdoor.sh &
```

---

## 🗺️ Exam Mental Model

```text
Advanced Command Obfuscation
├── Case Manipulation
│   ├── Windows: case-insensitive
│   └── Linux: case-sensitive, use tr or bash parameter expansion
├── Reversed Commands
│   ├── Linux: rev command
│   └── Windows: PowerShell substring and join
├── Encoded Commands
│   ├── Base64 encoding (Linux/Windows)
│   └── Hex encoding (xxd)
└── Alternative Techniques
    ├── Wildcard Obfuscation
    ├── Integer Expansion
    ├── Output Redirection
    └── Environment Variable Exploitation
```

> [!SUCCESS] Advanced Command Obfuscation Rule of Thumb
> Use a layered approach, starting with basic techniques and moving to more complex methods as needed.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Case Manipulation | Monitor for unusual case variations in logs | Implement strict case sensitivity checks |
| Reversed Commands | Detect reversed strings in input | Use string normalization before processing commands |
| Encoded Commands | Decode and inspect payloads | Employ multi-layered decoding and filtering |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Basic obfuscation techniques may fail against sophisticated WAFs.
> 2. Layered approach is essential for bypassing multiple filter layers.
> 3. Use a combination of case manipulation, reversed commands, and encoding to evade detection.

---

## 🔗 Related Topics

- [[command-injection]]
- [[web-application-firewalls]]
- [[penetration-testing-strategies]]

---

## 🧪 Practice

- [ ] HTB Room: Advanced Obfuscation
- [ ] CTF Challenge: WAF Bypass
- [ ] Reproduce exploit manually without tools
```