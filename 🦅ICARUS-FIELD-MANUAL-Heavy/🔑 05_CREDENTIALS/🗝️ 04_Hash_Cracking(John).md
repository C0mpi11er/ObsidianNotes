# 🗝️ 04_Hash_Cracking(John)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ CREDS_HUB]]

 John the Ripper (JtR)

> [!TLDR]
> **WHEN:** You have extracted password hashes or protected files and need to recover plaintext credentials for lateral movement or privilege escalation.
>
> **FLOW:** IDENTIFY HASH (`hashid`) → CONVERT (if file, via `*2john`) → SELECT MODE (Single / Wordlist / Incremental) → APPLY RULES → VERIFY
>
> **PRIMARY CHECKS:** `hashid -j`, `--format`, `--rules`, `--show`, `--wordlist`
>
> **GOAL:** Efficiently crack cryptographic hashes and protected file archives using John the Ripper's versatile cracking engines, custom transformation rules, and built-in format converters.

---

## 🎯 OBJECTIVE

Leverage John the Ripper's advanced cracking capabilities to recover plaintext passwords. Unlike purely brute-force tools, JtR excels at intelligent password guessing through its "Single Crack" mode (using username/GECOS context), powerful wordlist mutation rules, and statistical incremental (Markov) modes, making it highly effective against real-world password policies.

---

# 🔎 01 — DISCOVERY

## Automated Hash Identification

```bash
# Identify hash format using hashid (JtR compatible output)
hashid -j "5e884898da28047151d0e56f8dc6292773603d0d6aabbdd62a11ef721d1542d8"

# Alternatively, let John auto-detect (works for most common formats)
john --wordlist=/usr/share/wordlists/rockyou.txt hashes.txt
```

## Manual Format Selection
If auto-detection fails or is ambiguous, explicitly define the format:
```bash
# List all supported formats
john --list=formats | grep -i "nt\|md5\|sha"

# Specify format explicitly
john --format=raw-sha1 hashes.txt
john --format=nt hashes.txt
```

> [!CHECK]  
> **Look for:**
> - **File-based hashes:** Require conversion via `*2john` scripts before cracking.
> - **Salted hashes:** Ensure the salt is included in the hash string (e.g., `$6$salt$hash` for SHA-512 crypt).
> - **JtR Potfile:** Check `~/.john/john.pot` to see if the hash was already cracked in a previous session.

---

# 🧭 02 — DECISION TREE

```text
                     HASH OR PROTECTED FILE ACQUIRED
                          │
                          ▼
                 Is it a protected file? 
                 (.zip, .ssh, .pdf, .kdbx, .docx)
                    │           │
                   YES          NO (Raw Hash)
                    │           │
                    ▼           ▼
              Convert via      Identify Hash Format
              *2john scripts   (hashid -j)
                    │           │
                    └─────┬─────┘
                          ▼
                 Select Cracking Mode
                    │
        ┌───────────┼───────────┐
        ▼           ▼           ▼
   Single Crack  Wordlist    Incremental
   (Context)     (+ Rules)   (Brute-force)
        │           │           │
        └─────┬─────┴─────┬─────┘
              ▼           ▼
         Cracked?      Still Running?
              │           │
             YES          ▼
              │      Pause (s) / Status
              ▼           │
         john --show ◄────┘
```

---

# 💥 03 — EXPLOITATION

## Attack Vector 1 — File Conversion & Cracking

> [!WHEN]  
> You have a protected file (e.g., SSH key, ZIP archive, PDF, KeePass database, Office document) and need to extract its hash for JtR.

### EXPLOIT
```bash
# 1. Convert file to JtR-compatible hash format
zip2john archive.zip > zip.hash
ssh2john id_rsa > ssh.hash
pdf2john document.pdf > pdf.hash
keepass2john database.kdbx > keepass.hash
office2john document.docx > office.hash

# 2. Crack the converted hash
john --wordlist=/usr/share/wordlists/rockyou.txt zip.hash

# 3. View cracked password
john --show zip.hash
```

---

## Attack Vector 2 — Wordlist Mode with Rules (Recommended)

> [!WHEN]  
> You have a list of candidate passwords and want to maximize hits by applying common mutations (e.g., `Password` → `Password123!`, `p@ssword`).

### EXPLOIT
```bash
# Basic dictionary attack
john --wordlist=/usr/share/wordlists/rockyou.txt hashes.txt

# Dictionary attack WITH transformation rules (Highly Effective)
john --wordlist=/usr/share/wordlists/rockyou.txt --rules hashes.txt

# Use a specific, aggressive rule set (e.g., Best64, Dive, or custom)
john --wordlist=/usr/share/wordlists/rockyou.txt --rules=Best64 hashes.txt
```

---

## Attack Vector 3 — Single Crack Mode

> [!WHEN]  
> You are targeting Linux `/etc/passwd` and `/etc/shadow` files, and want JtR to use the username and GECOS (full name/comment) field to generate highly targeted, context-aware guesses.

