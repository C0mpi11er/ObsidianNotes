```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Network Scanning"
date: "2023-10-05"
status: complete
difficulty: intermediate
---

# Network Scanning

> **🎯 Objective:** Identify active hosts and services on a target network.

---

## 📋 Overview

Network scanning is the process of discovering live hosts, open ports, and running services within a network. This phase helps in gathering information about potential targets for further exploitation.

**Key Concepts:**
- Network Scanning
- Port Scanning
- Service Enumeration

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sn 192.168.1.0/24
```

### Service-Specific Enumeration
```bash
nmap -sV -p 80,443 192.168.1.10
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Open ports with default services | Increased attack surface | High |
| Outdated software versions | Exploitable vulnerabilities | Critical |

### Misconfiguration Checklist
- [ ] Default credentials in use
- [ ] Unencrypted data transmission
- [ ] Weak firewall rules

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Service Enumeration
```bash
nmap -sV --script=http-vhosts,http-userdir-enum,http-apache-negotiation 192.168.1.10
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
N/A

### Persistence & Lateral Movement
N/A

---

## 🗺️ Exam Mental Model

```text
Network Scanning -> Initial Reconnaissance (nmap -sn) -> Service-Specific Enumeration (nmap -sV)
```

> [!SUCCESS] Network Scanning Rule of Thumb
> Always start with a basic scan to identify active hosts before diving into detailed service enumeration.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Open ports and services | Intrusion Detection Systems (IDS) | Regular patch management |
| Default credentials | Security Information and Event Management (SIEM) | Strong password policies |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `nmap -sn` for initial reconnaissance.
> 2. Employ `nmap -sV` to enumerate services on specific ports.
> 3. Look for default credentials and outdated software.

---

## 🔗 Related Topics

- [[Port Scanning]]
- [[Service Enumeration]]
- [[Network Reconnaissance]]

---

## 🧪 Practice

- [ ] HTB Room: Network Scan
- [ ] CTF Challenge: Identify open services on a target network.
```

This structured Markdown document is tailored for the HTB CPTS certification, focusing on network scanning techniques and their application in penetration testing.