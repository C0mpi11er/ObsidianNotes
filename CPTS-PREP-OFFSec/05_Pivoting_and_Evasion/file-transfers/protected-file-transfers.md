```markdown
---
tags:
  - cpts
  - penetration-testing
  - file-transfers
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# Protected File Transfers

> **🎯 Objective:** Securely transfer sensitive data during a penetration test.

---

## 📋 Overview

As penetration testers, we often gain access to highly sensitive data such as user lists, credentials (i.e., downloading the NTDS.dit file for offline password cracking), and enumeration data that can contain critical information about the organization's network infrastructure and Active Directory environment. Therefore, it is essential to encrypt this data or use encrypted data connections such as SSH, SFTP, and HTTPS.

**Key Concepts:**
- File Encryption
- Secure Transfer Protocols
- Compliance and Legal Considerations

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV -O <target_ip>
```

### Service-Specific Enumeration
```bash
hydra -l admin -P /usr/share/wordlists/rockyou.txt ssh://<target_ip>
crackmapexec smb <target_ip> -u users.txt -p passwords.txt --shares
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Unencrypted data transfer | Data leakage | High |
| Weak encryption keys | Key compromise | Medium |
| Misconfigured SFTP/SCP settings | Unauthorized access | Medium |

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Unencrypted File Transfer
```bash
curl -X POST -F "file=@sensitive_data.txt" http://<target_ip>/upload
```

### Attack Vector 2: Weak Encryption Keys
```powershell
Invoke-AESEncryption -Mode Encrypt -Key "weakpass" -Path sensitive_file.txt
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
crackmapexec smb <target_ip> -u admin -p 'password123' --priv
```

### Persistence & Lateral Movement
```powershell
Invoke-Mimikatz -DumpCreds | Out-File creds.txt
```

---

## 🗺️ Exam Mental Model

```text
Protected File Transfers -> Encryption Methods (Windows/Linux) -> Secure Transfer Protocols -> Compliance and Legal Considerations
```

> [!SUCCESS] Rule of Thumb for Protected File Transfers
> Always encrypt sensitive data before transfer during a penetration test.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Unencrypted file transfers | Network monitoring tools (Wireshark) | Implement encrypted protocols (HTTPS, SFTP) |
| Weak encryption keys | Key management logs | Use strong, unique passwords and rotate keys regularly |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Always encrypt sensitive data before transfer during a penetration test.
> 2. Use strong, unique passwords for each encryption operation.
> 3. Prefer secure transport protocols when available.
> 4. Document encryption methods and key management procedures.
> 5. Verify file integrity after encryption and transfer.

---

## 🔗 Related Topics

- [[File Encryption on Windows]]
- [[Secure Transfer Protocols]]
- [[Compliance and Legal Considerations]]

---

## 🧪 Practice

- [ ] HTB Room: Protected File Transfers
- [ ] CTF Challenge: Secure Data Exfiltration
- [ ] Reproduce exploit manually without tools
```