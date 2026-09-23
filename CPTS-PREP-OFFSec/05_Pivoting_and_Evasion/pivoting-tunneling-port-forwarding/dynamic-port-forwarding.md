```markdown
---
tags:
  - cpts
  - penetration-testing
  - dynamic-port-forwarding
date: "2023-10-04"
status: complete
difficulty: intermediate
---

# Dynamic Port Forwarding with SSH and SOCKS Tunneling

> **🎯 Objective:** Understand how to use SSH for local port forwarding and dynamic port forwarding (SOCKS) to pivot through compromised hosts.

## 📋 Overview

Dynamic port forwarding with SSH creates a SOCKS proxy that allows us to pivot through compromised hosts to access internal networks. This technique is essential when we need to access multiple services on networks that are not directly reachable from our attack host.

**Key Concepts:**
- Local Port Forwarding
- Dynamic Port Forwarding (SOCKS)
- Proxychains Configuration

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sT -p22,3306 10.129.202.64
```

### Service-Specific Enumeration
```bash
ssh -L 1234:localhost:3306 ubuntu@10.129.202.64
nmap -v -sV -p1234 localhost
proxychains nmap -Pn -sT 172.16.5.1-200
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

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Open MySQL service on localhost only | Limited access to internal services | Medium |
| Closed ports on external interfaces | Potential misconfiguration or firewall rules | Low |

### Misconfiguration Checklist
- [ ] Open MySQL service on localhost only
- [ ] Closed ports on external interfaces

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Local Port Forwarding
```bash
ssh -L 1234:localhost:3306 ubuntu@10.129.202.64
```

### Attack Vector 2: Dynamic Port Forwarding (SOCKS)
```bash
ssh -D 9050 ubuntu@10.129.202.64
proxychains nmap -Pn -sT 172.16.5.1-200
```

### Attack Vector 3: Metasploit through Proxychains
```bash
proxychains msfconsole
use auxiliary/scanner/rdp/rdp_scanner
set rhosts 172.16.5.19
run
```

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
ssh -L 3389:172.16.5.19:3389 ubuntu@10.129.202.64
proxychains xfreerdp /v:172.16.5.19 /u:victor /p:pass@123
```

### Persistence & Lateral Movement
```bash
ssh -fNT -D 9050 ubuntu@10.129.202.64
proxychains nmap -Pn -sT 172.16.5.1-200
```

## 🗺️ Exam Mental Model

```text
Dynamic Port Forwarding (SSH) -> Local Port Forwarding -> SOCKS Proxy -> Metasploit/Proxychains -> RDP Access
```

> [!SUCCESS] Dynamic Port Forwarding Rule of Thumb
> Always use SSH for local port forwarding and dynamic port forwarding to pivot through compromised hosts.

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Local Port Forwarding | Network traffic analysis | Limit external access to critical services |
| Dynamic Port Forwarding (SOCKS) | Proxychains logs, network monitoring | Use firewalls and IDS/IPS |

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. SSH can be used for both local port forwarding and dynamic port forwarding.
> 2. SOCKS proxies allow pivoting through compromised hosts to access internal networks.
> 3. Proxychains is essential for tunneling traffic through the pivot host.

## 🔗 Related Topics

- [[SSH Port Forwarding]]
- [[Proxychains Configuration]]
- [[SOCKS Protocol]]

---

## 🧪 Practice

- [ ] HTB Room: DynamicPortForward
- [ ] CTF Challenge: PivotThroughHosts
- [ ] Reproduce exploit manually without tools
```