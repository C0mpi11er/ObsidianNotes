```markdown
---
tags:
  - cpts
  - penetration-testing
  - "Credential Hunting"
date: "{{DATE}}"
status: complete
difficulty: intermediate
---

# Credential Hunting in Network Traffic

> **🎯 Objective:** Extract credentials, authentication tokens, and sensitive information from unencrypted network traffic.

---

## 📋 Overview

**Network traffic credential hunting** focuses on intercepting and analyzing unencrypted network communications to extract credentials, authentication tokens, and sensitive information. While most modern applications use encryption (TLS/SSL), legacy systems, misconfigured services, and test environments often still transmit credentials in cleartext.

> **"Legacy systems, misconfigured services, or test applications launched without HTTPS can still result in the use of unencrypted protocols, presenting valuable opportunities for credential hunting."**

**Key Concepts:**
- Unencrypted Protocols
- Wireshark Filters
- Pcredz Tool Usage

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Identify capture source and timeframe
tcpdump -i eth0 -w capture.pcap
```

### Service-Specific Enumeration
```bash
# Analyze HTTP traffic for credentials
wireshark -Y "http"
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Unencrypted HTTP Basic Auth | Credentials exposed in cleartext | High |
| FTP LOGIN/PASS commands | Username and password transmitted unencrypted | Medium |
| SNMP community strings | Unauthorized access to network devices | Medium |
| POP3/IMAP/SMTP credentials | Email account compromise | High |
| NTLM hashes over SMB | Domain user authentication compromised | High |

### Misconfiguration Checklist
- [ ] HTTP Basic Auth in cleartext
- [ ] FTP LOGIN/PASS commands
- [ ] SNMP community strings exposed
- [ ] POP3/IMAP/SMTP credentials transmitted unencrypted

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Unencrypted HTTP Basic Authentication
```bash
# Wireshark filter for HTTP Basic Auth
http.authorization
```

### Attack Vector 2: FTP Credentials
```bash
# Wireshark filters for FTP commands
ftp.request.command == "USER"
ftp.request.command == "PASS"
```

### Attack Vector 3: SNMP Community Strings
```bash
# Wireshark filter for SNMP traffic
snmp.community
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Follow TCP streams to identify full conversation
tcp.stream eq X
```

### Persistence & Lateral Movement
```bash
# Use extracted credentials for lateral movement
crackmapexec smb -u user -p pass 192.168.0.100
```

---

## 🗺️ Exam Mental Model

```text
Credential Hunting -> Unencrypted Protocols -> Wireshark Filters -> Pcredz Extraction -> Manual Verification -> Reporting
```

> [!SUCCESS] Credential Hunting Rule of Thumb
> Always prioritize unencrypted protocols and use automated tools like Pcredz for efficient credential extraction.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Unencrypted HTTP Basic Auth | Monitor for "Authorization: Basic" headers | Implement HTTPS with TLS certificates |
| FTP LOGIN/PASS commands | Detect unencrypted FTP traffic patterns | Migrate to SFTP/FTPS |
| SNMP community strings | Analyze SNMP traffic for unauthorized access attempts | Enable SNMPv3 encryption |
| POP3/IMAP/SMTP credentials | Monitor email protocols for cleartext authentication | Use encrypted alternatives (POP3S, IMAPS) |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. **Legacy Protocols**: Many environments still use unencrypted protocols.
> 2. **Wireshark Mastery**: Essential for network traffic analysis.
> 3. **Pcredz Efficiency**: Automates credential extraction from captures.
> 4. **Protocol Knowledge**: Understanding authentication flows is crucial.
> 5. **Stream Analysis**: Following TCP conversations reveals full context.
> 6. **Pattern Recognition**: Learn to identify credential-bearing traffic.
> 7. **Automated Tools**: Combine manual analysis with automated extraction.
> 8. **Defense Awareness**: Recommend encrypted alternatives.

---

## 🔗 Related Topics

- [[Network Traffic Analysis]]
- [[Unencrypted Protocols]]
- [[Credential Extraction]]

---

## 🧪 Practice

- [ ] HTB Room: Password Attacks
- [ ] CTF Challenge: Network Sniffing
- [ ] Reproduce exploit manually without tools
```