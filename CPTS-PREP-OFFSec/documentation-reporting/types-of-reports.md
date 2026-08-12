---
tags:
  - cpts
  - penetration-testing
  - reports
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# Types of Reports

> **🎯 Objective:** Understand different types of security assessment reports and their structures.

---

## 📋 Overview

Report structure varies based on the type of assessment (vulnerability assessments, penetration tests, attestation reports) and client requirements. This ensures appropriate deliverables for various security needs.

**Key Concepts:**
- Assessment methodologies
- Report formats
- Client communication
- Ethical boundaries

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Not applicable in this context.
```

### Service-Specific Enumeration
```bash
# Not applicable in this context.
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
| Unauthenticated RCE | Full system compromise | Critical |
| Weak default credentials | Easy access to systems | High |
| Missing security patches | Exploitable vulnerabilities | Medium |
| Misconfigured firewall rules | Open ports and services | Low |

### Misconfiguration Checklist
- [ ] Default passwords in use
- [ ] Insecure file permissions
- [ ] Unpatched software versions
- [ ] Exposed sensitive data

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Weak Credentials
```bash
# Example command:
hydra -l admin -p password ssh://target_ip
```

### Attack Vector 2: Unpatched Vulnerabilities
```bash
# Example command:
nmap --script vuln target_ip
```

### Attack Vector 3: Misconfigured Services
```bash
# Example command:
crackmapexec smb //target_ip -u admin -p password
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Example commands:
whoami /all
net user administrator /add
```

### Persistence & Lateral Movement
```bash
# Example commands:
mimikatz.exe "sekurlsa::logonpasswords" exit
powershell -c "Add-MpPreference -ExclusionPath 'C:\path\to\malware'"
```

---

## 🗺️ Exam Mental Model

```text
Types of Reports -> Assessment Types (Vulnerability, Penetration) -> Report Categories (Internal/External) -> Specialized Assessments (Purple Team, Cloud-Focused) -> Additional Deliverables (Attestation, Presentation)
```

> [!SUCCESS] Reporting Rule of Thumb
> Ensure the report structure aligns with the assessment type and client requirements.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Weak credentials | Intrusion detection systems (IDS) | Regular password audits |
| Unpatched software | Vulnerability scanners | Patch management policies |
| Misconfigured services | Security configuration reviews | Automated compliance checks |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. **Assessment type** determines report structure and content.
> 2. **Client perspective** (black/grey/white box) affects methodology.
> 3. **Draft report process** enables client collaboration.
> 4. **Specialized assessments** require interdisciplinary expertise.
> 5. **Post-remediation testing** needs strict scope control.
> 6. **Ethical boundaries** must be maintained throughout.
> 7. **Professional communication** essential for client success.

---

## 🔗 Related Topics

- [[Assessment Methodologies]]
- [[Report Writing Best Practices]]
- [[Penetration Testing Phases]]

---

## 🧪 Practice

- [ ] HTB Room: Types of Reports
- [ ] CTF Challenge: Reporting Vulnerabilities
- [ ] Reproduce report structure manually without tools