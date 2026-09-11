`
# 🔐 Login Brute Forcing - Ultimate Cheat Sheet

---

## 📚 What is Brute Forcing?

A **trial-and-error method** used to crack passwords, login credentials, or encryption keys by systematically trying every possible combination of characters.

### Key Factors
- **Password Complexity** - Length and character variety
- **Computational Power** - Resources available to attacker
- **Security Measures** - Lockout policies, rate limiting, MFA

---

## 🔄 How Brute Forcing Works

```
1. START → 2. Generate Combination → 3. Apply to Target
                    ↓
2. Access Granted ← 4. Check Success
        ↓
    END (if unsuccessful, repeat)
```

---

## 🎯 Types of Brute Force Attacks

| Attack Type | Description | Best Used When |
|------------|-------------|----------------|
| **Simple Brute Force** | Tries every possible character combination (a-z, A-Z, 0-9, symbols) | No prior information about password |
| **Dictionary Attack** | Uses pre-compiled list of common passwords | Password likely weak or follows common patterns |
| **Hybrid Attack** | Combines dictionary + brute force (adds numbers/symbols to words) | Target uses slightly modified common passwords |
| **Credential Stuffing** | Uses leaked credentials from other breaches | Users may have reused passwords |
| **Password Spraying** | Attempts common passwords across many accounts | Account lockout policies are in place |
| **Rainbow Table Attack** | Uses precomputed hash tables to reverse passwords | Large number of password hashes need cracking |
| **Reverse Brute Force** | Tests known password against multiple usernames | Suspicion of password reuse across accounts |
| **Distributed Brute Force** | Distributes attempts across multiple machines | Password highly complex, single machine insufficient |

---

## 🔑 Default Credentials

### Common Router Defaults

| Device | Username | Password |
|--------|----------|----------|
| Linksys Router | admin | admin |
| Netgear Router | admin | password |
| TP-Link Router | admin | admin |
| Cisco Router | cisco | cisco |
| Ubiquiti UniFi AP | ubnt | ubnt |

---

## 🛠️ Brute-Forcing Tools

### **HYDRA** - Fast Network Login Cracker

**Features:**
- ✅ Supports numerous protocols
- ✅ Parallel connections for speed
- ✅ Flexible and adaptable
- ✅ Easy to use

**Syntax:**
```bash
hydra [-l LOGIN|-L FILE] [-p PASS|-P FILE] [-C FILE] -m MODULE [service://server[:PORT][/OPT]]
```

**Common Services:**

| Service | Description | Example Command |
|---------|-------------|-----------------|
| **FTP** | Brute-force FTP login | `hydra -l admin -P /path/to/password_list.txt ftp://192.168.1.100` |
| **SSH** | Brute-force SSH credentials | `hydra -l root -P /path/to/password_list.txt ssh://192.168.1.100` |
| **HTTP-POST** | Brute-force web login forms | `hydra -l admin -P /path/to/password_list.txt 127.0.0.1 http-post-form "/login.php:user=^USER^&pass=^PASS^:F=incorrect"` |

---

### **MEDUSA** - Massively Parallel Brute-Forcer

**Features:**
- ✅ Fast and parallel
- ✅ Modular design
- ✅ Wide service support

**Syntax:**
```bash
medusa [-h host|-H file] [-u username|-U file] [-p password|-P file] [-C file] -M module [OPT]
```

**Common Modules:**

| Module | Description | Example Command |
|--------|-------------|-----------------|
| **SSH** | Brute-force SSH login | `medusa -h 192.168.1.100 -u admin -P passwords.txt -M ssh` |
| **FTP** | Brute-force FTP (5 threads) | `medusa -h 192.168.1.100 -U users.txt -P passwords.txt -M ftp -t 5` |
| **RDP** | Brute-force Remote Desktop | `medusa -h 192.168.1.100 -u admin -P passwords.txt -M rdp` |
| **HTTP-GET** | Brute-force HTTP Basic Auth | `medusa -h www.example.com -U users.txt -P passwords.txt -M http -m GET` |
| **SSH (Stop on Success)** | Stop after first valid login | `medusa -h 192.168.1.100 -u admin -P passwords.txt -M ssh -f` |

---

## 📝 Custom Wordlist Generation

### **Username-Anarchy** - Generate Potential Usernames

| Command | Description |
|---------|-------------|
| `username-anarchy "Jane Smith"` | Generate usernames for "Jane Smith" |
| `username-anarchy -i names.txt` | Use file with names (space/CSV/TAB delimited) |
| `username-anarchy -a --country us` | Generate from US common names dataset |
| `username-anarchy -l` | List available format plugins |
| `username-anarchy -f format1,format2` | Use specific format plugins |
| `username-anarchy -@ example.com` | Append @example.com suffix |
| `username-anarchy --case-insensitive` | Generate lowercase usernames |

---

### **CUPP** (Common User Passwords Profiler) - Personalized Wordlists

| Command | Description |
|---------|-------------|
| `cupp -i` | Interactive mode - generate based on personal info |
| `cupp -w profiles.txt` | Generate from predefined profile file |
| `cupp -l` | Download popular password lists (rockyou.txt, etc.) |

---

## 🔍 Password Policy Filtering with GREP

Filter wordlists to match specific password policies using regex patterns:

| Policy Requirement | Grep Regex Pattern | Explanation |
|-------------------|-------------------|-------------|
| **Minimum Length (8 chars)** | `grep -E '^.{8,}$' wordlist.txt` | Matches 8+ characters |
| **At Least One Uppercase** | `grep -E '[A-Z]' wordlist.txt` | Matches uppercase letters |
| **At Least One Lowercase** | `grep -E '[a-z]' wordlist.txt` | Matches lowercase letters |
| **At Least One Digit** | `grep -E '[0-9]' wordlist.txt` | Matches digits 0-9 |
| **At Least One Special Char** | `grep -E '[!@#$%^&*()_+\-=\[\]{};:\'",.<>/?]' wordlist.txt` | Matches special symbols |
| **No Consecutive Repeated Chars** | `grep -v -E '(.)\1' wordlist.txt` | Excludes repeated characters |
| **Exclude Common Patterns** | `grep -v -i 'password' wordlist.txt` | Excludes "password" (case-insensitive) |
| **Exclude Dictionary Words** | `grep -v -f dictionary.txt wordlist.txt` | Excludes words from dictionary file |

### **Combining Multiple Requirements:**
```bash
# Minimum 8 chars AND at least one uppercase
grep -E '^.{8,}$' wordlist.txt | grep -E '[A-Z]'

# Minimum 8 chars, uppercase, AND digit
grep -E '^.{8,}$' wordlist.txt | grep -E '[A-Z]' | grep -E '[0-9]'
```

---

## 💡 Pro Tips

### **Hydra HTTP Form Placeholders:**
- `^USER^` - Replaced with each username
- `^PASS^` - Replaced with each password
- `F=` - Failure condition (string in response)
- `S=` - Success condition (string in response)

### **Performance Optimization:**
- Use `-t [threads]` to control parallel connections (default: 16)
- Use `-w [seconds]` to set timeout between attempts
- Use `-f` to exit after first valid credential found

### **Avoiding Detection:**
- Use password spraying for lockout policies
- Implement delays between attempts
- Rotate source IPs if possible
- Use realistic User-Agent headers

---

## ⚠️ Legal & Ethical Notice

**Only use these techniques on:**
- ✅ Systems you own
- ✅ Systems with explicit written permission
- ✅ Authorized penetration testing engagements
- ✅ CTF competitions and practice labs

**Unauthorized access to computer systems is illegal.**

---

## 📖 Quick Reference Card

```
HYDRA BASIC:
hydra -l [user] -P [wordlist] [target] [service]

HYDRA HTTP POST:
hydra -l [user] -P [wordlist] [target] http-post-form "/path:user=^USER^&pass=^PASS^:F=error"

MEDUSA BASIC:
medusa -h [host] -u [user] -P [wordlist] -M [module]

USERNAME GENERATION:
username-anarchy "[Full Name]"

PASSWORD PROFILING:
cupp -i

WORDLIST FILTERING:
grep -E '^.{8,}$' wordlist.txt | grep -E '[A-Z]'
```

---

**🎓 Practice Responsibly | ️ Stay Legal | 🔒 Secure Systems Ethically**
```