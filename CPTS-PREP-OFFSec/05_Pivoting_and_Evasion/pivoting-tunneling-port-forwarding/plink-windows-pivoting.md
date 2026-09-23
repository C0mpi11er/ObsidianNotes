```markdown
---
tags:
  - cpts
  - penetration-testing
  - plink-exe
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# Plink.exe Windows Pivoting

> **🎯 Objective:** Understand and utilize PuTTY Link (Plink) for SSH tunneling and pivoting on Windows systems.

---

## 📋 Overview

**Purpose:** Utilize Plink.exe to establish dynamic port forwarding and SOCKS proxy connections from a compromised or attack host in a Windows environment.
**Tool:** PuTTY Link (plink.exe)
**Scenario:** Use Plink as an SSH client for tunneling traffic through a pivot point.

### Key Concepts:
- **Plink**: Command-line SSH tool
- **Dynamic Port Forwarding**
- **SOCKS Proxy**

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV -p22 <pivot_ip>
```

### Service-Specific Enumeration
```bash
ssh-keyscan -t rsa <pivot_ip> > known_hosts
```

### High-Value Targets to Search For
| File/Artifact | Why It Matters |
|---|---|
| `plink.exe` | Pre-installed SSH client on Windows systems |

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Legacy Windows system with Plink installed | Potential for pivoting and tunneling without additional tools | High |
| Unsecured SSH service on pivot host | Unauthorized access to internal network resources | Critical |

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Dynamic Port Forwarding
```bash
plink -ssh -D 9050 ubuntu@<pivot_ip>
```

### Attack Vector 2: Proxifier Integration for RDP
```cmd
# Configure Proxifier to route mstsc.exe through Plink SOCKS proxy
Proxifier → Profile Menu → Proxy Servers → Add (127.0.0.1:9050)
Proxifier → Profile Menu → Proxification Rules → Add (mstsc.exe, 172.16.5.*)
```

### Attack Vector 3: RDP Through Plink SOCKS Tunnel
```cmd
# Launch Remote Desktop Connection through configured proxy
mstsc.exe /v:<internal_ip>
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
Plink.exe -> SSH Tunneling -> Dynamic Port Forwarding -> SOCKS Proxy -> Proxifier Integration -> RDP Through Plink
```

> [!SUCCESS] Rule of Thumb for Windows Pivoting with Plink
> Use Plink to establish dynamic port forwarding and integrate with Proxifier for application-level tunneling.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| SSH connections from unexpected hosts | Network monitoring, anomaly detection | Implement strict access controls, monitor SSH logs |
| Unusual Plink.exe usage patterns | Process monitoring, behavior analysis | Educate users on legitimate use cases, restrict administrative tools |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use Plink for dynamic port forwarding and SOCKS proxy creation.
> 2. Integrate Proxifier to route application traffic through the tunnel.
> 3. Ensure stealth by leveraging legitimate Windows administrative tools.

---

## 🔗 Related Topics

- [[SSH Tunneling]]
- [[Windows Pivoting Techniques]]
- [[Proxifier Configuration]]

---

## 🧪 Practice

- [ ] HTB Room: Plink Pivot
- [ ] CTF Challenge: RDP Through SSH Tunnel
- [ ] Reproduce exploit manually without tools
```