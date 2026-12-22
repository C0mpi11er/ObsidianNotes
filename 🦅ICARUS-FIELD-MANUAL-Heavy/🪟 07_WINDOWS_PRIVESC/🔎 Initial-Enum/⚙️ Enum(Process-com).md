# ⚙️ Enum(Process-com)
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WINPE_HUB]]

> [!TLDR]
> **WHEN:** You need to identify privilege escalation paths through running services, localhost bindings, or inter-process communication (IPC).
>
> **FLOW:** ENUMERATE CONNECTIONS → MAP PIDs → CHECK NAMED PIPES → EXPLOIT MISCONFIGURATION
>
> **PRIMARY CHECKS:** `netstat -ano`, `tasklist`, `Get-ChildItem \\.\pipe\`, `accesschk.exe`
>
> **GOAL:** Discover insecure localhost services, vulnerable named pipes, or misconfigured web servers running with elevated privileges to escalate to SYSTEM.

---

## 🎯 OBJECTIVE

Analyze process communication and network bindings to find services running with excessive privileges (e.g., `SYSTEM`, `Administrator`) that lack proper authentication or access controls. Focus on localhost-only services and named pipes with weak ACLs.

---

# 🔎 01 — DISCOVERY

## Automated

```powershell
# WinPEAS (Flags interesting ports, pipes, and services)
.\winPEAS.exe quiet cmd

# AccessChk for writable named pipes
.\accesschk.exe /accepteula -w \pipe\* -v
```

## Manual

### Network Service Enumeration

```cmd
# List all listening ports and associated PIDs
netstat -ano | findstr LISTENING

# Focus on localhost-only services (often insecure by design)
netstat -ano | findstr "127.0.0.1"
netstat -ano | findstr "::1"

# Map PID to process name
tasklist | findstr "<PID>"
```

### Named Pipe Enumeration

```powershell
# List all named pipes (PowerShell)
Get-ChildItem \\.\pipe\

# Or using Sysinternals Pipelist
.\pipelist.exe /accepteula
```

> [!CHECK]  
> **Look for:**
> - **Localhost Services:** FileZilla Admin (14147), Splunk Forwarder (8089), Tomcat (8080).
> - **Named Pipe Permissions:** `Everyone` or `BUILTIN\Users` with `FILE_ALL_ACCESS` or `WRITE_DAC`.
> - **High-Privilege Context:** Services running as `NT AUTHORITY\SYSTEM`.

---

# 🧭 02 — DECISION TREE

```text
                     PROCESS / PIPE ANALYSIS
                          │
                          ▼
                 Check Listening Ports
                 (netstat -ano)
                          │
                          ▼
                 Localhost Only (127.0.0.1)?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Identify Process  Check External Services
              (tasklist)        (Web, DB, RDP)
                    │           │
                    ▼           ▼
              Vulnerable App?   Check Named Pipes
              (FileZilla, etc)  (Get-ChildItem \\.\pipe\)
                    │           │
                   YES          YES
                    │           │
                    ▼           ▼
              Exploit App     Check Pipe ACLs
              (Extract Creds) (accesschk -w)
                    │           │
                    ▼           ▼
              Escalate        WRITE_DAC / ALL_ACCESS?
                                │
                               YES
                                │
                                ▼
                          Exploit Pipe
                          (Privilege Escalation)
```

---

# 💥 03 — EXPLOITATION

## Attack Vector 1 — Localhost Service Exploitation

> [!WHEN]  
> A service like FileZilla Server or Splunk Universal Forwarder is bound to `127.0.0.1` and runs as `SYSTEM`.

### CHECK
```cmd
# Find FileZilla Admin port
netstat -ano | findstr 127.0.0.1:14147
```

### EXPLOIT
```cmd
# 1. Connect to the unauthenticated admin interface (e.g., via telnet or custom script)
# 2. Extract FTP user credentials
# 3. Create a new FTP share pointing to C:\ with full privileges
# 4. Access C:\ via FTP to retrieve flags or plant backdoors
```

---

## Attack Vector 2 — Named Pipe Permission Abuse

> [!WHEN]  
> A named pipe has `WRITE_DAC` or `FILE_ALL_ACCESS` for `Everyone` or `BUILTIN\Users`.

### CHECK
```cmd
# Check permissions on a specific pipe
.\accesschk.exe /accepteula -w \pipe\WindscribeService -v

