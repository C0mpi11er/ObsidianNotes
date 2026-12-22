# 🐈 04_Hash_Cracking(HASHCAT)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ CREDS_HUB]]

> [!TLDR]
> **WHEN:** You have extracted password hashes (e.g., from SAM, NTDS.dit, `/etc/shadow`, or web databases) and need to recover the plaintext passwords.
>
> **FLOW:** IDENTIFY HASH TYPE (`hashid`) → SELECT ATTACK MODE (Dict → Rules → Mask) → EXECUTE → VERIFY CRACKED PASSWORDS
>
> **PRIMARY CHECKS:** `hashid`, `hashcat --help`, `-m` (mode), `-a` (attack mode), `-r` (rules), `?l?u?d?s` (charsets)
>
> **GOAL:** Efficiently recover plaintext passwords from cryptographic hashes using GPU-accelerated brute-force, dictionary, and hybrid attacks to enable lateral movement or privilege escalation.

---

## 🎯 OBJECTIVE

Leverage Hashcat, the world's fastest password recovery utility, to crack extracted hashes. By combining optimized wordlists, transformation rules, and custom mask patterns, you can systematically defeat weak or predictable password policies and recover credentials for further exploitation.

---

# 🔎 01 — DISCOVERY

## Automated Hash Identification

```bash
# Identify hash type using hashid
hashid -m "5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8"
# Output: [+] SHA-256 [Hashcat Mode: 1400]

# Alternatively, use hashcat's built-in help to search
hashcat --help | grep -i "ntlm\|sha256\|bcrypt"
```

## Manual Hash Analysis
> [!CHECK]  
> **Look for:**
> - **Length & Character Set:** NTLM is always 32 hex chars. SHA-512 is 128 hex chars.
> - **Format:** `$6$` indicates sha512crypt (Linux). `$2a$` or `$2b$` indicates bcrypt.
> - **Salting:** Modern hashes (bcrypt, sha512crypt) include a salt, making pre-computed rainbow tables useless.

---

# 🧭 02 — DECISION TREE

```text
                     HASH EXTRACTED
                          │
                          ▼
                 Identify Hash Type (-m)
                          │
                          ▼
                 Is it a weak/fast hash? 
                 (e.g., MD5, NTLM, SHA1)
                    │           │
                   YES          NO (Slow: bcrypt, Argon2)
                    │           │
                    ▼           ▼
              Dictionary Attack   Hybrid/Mask Attack
              (-a 0)              (-a 6 / -a 7 / -a 3)
                    │           │
                    ▼           ▼
              Apply Rules?      Define Custom Charset
              (-r best64)       (-1 ?l?d)
                    │           │
                    ▼           ▼
              Still Uncracked?  Still Uncracked?
                    │           │
                    └─────┬─────┘
                          ▼
                 Combine: Hybrid Wordlist + Mask
                 (-a 6 wordlist.txt ?d?s)
                          │
                          ▼
                 Verify with --show
```

---

# 💥 03 — EXPLOITATION

## Attack Vector 1 — Dictionary Attack (Mode 0)

> [!WHEN]  
> You suspect users are using common passwords, leaked credentials, or company-specific patterns.

### EXPLOIT
```bash
# Basic dictionary attack (e.g., NTLM hash)
hashcat -a 0 -m 1000 hashes.txt /usr/share/wordlists/rockyou.txt

# With transformation rules (highly recommended)
hashcat -a 0 -m 1000 hashes.txt /usr/share/wordlists/rockyou.txt -r /usr/share/hashcat/rules/best64.rule

# Output results to a specific file
hashcat -a 0 -m 1000 hashes.txt rockyou.txt -r best64.rule -o cracked.txt
```

---

## Attack Vector 2 — Mask Attack / Brute-Force (Mode 3)

> [!WHEN]  
> You know the password policy (e.g., "8 characters, 1 uppercase, 1 digit, 1 special") and dictionary attacks have failed.

### EXPLOIT
```bash
# 8 characters, all lowercase
hashcat -a 3 -m 1000 hashes.txt "?l?l?l?l?l?l?l?l"

# Uppercase + 4 lowercase + digit + symbol (e.g., Summer1!)
hashcat -a 3 -m 1000 hashes.txt "?u?l?l?l?l?d?s"

# Incremental mode: Try lengths 6 through 8 (all chars)
hashcat -a 3 -m 1000 hashes.txt --increment --increment-min=6 --increment-max=8 "?a?a?a?a?a?a?a?a"
```

---

## Attack Vector 3 — Hybrid Attacks (Modes 6 & 7)

> [!WHEN]  
> You have a base wordlist (e.g., company name, seasons) but need to append/prepend predictable patterns (e.g., `2024!`, `123`).

