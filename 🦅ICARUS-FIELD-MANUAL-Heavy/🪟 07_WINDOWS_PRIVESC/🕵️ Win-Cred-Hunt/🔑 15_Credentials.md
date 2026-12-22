# 🔑 15_Credentials
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WINPE_HUB]]

> [!TLDR] Credential Hunting — Windows Field Manual  
> **WHEN:** During an authorized assessment, after initial access, when investigating exposed passwords, hashes, tokens, connection strings, or cached credentials.
> 
> **FLOW:** ASSESS CONTEXT → ENUMERATE CREDENTIAL STORES → SEARCH FILES → INSPECT REGISTRY & SHARES → VALIDATE → DOCUMENT
> 
> **PRIMARY TOOLS:** `whoami`, `cmdkey`, `LaZagne`, `findstr`, PowerShell, `reg query`, `net use`
> 
> **GOAL:** Identify credential exposure systematically, determine what each finding enables, and establish whether it is valid and in scope.
> 
> **PRIORITY:** Start with accessible, high-value locations. Avoid indiscriminate whole-disk searches until targeted enumeration is complete.

---

## 🎯 OBJECTIVE

Perform context-driven credential discovery on Windows systems to identify plaintext secrets, password hashes, authentication artifacts, API keys, and reusable credentials.

The highest-yield locations depend on the machine's role:

- **Developer workstation:** `.env`, source code, Git history, deployment files, cloud tokens, database connection strings.
    
- **IT / administrator workstation:** PuTTY, WinSCP, RDP artifacts, scripts, scheduled tasks, administrative configuration files.
    
- **Application / web server:** `web.config`, `appsettings.json`, service configurations, deployment directories, database credentials.
    
- **Domain controller / domain-joined host:** SYSVOL, GPP remnants, accessible administrative shares, service-account configuration.
    
- **General workstation:** Credential Manager, PowerShell history, browser profiles, saved application sessions.
    

> [!WARNING] Scope and handling  
> Perform these checks only on systems and accounts covered by your authorization. Treat passwords, hashes, private keys, session tokens, and API keys as sensitive evidence. Do not copy secrets into reports or validate them against out-of-scope systems.

---

# 🔎 01 — DISCOVERY & CONTEXT

## 1.1 Establish your security context

> [!INFO] Why this matters  
> Your current user, group memberships, integrity level, and privileges determine which credential stores and files you can access.

> [!EXAMPLE] Identify the current identity and privileges
> 
> ```
> whoami
> whoami /all
> whoami /priv
> ```
> 
> ```
> # Current Windows identity
> [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
> 
> # Current process and integrity context
> Get-Process -Id $PID | Select-Object Id, ProcessName, Path
> ```

> [!CHECK] Record
> 
> - Current username and domain.
>     
> - Local administrator or privileged group membership.
>     
> - Enabled privileges and integrity level.
>     
> - Whether the host is domain-joined.
>     
> - Whether your access is interactive, remote, or service-based.
>     

## 1.2 Identify the system role

> [!EXAMPLE] Host and domain context
> 
> ```
> hostname
> systeminfo
> echo %USERDOMAIN%
> echo %USERPROFILE%
> net config workstation
> ```
> 
> ```
> Get-CimInstance Win32_OperatingSystem |
>     Select-Object Caption, Version, OSArchitecture
> 
> Get-CimInstance Win32_ComputerSystem |
>     Select-Object Name, Domain, PartOfDomain, Manufacturer, Model
> ```

> [!EXAMPLE] Enumerate installed software and running services
> 
> ```
> # Installed applications; unlike Win32_Product, this avoids
> # the MSI consistency checks that can be triggered by that class.
> $uninstallPaths = @(
>   'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
>   'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
>   'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
> )
> 
> Get-ItemProperty $uninstallPaths -ErrorAction SilentlyContinue |
>     Select-Object DisplayName, DisplayVersion, Publisher
> 
> # Services and listening TCP ports
> Get-CimInstance Win32_Service |
>     Select-Object Name, StartName, State, PathName
> 
> Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
>     Select-Object LocalAddress, LocalPort, OwningProcess
> ```