### EXPLOIT
```bash
# Combine passwd and shadow into a single file (unshadow)
unshadow /etc/passwd /etc/shadow > unshadowed.txt

# Run Single Crack mode (uses username/GECOS as base for mutations)
john --single unshadowed.txt

# View results
john --show unshadowed.txt
```

---

## Attack Vector 4 — Incremental (Brute-Force) Mode

> [!WHEN]  
> Dictionary attacks have failed, and you need to exhaustively search the keyspace using JtR's statistical Markov chain models.

### EXPLOIT
```bash
# Default incremental mode (uses config-defined charset)
john --incremental hashes.txt

# Specific charset incremental (e.g., ASCII printable)
john --incremental=ASCII hashes.txt

# Custom length-constrained incremental (via john.conf)
john --incremental=Digits hashes.txt
```

---

# 🧪 04 — VERIFICATION

After the cracking session (or while it is running):

```bash
# Display all successfully cracked passwords
john --show hashes.txt

# Display only cracked passwords for a specific format
john --show --format=nt hashes.txt

# Monitor real-time progress (in a separate terminal)
john --status
# Press 's' to pause, 'r' to resume, 'q' to quit and save progress
```

> [!SUCCESS]  
> The plaintext password is recovered and displayed, ready to be used for authentication, Pass-the-Hash, or further lateral movement.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> JtR saves all cracked hashes in the `john.pot` file. Leaving this file on a shared or compromised attack machine can leak your findings.

### Action
```bash
# 1. View the potfile (optional, for record-keeping)
cat ~/.john/john.pot

# 2. Delete the potfile to clear history (Operational Security)
rm -f ~/.john/john.pot

# 3. Remove temporary hash files generated during the engagement
rm -f *.hash unshadowed.txt

# 4. Clear bash history containing sensitive hash paths
history -c
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
JOHN THE RIPPER WORKFLOW
│
├── 1. Identify: `hashid -j 2b576acbe6bcfda7294d6bd18041b8fe` or let JtR auto-detect
├── 2. Convert: If file, run `*2john file > file.hash`
├── 3. Select Mode: 
│      ├── Context available? → `--single`
│      ├── Have wordlist? → `--wordlist=rockyou.txt --rules`
│      └── Last resort? → `--incremental`
├── 4. Monitor: `john --status` (Pause 's', Resume 'r', Quit 'q')
└── 5. Extract: `john --show <file>` to get plaintext results
```

---

# ⚡ 07 — QUICK REFERENCE

| Goal | Command |
|---|---|
| Identify Hash Format | `hashid -j 2b576acbe6bcfda7294d6bd18041b8fe` |
| List Supported Formats | `john --list=formats` |
| Basic Wordlist Attack | `john --wordlist=rockyou.txt hashes.txt` |
| Wordlist + Rules | `john --wordlist=rockyou.txt --rules hashes.txt` |
| Single Crack (Linux) | `john --single unshadowed.txt` |
| Incremental Brute-Force | `john --incremental=ASCII hashes.txt` |
| Show Cracked Passwords | `john --show hashes.txt` |
| Monitor Progress | `john --status` |
| Convert ZIP to Hash | `zip2john archive.zip > zip.hash` |
| Convert SSH to Hash | `ssh2john id_rsa > ssh.hash` |
| Convert PDF to Hash | `pdf2john doc.pdf > pdf.hash` |
| Convert KeePass to Hash| `keepass2john db.kdbx > keepass.hash` |
| Convert Office to Hash | `office2john doc.docx > office.hash` |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection | Mitigation |
|---|---|---|
| Dictionary/Rule Attacks | N/A (Performed offline on attacker hardware) | Enforce **long, complex passwords** (14+ chars) and block common dictionary words + mutations. |
| Incremental Brute-Force | N/A | Use **slow, salted hashing algorithms** (e.g., bcrypt, Argon2, SHA-512 crypt) to drastically reduce guesses per second. |
| File Extraction | N/A | Encrypt sensitive files with **strong, unique passphrases**; avoid reusing passwords across services. |
| Potfile Leakage | File system monitoring on attack infrastructure | Secure attack machines; regularly wipe `~/.john/john.pot` and temporary hash files post-engagement. |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **John the Ripper’s true power lies in its `--rules` engine.** A raw wordlist attack might fail, but appending `--rules` (like `Best64` or `Dive`) mutates base words with common patterns (capitalization, leetspeak, appending years/symbols), cracking real-world passwords exponentially faster than pure brute-force. Always check `john --show` before starting a new session—JtR automatically checks the `john.pot` file and will instantly display previously cracked hashes without wasting compute cycles.

> [!TLDR]  
> **1. Identify/Convert → 2. Wordlist + `--rules` → 3. Fallback to `--incremental` → 4. `john --show`.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ CREDS_HUB]]  ·  Manual home → [[README]]

