```markdown
---
tags:
  - cpts
  - penetration-testing
  - icmp-tunneling
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# ICMP Tunneling with SOCKS

> **🎯 Objective:** Understand and implement ICMP tunneling using ptunnel-ng for data exfiltration, covert communication channels, and firewall bypass.

---

## 📋 Overview

ICMP tunneling involves encapsulating TCP traffic within ICMP echo requests/responses to bypass restrictive firewalls that allow ping. The tool `ptunnel-ng` is used to establish such tunnels on Linux/Unix systems.

**Key Concepts:**
- **ICMP Tunneling:** Traffic hidden in ping packets.
- **Stealth Communication:** Appears as legitimate network diagnostics.
- **Firewall Bypass:** Works when ICMP is allowed outbound.

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sP <target-ip-range>
```

### Service-Specific Enumeration
```bash
nmap -p80,443,22 <target-ip> --script http-enum,smb-enum-shares
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Restrictive Firewall Rules | Limited outbound traffic | High |
| ICMP Allowed Outbound | Potential for tunneling | Medium |

### Misconfiguration Checklist
- [ ] Restrictive firewall rules allowing only ICMP.
- [ ] No deep packet inspection on ICMP traffic.

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: ICMP Tunneling with ptunnel-ng
```bash
# On pivot host (server)
sudo ./ptunnel-ng -r<target-ip> -R22

# On attack host (client)
sudo ./ptunnel-ng -p<pivot-ip> -l2222 -r<target-ip> -R22
```

### Attack Vector 2: Dynamic Port Forwarding
```bash
ssh -D 9050 -p2222 -lubuntu 127.0.0.1

# Configure proxychains to use SOCKS proxy
sudo nano /etc/proxychains4.conf
[ProxyList]
socks4 127.0.0.1 9050
```

### Attack Vector 3: Network Scanning Through Tunnel
```bash
proxychains nmap -sV -sT <internal-ip-range>
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Use SSH tunnel to access internal network services
ssh -p2222 -lubuntu 127.0.0.1
sudo su -
```

### Persistence & Lateral Movement
```bash
# Establish persistent SOCKS proxy for long-term access
nohup ssh -D 9050 -p2222 -lubuntu 127.0.0.1 &
```

---

## 🗺️ Exam Mental Model

```text
ICMP Tunneling -> ptunnel-ng -> SSH/TCP Forwarding -> Firewall Bypass
```

> [!SUCCESS] ICMP Tunneling Rule of Thumb
> Use when only ICMP is allowed outbound and firewall rules are restrictive.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| ICMP Tunneling | Monitor for large ICMP payloads, high-frequency traffic | Implement deep packet inspection on ICMP |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use ptunnel-ng to establish TCP tunnels over ICMP.
> 2. Configure SOCKS proxy through SSH tunnel for network scanning.
> 3. Monitor and inspect ICMP traffic for anomalies.

---

## 🔗 Related Topics

- [[ICMP Protocol]]
- [[Firewall Bypass Techniques]]
- [[SSH Tunneling]]

---

## 🧪 Practice

- [ ] HTB Academy Lab Exercise: Connect to target, establish ICMP tunnel, pivot to DC.
- [ ] Implement ptunnel-ng on Kali Linux and test against a simulated network environment.

```