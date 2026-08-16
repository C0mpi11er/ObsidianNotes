---
tags:
  - cpts
  - penetration-testing
  - "how-to-write-up-a-finding"
date: "{{DATE}}"
status: complete
difficulty: intermediate

---

# How to Write Up a Finding

> **🎯 Objective:** Learn how to document findings in a detailed, actionable manner for effective vulnerability remediation.

---

## 📋 Overview

Findings are the core of penetration testing reports. They detail discovered vulnerabilities, provide evidence of exploitation, and offer remediation guidance. Well-written findings enable technical teams to reproduce issues, validate fixes, and support post-remediation assessments.

**Key Concepts:**
- Detailed finding components
- Evidence best practices
- Remediation guidelines

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Example commands:
nmap -sV -p- <target_ip>
crackmapexec smb <target_ip> -u administrator -p '<REDACTED>'
```

### Service-Specific Enumeration
```bash
# Example commands:
hydra -l admin -P /usr/share/wordlists/rockyou.txt ssh://<target_ip>
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Weak Kerberos Authentication ("Kerberoasting") | Service account credentials can be extracted and cracked, leading to lateral movement. | High |
| Tomcat Manager Weak/Default Credentials | Unauthorized administrative access and potential remote code execution. | High |

### Misconfiguration Checklist
- [ ] Default service accounts with weak passwords
- [ ] Unrestricted management interfaces
- [ ] Missing security patches

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Kerberoasting
```bash
# Example commands:
GetUserSPNs.py -request -dc-ip <target_ip> -username administrator -hashes LM:NTLM=<REDACTED>
```

### Attack Vector 2: Tomcat Manager Weak Credentials
```bash
# Example commands:
curl -u tomcat:tomcat http://<target_ip>:8080/manager/html
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Example commands:
crackmapexec smb <target_ip> -u administrator -p '<REDACTED>' --shares
```

### Persistence & Lateral Movement
```bash
# Example commands:
crackmapexec smb <target_ip> -u administrator -p '<REDACTED>' --privs
```

---

## 🗺️ Exam Mental Model

```text
Finding Structure -> Evidence Quality -> Remediation Guidance
└──┬─────────────┐
  │            │
│ Description ├── Impact ───┐
│             │            │
└──┬─────────────┘          │
   │                        │
│ Affected Systems ───────>│ Remediation
│                         │
└──┬─────────────┐        │
   │            │        │
│ Reproduction Steps ├── References
│                   │
└──┬─────────────┘
   │
│ Optional Elements (CVE, CVSS Score)
```

> [!SUCCESS] Finding Rule of Thumb
> Ensure findings are detailed, actionable, and professionally presented.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Kerberoasting | Monitor for unusual TGS ticket requests | Enable AES encryption, implement gMSA, rotate passwords |
| Tomcat Manager Weak Credentials | Intrusion detection systems (IDS) monitoring | Change default credentials, restrict access by IP |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Detailed findings enable technical teams to reproduce and validate issues.
> 2. Evidence must be clear, defensible, and professionally presented.
> 3. Remediation recommendations should be specific and actionable.
> 7. Professional language is essential for client credibility.

---

## 🔗 Related Topics

- [[vulnerability-assessment]]
- [[CPTS-PREP-OFFSec/attacking-enterprise-networks/post-exploitation]]
- [[remediation-strategies]]

---

## 🧪 Practice

- [ ] HTB Room: Kerberoasting
- [ ] CTF Challenge: Tomcat Manager Weak Credentials