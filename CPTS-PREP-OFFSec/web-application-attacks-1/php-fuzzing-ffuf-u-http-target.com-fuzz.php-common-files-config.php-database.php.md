```markdown
---
tags:
  - cpts
  - penetration-testing
  - php-fuzzing
date: "2023-11-09"
status: complete
difficulty: intermediate
---

# PHP Fuzzing with ffuf

> **🎯 Objective:** Identify and exploit common PHP files on a target server using fuzzing techniques.

---

## 📋 Overview

PHP fuzzing involves sending various inputs to web applications to discover hidden or sensitive files. This technique is useful for finding configuration files, database connection strings, and other critical resources that may contain valuable information.

**Key Concepts:**
- **Fuzzing:** Automated process of submitting random data to a program.
- **ffuf:** A powerful HTTP Fuzzer written in Go.
- **Common PHP Files:** `config.php`, `database.php`, `web.config`

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
ffuf -u http://target.com/FUZZ.php -w /usr/share/seclists/Discovery/Web_Content/common.txt
```

### Service-Specific Enumeration
```bash
ffuf -u http://target.com/FUZZ.php -w /usr/share/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt
```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Unrestricted access to `config.php` | Exposure of database credentials | High |
| Presence of `database.php` with DB connection strings | Potential for SQL injection attacks | Medium |

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: Accessing Config Files
```bash
ffuf -u http://target.com/FUZZ.php -w /usr/share/seclists/Discovery/Web-Content/config_files.txt
```

### Attack Vector 2: Enumerating Database Connection Strings
```bash
ffuf -u http://target.com/FUZZ.php -w /usr/share/seclists/Injections/MYSQL-Injection-Dict.txt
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
PHP Fuzzing -> ffuf -> Common PHP Files (config.php, database.php) -> Identify Vulnerabilities -> Exploit
```

> [!SUCCESS] PHP Fuzzing Rule of Thumb
> Use `ffuf` with wordlists to discover hidden PHP files that may contain sensitive information.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| Unrestricted access to config.php | Monitor HTTP requests for unusual file accesses | Implement proper file permissions and restrict access via web server configurations |
| Presence of database.php with DB connection strings | Use WAF rules to block SQL injection attempts | Encrypt sensitive data in configuration files |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. `ffuf` is a powerful tool for fuzzing HTTP requests.
> 2. Common PHP files like `config.php` and `database.php` often contain valuable information.
> 3. Proper file permissions and WAF rules can mitigate risks associated with exposed configuration files.

---

## 🔗 Related Topics

- [[Web Application Fuzzing]]
- [[HTTP Request Smuggling]]
- [[SQL Injection]]

---

## 🧪 Practice

- [ ] HTB Room: PHPFuzz
- [ ] CTF Challenge: SQLiConfig
- [ ] Reproduce exploit manually without tools
```