> [!NOTE] Interpreting service accounts  
> A service running as `LocalSystem`, `NetworkService`, a virtual service account, or a domain account has different security implications. A service's `StartName` is a lead for further investigation, **not proof that its password is recoverable**.

## 1.3 Enumerate existing credential artifacts

> [!EXAMPLE] Windows Credential Manager and saved connections
> 
> ```
> cmdkey /list
> net use
> ```
> 
> ```
> # Recent PowerShell history location
> (Get-PSReadLineOption).HistorySavePath
> 
> # Current user's environment variables; inspect locally for
> # relevant configuration names without dumping secrets into logs.
> Get-ChildItem Env: | Select-Object Name
> ```

> [!CHECK] Look for
> 
> - Saved credentials or target names in Credential Manager.
>     
> - Existing mapped drives and administrative connections.
>     
> - Environment variable names related to deployments, databases, and cloud services.
>     
> - Shell history containing authentication commands or connection strings.
>     
> - Applications that manage remote hosts, databases, source code, or deployments.
>     

**Important:** `cmdkey /list` lists saved credential targets and metadata. It does not ordinarily reveal the stored plaintext passwords.

---

# 🧭 02 — DECISION TREE

> [!ABSTRACT] Follow the evidence rather than running every tool blindly.

```
                 AUTHORIZED INITIAL ACCESS
                           |
                           v
                  Identify User & Host
                           |
                           v
                  Determine System Role
                           |
             +-------------+-------------+
             |             |             |
             v             v             v
         Developer       Admin        Server
             |             |             |
             v             v             v
        Source/.env     Saved tools    App configs
        Git history     RDP/SSH        Service configs
        API tokens      File transfers Database strings
             |             |             |
             +-------------+-------------+
                           |
                           v
                 Credential Store Review
                           |
                           v
                   Targeted File Search
                           |
                           v
                Registry / Share Review
                           |
                           v
                  Validate In Scope
                           |
                           v
               Document Impact & Evidence
```

> [!SUCCESS] Decision rule  
> If a tool produces no findings, move to the next relevant source. A negative result from one tool does not establish that the machine contains no credentials.

---

# 💥 03 — CREDENTIAL DISCOVERY

## Attack Vector 1 — Automated extraction with LaZagne

> [!INFO] WHEN  
> Use an approved credential-auditing tool to assess supported local application and credential stores. Module coverage depends on the tool version, user context, application, and Windows protections.

> [!EXAMPLE] Run targeted modules in an authorized lab
> 
> ```
> LaZagne.exe all -vv
> LaZagne.exe browsers -vv
> LaZagne.exe sysadmin -vv
> LaZagne.exe windows -vv
> ```

> [!NOTE] Output and interpretation
> 
> - Review the results for discovered artifacts and their source applications.
>     
> - Confirm which user context was assessed.
>     
> - A successful execution does not guarantee access to every application store.
>     
> - Some stores require an interactive user session or additional permissions.
>     
> - Do not assume a reported artifact is still valid.
>     

> [!WARNING] Operational considerations  
> Credential extraction can expose sensitive material and trigger EDR alerts. Use approved tooling and storage, and avoid placing collected secrets in shared logs or repositories.

---

## Attack Vector 2 — Targeted file and configuration searches

> [!INFO] WHEN  
> Prioritize files that commonly contain credentials: `.env`, `.config`, `.xml`, `.json`, `.ini`, `.ps1`, deployment scripts, and application-specific configuration directories.

### 2.1 Search the current directory

> [!EXAMPLE] `findstr` keyword search
> 
> ```
> findstr /SIM /C:"password" /C:"passwd" /C:"pwd" *.txt *.xml *.config *.ini *.json *.ps1
> ```
> 
> ```
> findstr /SIM /C:"api_key" /C:"apikey" /C:"client_secret" /C:"connectionString" *.txt *.xml *.config *.json *.ini
> ```

> [!NOTE] Switch reference
> 
> - `/S` — search matching files in subdirectories.
>     
> - `/I` — case-insensitive matching.
>     
> - `/M` — display filenames containing matches rather than full matching lines.
>     
> - `/R` — interpret the search string as a regular expression.
>     
> - `/P` — skip files containing non-printable characters.
>     
> 
> **Caution:** `/M` is useful when you want to locate candidate files without printing secret values to the terminal. `/SIM` combines recursive search, case-insensitive matching, and filename-only output.

