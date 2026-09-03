
---

## 📋 Overview

This section covers gathering intelligence against Windows targets via the SMB protocol without requiring any credentials. Windows systems inherently leak valuable information during the initial SMB handshake. 

**Key Concepts:**
- Zero-Authentication Reconnaissance
- Domain vs. Workgroup (Standalone) Identification
- SMB Signing (Enabled vs. Disabled)
- SMBv1 Legacy Protocol Risks

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial SMB Reconnaissance
```bash
# Scan an entire subnet for live SMB hosts and basic OS/Domain info
crackmapexec smb 192.168.133.0/24
```

### Vulnerability-Specific Enumeration
```bash
# Generate a text file containing ONLY IPs of hosts with SMB Signing disabled
crackmapexec smb 192.168.1.0/24 --gen-relay-list relaylist.txt

# View the generated target list for NTLM Relay attacks
cat relaylist.txt
```

### High-Value Indicators in CME Output

| Output Artifact | Why It Matters |
|---|---|
| `Windows Server ... x64` | High-value target. Likely holds shares, passwords, website/DB backups, and supports x64 custom binary execution. |
| `domain:WIN7` (matches `name`) | Indicates a **standalone/workgroup** machine, *not* joined to the corporate Active Directory domain. |
| `domain:inlanefreight.htb` | Identifies the actual Active Directory domain name for future credential formatting (e.g., `DOMAIN\user`). |
| `signing:False` | **Critical:** Vulnerable to NTLM Relay attacks (chain with Responder + `ntlmrelayx.py`). |
| `SMBv1:True` | **Critical:** Legacy protocol enabled. Highly vulnerable to exploits like EternalBlue (MS17-010). |

> [!TIP] Output Reading Strategy
> Always cross-reference the `name` and `domain` fields. If they are identical, the target is isolated from the main domain. Prioritize `Windows Server` entries and `signing:False` targets for advanced exploitation.

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| SMB Signing Disabled | Allows NTLM Relay attacks (Attacker relays victim's auth to another server) | High |
| SMBv1 Enabled | Susceptible to unauthenticated remote code execution (e.g., EternalBlue) | High |
| Outdated OS (e.g., Win 7) | Likely missing modern security patches, easier to compromise | Medium |

### Misconfiguration Checklist
- [ ] SMB Signing is not enforced across the domain
- [ ] Legacy SMBv1 protocol is still enabled on servers/workstations
- [ ] Standalone machines exist within a supposedly domain-managed network

---

## ⚔️ Phase 3: Exploitation Preparation

### Attack Vector 1: NTLM Relay Setup
*Note: CME generates the target list; the actual relay is performed by Impacket tools.*
```bash
# 1. Generate the target list (from Phase 1)
crackmapexec smb 192.168.1.0/24 --gen-relay-list targets.txt

# 2. Run Responder to capture NBNS/LLMNR requests (in a separate terminal)
responder -I eth0

# 3. Relay the captured hash to a target from the generated list
ntlmrelayx.py -tf targets.txt -smb2support
```

### Attack Vector 2: SMBv1 Exploitation
```bash
# If SMBv1:True is detected, test for MS17-010 (EternalBlue)
nmap -p 445 --script smb-vuln-ms17-010 <TARGET_IP>
```

---

## 🧠 Phase 4: Post-Exploitation Context

### Target Prioritization
Once access is gained, the reconnaissance data dictates the next steps:
- **x64 Architecture Confirmed:** Safe to deploy 64-bit custom binaries or agents.
- **Windows Server Identified:** Prioritize enumeration of SMB shares, database backups, and credential dumping (SAM/LSASS).
- **Standalone Machine Identified:** Focus on local account brute-forcing or local privilege escalation, as domain credentials will not work here.

---

## 🗺️ Exam Mental Model

```text
SMB Recon -> Parse OS/Domain/Architecture -> Identify signing:False or SMBv1:True -> Generate Relay List -> Execute NTLM Relay / SMBv1 Exploit
```

> [!SUCCESS] SMB Reconnaissance Rule of Thumb
> Never assume a machine is domain-joined just because it's on a corporate network. Always verify by checking if the `domain` field differs from the `name` field.

---

## 🛡️ Defensive Perspective

| Attack / Misconfiguration | Detection | Mitigation |
|---|---|---|
| SMB Signing Disabled | Network monitoring for unsigned SMB packets | Enforce SMB Signing via Group Policy (GPO) |
| NTLM Relaying | Unexpected SMB authentication from non-standard sources | Enable SMB Signing, disable NTLM, use LDAP signing/channel binding |
| SMBv1 Enabled | Firewall/IDS alerts on SMBv1 negotiation | Disable SMBv1 feature entirely via Windows Features/Registry |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. CME can gather OS, architecture, domain, and signing status **without any credentials**.
> 2. `--gen-relay-list` is the fastest way to find NTLM Relay targets in a large subnet.
> 3. If `name` == `domain`, the machine is a standalone workgroup host, not domain-joined.
> 4. Windows Servers are high-value targets for data extraction and x64 payload execution.

---

## 🔗 Related Topics

- [[Attacking Common Services: SMB]]
- [[Stealing Hashes: Responder & NTLM Relaying]]
- [[Impacket: ntlmrelayx.py]]

---

## 🧪 Practice

- [ ] Run `crackmapexec smb` against an HTB Active Directory lab subnet.
- [ ] Identify which machines have `signing:False` and generate a relay list.
- [ ] Manually parse the output to distinguish between domain-joined and standalone hosts.
```