```markdown
---
tags:
  - cpts
  - penetration-testing
  - upload-paths
date: "2023-11-07"
status: complete
difficulty: intermediate
---

# Upload Paths Discovery

> **🎯 Objective:** Identify and exploit insecure file upload paths to gain unauthorized access.

---

## 📋 Overview

Upload paths are directories on a web server where users can upload files. These paths often serve as entry points for attackers looking to inject malicious content or bypass security measures. Identifying these paths is crucial in the reconnaissance phase of an engagement.

**Key Concepts:**
- File Upload Vulnerabilities
- Directory Traversal
- Source Code Inspection

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
nmap -sC -sV <TARGET_IP>
```

### Service-Specific Enumeration
```bash
gobuster dir -u http://<TARGET_IP>/ -w /usr/share/wordlists/dirb/common.txt
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `/uploads/` | Common upload directory for user-uploaded files |
| `/profile_images/` | Directory for profile pictures and other personal images |
| `/assets/images/` | Asset management folder with potentially insecure permissions |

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
| Insecure file upload paths | Unauthorized access to sensitive data | High |
| Directory traversal vulnerabilities | Remote code execution | Critical |

### Misconfiguration Checklist
- [ ] Unrestricted file uploads
- [ ] Lack of MIME type validation
- [ ] Missing server-side validation

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Insecure File Uploads
```bash
curl -X POST http://<TARGET_IP>/uploads/ -F "file=@malicious_payload.php"
```

### Attack Vector 2: Directory Traversal
```bash
curl http://<TARGET_IP>/uploads/../../../../etc/passwd
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
find / -name .htaccess -type f 2>/dev/null
```

### Persistence & Lateral Movement
```bash
crackmapexec smb <TARGET_IP> -u admin -p 'password' --shares
```

---

## 🗺️ Exam Mental Model

```text
Upload Paths -> Discovery (gobuster, nmap) -> Enumeration (grep, curl) -> Exploitation (file upload, directory traversal)
```

> [!SUCCESS] Upload Path Rule of Thumb
> Always check for common upload directories like `/uploads/`, `/profile_images/`, and `/assets/images/`.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Insecure file uploads | Monitor logs for unauthorized file types | Implement strict MIME type validation |
| Directory traversal | Use web application firewalls (WAF) | Restrict directory access permissions |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Common upload paths include `/uploads/`, `/profile_images/`, and `/assets/images/`.
> 2. Use tools like gobuster to discover directories.
> 3. Validate file types and restrict directory access.

---

## 🔗 Related Topics

- [[File Upload Vulnerabilities]]
- [[Directory Traversal Attacks]]
- [[Web Application Firewalls]]

---

## 🧪 Practice

- [ ] HTB Room: Upload Paths
- [ ] CTF Challenge: Insecure File Uploads
- [ ] Reproduce exploit manually without tools
```