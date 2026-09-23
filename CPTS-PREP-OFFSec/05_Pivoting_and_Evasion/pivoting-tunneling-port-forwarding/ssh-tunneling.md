```markdown
---
tags:
  - cpts
  - penetration-testing
  - "ssh-tunneling"
date: "{{DATE}}"
status: complete
difficulty: intermediate
---

# SSH Tunneling

> **🎯 Objective:** Understand and apply SSH tunneling techniques for pivoting, port forwarding, and accessing internal services.

---

## 📋 Overview

SSH tunneling is a method used to create encrypted tunnels through which network traffic can be forwarded. This technique is essential in penetration testing scenarios where direct access to target systems is restricted by firewalls or other security measures.

**Key Concepts:**
- Local Port Forwarding
- Remote Port Forwarding
- Dynamic Port Forwarding (SOCKS)
- SSH Options and Flags

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV -Pn <target_ip>
```

### Service-Specific Enumeration
```bash
ssh-keyscan -t rsa <target_ip> > ~/.ssh/known_hosts
ssh user@<target_ip> -p <port>
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Weak SSH configurations (e.g., PermitRootLogin) | Compromise of root access | High |
| Unencrypted SSH connections | Data interception and eavesdropping | Medium |
| Default or weak passwords | Unauthorized access | High |

### Misconfiguration Checklist
- [ ] PermitRootLogin set to yes
- [ ] PasswordAuthentication enabled without key-based authentication
- [ ] GatewayPorts disabled

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Local Port Forwarding
```bash
ssh -L 8080:<target_ip>:80 user@<pivot_ip>
```

### Attack Vector 2: Remote Port Forwarding
```bash
ssh -R 8080:localhost:80 user@<remote_ip>
```

### Attack Vector 3: Dynamic Port Forwarding (SOCKS)
```bash
ssh -D 1080 user@<pivot_ip>
proxychains nmap -sT -Pn <target_network>
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
ssh -L 3389:<target_ip>:3389 user@<pivot_ip>
rdesktop localhost:3389
```

### Persistence & Lateral Movement
```bash
autossh -M 20000 -fNT -L 8080:<target_ip>:80 user@<pivot_ip>
```

---

## 🗺️ Exam Mental Model

```text
SSH Tunneling -> Local Port Forwarding (-L) -> Remote Port Forwarding (-R) -> Dynamic Port Forwarding (-D)
```

> [!SUCCESS] SSH Tunneling Rule of Thumb
> Always test basic SSH connectivity before setting up tunnels.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak SSH configurations | Monitor logs for unauthorized access attempts | Harden SSH configuration (e.g., disable root login, use key-based auth) |
| Unencrypted SSH connections | Use network monitoring tools to detect plaintext traffic | Enable encryption and enforce strong policies |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Local port forwarding (-L) is used for accessing internal services.
> 2. Remote port forwarding (-R) allows exposing local services to remote networks.
> 3. Dynamic port forwarding (-D) creates a SOCKS proxy for multiple connections.

---

## 🔗 Related Topics

- [[ssh-config]]
- [[port-forwarding]]
- [[network-penetration]]

---

## 🧪 Practice

- [ ] HTB Room: SSH Tunneling
- [ ] CTF Challenge: Port Forwarding
- [ ] Reproduce exploit manually without tools
```