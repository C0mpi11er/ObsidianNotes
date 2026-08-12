---
tags:
  - cpts
  - penetration-testing
  - snmp
date: "{{DATE}}"
status: complete
difficulty: intermediate
---

# SNMP (Simple Network Management Protocol) Enumeration

> **🎯 Objective:** Learn how to enumerate and exploit SNMP services for information gathering, credential harvesting, and network reconnaissance.

---

## 📋 Overview

SNMP is a protocol used for monitoring and managing network devices. It can reveal extensive information about network infrastructure, system configuration, and running processes, making it valuable for both administration and penetration testing.

**Key Concepts:**
- **Port 161**: SNMP (UDP) - Queries and commands
- **Port 162**: SNMP Traps (UDP) - Unsolicited notifications  
- **Versions**: SNMPv1, SNMPv2c, SNMPv3
- **Authentication**: Community strings (v1/v2c), user-based (v3)
- **Data Structure**: Management Information Base (MIB)

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sU -p161 target
```

### Service-Specific Enumeration
```bash
nmap -sU -p161 --script snmp-info,snmp-netstat,snmp-processes target
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `creds.txt` / `credentials.xml` | Plaintext credentials |
| `backup.zip` / `*.bak` / `*.old` | Forgotten sensitive data |
| `KeePass (*.kdbx)` | Password database |
| `web.config` / `config.php` | DB connection strings |
| `groups.xml` / `services.xml` | GPP Password (cpassword) |
| `id_rsa` / `id_ed25519` | SSH private keys |
| `database.yml` / `.env` | Framework DB configs |
| `*.vpn` / `*.ovpn` | VPN profiles |
| `unattend.xml` / `sysprep.inf` | Windows unattend creds |
| `NTDS.dit` / `SAM` / `SYSTEM` | Domain hash extraction |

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
| Default Community Strings | Information Disclosure | High |
| Weak Community Strings | Information Disclosure | Medium |
| SNMPv1/v2c Usage | Unencrypted Protocols | High |
| Write Access Permissions | Unauthorized Configuration Changes | Critical |

### Misconfiguration Checklist
- [ ] Default community strings in use (public, private)
- [ ] Weak community strings (e.g., admin, root)
- [ ] SNMPv1 or v2c enabled without encryption
- [ ] Unrestricted write access permissions

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Community String Brute Force
```bash
onesixtyone -c /usr/share/wordlists/seclists/Discovery/SNMP/common-snmp-community-strings.txt target
```

### Attack Vector 2: SNMP Walking
```bash
snmpwalk -v2c -c public target
```

### Attack Vector 3: Custom OID Queries
```bash
snmpget -v2c -c public target 1.3.6.1.2.1.1.4.0
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Use discovered information to escalate privileges
snmpset -v2c -c public target sysContact "New Admin <newadmin@domain.com>"
```

### Persistence & Lateral Movement
```bash
# Modify SNMP configuration for persistence
echo "rwcommunity new_community_string 0.0.0.0/0" >> /etc/snmp/snmpd.conf
systemctl restart snmpd
```

---

## 🗺️ Exam Mental Model

```text
SNMP Enumeration -> Service Detection -> Community String Brute Force -> SNMP Walking -> Custom OID Queries -> Information Extraction -> Security Testing -> Exploitation -> Post-Exploitation
```

> [!SUCCESS] SNMP Rule of Thumb
> Always check for default and weak community strings before proceeding with further enumeration.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Information Gathering | Monitor SNMP logs | Use SNMPv3 with strong authentication |
| Credential Harvesting | Analyze unusual SNMP queries | Limit access to specific IP ranges |
| Network Reconnaissance | Review network topology data | Disable unnecessary SNMP services |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Default and weak community strings are common vulnerabilities.
> 2. Use SNMPv3 with strong authentication for secure configurations.
> 3. Limit access to specific IP ranges to prevent unauthorized enumeration.

---

## 🔗 Related Topics

- [[SNMP Security]]
- [[Network Reconnaissance]]
- [[Credential Harvesting]]

---

## 🧪 Practice

- [ ] HTB Room: `inlanefreight`
- [ ] CTF Challenge: `snmp_brute_force`
- [ ] Reproduce exploit manually without tools