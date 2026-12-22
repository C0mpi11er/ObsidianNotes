# 🐈 09_Hashcat
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

🔓 Password Cracking

> [!EXAMPLE] Identify Hash Type
> ```bash
> hash-identifier 2b576acbe6bcfda7294d6bd18041b8fe
> hashid 2b576acbe6bcfda7294d6bd18041b8fe
> name-that-hash -t 2b576acbe6bcfda7294d6bd18041b8fe
> ```

> [!CHECK] Common Hashcat Modes
> ```bash
> hashcat -m 0    # MD5
> hashcat -m 100  # SHA1
> hashcat -m 500  # MD5crypt ($1$)
> hashcat -m 1000 # NTLM
> hashcat -m 1800 # sha512crypt ($6$) – Linux /etc/shadow
> hashcat -m 3200 # bcrypt
> hashcat -m 5600 # NTLMv2 (Responder captures)
> hashcat -m 13100 # Kerberoast (TGS-REP)
> hashcat -m 18200 # AS-REP Roast (KRB5 AS-REP)
> ```

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

