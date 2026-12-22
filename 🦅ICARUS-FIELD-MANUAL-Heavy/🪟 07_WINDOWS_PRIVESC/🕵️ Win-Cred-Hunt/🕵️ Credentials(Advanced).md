# 🕵️ Credentials(Advanced)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WINPE_HUB]]

## 🔎 01 — Initial Enumeration

> [!CHECK] Establish the current execution context before searching for credentials.

- **Current identity and privileges**
    
    > [!EXAMPLE]
    > 
    > ```
    > whoami
    > whoami /all
    > whoami /priv
    > ```
    
- **Identify the host and user environment**
    
    > [!EXAMPLE]
    > 
    > ```
    > hostname
    > echo %USERDOMAIN%
    > echo %USERPROFILE%
    > echo %APPDATA%
    > ```
    
- **Enumerate saved Windows credentials**
    
    > [!EXAMPLE]
    > 
    > ```
    > cmdkey /list
    > net use
    > ```
    

> [!CHECK] **What to look for**
> 
> - `TERMSRV/hostname` — saved RDP credential references.
>     
> - Internal SMB shares and remote systems.
>     
> - Usernames, domains, and application connection details.
>     

---

## 🧰 02 — Automated Credential Discovery

### LaZagne

> [!INFO] Use LaZagne for broad discovery across supported applications. Results depend on the installed modules and execution context.

- **Review available options**
    
    > [!EXAMPLE]
    > 
    > ```
    > .\LaZagne.exe -h
    > ```
    
- **Run supported credential modules**
    
    > [!EXAMPLE]
    > 
    > ```
    > .\LaZagne.exe all -vv
    > ```
    
- **Focus on browser artifacts**
    
    > [!EXAMPLE]
    > 
    > ```
    > .\LaZagne.exe browsers -vv
    > ```
    
- **Focus on administrative utilities**
    
    > [!EXAMPLE]
    > 
    > ```
    > .\LaZagne.exe sysadmin -vv
    > ```
    

### SessionGopher

- **Import the module and inspect its parameters**
    
    > [!EXAMPLE]
    > 
    > ```
    > Import-Module .\SessionGopher.ps1
    > Get-Command -Module SessionGopher
    > Get-Help Invoke-SessionGopher -Full
    > ```
    
- **Inspect local remote-access artifacts**
    
    > [!EXAMPLE]
    > 
    > ```
    > Invoke-SessionGopher -Target localhost
    > ```
    

> [!WARNING] Tool parameters can differ between versions. Check the installed tool's help before relying on a command during an exam.

---

## 🪟 03 — Registry Credential Hunting

### Windows AutoLogon

- **Inspect Winlogon configuration**
    
    > [!EXAMPLE]
    > 
    > ```
    > reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /s
    > ```
    
- **Check individual AutoLogon values**
    
    > [!EXAMPLE]
    > 
    > ```
    > reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v AutoAdminLogon
    > reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultUserName
    > reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon" /v DefaultPassword
    > ```
    

> [!WARNING] `DefaultPassword` may be absent even when automatic logon is configured. Other credential-storage mechanisms may be involved.

### PuTTY and WinSCP

- **Enumerate saved PuTTY sessions**
    
    > [!EXAMPLE]
    > 
    > ```
    > reg query "HKCU\Software\SimonTatham\PuTTY\Sessions" /s
    > ```
    
- **Enumerate WinSCP sessions**
    
    > [!EXAMPLE]
    > 
    > ```
    > reg query "HKCU\Software\Martin Prikryl\WinSCP 2\Sessions" /s
    > ```
    

> [!CHECK] Extract useful context from saved sessions: hostnames, usernames, ports, proxy configuration, and authentication methods. Do not assume every saved value is a cleartext password.

---

## 🌐 04 — Browser Credential Artifacts

### Chrome and Edge

- **Enumerate Chrome profile databases**
    
    > [!EXAMPLE]
    > 
    > ```
    > Get-ChildItem "$env:LOCALAPPDATA\Google\Chrome\User Data" -Recurse -File -ErrorAction SilentlyContinue |
    >     Where-Object Name -In 'Login Data','Local State' |
    >     Select-Object FullName, Length
    > ```
    
- **Enumerate Edge profile databases**
    
    > [!EXAMPLE]
    > 
    > ```
    > Get-ChildItem "$env:LOCALAPPDATA\Microsoft\Edge\User Data" -Recurse -File -ErrorAction SilentlyContinue |
    >     Where-Object Name -In 'Login Data','Local State' |
    >     Select-Object FullName, Length
    > ```
    
- **Check SharpChrome usage**
    
    > [!EXAMPLE]
    > 
    > ```
    > .\SharpChrome.exe --help
    > .\SharpChrome.exe logins /unprotect
    > ```
    

> [!WARNING] Browser decryption depends on the browser version, the user's execution context, and the available cryptographic material.

### Firefox

