```markdown
---
tags:
  - cpts
  - penetration-testing
  - socks5-tunneling-chisel
date: "2023-10-18"
status: complete
difficulty: intermediate
---

# SOCKS5 Tunneling with Chisel

> **🎯 Objective:** Learn how to use Chisel for TCP/UDP tunneling using HTTP transport secured with SSH.

---

## 📋 Overview

**Purpose:** TCP/UDP tunneling using HTTP transport secured with SSH  
**Tool:** Chisel - Go-based tunneling tool  
**Protocol:** HTTP with SSH encryption  
**Advantage:** Bypasses firewall restrictions, SOCKS5 proxy support  
**Use Case:** Internal network access, traffic pivoting, RDP tunneling  

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV -Pn <target_ip>
```

### Service-Specific Enumeration
```bash
curl http://<target_ip>:80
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
| Insecure SSH configuration | Compromise of server | High |
| Weak credentials | Unauthorized access | Medium |
| Open RDP port without proper authentication | Remote code execution | Critical |

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Chisel Tunneling
```bash
# Download and extract chisel binary
wget -q https://github.com/jpillora/chisel/releases/download/v1.7.6/chisel_1.7.6_linux_amd64.gz
gunzip chisel_1.7.6_linux_amd64.gz

# Start Chisel server on pivot host
./chisel_1.7.6_linux_amd64 server -v -p 9001 --socks5

# Connect client from attack host
./chisel_1.7.6_linux_amd64 client -v <pivot_ip>:9001 socks
```

### Attack Vector 2: RDP through Chisel Tunnel
```bash
proxychains xfreerdp /v:<internal_rdp_ip> /u:<username> /p:<password>
```

---

## 🛠 Phase 4: Post-Exploitation

### Advanced Chisel Techniques
```bash
# Port forwarding (local)
./chisel client <pivot_ip>:1234 3389:<internal_rdp_ip>:3389

# HTTP proxy mode
./chisel server -p 1234 --proxy http://127.0.0.1:8080
```

### Integration with Other Tools
```bash
# Metasploit integration
echo "setg Proxies socks5:127.0.0.1:1080" > /tmp/msf_proxy.rc
msfconsole -r /tmp/msf_proxy.rc

# Nmap through tunnel
proxychains nmap -sT -Pn <internal_network>
```

---

## 🛡 Phase 5: Operational Security (OPSEC)

### Stealth Considerations
1. **HTTP Traffic** - appears as web traffic  
2. **Custom User-Agent** - avoid detection signatures  
3. **Port Selection** - use common HTTP ports (80, 8080)  

### Detection Evasion
```bash
# Use common ports
./chisel server -p 80 --socks5

# Custom headers to blend in
./chisel server --headers "Server: Apache/2.4.41"
```

---

## 📚 References

- **HTB Academy**: Pivoting, Tunneling & Port Forwarding - Page 13  
- **Chisel GitHub**: [Official Repository](https://github.com/jpillora/chisel)  
- **Go Programming**: [Official Documentation](https://golang.org/doc/)  
- **Oxdf Blog**: [Tunneling with Chisel and SSF](https://0xdf.gitlab.io/2020/08/10/tunneling-with-chisel-and-ssf-update.html)  
- **IppSec Video**: [Reddish Box Walkthrough](https://www.youtube.com/watch?v=Yp4oxoQIBAM&t=1469s)
```