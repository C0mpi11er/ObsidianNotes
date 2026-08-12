```markdown
---
tags:
  - cpts
  - penetration-testing
  - ftp
date: "2023-11-07"
status: complete
difficulty: intermediate
---

# FTP Exploitation

> **🎯 Objective:** Understand and exploit anonymous access on an FTP server.

---

## 📋 Overview

FTP (File Transfer Protocol) is a standard network protocol used for transferring files between computers over the internet. When an FTP service allows anonymous access, it can be exploited to upload or download sensitive files.

**Key Concepts:**
- Anonymous FTP
- File Upload/Download
- Passive and Active Modes

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sV --script=ftp-anon,ftp-bounce,ftp-libopie,ftp-proftpd-backdoor,ftp-vsftpd-backdoor,ftp-vuln-cmd <TARGET_IP>
```

### Service-Specific Enumeration
```bash
ftp <TARGET_IP>
```
- Login as anonymous user: `anonymous`
- Use commands like `ls`, `get`, and `put` to interact with the FTP server.

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Anonymous access enabled | Unauthorized file access | High |
| Weak permissions on files | File tampering | Medium |

### Misconfiguration Checklist
- [ ] FTP service allows anonymous login.
- [ ] Files are accessible with weak permissions.

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Upload/Download Sensitive Files
```bash
ftp <TARGET_IP>
```
- Login as `anonymous`.
- Use `put` to upload a file or `get` to download files.
- Example:
  ```bash
  put /path/to/local/file.txt
  get /path/to/server/file.txt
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
FTP Exploitation
├── Initial Reconnaissance
│   └── nmap --script=ftp-anon <TARGET_IP>
├── Service-Specific Enumeration
│   └── ftp <TARGET_IP>
└── File Upload/Download
    ├── put /path/to/local/file.txt
    └── get /path/to/server/file.txt
```

> [!SUCCESS] FTP Rule of Thumb
> Always check for anonymous access and weak file permissions.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Anonymous login abuse | Monitor FTP logs for unauthorized access attempts | Disable anonymous login or restrict permissions |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `nmap` scripts to detect anonymous FTP.
> 2. Exploit anonymous access by uploading/downloading files.
> 3. Monitor and secure FTP services from unauthorized access.

---

## 🔗 Related Topics

- [[FTP Enumeration]]
- [[File Upload/Download]]
- [[Service Misconfiguration]]

---

## 🧪 Practice

- [ ] HTB Room: `ftp`
- [ ] CTF Challenge: `ftp-anon`
```

This structured markdown document covers the theoretical and practical aspects of FTP exploitation, including reconnaissance, enumeration, vulnerability identification, exploitation, post-exploitation actions, defensive measures, and key takeaways.