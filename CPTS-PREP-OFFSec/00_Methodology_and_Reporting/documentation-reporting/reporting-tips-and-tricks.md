---
tags:
  - cpts
  - penetration-testing
  - "reporting"
date: "{{DATE}}"
status: complete
difficulty: intermediate

---

# Reporting Tips and Tricks

> **🎯 Objective:** Learn best practices for professional reporting in penetration testing.

---

## 📋 Overview

Professional reporting workflow requires templates, automation, and quality processes. Working on reports throughout assessments ensures comprehensive documentation and prevents rushed deliverables with errors.

**Key Concepts:**
- Work-as-you-go approach
- Template management
- MS Word techniques
- Automation strategies
- Client communication
- Quality assurance process
- Professional presentation standards

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
N/A

### Service-Specific Enumeration
N/A

### High-Value Targets to Search For
N/A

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
| Internet-exposed RCE vulnerabilities | High | Critical |
| Unauthenticated sensitive data exposure | Medium | High |
| Default/weak credential systems | Low | Medium |
| SQL injection on external applications | Medium | High |

### Misconfiguration Checklist
- [ ] Internet-exposed RCE vulnerabilities
- [ ] Unauthenticated sensitive data exposure
- [ ] Default/weak credential systems
- [ ] SQL injection on external applications

---

## ⚔️ Phase 3: Exploitation

N/A

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
N/A

### Persistence & Lateral Movement
N/A

---

## 🗺️ Exam Mental Model

```text
Reporting Tips and Tricks
├── Work-as-you-go approach
│   ├── Fill templated sections during assessment
│   ├── Document attack chain in real-time
│   ├── Write findings with evidence immediately
│   └── Maintain organized evidence collection
├── Template management
│   ├── Use placeholders for dynamic content
│   ├── Consistent formatting across team
│   └── Regular template updates
├── MS Word techniques
│   ├── Font styles and table formats
│   ├── Captions and navigation features
│   └── Useful hotkeys
├── Automation strategies
│   ├── Macro automation in Windows Word
│   │   ├── Common macro applications
│   │   └── Requirements for macros
│   └── Findings database tools
└── Client communication
    ├── Start/stop notifications
    ├── Critical finding notifications
    └── Ongoing communication
```

> [!SUCCESS] Reporting Rule of Thumb
> Maintain a work-as-you-go approach to ensure comprehensive documentation and prevent rushed final reports.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Internet-exposed RCE vulnerabilities | Intrusion detection systems (IDS) | Regular security audits and patch management |
| Unauthenticated sensitive data exposure | Web application firewalls (WAF) | Implement strong authentication mechanisms |
| Default/weak credential systems | Password policies enforcement | Use multi-factor authentication (MFA) |
| SQL injection on external applications | WAF and input validation | Parameterized queries |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. **Work-as-you-go** prevents rushed final reports.
> 2. **Templates and automation** ensure consistency and efficiency.
> 3. **Professional MS Word techniques** improve document quality.
> 4. **Strong client communication** builds trusted advisor relationships.
> 7. **Quality assurance process** essential for professional deliverables.
> 8. **Evidence presentation standards** affect report credibility.

---

## 🔗 Related Topics

- [[reporting-best-practices]]
- [[client-communication-strategies]]
- [[quality-assurance-processes]]

---

## 🧪 Practice

- [ ] HTB Room: Reporting Tips and Tricks
- [ ] CTF Challenge: Professional Report Generation
- [ ] Reproduce report manually without tools