### 2.2 Search likely application directories with PowerShell

> [!EXAMPLE] Locate candidate configuration files
> 
> ```
> $roots = @(
>     "$env:USERPROFILE\Documents",
>     "$env:USERPROFILE\Desktop",
>     "$env:USERPROFILE\source",
>     "$env:APPDATA"
> )
> 
> $extensions = @(
>     '.env', '.config', '.xml', '.json',
>     '.ini', '.ps1', '.yaml', '.yml'
> )
> 
> Get-ChildItem $roots -File -Recurse -ErrorAction SilentlyContinue |
>     Where-Object { $_.Extension -in $extensions } |
>     Select-Object -ExpandProperty FullName
> ```

> [!EXAMPLE] Search candidate text files without printing matching secrets
> 
> ```
> $roots = @(
>     "$env:USERPROFILE\Documents",
>     "$env:USERPROFILE\Desktop",
>     "$env:USERPROFILE\source"
> )
> 
> $patterns = 'password|passwd|api[_-]?key|client[_-]?secret|connectionString|token'
> 
> Get-ChildItem $roots -File -Recurse -ErrorAction SilentlyContinue |
>     Where-Object {
>         $_.Extension -in @(
>             '.txt', '.xml', '.config', '.json',
>             '.ini', '.ps1', '.yaml', '.yml', '.env'
>         )
>     } |
>     Select-String -Pattern $patterns -List -ErrorAction SilentlyContinue |
>     Select-Object -ExpandProperty Path -Unique
> ```

> [!WARNING] Search limitations
> 
> - `findstr` is not a universal parser for binary files, large files, or every Unicode encoding.
>     
> - PowerShell recursive searches may be slow on large directory trees.
>     
> - Access-denied results are not proof that a location is empty.
>     
> - Begin with user and application directories before expanding scope.
>     
> - Treat matches as leads: words such as `password` may appear in documentation or test data.
>     

### 2.3 Prioritize development artifacts

> [!EXAMPLE] Look for likely project configuration files
> 
> ```
> $roots = @(
>     "$env:USERPROFILE\source",
>     "$env:USERPROFILE\Documents",
>     "$env:USERPROFILE\Desktop"
> )
> 
> Get-ChildItem $roots -File -Recurse -Force -ErrorAction SilentlyContinue |
>     Where-Object {
>         $_.Name -in @(
>             '.env', '.env.local', 'appsettings.json',
>             'web.config', 'docker-compose.yml',
>             'nuget.config', 'settings.xml'
>         )
>     } |
>     Select-Object -ExpandProperty FullName
> ```

> [!CHECK] Developer-specific leads
> 
> - `.env` and environment-specific configuration files.
>     
> - Database connection strings and deployment manifests.
>     
> - Git remotes, commit history, and accidentally committed secrets.
>     
> - CI/CD configuration, package-manager configuration, and build scripts.
>     
> - Cloud credentials or API tokens in local tooling configuration.
>     

> [!WARNING] Git history  
> Removing a secret from the current source file does not remove it from previous commits. If an exposed credential is confirmed, record the location and arrange rotation or revocation with the system owner.

---

## Attack Vector 3 — Registry, AppData, and deployment artifacts

> [!INFO] WHEN  
> Investigate known application configuration locations and Windows deployment artifacts relevant to the host's role.

### 3.1 Windows AutoLogon

> [!EXAMPLE] Inspect Winlogon configuration
> 
> ```
> reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"
> ```
> 
> Check for values such as `AutoAdminLogon`, `DefaultUserName`, `DefaultDomainName`, and `DefaultPassword`.
> 
> > [!WARNING] A `DefaultPassword` value, if present, may expose a plaintext credential. Do not paste its value into your notes or report.

### 3.2 PuTTY and WinSCP

> [!EXAMPLE] Inspect saved session configuration
> 
> ```
> reg query "HKCU\Software\SimonTatham\PuTTY\Sessions" /s
> reg query "HKCU\Software\Martin Prikryl\WinSCP 2\Sessions" /s
> ```
> 
> > [!NOTE] Saved session details may disclose hostnames, usernames, ports, and authentication settings. A saved session does not necessarily contain a recoverable password.

