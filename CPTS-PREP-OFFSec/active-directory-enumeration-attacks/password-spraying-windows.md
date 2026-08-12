```markdown
---
tags:
  - cpts
  - penetration-testing
  - windows-password-spraying
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# Internal Password Spraying - from Windows

> **🎯 Objective:** Understand how to leverage PowerShell-based tools for password spraying in a domain-joined Windows environment.

## 📋 Overview

When operating from a domain-joined Windows host, password spraying becomes significantly more powerful and automated. The **DomainPasswordSpray.ps1** tool leverages domain context to automatically generate user lists, query password policies, and intelligently avoid account lockouts while maximizing attack efficiency.

**Key Concepts:**
- Domain integration
- Fine-grained control over spray attempts
- Policy awareness

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# RDP to target machine
xfreerdp /v:TARGET_IP /u:htb-student /p:Academy_student_AD!

# Access PowerShell as Administrator
powershell -Command "cd C:\Tools; Import-Module .\DomainPasswordSpray.ps1"
```

### Service-Specific Enumeration
```bash
Invoke-DomainPasswordSpray -Password Welcome1 -OutFile spray_success -ErrorAction SilentlyContinue
```

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Weak password policies | High | Critical |
| Lack of multi-factor authentication (MFA) | Medium | High |
| Inadequate account lockout thresholds | Low | Medium |

### Misconfiguration Checklist
- [ ] Weak or default passwords in use
- [ ] No MFA enforced for critical accounts
- [ ] Insufficient account lockout policies

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: DomainPasswordSpray.ps1
```powershell
Invoke-DomainPasswordSpray -Password Welcome1 -OutFile spray_success -ErrorAction SilentlyContinue
```

### Attack Vector 2: Kerbrute
```cmd
kerbrute.exe passwordspray -d inlanefreight.local --dc DC_IP users.txt Winter2022
```

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```powershell
# Test discovered credentials against multiple services
net use \\DC_IP\IPC$ /user:DOMAIN\USERNAME PASSWORD
mstsc /v:TARGET_IP /u:USERNAME /p:PASSWORD
```

### Persistence & Lateral Movement
```powershell
# Use credentials for further domain enumeration
Test-WSMan -ComputerName TARGET -Credential $cred
```

## 🗺️ Exam Mental Model

```text
Windows Password Spraying -> DomainPasswordSpray.ps1 -> Kerbrute -> Credential Validation -> Privilege Escalation
```

> [!SUCCESS] Windows Password Spraying Rule of Thumb
> Always validate discovered credentials against multiple services to confirm their validity.

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak password policies | Monitor for common passwords in failed login attempts | Implement strong password complexity requirements |
| Lack of MFA | Event ID 4625 monitoring | Enable multi-factor authentication for critical accounts |
| Insufficient lockout thresholds | Account lockout threshold analysis | Configure progressive delays and manual unlock procedures |

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. DomainPasswordSpray.ps1 leverages domain context to automatically generate user lists.
> 2. Kerbrute is an alternative tool for password spraying in Windows environments.
> 3. Validate discovered credentials against multiple services post-exploitation.

## 🔗 Related Topics

- [[Windows Privilege Escalation]]
- [[Kerberos Attacks]]
- [[Password Spraying Techniques]]

---

## 🧪 Practice

- [ ] HTB Room: Winter2022
- [ ] CTF Challenge: PasswordSprayCTF
```

This formatted content adheres to the provided template and includes all necessary sections with relevant commands, findings, and key takeaways for exam preparation.