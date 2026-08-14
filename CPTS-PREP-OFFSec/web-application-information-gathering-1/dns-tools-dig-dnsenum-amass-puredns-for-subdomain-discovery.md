```markdown
---
tags:
  - cpts
  - penetration-testing
  - "DNS"
date: "{{DATE}}"
status: complete
difficulty: "Intermediate"
---

# DNS Reconnaissance

> **🎯 Objective:** Utilize DNS tools to discover and enumerate subdomains.

---

## 📋 Overview

DNS reconnaissance involves using various tools like `dig`, `dnsenum`, `amass`, and `puredns` to gather information about a target's domain structure. This phase is crucial for identifying potential entry points and hidden services.

**Key Concepts:**
- DNS Enumeration
- Subdomain Discovery
- Zone Transfers

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
dig +nocmd example.com any | grep -i "example\.com"
dnsenum --threads=5 example.com
amass enum -d example.com
puredns find example.com subdomains.txt
```

### Service-Specific Enumeration
```bash
dig @8.8.8.8 example.com axfr
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `*.txt` / `*.xml` | Configuration files with sensitive information |
| `*.json` / `*.yaml` | Application configuration files |
| `*.conf` / `*.ini` | Service configurations |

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
| Open DNS Resolvers | Unauthorized access to internal zones | High |
| Zone Transfer Enabled | Full disclosure of domain structure and records | Critical |

### Misconfiguration Checklist
- [ ] Open DNS resolvers allowing zone transfers
- [ ] Insecurely configured subdomains
- [ ] Missing SPF, DKIM, DMARC records

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Zone Transfer
```bash
dig @ns.example.com example.com axfr
```

### Attack Vector 2: DNS Cache Poisoning
```bash
# Example command for cache poisoning (hypothetical)
python dns_cache_poison.py -t ns.example.com -d example.com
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
DNS Reconnaissance -> Initial Enumeration (dig, dnsenum) -> Subdomain Discovery (amass, puredns) -> Vulnerability Identification (Zone Transfer, Open Resolvers)
```

> [!SUCCESS] DNS Rule of Thumb
> Always check for zone transfers and open resolvers during initial reconnaissance.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Zone Transfer | Monitor DNS logs for unauthorized queries | Restrict zone transfer permissions |
| Open Resolvers | Use firewall rules to block external requests | Implement DNSSEC |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use `dig`, `dnsenum`, `amass`, and `puredns` for subdomain discovery.
> 2. Check for zone transfers and open resolvers to identify misconfigurations.
> 3. Secure DNS configurations to prevent unauthorized access.

---

## 🔗 Related Topics

- [[DNS Enumeration]]
- [[Subdomain Discovery]]
- [[Zone Transfer]]

---

## 🧪 Practice

- [ ] HTB Room: `dns-recon`
- [ ] CTF Challenge: `dns-cache-poisoning`
- [ ] Reproduce exploit manually without tools
```