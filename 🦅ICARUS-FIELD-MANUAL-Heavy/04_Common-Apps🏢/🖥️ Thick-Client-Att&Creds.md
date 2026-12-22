#  Thick Client Attacks & Credential Extraction
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ APPS_HUB]]

> [!TLDR]
> **WHEN:** Assessing locally installed enterprise applications (.NET, Java, C++) that communicate with backend databases or APIs.
>
> **FLOW:** DYNAMIC MONITORING (ProcMon) → INTERCEPT TEMP FILES → MEMORY DUMPING (x64dbg) → DEOBFUSCATION (de4dot) → STATIC ANALYSIS (dnSpy/JADX)
>
> **PRIMARY CHECKS:** `Procmon64`, x64dbg Memory Map, `strings`, `de4dot`, `dnSpy`, Wireshark/Burp Suite
>
> **GOAL:** Extract hardcoded credentials, API keys, or database connection strings hidden within thick client binaries by bypassing basic packing and analyzing decompiled source code.

---

## 🎯 OBJECTIVE

Systematically reverse-engineer thick client applications to uncover hardcoded secrets, insecure storage, and logic flaws. Unlike web applications, thick clients execute locally, making dynamic analysis (monitoring file system/registry activity) and memory dumping highly effective techniques for bypassing basic obfuscation and extracting sensitive data.

---

# 🔎 01 — DISCOVERY

## Automated

```bash
# Identify file type and architecture
detectit.exe target_app.exe
cff explorer target_app.exe

# Extract readable strings (baseline)
strings64.exe target_app.exe > strings_output.txt
grep -iE "password|api_key|connection|user" strings_output.txt
```

## Manual

### Dynamic Analysis (Process Monitoring)
```text
# Tool: Sysinternals Process Monitor (ProcMon)
1. Open ProcMon and clear the default filters.
2. Add Filter: `Process Name` `is` `target_app.exe` `Include`
3. Add Filter: `Operation` `is` `CreateFile` `Include`
4. Add Filter: `Operation` `is` `WriteFile` `Include`
5. Run the application and observe dropped files, registry queries, or network connections.
```

### Network Traffic Analysis
```text
# Tool: Burp Suite / Wireshark
1. Configure the thick client to proxy through Burp (if HTTP/HTTPS).
2. For raw TCP/UDP, use Wireshark with display filter: `ip.addr == 172.16.5.25`
3. Look for cleartext authentication, hardcoded tokens, or SQL queries.
```

> [!CHECK]  
> **Look for:**
> - Temporary `.bat`, `.ps1`, or `.tmp` files dropped in `%TEMP%` or `C:\ProgramData\`.
> - Memory maps containing `MZ` (DOS header) or `.NET` framework strings.
> - Cleartext credentials in network payloads.

---

# 🧭 02 — DECISION TREE

```text
                     THICK CLIENT ACQUIRED
                          │
                          ▼
                 Run ProcMon during execution
                          │
                          ▼
                 Drops temp files/scripts?
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Intercept & Modify   Attach x64dbg
              Script to prevent    (Exit Breakpoint)
              deletion of payloads      │
                    │                   ▼
                    ▼             Follow in Memory Map
              Extract dropped      (Look for MZ / .NET)
              executables               │
                    │                   ▼
                    ▼             Dump Memory to File
              Analyze dropped             │
              payload statically          ▼
                    │               Run `strings` on dump
                    ▼                   │
              Found Credentials?        ▼
                    │            Is it .NET/Java?
                   YES          │           │
                    │          YES         NO
                    ▼           │           │
              Document &     de4dot      Ghidra/IDA
              Report         then dnSpy  Static Analysis
