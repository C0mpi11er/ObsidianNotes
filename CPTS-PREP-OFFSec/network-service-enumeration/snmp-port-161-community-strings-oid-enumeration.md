```markdown
---
tags:
  - cpts
  - penetration-testing
  - snmp
date: "2023-11-07"
status: complete
difficulty: intermediate
---

# SNMP Enumeration

> **🎯 Objective:** Enumerate and exploit SNMP services to gather sensitive information.

---

## 📋 Overview

Simple Network Management Protocol (SNMP) is a protocol used for network management. It operates on UDP port 161 and uses community strings for authentication. Common tasks include enumerating devices, retrieving configuration data, and discovering vulnerabilities.

**Key Concepts:**
- SNMP Community Strings
- OID Enumeration
- SNMP Vulnerabilities

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sU --script snmp-brute -p 161 <TARGET_IP>
```

### Service-Specific Enumeration
```bash
snmpwalk -c public -v1 <TARGET_IP> .1
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `snmpd.conf` | SNMP configuration file |

> [!TIP] Keyword Search Strategy
> Always grep for these keywords in downloaded files:
> ```text
> community | securityModel | authProtocol | privProtocol
> ```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Default Community Strings (public, private) | Unauthorized access to SNMP data | High |
| Weak Authentication Mechanisms | Eavesdropping and man-in-the-middle attacks | Medium |

### Misconfiguration Checklist
- [ ] Use of default community strings
- [ ] Lack of encryption for sensitive information

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Default Community Strings
```bash
snmpwalk -c public -v1 <TARGET_IP> .1.3.6.1.2.1.1
```

### Attack Vector 2: Weak Authentication Mechanisms
```bash
snmpwalk -c private -v1 <TARGET_IP> .1.3.6.1.4.1.7777.7777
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
SNMP -> Port 161 -> Community Strings -> OID Enumeration -> Vulnerabilities
```

> [!SUCCESS] SNMP Rule of Thumb
> Always check for default community strings and weak authentication mechanisms.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Default Community Strings | Monitor SNMP traffic for common strings | Use strong, unique community strings |
| Weak Authentication Mechanisms | Enable encryption (SNMPv3) | Configure SNMP to use secure protocols |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. SNMP operates on UDP port 161.
> 2. Default community strings are a common vulnerability.
> 3. Use strong authentication mechanisms and encryption.

---

## 🔗 Related Topics

- [[SNMP Security]]
- [[Network Scanning Techniques]]
- [[Vulnerability Assessment]]

---

## 🧪 Practice

- [ ] HTB Room: SNMP Enumeration
- [ ] CTF Challenge: Exploit Default Community Strings
```

```bash
nano /home/icarus/Documents/CPTS-PREP-NOTES/snmp.md
```