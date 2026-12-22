# 🕵️ John
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

🔓 Password Cracking (John the Ripper Edition)

> [!EXAMPLE] Identify Hash Type
> ```bash
> hash-identifier 2b576acbe6bcfda7294d6bd18041b8fe
> hashid 2b576acbe6bcfda7294d6bd18041b8fe
> name-that-hash -t 2b576acbe6bcfda7294d6bd18041b8fe
> john --show=types hash.txt   # John can also auto-detect formats
> ```

> [!CHECK] Common John Formats
> ```bash
> john --format=raw-md5        # MD5
> john --format=raw-sha1       # SHA1
> john --format=md5crypt       # MD5crypt ($1$)
> john --format=NT             # NTLM (Windows)
> john --format=sha512crypt    # sha512crypt ($6$) – Linux /etc/shadow
> john --format=bcrypt         # bcrypt ($2a$/$2b$/$2y$)
> john --format=netntlmv2      # NTLMv2 (Responder captures)
> john --format=krb5tgs        # Kerberoast (TGS-REP)
> john --format=krb5pa-md5     # AS-REP Roast (KRB5 AS-REP)
> ```

> [!SUCCESS] Essential John Commands
> ```bash
> # Basic crack with default wordlist
> john hash.txt
> 
> # Crack with a specific wordlist
> john --wordlist=/usr/share/wordlists/rockyou.txt hash.txt
> 
> # Force a specific format (when auto-detect fails)
> john --format=NT --wordlist=rockyou.txt hashes.txt
> 
> # Show already cracked passwords
> john --show hash.txt
> 
> # Display the pot file (all cracked hashes)
> cat ~/.john/john.pot
> 
> # Reset progress and start over
> john --pot=custom.pot --wordlist=rockyou.txt hash.txt
> ```

> [!TIP] Pro Tips
> - [ ] **Auto-detection is John's superpower:** Unlike Hashcat, John will usually detect the hash type automatically. You rarely *need* `--format=` unless you have ambiguous hashes.
> - [ ] **Jumbo version:** Make sure you're using `john` (Jumbo) — the community version has way fewer formats. Check with `john --list=formats | wc -l` (Jumbo has 400+).
> - [ ] **Rules are powerful:** Use `--rules=Single` or `--rules=RockYou` to apply mangling rules on top of your wordlist for way more hits.
> - [ ] **Combine with Hashcat:** Many pros use Hashcat for raw GPU speed on simple hashes, and John for complex formats or when they need rules/mangling. Both write to the same `.pot` file style!

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