```

---

# 💥 03 — EXPLOITATION

## Attack Vector 1 — Temp File Interception (Dynamic)

> [!WHEN]  
> The application drops a script or payload to disk and immediately deletes it, but you need to analyze the dropped file.

### EXPLOIT
1. **Identify Temp Path:** Use ProcMon to find where the file is created (e.g., `C:\Users\User\AppData\Local\Temp\2\6F39.bat`).
2. **Modify Permissions:** 
   - Right-click the `Temp` folder → Properties → Security → Advanced.
   - Disable inheritance → Convert to explicit permissions.
   - Edit the user's permissions: **Deny** or remove `Delete` and `Delete subfolders and files`.
3. **Re-execute:** Run the thick client again. The dropped files (e.g., `oracle.txt`, `monta.ps1`) will now persist.
4. **Analyze:** Read the intercepted scripts to find base64-encoded payloads or hardcoded credentials.

---

## Attack Vector 2 — Memory Dumping & Static Analysis (.NET)

> [!WHEN]  
> The application does not drop files, but you suspect hardcoded credentials are loaded into memory at runtime.

### EXPLOIT
**Step 1: Attach Debugger**
1. Open **x64dbg** and load `target_app.exe`.
2. Go to `Options` → `Preferences` → Uncheck everything **except** `Exit Breakpoint`. (This skips initial DLL loading and jumps to the end of execution, where decrypted payloads often reside).
3. Press `F9` to run until the exit breakpoint is hit.

**Step 2: Memory Map Analysis**
1. Navigate to the **Memory Map** tab.
2. Look for a region with `Type: MAP` and `Protection: -RW--` (Read/Write).
3. Double-click the region and look at the ASCII column for `MZ` (indicating a PE executable) or `.NETFramework`.

**Step 3: Dump and Analyze**
1. Right-click the memory region → **Dump Memory to File** (e.g., `dump.bin`).
2. Run `strings64.exe dump.bin` to confirm it's a .NET binary.
3. Clean obfuscation: Drag `dump.bin` onto **de4dot**.
4. Decompile: Drag the `-cleaned.bin` file into **dnSpy**.
5. Search the source code for `ProcessStartInfo`, `SecureString`, `password`, or `connectionString`.

---

## Attack Vector 3 — Network Replay & Manipulation

> [!WHEN]  
> The application communicates with a backend server, and you have intercepted the traffic.

### EXPLOIT
1. **Intercept:** Capture the login or data-sync request in Burp Suite.
2. **Modify:** Alter parameters (e.g., change `role=user` to `role=admin`, or modify SQL query parameters).
3. **Replay:** Forward the modified request to test for IDOR, SQLi, or privilege escalation on the backend server.

---

# 🧪 04 — VERIFICATION

After analysis:

```csharp
// Example of what you are looking for in dnSpy:
ProcessStartInfo processStartInfo = new ProcessStartInfo {
    FileName = "cmd.exe",
    Arguments = "/c net use \\\\server\\share /user:frankytech P@ssw0rd123",
    // Hardcoded credentials found!
};
```

> [!SUCCESS]  
> You have successfully extracted cleartext credentials, API keys, or database connection strings from the thick client binary.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Reverse engineering and file system manipulation leave artifacts.

### Action
- Restore original folder permissions on the `Temp` directory.
- Delete any intercepted or dumped binaries (`dump.bin`, `*-cleaned.bin`).
- Clear x64dbg/dnSpy history and temporary project files.
- Remove any modified batch scripts or PowerShell scripts from the target system.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
THICK CLIENT REVERSE ENGINEERING
│
├── 1. Baseline: strings, Detect It Easy, CFF Explorer
├── 2. Dynamic: ProcMon to find dropped temp files/scripts
├── 3. Interception: Modify folder permissions to prevent file deletion
├── 4. Debugging: x64dbg → Exit Breakpoint → Memory Map → Find MZ/.NET
├── 5. Extraction: Dump Memory to File
├── 6. Cleaning: de4dot (for .NET) or JADX (for Java)
└── 7. Analysis: dnSpy to read decompiled C# source code for secrets
```

---

# ⚡ 07 — QUICK REFERENCE

| Goal | Tool / Command |
|---|---|
| File Type ID | `detectit.exe`, `cff explorer` |
| String Extraction | `strings64.exe target.exe \| grep -i "pass"` |
| Process Monitoring | Sysinternals `Procmon64.exe` (Filter: Process Name) |
| Debugging | `x64dbg` (Use Exit Breakpoint to skip unpacking) |
| Memory Dump | x64dbg → Memory Map → Right-click → Dump Memory to File |
| .NET Deobfuscation | `de4dot.exe dumped_file.bin` |
| .NET Decompilation | `dnSpy` (Drag and drop cleaned binary) |
| Java Decompilation | `JADX-GUI` (for `.jar` or `.apk` files) |
| Network Analysis | `Wireshark`, `Burp Suite` (with Java/Burp extensions) |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Attack Vector | Detection | Mitigation |
|---|---|---|
| Temp File Interception | Unusual permission changes on `%TEMP%` directories | Avoid dropping sensitive payloads to disk; use memory-only execution. |
| Memory Dumping | Debugger attachment (e.g., x64dbg, OllyDbg) detected | Implement anti-debugging techniques (e.g., `IsDebuggerPresent`, timing checks). |
| Static Analysis | Decompilation of source code | Use robust code obfuscation (e.g., .NET Reactor, ProGuard for Java). |
| Hardcoded Secrets | Secrets found in decompiled binaries | Use OS-level secure storage (Windows DPAPI, Credential Manager) or remote KMS. |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **Thick clients often suffer from "security through obscurity."** Developers frequently assume that because the binary is installed locally, hardcoded credentials or logic are safe. They are not. By combining dynamic analysis (ProcMon) to catch runtime behavior with memory dumping (x64dbg) to bypass basic packers, you can reliably extract the decompiled source code (via dnSpy/JADX) and find the secrets hidden within.

> [!TLDR]  
> **1. ProcMon for Temp Files → 2. Intercept/Modify Script → 3. x64dbg Memory Dump → 4. de4dot → 5. dnSpy Source Analysis → 6. Extract Credentials.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ APPS_HUB]]  ·  Manual home → [[README]]

