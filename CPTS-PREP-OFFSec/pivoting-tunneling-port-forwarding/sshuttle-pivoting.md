```markdown
---
tags:
  - cpts
  - penetration-testing
  - ssh-pivoting
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# SSH Pivoting with sshuttle

> **🎯 Objective:** Learn to use `sshuttle` for transparent SSH pivoting and network routing.

---

## 📋 Overview

**Purpose:** Automated SSH pivoting with transparent traffic routing  
**Tool:** sshuttle - Python-based SSH tunnel manager  
**Key Feature:** Automatic iptables configuration (no proxychains needed)  
**Protocol:** SSH-only (no TOR/HTTPS proxy support)

### Key Concepts:
- **sshuttle**: Python-based networking tool for SSH pivoting
- **iptables management**: Automatic creation of routing rules
- **Transparent operation**: Tools work normally without additional setup

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV -p22 --script ssh-brute 10.129.202.64
```

### Service-Specific Enumeration
```bash
ssh ubuntu@10.129.202.64 'cat /etc/passwd'
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Weak SSH password | Compromise of pivot host | High |
| Missing firewall rules | Unauthorized access to internal network | Medium |

### Misconfiguration Checklist
- [ ] Weak SSH passwords
- [ ] Open SSH ports without proper authentication
- [ ] Insecure iptables configurations

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Weak SSH Passwords
```bash
hydra -l ubuntu -P /usr/share/wordlists/rockyou.txt ssh://10.129.202.64
```

### Attack Vector 2: Missing Firewall Rules
```bash
sshuttle -r ubuntu@10.129.202.64 172.16.5.0/23 -v
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
sudo sshuttle -r ubuntu@10.129.202.64 172.16.5.0/23 -v
```

### Persistence & Lateral Movement
```bash
sshuttle -D -r ubuntu@10.129.202.64 172.16.5.0/23 --pidfile=/var/run/sshuttle.pid
```

---

## 🗺️ Exam Mental Model

```text
ssh-pivoting -> sshuttle -> transparent-routing -> iptables-management
```

> [!SUCCESS] SSH Pivoting Rule of Thumb
> Use `sshuttle` for direct tool usage without proxychains.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak SSH password | Brute force attempts logged | Strong password policies, multi-factor authentication |
| Missing firewall rules | Network traffic analysis | Implement strict firewall rules |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. `sshuttle` simplifies SSH pivoting with automatic iptables management.
> 2. Transparent operation allows direct tool usage without proxychains.
> 3. Secure SSH configurations are critical to prevent unauthorized access.

---

## 🔗 Related Topics

- [[SSH Brute Force]]
- [[Firewall Configuration]]
- [[Network Scanning]]

---

## 🧪 Practice

- [ ] HTB Room: Pwnbox
- [ ] CTF Challenge: ssh-pivoting-lab
- [ ] Reproduce exploit manually without tools
```