# 🗝️ SSH Keys HOOPS
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

[!TLDR] 
The bash command itself will execute without throwing an error, but **using the resulting file for SSH authentication will almost certainly fail**. This is due to three critical issues: the key is **password-encrypted**, the file **permissions will be too open**, and using `-a` (append) risks corrupting the file if it already exists.

---

### [!CHECK] Why It Will Fail (The Checklist)
- [ ] **Encrypted Key**: The header `Proc-Type: 4,ENCRYPTED` means this private key is locked with a passphrase. SSH will prompt for it, and if you don't know it, authentication will fail.
- [ ] **File Permissions**: SSH strictly requires private keys to be readable *only* by the owner. A file created with `echo | tee` will likely default to `644` (world-readable), causing SSH to abort with: `Permissions 0644 for 'id_rsa' are too open.`
- [ ] **Append vs. Overwrite**: The `-a` flag in `tee -a` means *append*. If `id_rsa` already exists (even with a single hidden character or old data), appending this block will corrupt the file, making it an invalid PEM format.
- [ ] **Hidden Characters**: Copy-pasting large blocks into a terminal can sometimes introduce invisible carriage returns (`\r`) or truncate the final `-----END...` line, breaking the parser.

---

### [!DANGER] The Encryption Problem
This is not a raw, usable private key. It is locked. 
```text
Proc-Type: 4,ENCRYPTED
DEK-Info: DES-EDE3-CBC,9FB14B3F3D04E90E
```
If you try to use it (`ssh -i id_rsa user@target`), you will see:
> `Enter passphrase for key 'id_rsa':`

If you do not know the passphrase, the key is useless until you crack it.

---

### [!EXAMPLE] The Bulletproof Way to Save & Use It
Instead of `echo | tee`, use a **Heredoc**. It prevents shell interpretation issues and safely overwrites the file.

```bash
# 1. Safely overwrite (not append) the file using a Heredoc
cat << 'EOF' > id_rsa
-----BEGIN RSA PRIVATE KEY-----
Proc-Type: 4,ENCRYPTED
DEK-Info: DES-EDE3-CBC,9FB14B3F3D04E90E

uuQm2CFIe/eZT5pNyQ6+K1Uap/FYWcsEklzONt+x4AO6FmjFmR8RUpwMHurmbRC6
hqyoiv8vgpQgQRPYMzJ3QgS9kUCGdgC5+cXlNCST/GKQOS4QMQMUTacjZZ8EJzoe
o7+7tCB8Zk/sW7b8c3m4Cz0CmE5mut8ZyuTnB0SAlGAQfZjqsldugHjZ1t17mldb
+gzWGBUmKTOLO/gcuAZC+Tj+BoGkb2gneiMA85oJX6y/dqq4Ir10Qom+0tOFsuot
b7A9XTubgElslUEm8fGW64kX3x3LtXRsoR12n+krZ6T+IOTzThMWExR1Wxp4Ub/k
HtXTzdvDQBbgBf4h08qyCOxGEaVZHKaV/ynGnOv0zhlZ+z163SjppVPK07H4bdLg
9SC1omYunvJgunMS0ATC8uAWzoQ5Iz5ka0h+NOofUrVtfJZ/OnhtMKW+M948EgnY
zh7Ffq1KlMjZHxnIS3bdcl4MFV0F3Hpx+iDukvyfeeWKuoeUuvzNfVKVPZKqyaJu
rRqnxYW/fzdJm+8XViMQccgQAaZ+Zb2rVW0gyifsEigxShdaT5PGdJFKKVLS+bD1
tHBy6UOhKCn3H8edtXwvZN+9PDGDzUcEpr9xYCLkmH+hcr06ypUtlu9UrePLh/Xs
94KATK4joOIW7O8GnPdKBiI+3Hk0qakL1kyYQVBtMjKTyEM8yRcssGZr/MdVnYWm
VD5pEdAybKBfBG/xVu2CR378BRKzlJkiyqRjXQLoFMVDz3I30RpjbpfYQs2Dm2M7
Mb26wNQW4ff7qe30K/Ixrm7MfkJPzueQlSi94IHXaPvl4vyCoPLW89JzsNDsvG8P
hrkWRpPIwpzKdtMPwQbkPu4ykqgKkYYRmVlfX8oeis3C1hCjqvp3Lth0QDI+7Shr
Fb5w0n0qfDT4o03U1Pun2iqdI4M+iDZUF4S0BD3xA/zp+d98NnGlRqMmJK+StmqR
IIk3DRRkvMxxCm12g2DotRUgT2+mgaZ3nq55eqzXRh0U1P5QfhO+V8WzbVzhP6+R
MtqgW1L0iAgB4CnTIud6DpXQtR9l//9alrXa+4nWcDW2GoKjljxOKNK8jXs58SnS
62LrvcNZVokZjql8Xi7xL0XbEk0gtpItLtX7xAHLFTVZt4UH6csOcwq5vvJAGh69
Q/ikz5XmyQ+wDwQEQDzNeOj9zBh1+1zrdmt0m7hI5WnIJakEM2vqCqluN5CEs4u8
p1ia+meL0JVlLobfnUgxi3Qzm9SF2pifQdePVU4GXGhIOBUf34bts0iEIDf+qx2C
pwxoAe1tMmInlZfR2sKVlIeHIBfHq/hPf2PHvU0cpz7MzfY36x9ufZc5MH2JDT8X
KREAJ3S0pMplP/ZcXjRLOlESQXeUQ2yvb61m+zphg0QjWH131gnaBIhVIj1nLnTa
i99+vYdwe8+8nJq4/WXhkN+VTYXndET2H0fFNTFAqbk2HGy6+6qS/4Q6DVVxTHdp
4Dg2QRnRTjp74dQ1NZ7juucvW7DBFE+CK80dkrr9yFyybVUqBwHrmmQVFGLkS2I/
8kOVjIjFKkGQ4rNRWKVoo/HaRoI/f2G6tbEiOVclUMT8iutAg8S4VA==
-----END RSA PRIVATE KEY-----
EOF

# 2. Apply STRICT PERMISSIONS (Mandatory for SSH)
chmod 600 id_rsa

# 3. Verify the key is readable by OpenSSL (no errors = good format)
openssl rsa -check -noout -in id_rsa
```

---

### [!QUESTION] What if you don't know the passphrase?
You must crack it before you can use the key.

> [!EXAMPLE] Cracking the SSH Key
> ```bash
> # 1. Convert the key to a format John the Ripper can crack
> python3 /usr/share/john/ssh2john.py id_rsa > id_rsa.hash
> 
> # 2. Crack it using a wordlist (e.g., rockyou.txt)
> john --wordlist=/usr/share/wordlists/rockyou.txt id_rsa.hash
> 
> # 3. View the cracked password
> john --show id_rsa.hash
> 
> # 4. (Optional) Remove the passphrase entirely so you don't have to type it
> ssh-keygen -p -f id_rsa
> ```

---

### [!SUCCESS] Summary of Fixes
1. **Drop the `-a`**: Use `>` or a Heredoc (`cat << 'EOF'`) to guarantee a clean file.
2. **Lock it down**: Always run `chmod 600 id_rsa` immediately after creation.
3. **Expect a prompt**: Prepare to supply or crack the passphrase due to the `ENCRYPTED` header.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

