---
tags:
  - cpts
  - oscp
  - exam-cheatsheet
  - reverse-engineering
  - thick-client
date: "2026-08-17"
status: active
difficulty: advanced
---

# 🧨 EXAM BATTLECARD: Thick Client Analysis

> [!DANGER] The Exam Mindset
> In an exam, if you find a random `.exe`, `.jar`, or `.msi` on an SMB share or a user's desktop, **do not just stare at it.** Developers are lazy. They write custom wrappers to restart services or connect to databases, and they **hardcode administrative credentials** inside the compiled code. Your only job is to tear the binary apart and steal those creds.

> [!CAUTION] Golden Rule
> **NEVER run untrusted thick clients on your Kali host.** Move the file to an isolated Windows VM (or a Windows Sandbox) for dynamic analysis. Assume it is malware.

---

## 🗺️ The 5-Step Exam Workflow

Memorize this exact sequence. When you find a suspicious binary, execute these steps in order.

### Step 1: The Triage (What language is it?)
Before running it, figure out how it was built. This tells you which decompiler to use later.

```powershell
# On Kali (Static Analysis)
file suspicious.exe
strings suspicious.exe | grep -iE "pass|key|http|jdbc|admin"
die-cli suspicious.exe      # Detect It Easy (Tells you if it's .NET, Java, C++, or Packed)
```
*   **If it says `.NET`** $\rightarrow$ You will use **dnSpy**.
*   **If it says `Java`** $\rightarrow$ You will use **JADX-GUI**.
*   **If it says `UPX` or `Packed`** $\rightarrow$ You must unpack it first (`upx -d suspicious.exe`).

### Step 2: The "Catch & Release" Trap (Crucial Exam Trick)
*Scenario: You run the `.exe` and nothing happens, or it flashes and closes. It’s likely a "dropper" that writes a malicious script to `%TEMP%`, runs it, and immediately deletes it to hide the evidence.*

**How to trap it:**
1. Open the Windows VM and navigate to `C:\Users\<User>\AppData\Local\Temp`.
2. Right-click the `Temp` folder $\rightarrow$ **Properties** $\rightarrow$ **Security** $\rightarrow$ **Advanced**.
3. Click **Disable Inheritance** $\rightarrow$ *Convert inherited permissions into explicit permissions*.
4. Edit your current user $\rightarrow$ **Show advanced permissions**.
5. **DENY** the `Delete` and `Delete subfolders and files` checkboxes.
6. Click **Apply/OK**.
7. **Run the `.exe` again.**

> [!SUCCESS] The Result
> The `.exe` will drop its hidden payload (usually a `.bat` or `.ps1` file) into `%TEMP%`, but Windows will block it from deleting it. You can now open the script, read the Base64 encoded payloads, and **stop the script from running the final `del` (delete) commands** to extract the final payload safely.

### Step 3: The RAM Heist (Extracting Hidden Payloads)
*Scenario: The app doesn't drop files to disk. Instead, it decrypts a hidden executable or a `.dll` entirely inside its own RAM.*

**How to steal it from memory using `x64dbg`:**
1. Open the `.exe` in **x64dbg**.
2. Go to `Options` $\rightarrow$ `Preferences` $\rightarrow$ `Events`.
3. **Uncheck everything** except **Exit Breakpoint**. (This prevents you from having to click through 10,000 Windows API calls).
4. Press `F9` (Run). The app will execute and pause exactly at the moment it tries to close.
5. Go to the **Memory Map** tab (icon looks like a grid).
6. Look for memory regions with `-RW-` (Read/Write) permissions.
7. Double-click them and look at the ASCII column on the right. If you see **`MZ`**, you found a hidden PE executable living in RAM!
8. Right-click the address $\rightarrow$ **Dump Memory to File**.
9. Take that dumped `.bin` file back to Kali and run `strings` on it.

### Step 4: The Source Code Reveal (Reading the Lazy Code)
Now that you have the final binary (or the dumped memory file), translate it back to human-readable code.

| Language | Tool | Exam Action |
| :--- | :--- | :--- |
| **.NET** | **dnSpy** | Drag the `.exe` into dnSpy. Press `Ctrl+Shift+K` and search for: `"password"`, `"ConnectionString"`, `"runas"`, `"ProcessStartInfo"`. |
| **Java** | **JADX-GUI** | Open the `.jar`. Search the text search bar for hardcoded API keys or JDBC database strings. |
| **C/C++** | **Ghidra** | Hardest to read. Focus on the `Strings` window in Ghidra and look for cross-references (XREF) to interesting strings like IP addresses. |

### Step 5: Pivot to the Backend
You found the credentials in the source code. Now what?

*   **If you found DB Credentials:** Use `mssqlclient.py`, `mysql`, or `sqsh` to connect directly to the database server using the hardcoded `sa` or `admin` password.
*   **If you found an API Endpoint:** Open Burp Suite, route the thick client's traffic through it (using Proxifier or Windows Proxy settings), and attack the API for SQLi or Command Injection.
*   **If you found a hardcoded local admin hash/password:** Use `netexec` (CrackMapExec) to spray those credentials across the internal network or use `psexec.py` / `wmiexec.py` to get a shell.

---

## 🧠 "I'm Stuck" Checklist

If the binary isn't giving up its secrets, run through this mental checklist:

- [ ] **Did I check for Insecure Local Storage?** Look in `C:\ProgramData\`, `C:\Users\<User>\AppData\Roaming\`, and the folder where the `.exe` lives. Look for `.ini`, `.xml`, `.json`, or `.sqlite` files. Open them with Notepad++.
- [ ] **Did I check for DLL Hijacking?** Run `ProcMon`, filter by the process, and look for `NAME NOT FOUND` on `.dll` files. If it's looking for a DLL in a folder *you have write access to* (like `C:\ProgramData` or the user's `Downloads`), compile a malicious DLL with `msfvenom`, name it what the app is looking for, and drop it in that folder. Restart the app to get a shell.
- [ ] **Is it a Java Applet/JAR communicating over HTTPS?** You can't intercept it in Burp unless you import the Burp CA Certificate into the Java Keystore.
  ```powershell
  # Windows command to import Burp cert into Java
  keytool -import -alias burp -keystore "C:\Program Files\Java\jre...\lib\security\cacerts" -file burp.crt
  # Password is usually: changeit
  ```
- [ ] **Did I miss the command-line arguments?** Sometimes an `.exe` does nothing when double-clicked, but if you run it via CMD with `.\app.exe --help` or `.\app.exe -debug`, it dumps a configuration file or logs credentials to the console.

---

> [!QUOTE] The Golden Exam Takeaway
> **"Thick clients are just locked boxes, and the developer left the key taped to the bottom."** 
> Your job isn't to write a zero-day exploit. Your job is to use ProcMon to watch where it hides the key, x64dbg to pull it out of memory, and dnSpy to read it.