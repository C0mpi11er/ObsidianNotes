```markdown
---
tags:
  - cpts
  - penetration-testing
  - notetaking-organization
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# Notetaking & Organization

> **🎯 Objective:** Master the art of structured documentation and evidence collection for professional penetration testing.

---

## 📋 Overview

Thorough notetaking is critical during assessments. Notes and tool output become the raw inputs for reports—typically the only deliverable clients see. Organized documentation saves time during reporting and provides essential references for client questions and team collaboration.

**Key Concepts:**
- Structured Notetaking
- Evidence Collection
- Tool Selection

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Example commands:
nmap -sV -O <target>
hydra -l admin -P /usr/share/wordlists/rockyou.txt ssh://<target>
```

### Service-Specific Enumeration
```bash
# Example commands:
crackmapexec smb <target> -u users.txt -p passwords.txt
nikto -h http://<target>:80
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Unpatched vulnerabilities | Exposure to known exploits | High |
| Misconfigured services | Unauthorized access possible | Medium |
| Weak authentication mechanisms | Easy compromise of credentials | High |

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Unpatched Vulnerabilities
```bash
# Example commands:
exploit/windows/local/bypassuac -j <target>
```

### Attack Vector 2: Misconfigured Services
```bash
# Example commands:
crackmapexec smb <target> -u admin -p '<REDACTED>'
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Example commands:
powershell -c "Invoke-Mimikatz -DumpCreds"
```

### Persistence & Lateral Movement
```bash
# Example commands:
crackmapexec smb <target> -u htb-user -p '<REDACTED>' --cmd='net user /add testuser'
```

---

## 🗺️ Exam Mental Model

```text
Notetaking -> Structured Documentation -> Evidence Collection -> Reporting
```

> [!SUCCESS] Notetaking Rule of Thumb
> Always maintain a structured approach to documentation and evidence collection.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Unpatched vulnerabilities | Regular vulnerability scans | Patch management |
| Misconfigured services | Security audits | Configuration hardening |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Structured notetaking essential for comprehensive documentation.
> 2. Tmux logging provides complete session recording.
> 3. Evidence organization saves time during reporting.
> 4. Proper redaction protects sensitive information.
> 5. Terminal output preferred over screenshots when possible.
> 6. Artifact tracking critical for professional assessments.

---

## 🔗 Related Topics

- [[Notetaking Tools]]
- [[Evidence Collection]]
- [[Penetration Testing Workflow]]

---

## 🧪 Practice

- [ ] HTB Room: Notetaking Lab
- [ ] CTF Challenge: Evidence Gathering
```

This structured markdown file covers the essential aspects of notetaking and organization in penetration testing, including commands for discovery and enumeration, common findings matrix, attack vectors, post-exploitation paths, mental model tree, defensive perspective, key takeaways, related topics, and practice exercises.