### 3.3 FileZilla configuration

> [!EXAMPLE] Locate the current user's FileZilla artifacts
> 
> ```
> dir "%APPDATA%\FileZilla"
> type "%APPDATA%\FileZilla\recentservers.xml"
> type "%APPDATA%\FileZilla\sitemanager.xml"
> ```
> 
> Review these files only where they exist and are within the assessment scope. Depending on the version and configuration, saved credentials may be stored in recoverable or protected forms.

### 3.4 Unattended installation files

> [!EXAMPLE] Check common deployment locations
> 
> ```
> dir C:\Windows\Panther
> dir C:\Windows\System32\sysprep
> dir C:\Windows\Panther\unattend.xml
> dir C:\Windows\System32\sysprep\unattend.xml
> ```
> 
> ```
> $paths = @(
>     'C:\Windows\Panther\unattend.xml',
>     'C:\Windows\Panther\Unattend\unattend.xml',
>     'C:\Windows\System32\sysprep\unattend.xml',
>     'C:\unattend.xml'
> )
> 
> $paths | Where-Object { Test-Path $_ }
> ```

> [!CHECK] Interpret the result  
> An installation file may contain account settings, deployment configuration, or encoded values. Encoded values are not necessarily encrypted, but they are not automatically usable credentials either. Confirm their meaning before drawing conclusions.

---

## Attack Vector 4 — Credential Manager and application profiles

> [!INFO] WHEN  
> A user's profile contains saved connections, browser profiles, remote-access tools, or application-specific authentication state.

> [!EXAMPLE] Enumerate profile locations
> 
> ```
> $locations = @(
>     "$env:APPDATA",
>     "$env:LOCALAPPDATA",
>     "$env:USERPROFILE\.ssh",
>     "$env:USERPROFILE\.gitconfig",
>     "$env:USERPROFILE\.aws",
>     "$env:USERPROFILE\.azure"
> )
> 
> foreach ($path in $locations) {
>     if (Test-Path $path) {
>         Get-Item $path | Select-Object FullName, Attributes
>     }
> }
> ```

> [!CHECK] Application-specific leads
> 
> - Browser profiles and password-manager databases.
>     
> - SSH private-key files and SSH client configuration.
>     
> - Git configuration and credential-helper configuration.
>     
> - Cloud CLI profiles and local configuration.
>     
> - Database clients, remote administration tools, and deployment utilities.
>     

> [!WARNING] Tokens are credentials  
> A token may authorize API or cloud access without exposing a password. Do not test it against unrelated services. Record its type and location, then arrange scope-approved validation with the owner.

---

## Attack Vector 5 — Domain shares and Group Policy Preferences

> [!INFO] WHEN  
> The host is domain-joined and you are authorized to assess domain-accessible configuration or file shares.

### 5.1 Identify accessible shares

> [!EXAMPLE] Enumerate visible shares and current connections
> 
> ```
> net view \\fileserver
> net use
> ```
> 
> Use a known, in-scope server name. Share visibility and share access are separate permissions; a server may hide shares from enumeration while still permitting access to a known share.

### 5.2 Review SYSVOL configuration

> [!EXAMPLE] Search an authorized SYSVOL path for legacy GPP indicators
> 
> ```
> findstr /S /I /M "cpassword" \\domain.local\SYSVOL\domain.local\*.xml
> ```
> 
> Replace `domain.local` with the actual in-scope AD DNS domain.

> [!NOTE] GPP `cpassword`  
> Legacy Group Policy Preferences could store credentials in XML using a publicly documented encryption scheme. Microsoft addressed this issue with MS14-025, and the feature was deprecated. An old file or matching string is an indicator to investigate, not proof that a usable password is present.

### 5.3 Inspect authorized IT or application shares

> [!EXAMPLE] Search filenames before searching file contents
> 
> ```
> Get-ChildItem '\\fileserver\shared' -File -Recurse -ErrorAction SilentlyContinue |
>     Where-Object {
>         $_.Name -match 'config|deploy|backup|credential|password|database'
>     } |
>     Select-Object -ExpandProperty FullName
> ```

