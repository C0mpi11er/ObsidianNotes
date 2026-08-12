```markdown
---
tags:
  - cpts
  - penetration-testing
  - pivoting-tunneling-port-forwarding
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# Pivoting, Tunneling & Port Forwarding

> **🎯 Objective:** Understand and apply pivoting, tunneling, and port forwarding techniques for network penetration testing.

---

## 📋 Overview

This module covers essential techniques such as pivoting, tunneling, and port forwarding to navigate segmented networks. Key concepts include:

- Network segmentation and NAT
- Identifying pivot opportunities
- Traffic flow analysis and routing
- Security implications of tunneling

**Key Concepts:**
- Pivoting through compromised machines
- Tunneling traffic through established connections
- Port forwarding for service access

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sn 10.129.202.64/24
```

### Service-Specific Enumeration
```bash
proxychains nmap -Pn -sT --top-ports 1000 172.16.5.0/24
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Multi-homed hosts with network access | Exposure to internal networks | High |
| Weak firewall rules allowing SSH traffic | Unauthorized access possible | Medium |
| Unencrypted tunnels | Data interception risk | Low |

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Dynamic Port Forwarding
```bash
ssh -D 9050 user@pivot
```

### Attack Vector 2: Remote Port Forwarding
```bash
ssh -R 8080:localhost:80 user@pivot
```

### Attack Vector 3: SSH Tunneling
```bash
ssh -L 1234:target:3306 user@pivot
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
proxychains nmap -sn 172.16.5.0/24
proxychains xfreerdp /v:172.16.5.19 /u:victor /p:pass@123
```

### Persistence & Lateral Movement
```bash
ssh -fNT -D 9050 user@pivot
nc -zv 172.16.5.19 8080
```

---

## 🗺️ Exam Mental Model

```text
Pivoting -> Tunneling -> Port Forwarding
    |           |            |
Network Segmentation   Traffic Flow Analysis
                      Security Implications
```

> [!SUCCESS] Pivoting Rule of Thumb
> Use multi-homed hosts as pivot points to access internal networks.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Dynamic Port Forwarding | DPI, Traffic Analysis | Encrypted tunnels, standard ports |
| Remote Port Forwarding | Connection Monitoring | Network Segmentation, Firewall Rules |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Identify multi-homed hosts for pivoting.
> 2. Use SSH tunneling techniques to access internal services.
> 3. Configure proxychains for tool integration.

---

## 🔗 Related Topics

- [[network-segmentation]]
- [[ssh-tunneling]]
- [[proxychains]]

---

## 🧪 Practice

- [ ] HTB Room: pivoting-tunneling-port-forwarding
- [ ] CTF Challenge: Pivoting Techniques
```

This structured format ensures all critical information is captured and organized for exam preparation.