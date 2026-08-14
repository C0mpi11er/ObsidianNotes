```markdown
---
tags:
  - cpts
  - penetration-testing
  - binary-reverse-engineering
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# Binary Reverse Engineering - Connection String Extraction

> **🎯 Objective:** Extract database connection strings and credentials from compiled applications using reverse engineering techniques.

---

## 📋 Overview

Applications often contain **hardcoded connection strings** with database credentials. Two main approaches are used for credential extraction:
- **ELF binary analysis** using GDB
- **.NET DLL examination** using dnSpy

**Key Concepts:**
- Hardcoded connection strings
- ELF binary analysis
- .NET assembly analysis

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
find / -name "octopus_checker" 2>/dev/null
```

### Service-Specific Enumeration
```bash
strings MultimasterAPI.dll | grep -i "server\|password\|connection"
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| SQL Server credentials (sa, admin accounts) | High impact on database security | Critical |
| Database names and server information | Reveals infrastructure details | Medium |
| Network topology from connection strings | Enables lateral movement | High |
| Development/production environment details | Provides context for further attacks | Low |

### Misconfiguration Checklist
- [ ] Hardcoded credentials in binaries
- [ ] Missing encryption on connection strings
- [ ] Lack of secret management systems

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: ELF Binary Analysis (GDB)
```bash
ssh htb-student@10.129.205.20
gdb ./octopus_checker
set disassembly-flavor intel
disas main
b *0x5555555551b0
run
info registers
x/s $rdx
```

### Attack Vector 2: .NET Assembly Analysis (dnSpy)
```bash
# Using dnSpy (.NET decompiler)
# Load DLL in dnSpy
# Navigate to Controllers/Classes
# Look for connection strings in:
# - Configuration sections
# - Database context classes
# - Connection string variables

strings MultimasterAPI.dll | grep -i "server\|password\|connection"
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Use extracted credentials for database access
sqlplus user/pass@db
```

### Persistence & Lateral Movement
```bash
# Password spraying with discovered passwords
hydra -l username -P password_list.txt ssh://target_ip
```

---

## 🗺️ Exam Mental Model

```text
Binary Reverse Engineering -> Connection String Extraction
  ├── ELF Binary Analysis (GDB)
  │   └── Set breakpoints, disassemble main function, examine registers
  └── .NET Assembly Analysis (dnSpy)
      └── Load DLL, navigate to classes, search for connection strings
```

> [!SUCCESS] Rule of Thumb: Always check compiled applications for hardcoded credentials.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Hardcoded credentials in binaries | Binary analysis attempts detection | Use configuration files or environment variables for sensitive data |
| Missing encryption on connection strings | Unauthorized GDB usage monitoring | Encrypt connection strings and use secret management systems |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Hardcoded credentials in binaries are a common vulnerability.
> 2. Use tools like GDB for ELF binary analysis and dnSpy for .NET assembly analysis.
> 3. Always check compiled applications for hardcoded connection strings.

---

## 🔗 Related Topics

- [[Binary Analysis]]
- [[Database Security]]
- [[Reverse Engineering]]

---

## 🧪 Practice

- [ ] HTB Room: Database Credentials Discovery
- [ ] CTF Challenge: Binary Reverse Engineering
```

---