# Look for: RW Everyone FILE_ALL_ACCESS
```

### EXPLOIT
1. Identify the service owning the vulnerable pipe.
2. Use a custom exploit or tool (e.g., PipeViewer, custom C# injector) to communicate with the pipe.
3. Trigger the service to execute code or modify its configuration, resulting in `SYSTEM` execution.

> [!WARNING]  
> Named pipe exploitation often requires custom tooling or specific CVE exploits (e.g., WindscribeService vulnerability).

---

## Attack Vector 3 — Web Server / Application Exploitation

> [!WHEN]  
> A web server (IIS, XAMPP, Tomcat) is running as a privileged user and allows file uploads or has known vulnerabilities.

### CHECK
```cmd
# Identify web server PID
netstat -ano | findstr :8080
tasklist | findstr "<PID>"
```

### EXPLOIT
```cmd
# 1. Deploy a web shell (if write access to web root exists)
# 2. Access shell via browser: http://127.0.0.1:8080/shell.aspx
# 3. Execute commands as the web server user
# 4. If user has SeImpersonatePrivilege, chain with Potato attack for SYSTEM
```

---

# 🧪 04 — VERIFICATION

After exploitation:

```cmd
# Verify process context
whoami
whoami /priv

# Verify pipe access
.\accesschk.exe /accepteula -w \pipe\TargetPipe -v
```

> [!SUCCESS]  
> You have successfully interacted with a privileged service or escalated via a named pipe vulnerability.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Modifying service configurations or dropping exploit binaries leaves clear artifacts.

### Action
```cmd
# Remove dropped tools (accesschk, pipelist, custom exploits)
del C:\Tools\accesschk.exe
del C:\temp\pipe_exploit.exe

# Restore original service configurations (if modified)
# Clear command history
doskey /reinstall
```

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
PROCESS & PIPE ANALYSIS
│
├── netstat -ano → Find localhost services
├── tasklist → Map PID to Process
├── Get-ChildItem \\.\pipe\ → Enumerate pipes
├── accesschk -w \pipe\* → Find writable pipes
└── Exploit Misconfiguration (FileZilla, Pipe ACLs, Web Shell)
```

---

# ⚡ 07 — QUICK REFERENCE

|Goal|Command|
|---|---|
|List Listening Ports|`netstat -ano \| findstr LISTENING`|
|Find Localhost Services|`netstat -ano \| findstr "127.0.0.1"`|
|Map PID to Process|`tasklist \| findstr "<PID>"`|
|List Named Pipes (PS)|`Get-ChildItem \\.\pipe\`|
|List Named Pipes (Sys)|`.\pipelist.exe /accepteula`|
|Check Pipe Perms|`.\accesschk.exe /accepteula -w \pipe\<name> -v`|
|Find Writable Pipes|`.\accesschk.exe /accepteula -w \pipe\* -v`|

---

# 🛡️ 08 — DEFENSIVE NOTES

|Attack Vector|Detection|Mitigation|
|---|---|---|
|Localhost Exploitation|Unexpected process execution from localhost|Enforce authentication on all admin interfaces|
|Named Pipe Abuse|Event ID 4656/4663 on `\\.\pipe\*`|Restrict pipe ACLs to specific service accounts|
|Web Shell Deployment|File creation in web root; suspicious process trees|WAF; Restrict write permissions in web directories|
|Tool Execution|Process creation of `accesschk.exe`, `pipelist.exe`|AppLocker/WDAC; EDR behavioral monitoring|

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Localhost is not a security boundary.** Services bound to `127.0.0.1` often assume they are safe from external access and skip authentication. Named pipes are the veins of Windows IPC; if a pipe is writable by `Everyone`, the service it connects to is compromised.

> [!TLDR]  
> **1. netstat (find localhost) → 2. tasklist (map PID) → 3. Enumerate Pipes → 4. Check ACLs (accesschk) → 5. Exploit.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WINPE_HUB]]  ·  Manual home → [[README]]

