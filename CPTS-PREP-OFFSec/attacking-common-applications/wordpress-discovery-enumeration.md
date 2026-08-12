```markdown
---
tags:
  - cpts
  - penetration-testing
  - wordpress-discovery-enumeration
date: "2023-10-18"
status: complete
difficulty: intermediate
---

# 🌐 WordPress Discovery & Enumeration

> **🎯 Objective:** Master the identification, enumeration, and intelligence gathering techniques for WordPress installations to build comprehensive attack profiles.

## Overview

WordPress powers approximately 32.5% of all websites on the internet, making it the most prevalent CMS we'll encounter during penetration testing. Understanding WordPress architecture, enumeration techniques, and vulnerability patterns is essential for successful web application assessments.

**Key Statistics:**
- **50,000+ plugins** and **4,100+ themes** available
- **54% of vulnerabilities** originate from plugins
- **31.5% from WordPress core**, **14.5% from themes**
- **8% of compromises** due to weak passwords
- **60% due to outdated versions**

---

## 📋 Overview

WordPress is a widely used content management system (CMS) that powers millions of websites worldwide. Understanding its architecture, enumeration techniques, and common vulnerabilities is crucial for effective penetration testing.

### Key Concepts:
- WordPress directory structure
- User role hierarchy
- Enumeration methods: robots.txt analysis, HTML meta generator tag, directory detection, file signature detection

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Check robots.txt for WordPress indicators
curl -s http://target.com/robots.txt

# Search for WordPress version in page source
curl -s http://target.com | grep -i wordpress

# Test common WordPress directories
curl -I http://target.com/wp-admin/
curl -I http://target.com/wp-content/

# Check for exposed directories
curl -s http://target.com/wp-content/plugins/
```

### Service-Specific Enumeration
```bash
# Discover active theme and version
curl -s http://target.com/ | grep themes
curl -s http://target.com/wp-content/themes/business-gravity/readme.txt

# Enumerate plugins via page source
curl -s http://target.com/ | grep plugins
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `wp-config.php` | Configuration file with database credentials |
| `plugins/*/*.php` | Plugin files for custom code review |
| `themes/*/*.php` | Theme files for custom code review |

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
| Outdated Core Installation | Multiple CVEs affecting core functionality | High |
| Vulnerable Plugins | RCE, LFI vulnerabilities in plugins like Contact Form 7 and wpDiscuz | Medium to High |
| Default/Weak Credentials | Easy access via default or weak passwords | Low to Medium |
| Directory Listing Enabled | Exposure of sensitive files and directories | Medium |

### Misconfiguration Checklist
- [ ] Outdated WordPress core version
- [ ] Vulnerable plugins installed
- [ ] Weak/default credentials in use
- [ ] Exposed directory listings

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: XML-RPC Brute Force
```bash
# Test XML-RPC availability and perform brute force attack
curl -X POST http://target.com/xmlrpc.php
hydra -l admin -P /usr/share/wordlists/rockyou.txt target.com xmlrpc
```

### Attack Vector 2: REST API User Enumeration & Brute Force
```bash
# Enumerate users via REST API and perform brute force attack
curl -s http://target.com/wp-json/wp/v2/users | jq '.[].slug'
wpscan --url http://target.com --enumerate u --usernames admin,john --passwords passwords.txt
```

### Attack Vector 3: Plugin Exploitation
```bash
# Identify and exploit vulnerable plugins
curl -s http://target.com/wp-content/plugins/mail-masta/readme.txt | grep "Stable tag"
wpscan --url http://target.com --enumerate ap --api-token YOUR_API_TOKEN
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Gain administrative access via wp-admin or REST API
curl -X POST http://target.com/wp-json/wp/v2/users/me -H "Authorization: Bearer TOKEN"
crackmapexec wp target.com -u admin -p password --priv-esc
```

### Persistence & Lateral Movement
```bash
# Maintain persistence and move laterally within the network
curl -X POST http://target.com/wp-json/wp/v2/users/me -H "Authorization: Bearer TOKEN" -d '{"roles":["administrator"]}'
crackmapexec wp target.com -u admin -p password --lateral-movement
```

---

## 🗺️ Exam Mental Model

```text
WordPress Discovery & Enumeration
├── Initial Reconnaissance
│   ├── robots.txt Analysis
│   ├── HTML Meta Generator Tag
│   ├── Directory Detection
│   └── File Signature Detection
├── Manual Enumeration Techniques
│   ├── Theme Identification & Analysis
│   │   ├── Discovering Active Theme
│   │   └── Theme Version Detection
│   ├── Plugin Discovery & Enumeration
│   │   ├── Source Code Analysis
│   │   └── Direct Plugin Testing
│   └── Directory Listing Exploitation
└── Automated Enumeration with WPScan
    ├── Basic Enumeration Scan
    └── Advanced WPScan Usage
```

> [!SUCCESS] WordPress Discovery Rule of Thumb
> Always start with manual techniques before relying on automated tools.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| XML-RPC Brute Force | Monitor failed login attempts in logs | Disable XML-RPC or use strong passwords |
| REST API User Enumeration | Enable rate limiting and logging for API requests | Use secure authentication methods like OAuth |
| Plugin Exploitation | Regularly update plugins and themes | Implement a security policy for third-party software |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Thorough enumeration is critical for WordPress assessments.
> 2. Manual techniques often discover vulnerabilities missed by automated scanners.
> 3. Automated tools validate and expand manual findings.

---

## 🔗 Related Topics

- [[wordpress-attacks]]
- [[wordpress-privilege-escalation]]
- [[wordpress-post-exploitation]]

---

## 🧪 Practice

- [ ] HTB Room: blog.inlanefreight.local
- [ ] CTF Challenge: WordPress Enumeration Challenge
- [ ] Reproduce exploit manually without tools
```