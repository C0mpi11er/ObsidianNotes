---
tags:
  - cpts
  - penetration-testing
  - firewall-evasion
date: "2023-11-06"
status: complete
difficulty: intermediate
---

# Firewall and IDS/IPS Evasion

> **🎯 Objective:** Understand how to evade firewalls and intrusion detection/prevention systems (IDS/IPS) during penetration testing.

---

## 📋 Overview

Firewalls and IDS/IPS are designed to detect and block malicious traffic. This section covers techniques for evading these security measures, including source port manipulation, decoy scanning, packet fragmentation, timing manipulation, IPv6 evasion, idle scans, custom packet crafting, firewall detection, and best practices.

**Key Concepts:**
- Source Port Manipulation
- Decoy Scanning
- Packet Fragmentation
- Timing Manipulation
- IPv6 Evasion
- Idle Scan (Zombie Scan)
- Custom Packet Crafting

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
sudo nmap -g53 --max-retries=1 -Pn -p- --disable-arp-ping <target>
```

### Service-Specific Enumeration
```bash
sudo nmap -sA <target>
sudo nmap -sS <target> | grep filtered
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Source port manipulation bypasses firewall rules | Increased access to services | High |
| Decoy scanning hides real IP address | Reduced detection risk | Medium |
| Packet fragmentation evades signature-based detection | Enhanced stealth during scans | High |
| Timing manipulation avoids rate-based detection | Improved evasion success | Medium |

### Misconfiguration Checklist
- [ ] Firewall allows traffic from trusted ports (53, 80, 443)
- [ ] No monitoring for IPv6 traffic
- [ ] Lack of firewall fingerprinting

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Source Port Manipulation
```bash
sudo nmap -g53 --max-retries=1 -Pn -p- --disable-arp-ping <target>
```

### Attack Vector 2: Decoy Scanning
```bash
# Random decoys
nmap -D RND:10 <target>

# Specific decoys
nmap -D 192.168.1.5,192.168.1.10,ME,192.168.1.15 <target>
```

### Attack Vector 3: Packet Fragmentation
```bash
# Basic fragmentation
nmap -f <target>

# More aggressive fragmentation
nmap -ff <target>

# Custom MTU
nmap --mtu 24 <target>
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
Firewall Evasion Techniques:
- Source Port Manipulation (nmap -g53)
- Decoy Scanning (nmap -D RND:10)
- Packet Fragmentation (nmap -f <target>)
```

> [!SUCCESS] Rule of Thumb for Firewall Evasion
> Use a combination of stealth techniques to evade detection.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Source port manipulation | Monitor trusted ports (53, 80, 443) | Block suspicious traffic from these ports |
| Decoy scanning | Analyze network traffic patterns | Implement decoy detection mechanisms |
| Packet fragmentation | Use deep packet inspection | Configure firewalls to handle fragmented packets |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Source port manipulation can bypass firewall rules.
> 2. Decoy scanning hides your real IP address among fake ones.
> 3. Packet fragmentation evades signature-based detection.

---

## 🔗 Related Topics

- [[Firewall Configuration]]
- [[Intrusion Detection Systems (IDS/IPS)]]
- [[Network Scanning Techniques]]

---

## 🧪 Practice

- [ ] HTB Room: Hard
- [ ] CTF Challenge: Firewall Evasion
- [ ] Reproduce exploit manually without tools


[[CPTS-PREP-OFFSec/shells-payloads/IDS-IPS-Evasion]]