> [!WARNING] Scope boundary  
> Do not use discovered credentials to expand into additional systems unless that activity is explicitly authorized. Share access should be evaluated against the agreed scope and rules of engagement.

---

# 🧪 04 — VALIDATION & IMPACT

> [!TLDR] Finding a credential is not the same as proving it works.  
> Classify each finding as **exposed**, **plausibly valid**, or **validated**. Use only the least intrusive, explicitly authorized test needed to establish impact.

## 4.1 Validation checklist

> [!CHECK] For every candidate
> 
> - Identify the source and account or service associated with it.
>     
> - Determine whether it is a password, hash, private key, or token.
>     
> - Check whether the artifact appears stale, expired, or environment-specific.
>     
> - Confirm the target service is within scope.
>     
> - Use an approved authentication test where permitted.
>     
> - Record the result without copying the secret into the report.
>     
> - Identify potential privilege level and reachable resources only within scope.
>     

## 4.2 Approved authentication checks

> [!WARNING] Do not put real passwords in shell history  
> Commands that accept passwords as command-line arguments may expose them in process listings, logs, or shell history. Prefer approved interactive or managed authentication methods.

> [!EXAMPLE] Inspect existing SMB connections
> 
> ```
> net use
> ```
> 
> In an authorized Windows lab, an approved authentication test may use an interactive credential prompt rather than embedding a password in a command. For PowerShell, use a credential prompt:
> 
> ```
> $credential = Get-Credential
> ```
> 
> Then use that credential only with the in-scope service and approved test procedure.

> [!EXAMPLE] SSH validation
> 
> ```
> ssh username@target.example
> ```
> 
> Use only an authorized target and approved authentication method. Avoid placing passwords directly in command-line arguments.

> [!EXAMPLE] Database validation
> 
> ```
> sqlcmd -S server_name -E -Q "SELECT @@VERSION"
> ```
> 
> This example uses the current Windows identity for integrated authentication. For SQL authentication, use the approved secret-handling method defined for the engagement rather than placing the password in the command line.

> [!NOTE] WinRM / PowerShell remoting  
> A successful `Get-Credential` prompt only creates a credential object; it does not validate the credential. A connection attempt to a specific in-scope WinRM endpoint is required to test access, and the account must be authorized for that service.

## 4.3 Assess the impact

> [!CHECK] Record the security consequence
> 
> - Does the credential grant access to a user account, service, database, or API?
>     
> - Is the account privileged or a member of sensitive groups?
>     
> - Can the secret be reused across services?
>     
> - Is the artifact stored in a shared location or committed to source control?
>     
> - Does the finding permit unauthorized data access or privilege escalation within the defined scope?
>     

> [!SUCCESS] Evidence standard  
> A strong finding links **artifact source → credential type → in-scope validation result → demonstrated impact**. Redact the secret itself from screenshots, terminal output, and deliverables.

---

# 🧹 05 — CLEANUP & EVIDENCE HANDLING

> [!WARNING] Do not confuse cleanup with evidence destruction  
> Avoid renaming tools to evade AV, deleting logs, or clearing shell history to conceal activity. These actions can violate rules of engagement and destroy forensic evidence.

> [!CHECK] Authorized cleanup
> 
> - Remove temporary tools and outputs only where the engagement permits it.
>     
> - Preserve the minimum evidence needed to support findings.
>     
> - Store sensitive artifacts in the approved evidence repository.
>     
> - Redact passwords, tokens, keys, and personal data from reports.
>     
> - Record any temporary accounts, files, or configuration changes.
>     
> - Confirm cleanup with the system owner when required.
>     

> [!EXAMPLE] Review your PowerShell history location
> 
> ```
> (Get-PSReadLineOption).HistorySavePath
> ```
> 
> Use this to understand where command history is stored. Do not delete or alter history as a way to conceal credential-hunting activity.

---

# 🗺️ 06 — EXAM MENTAL MODEL

