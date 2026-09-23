---
tags:
  - cpts
  - penetration-testing
  - "report-components"
date: "{{DATE}}"
status: complete
difficulty: intermediate

# Components of a Report

> **🎯 Objective:** Understand the structure and key components of a professional penetration test report.

---

## 📋 Overview

The report is the main deliverable clients pay for during penetration tests. It must demonstrate work performed, provide maximum value, and be free of extraneous data. Everything included should have a clear purpose and help clients prioritize remediation efforts.

**Key Concepts:**
- Executive Summary
- Attack Chain
- Findings Section
- Recommendations

---

## 🔍 Phase 1: Discovery & Enumeration

N/A

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Remote Code Execution Flaws | Full system compromise | Critical |
| Sensitive Data Exposure | Confidentiality breach | High |
| Authentication Bypasses | Unauthorized access | Medium |
| Privilege Escalation Paths | Elevated privileges gained | High |

---

## ⚔️ Phase 3: Exploitation

N/A

---

## 🧠 Phase 4: Post-Exploitation

### Attack Vector 1: Remote Code Execution Flaws
```bash
# Example command output
```

### Attack Vector 2: Sensitive Data Exposure
```bash
# Example command output
```

### Attack Vector 3: Authentication Bypasses
```bash
# Example command output
```

---

## 🗺️ Exam Mental Model

```text
Report Components:
- Executive Summary (Non-technical stakeholders)
- Attack Chain (Exploitation path, interconnections, severity ratings)
- Findings Section (Technical details, evidence, reproduction steps, remediation recommendations)
- Recommendations (Short-term, medium-term, long-term actions with effort level estimates and business impact consideration)
```

> [!SUCCESS] Report Rule of Thumb
> Ensure the report is concise, clear, and actionable for non-technical stakeholders.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Remote Code Execution Flaws | Intrusion detection systems (IDS) | Patch management |
| Sensitive Data Exposure | Data loss prevention tools | Encryption |
| Authentication Bypasses | Multi-factor authentication (MFA) | Least privilege access |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. The **Executive Summary** is the most critical section for non-technical audiences.
> 2. **Attack chains** demonstrate finding interconnections and impact.
> 3. Use **specific metrics** instead of vague terms.
> 4. Avoid vendor recommendations in executive sections.
> 5. Appendices provide comprehensive supporting documentation.
> 6. Professional language is essential for stakeholder communication.
> 7. High-quality evidence determines report credibility.

---

## 🔗 Related Topics

- [[report-writing]]
- [[pen-testing-process]]
- [[vulnerability-assessment]]

---

## 🧪 Practice

- [ ] HTB Room: INLANEFREIGHT.LOCAL
- [ ] CTF Challenge: Report Writing Exercise