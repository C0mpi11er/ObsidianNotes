

---
tags:
  - security/reverse-engineering
  - vulnerability
  - credential-harvesting
  - pentesting
  - lateral-movement
aliases:
  - Attacking Applications Connecting to Services
  - Connection String Extraction
created: 2026-08-19
updated: 2026-08-19
---

# Attacking Applications Connecting to Services

## 🎯 Overview
Applications connecting to backend services (like databases) require **connection strings** containing credentials. If developers hardcode these strings, attackers can extract them via reverse engineering to gain direct database access or pivot laterally across the network.

> [!INFO] Core Concept
> Even if a binary is compiled, the password must exist in **plaintext in memory** at the exact moment the program attempts to use it.

---

## 🐧 Method 1: Linux ELF Binaries (GDB + PEDA)
**Target:** Compiled Linux executables (e.g., C/C++).  
**Goal:** Extract the connection string from memory during execution.

### 🔍 Step-by-Step Workflow
1. **Initial Execution:** Run the binary locally. Look for connection errors (e.g., `Can't open lib 'ODBC Driver'`), which hint at database usage.
2. **Load into GDB:** Open the binary with GDB (enhanced with PEDA).
   ```bash
   gdb ./octopus_checker
   ```
3. **Set Disassembly Flavor:** Make the assembly code easier to read (Intel syntax).
   ```gdb
   set disassembly-flavor intel
   ```
4. **Disassemble Main:** View the raw machine code of the main function.
   ```gdb
   disas main
   ```
5. **Locate the Target Function:** Scan the output for database connection calls (e.g., `SQLDriverConnect@plt`). Note the memory address (e.g., `0x5555555551b0`).
6. **Set a Breakpoint:** Pause the program *right before* it executes the connection function.
   ```gdb
   b *0x5555555551b0
   ```
7. **Run and Inspect:** Execute the program. When it pauses, inspect the CPU registers (often `RDX`, `RSI`, or `RDI`) to find the plaintext string.
   ```gdb
   run
   # Look at the register output:
   # RDX: 0x7fffffffda70 ("DRIVER={ODBC Driver 17 for SQL Server};SERVER=localhost, 1401;UID=username;PWD=password;")
   ```

> [!TIP] Pro Tip
> If the string looks reversed or scrambled in the `disas` output, it's due to **endianness**. Setting a breakpoint and inspecting registers at runtime bypasses this, showing the string exactly as the CPU reads it.

---

## 🪟 Method 2: Windows .NET DLLs (dnSpy)
**Target:** `.dll` or `.exe` files compiled with .NET Framework.  
**Goal:** Decompile the assembly to read the original source code.

### 🔍 Step-by-Step Workflow
1. **Identify the File:** Confirm the file is a .NET assembly (e.g., using `Get-FileMetaData` or `file` command in Linux).
2. **Open in dnSpy:** Load the `.dll` or `.exe` into **dnSpy** (a powerful .NET debugger and decompiler).
3. **Browse the Assembly Tree:** Expand the namespaces on the left panel (e.g., `MultimasterAPI` → `Controllers` → `ColleagueController`).
4. **Read the Decompiled Code:** dnSpy translates the intermediate language back into highly readable C# or VB.NET.
5. **Hunt for Strings:** Search (`Ctrl+Shift+F`) for keywords like `Server=`, `UID=`, `Password=`, or `ConnectionString`.

> [!WARNING] .NET Vulnerability
> .NET applications compile to Intermediate Language (IL), which is trivially easy to reverse-engineer. **Never** hardcode credentials in .NET applications.

---

## 🚀 Post-Exploitation: What to do with the credentials?
Finding a connection string is rarely the end goal. Use it to expand your foothold:

| Action | Description |
|--------|-------------|
| **Direct Database Access** | Use the credentials to connect directly to the DB (e.g., via `sqlcmd`, `mssql-cli`, or DBeaver) to dump sensitive data. |
| **Password Reuse** | Try the extracted password against the same username on other services (SSH, RDP, Web Portals). |
| **Password Spraying** | Test the extracted password against *other* user accounts on the network (humans reuse passwords constantly). |

---

## 🛡️ Remediation & Prevention
How developers should fix this vulnerability:

- [ ] **Never hardcode credentials** in source code or compiled binaries.
- [ ] Use **Environment Variables** to inject connection strings at runtime.
- [ ] Utilize secure secret management solutions (e.g., Azure Key Vault, HashiCorp Vault, AWS Secrets Manager).
- [ ] Implement **Managed Identities** (in cloud environments) so applications authenticate without needing static passwords.

---

## 🧪 Quick Reference Commands

```bash
# Linux: Install PEDA for GDB
git clone https://github.com/longld/peda.git ~/peda
echo "source ~/peda/peda.py" >> ~/.gdbinit

# Linux: Run GDB with PEDA
gdb ./binary_name

# Windows: Check .NET version of a file (PowerShell)
Get-Item .\file.dll | Select-Object VersionInfo
```

---

## 📚 Related Concepts
- [[Reverse Engineering Basics]]
- [[Lateral Movement]]
- [[Password Spraying]]
- [[Insecure Direct Object References (IDOR)]]
- [[Secrets Management]]

---

**Status:** #security/reverse-engineering #pentesting  
**Difficulty:** ⭐⭐☆☆ (Medium)  
**Tools Required:** `gdb`, `peda`, `dnSpy`
```

### 💡 How to use this in Obsidian:
1. **Copy** the entire markdown block above.
2. **Create a new note** in your Obsidian vault (e.g., `Attacking Applications Connecting to Services.md`).
3. **Paste** the content. 
4. The **YAML frontmatter** (top section) will automatically tag and categorize the note.
5. The **Callouts** (`> [!INFO]`, `> [!WARNING]`) will render as clean, color-coded boxes in Obsidian's Reading/Live Preview mode.
6. The `[[ ]]` links will automatically connect to other notes in your vault if you have them, or create new placeholder notes for your study map.