### EXPLOIT
```bash
# Mode 6: Wordlist + Mask (Append)
# Appends 1 digit and 1 special char to every word in rockyou.txt
hashcat -a 6 -m 1000 hashes.txt /usr/share/wordlists/rockyou.txt "?d?s"

# Mode 7: Mask + Wordlist (Prepend)
# Prepends 1 uppercase and 1 digit to every word
hashcat -a 7 -m 1000 hashes.txt "?u?d" /usr/share/wordlists/rockyou.txt
```

---

## Attack Vector 4 — Custom Charsets

> [!WHEN]  
> The default `?a` (all characters) is too large, but you know the specific character set used (e.g., only hex or specific symbols).

### EXPLOIT
```bash
# Define custom charset 1 (?1) as lowercase + digits
hashcat -a 3 -m 1000 hashes.txt -1 "?l?d" "?1?1?1?1?1?1?1?1"

# Define custom charset 1 (mixed case) and 2 (digits + specific symbols)
hashcat -a 3 -m 1000 hashes.txt -1 "?u?l" -2 "?d!@#$" "?1?1?1?1?2?2"
```

---

# 🧪 04 — VERIFICATION

After the attack completes (or is paused):

```bash
# Show all successfully cracked hashes
hashcat -m 1000 hashes.txt --show

# Show only the hashes that remain uncracked
hashcat -m 1000 hashes.txt --left

# Monitor attack progress in real-time (in a separate terminal or via screen/tmux)
hashcat -m 1000 hashes.txt rockyou.txt --status
```

> [!SUCCESS]  
> The plaintext password is recovered and can be used for Pass-the-Hash, SSH login, or web application authentication.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Hashcat stores cracked hashes in `hashcat.potfile`. While useful for resuming, it can leak cracked credentials if the attack machine is compromised.

### Action
```bash
# View the potfile
cat ~/.hashcat/hashcat.potfile

# Remove the potfile if operational security requires it
rm ~/.hashcat/hashcat.potfile

# Clear bash history containing sensitive hashcat commands
history -c
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
HASHCAT WORKFLOW
│
├── 1. Identify: hashid -m 2b576acbe6bcfda7294d6bd18041b8fe → Get Mode (-m)
├── 2. Start Simple: -a 0 (Dictionary) + -r best64.rule
├── 3. Escalate: -a 6 / -a 7 (Hybrid) with targeted wordlists
├── 4. Brute Force: -a 3 (Mask) with custom charsets (?l?u?d?s)
├── 5. Monitor: --status (Pause with 's', Resume with 'r', Quit with 'q')
└── 6. Extract: --show to get plaintext passwords
```

---

# ⚡ 07 — QUICK REFERENCE

| Category | Value / Command |
|---|---|
| **Common Modes** | `0`=MD5, `100`=SHA1, `1000`=NTLM, `1800`=sha512crypt, `3200`=bcrypt |
| **Attack Modes** | `-a 0` (Dict), `-a 3` (Mask), `-a 6` (Word+Mask), `-a 7` (Mask+Word) |
| **Charsets** | `?l` (a-z), `?u` (A-Z), `?d` (0-9), `?s` (symbols), `?a` (all) |
| **Custom Charset** | `-1 "?l?d"` (Assigns lowercase+digits to `?1`) |
| **Top Rules** | `best64.rule`, `rockyou-30000.rule`, `T0XlC.rule`, `leetspeak.rule` |
| **Show Cracked** | `hashcat -m <mode> <hashfile> --show` |
| **Show Uncracked** | `hashcat -m <mode> <hashfile> --left` |
| **Incremental** | `--increment --increment-min=6 --increment-max=8` |
| **Performance** | GPU accelerated by default; use `--status` to monitor |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection | Mitigation |
|---|---|---|
| Dictionary/Mask Cracking | N/A (Performed offline on attacker machine) | Enforce **long, complex passwords** (14+ chars) to make brute-force computationally infeasible. |
| Weak Hash Algorithms | N/A | Migrate from fast hashes (MD5, NTLM, SHA1) to **slow, salted hashes** (bcrypt, Argon2, sha512crypt). |
| Password Reuse | N/A | Implement **password history** policies and deploy **Multi-Factor Authentication (MFA)**. |
| Leaked Wordlists | N/A | Block known breached passwords using tools like Azure AD Password Protection or HaveIBeenPwned API. |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Hashcat is a force multiplier, but it is bound by mathematics.** A fast hash like NTLM can be cracked at billions of guesses per second on a modern GPU, making an 8-character password trivial to break. However, a slow hash like bcrypt or Argon2 reduces that rate to thousands of guesses per second. Always start with dictionary + rules (`-a 0 -r best64.rule`), as humans are predictable. Only resort to mask attacks (`-a 3`) when you have strict knowledge of the password policy, and use custom charsets (`-1`, `-2`) to drastically reduce the keyspace.

> [!TLDR]  
> **1. `hashid` → 2. `-a 0` + Rules → 3. `-a 6`/`-a 7` Hybrid → 4. `-a 3` Mask (Custom Charsets) → 5. `--show`.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ CREDS_HUB]]  ·  Manual home → [[README]]