> [!ABSTRACT] Credential Hunting Workflow
> 
> ```
> 1. ASSESS
>    ├── whoami /all
>    ├── hostname / systeminfo
>    └── Determine user and host role
> 
> 2. ENUMERATE
>    ├── cmdkey /list
>    ├── Installed applications
>    └── Services and configuration paths
> 
> 3. SEARCH
>    ├── LaZagne (authorized use)
>    ├── findstr / PowerShell
>    └── .env, XML, JSON, scripts, Git artifacts
> 
> 4. INSPECT
>    ├── Winlogon / PuTTY / WinSCP
>    ├── AppData and user profiles
>    └── Authorized shares / SYSVOL
> 
> 5. VALIDATE
>    ├── Confirm artifact type
>    ├── Test only against in-scope services
>    └── Establish access and impact
> 
> 6. DOCUMENT
>    ├── Source and evidence
>    ├── Account privilege / impact
>    └── Redact secrets and remediate
> ```

---

# ⚡ 07 — QUICK REFERENCE

|Objective|Command|
|---|---|
|Current identity|`whoami /all`|
|Saved credential targets|`cmdkey /list`|
|Existing mapped connections|`net use`|
|Host/domain context|`systeminfo`|
|Installed software|`Get-ItemProperty` against uninstall registry paths|
|Search text files|`findstr /SIM /C:"password" *.txt *.xml *.config`|
|Locate candidate configs|`Get-ChildItem ... -Recurse`|
|Winlogon configuration|`reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon"`|
|PuTTY saved sessions|`reg query "HKCU\Software\SimonTatham\PuTTY\Sessions" /s`|
|WinSCP sessions|`reg query "HKCU\Software\Martin Prikryl\WinSCP 2\Sessions" /s`|
|PowerShell history path|`(Get-PSReadLineOption).HistorySavePath`|
|Find legacy GPP indicators|`findstr /S /I /M "cpassword" \\domain.local\SYSVOL\domain.local\*.xml`|
|Check listening TCP ports|`Get-NetTCPConnection -State Listen`|

> [!TIP] Exam efficiency  
> Start with `whoami /all`, `cmdkey /list`, `net use`, application context, and likely configuration paths. Expand only when the host's role or an initial finding gives you a reason.

---

# 🛡️ 08 — DEFENSIVE NOTES

|Exposure|Defensive control|
|---|---|
|Passwords in source/configuration files|Secret managers, pre-commit scanning, repository secret scanning, rapid rotation|
|Plaintext AutoLogon credentials|Remove unnecessary AutoLogon; protect deployment workflows and configuration|
|Saved application sessions|Apply secure storage settings, restrict profile access, remove obsolete sessions|
|Legacy GPP credentials|Remove legacy artifacts, review SYSVOL, apply relevant Microsoft security updates|
|Broad share permissions|Least-privilege ACLs, access reviews, sensitive-file auditing|
|Secrets in PowerShell history|Avoid passing secrets as literals; use managed secret handling and secure administrative practices|
|Exposed cloud/API tokens|Revoke or rotate exposed tokens; restrict permissions and lifetime|
|Credential-extraction tooling|EDR monitoring, application control, least privilege, and alerting on suspicious access patterns|

> [!INFO] Detection perspective  
> A single file read or registry query may be legitimate. Detection is stronger when it correlates unusual process execution, broad file enumeration, access to sensitive locations, suspicious authentication, and activity inconsistent with the user's role.

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT] Context is king
> 
> - **Developer:** inspect source code, deployment configuration, Git artifacts, and API secrets.
>     
> - **Administrator:** inspect saved connection metadata, management tools, scripts, and authorized remote-access artifacts.
>     
> - **Server:** inspect application configuration, service identities, deployment artifacts, and database connection settings.
>     
> - **Domain-joined host:** investigate accessible SYSVOL and shares within scope.
>     
> - **Every finding:** identify the source, classify the secret, validate safely, assess impact, and document it without exposing the value.
>     

> [!SUCCESS] Final workflow  
> **ASSESS → ENUMERATE → SEARCH → INSPECT → VALIDATE → DOCUMENT → REMEDIATE**
> 
> The objective is not to collect as many secrets as possible. It is to identify credential exposure that creates a demonstrable security risk, prove that risk within the authorized scope, and preserve evidence responsibly.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WINPE_HUB]]  ·  Manual home → [[README]]