- **Locate Firefox credential artifacts**
    
    > [!EXAMPLE]
    > 
    > ```
    > Get-ChildItem "$env:APPDATA\Mozilla\Firefox\Profiles" -Recurse -File -ErrorAction SilentlyContinue |
    >     Where-Object Name -In 'logins.json','key4.db' |
    >     Select-Object FullName, Length
    > ```
    

> [!NOTE] Firefox's `logins.json` contains encrypted login records. The associated profile cryptographic material and any configured primary password affect recovery.

---

## 📂 05 — Filesystem & Configuration Searches

- **Search for KeePass databases**
    
    > [!EXAMPLE]
    > 
    > ```
    > Get-ChildItem $env:USERPROFILE -Recurse -Filter *.kdbx -File -ErrorAction SilentlyContinue |
    >     Select-Object FullName, Length, LastWriteTime
    > ```
    
- **Inspect PowerShell history for relevant commands**
    
    > [!EXAMPLE]
    > 
    > ```
    > $history = (Get-PSReadLineOption).HistorySavePath
    > Select-String -Path $history -Pattern 'password|credential|token|secret' -ErrorAction SilentlyContinue
    > ```
    
- **Locate RDP files**
    
    > [!EXAMPLE]
    > 
    > ```
    > Get-ChildItem $env:USERPROFILE -Recurse -Filter *.rdp -File -ErrorAction SilentlyContinue |
    >     Select-Object FullName, LastWriteTime
    > ```
    
- **Inspect SSH configuration and key filenames**
    
    > [!EXAMPLE]
    > 
    > ```
    > Get-ChildItem "$env:USERPROFILE\.ssh" -Force -ErrorAction SilentlyContinue
    > Get-Content "$env:USERPROFILE\.ssh\config" -ErrorAction SilentlyContinue
    > ```
    

> [!CAUTION] Keep filesystem searches targeted. Output may contain passwords, tokens, private keys, or unrelated sensitive information.

---

## 🔐 06 — KeePass Offline Recovery

- **Extract a supported KeePass database hash**
    
    > [!EXAMPLE]
    > 
    > ```
    > keepass2john database.kdbx > keepass.hash
    > ```
    
- **Attempt wordlist recovery with John the Ripper**
    
    > [!EXAMPLE]
    > 
    > ```
    > john --wordlist=/usr/share/wordlists/rockyou.txt keepass.hash
    > john --show keepass.hash
    > ```
    
- **Alternative: Hashcat**
    
    > [!EXAMPLE]
    > 
    > ```
    > hashcat -m 13400 keepass.hash /usr/share/wordlists/rockyou.txt
    > ```
    

> [!WARNING] Hashcat mode `13400` applies to supported KeePass 2 AES/Twofish hashes. Confirm the extracted format before selecting a mode.

---

## 📶 07 — Saved Wireless Profiles

- **Enumerate saved profiles**
    
    > [!EXAMPLE]
    > 
    > ```
    > netsh wlan show profiles
    > ```
    
- **Inspect an individual profile**
    
    > [!EXAMPLE]
    > 
    > ```
    > netsh wlan show profile name="CORP-WIFI"
    > ```
    
- **Request recoverable key material**
    
    > [!EXAMPLE]
    > 
    > ```
    > netsh wlan show profile name="CORP-WIFI" key=clear
    > ```
    

> [!CHECK] Where permitted, check whether `Key Content` appears in the security settings. Enterprise wireless authentication may not use a shared password.

---

## 🧪 08 — Validation & Evidence

- **Confirm the current identity**
    
    > [!EXAMPLE]
    > 
    > ```
    > whoami /all
    > ```
    
- **Test a recovered credential using the approved service authentication method**
    
    > [!EXAMPLE]
    > 
    > ```
    > runas /user:DOMAIN\username cmd.exe
    > ```
    

> [!SUCCESS] Record the artifact location, associated account, recovery status, validation result, and potential impact. Redact the actual secret from screenshots and reports.

> [!ABSTRACT] **Exam sequence:** Context → Credential stores → Registry → Application artifacts → Filesystem → Recovery → Validation.

### The formatting rule for all your future notes

Use this pattern whenever you want commands to be colorful in Obsidian:

```
- [ ] **Task name**
  > [!EXAMPLE]
  > ```powershell
  > Get-ChildItem $env:USERPROFILE
  > ```
```

The key is the nested callout indentation. The `> [!EXAMPLE]` line and the fenced code block must both remain inside the Markdown blockquote. This allows your Obsidian theme and callout CSS to style the command section separately from the surrounding checklist.

Keep `[!CHECK]` for what to do, `[!EXAMPLE]` for commands, `[!WARNING]` or `[!DANGER]` for hazards, and `[!SUCCESS]` for verification. That preserves the visual hierarchy you established in your Certipy notes.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WINPE_HUB]]  ·  Manual home → [[README]]

