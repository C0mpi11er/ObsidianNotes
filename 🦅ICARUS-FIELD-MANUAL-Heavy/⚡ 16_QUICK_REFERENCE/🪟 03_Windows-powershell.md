# 🪟 03_Windows-powershell
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

Here is a **high-value PowerShell cheat sheet** tailored for practical use, automation, and Active Directory/pentesting workflows (like your PowerView/ACL work). It follows the exact same fast-recall format.

---

# 🧠 PowerShell Cheat Sheet (Practical + Fast Recall)

---

## 🚀 Script Basics

```powershell
# Stop on errors (equivalent to bash set -e)
$ErrorActionPreference = "Stop"

# Strict mode (catches bad practices like undeclared variables)
Set-StrictMode -Version Latest

# Execution policy bypass (run from CLI to load unsigned scripts like PowerView)
powershell -ep Bypass -File .\script.ps1
```

---

## 📥 Variables & Strings

```powershell
$name = "John"          # Standard variable
$domain = "inlanefreight.local"

Write-Host "Hello $name"  # Double quotes = EXPANDS variables
Write-Host 'Hello $name'  # Single quotes = LITERAL string (no expansion)
Write-Host "Hello $($name.ToUpper())" # Subexpression for methods/properties
```

### Special Variables

```powershell
$_      # Current object in the pipeline (e.g., inside Where-Object)
$PSItem # Same as $_, but more readable
$args   # Array of undeclared parameters
$?      # $true if last command succeeded, $false if failed
$LASTEXITCODE # Exit code of the last native (non-PS) program run
$PWD    # Current directory
$HOME   # User profile path
```

---

## ⚙️ Input & Parameters

```powershell
# Interactive input
$user = Read-Host -Prompt "Enter username"
$pass = Read-Host -Prompt "Enter password" -AsSecureString

# Script parameters (Put at the VERY TOP of the script)
param(
    [Parameter(Mandatory=$true)]
    [string]$Target,
    
    [switch]$Verbose,
    
    [ValidateSet("User", "Group", "Computer")]
    [string]$Type = "User"
)
```

---

## 🧪 Conditionals & Operators

```powershell
if ($user -eq "joe.evans") {
    Write-Host "Found Joe"
} elseif ($user -like "*admin*") {
    Write-Host "Found an admin"
} else {
    Write-Host "Unknown"
}
```

### Comparison Operators (Crucial for AD filtering)

| Operator | Meaning | Example |
| :--- | :--- | :--- |
| `-eq` | Equal | `$a -eq 5` |
| `-ne` | Not equal | `$a -ne 5` |
| `-match` | Regex match | `$name -match "^joe"` |
| `-like` | Wildcard match | `$name -like "joe*"` |
| `-in` | Value in array | `$user -in @("joe","admin")` |
| `-contains`| Array contains value | `@("joe","admin") -contains $user` |

👉 **Pro Tip:** Use `-match` for PowerView ACLs (e.g., `$_.ActiveDirectoryRights -match "GenericAll"`).

---

## 🔁 Loops

### ForEach (Statement - Faster, uses less memory)
```powershell
foreach ($user in $users) {
    Write-Host $user.Name
}
```

### ForEach-Object (Cmdlet - Best for Pipelines)
```powershell
Get-ADUser -Filter * | ForEach-Object {
    Write-Host $_.SamAccountName
}
```

### While Loop
```powershell
while ($true) {
    Start-Sleep -Seconds 5
    # Do something
}
```

---

## 🔄 Switch Statement

```powershell
switch ($rights) {
    "GenericAll"  { Write-Host "Full Control" }
    "WriteDacl"   { Write-Host "Can change perms" }
    default       { Write-Host "Standard rights" }
}
```

---

## 📤 Functions

```powershell
function Get-TargetACL {
    param(
        [string]$Identity,
        [string]$Domain
    )
    
    Get-DomainObjectAcl -Identity $Identity -Domain $Domain -ResolveGUIDs
}

Get-TargetACL -Identity "joe.evans" -Domain "inlanefreight.local"
```

---

## 📦 Arrays & Hashtables (Dictionaries)

```powershell
# Array
$users = @("joe.evans", "admin", "svc_backup")
$users[0]          # First item
$users += "new_user" # Add item

# Hashtable (Key-Value pairs)
$userObj = @{
    Name = "Joe Evans"
    SID  = "S-1-5-21-12345"
    Role = "Admin"
}

$userObj.Name      # Access by key
$userObj["SID"]    # Access by key (alternative)
```

---

## 🔌 Error Handling

```powershell
try {
    Get-ADUser "nonexistent_user" -ErrorAction Stop
} catch {
    Write-Warning "User not found: $($_.Exception.Message)"
} finally {
    # Runs no matter what (cleanup)
    Write-Host "Done."
}
```

---

## 🧵 The Pipeline (PowerShell's Superpower)

```powershell
# 1. Get data
Get-DomainObjectAcl -Identity joe.evans | 

# 2. Filter data (Where-Object uses $_ or $PSItem)
Where-Object { $_.ActiveDirectoryRights -match "GenericAll" } | 

# 3. Select specific columns
Select-Object IdentityReference, ActiveDirectoryRights | 

# 4. Format or Export
Export-Csv .\acls.csv -NoTypeInformation
```

---

## 📌 Important Flags (Common Parameters)

Every advanced cmdlet accepts these:

| Flag | Meaning |
| :--- | :--- |
| `-ErrorAction Stop` | Turns non-terminating errors into terminating (triggers `catch`) |
| `-ErrorAction SilentlyContinue` | Hides errors (use sparingly!) |
| `-Verbose` | Shows detailed execution steps |
| `-Force` | Bypasses prompts or overwrites hidden/read-only items |
| `-Confirm:$false` | Skips "Are you sure?" prompts |

---

## ⚠️ Common Pitfalls (Critical)

### ❌ Using Aliases in Scripts
```powershell
ls | ? { $_.Name -like "*.txt" } | select Name  # ❌ BAD (Breaks in other environments)
Get-ChildItem | Where-Object { $_.Name -like "*.txt" } | Select-Object Name # ✅ GOOD
```
👉 **Rule:** Spell out full cmdlet names in saved scripts. Use aliases only in the interactive console.

### ❌ Unquoted Paths with Spaces
```powershell
Get-Content C:\My Files\log.txt  # ❌ FAILS
Get-Content "C:\My Files\log.txt" # ✅ WORKS
```

### ❌ Confusing ForEach and ForEach-Object
```powershell
# ForEach is a language keyword (fast, needs a pre-existing variable)
foreach ($item in $list) { ... } 

# ForEach-Object is a cmdlet (slower, processes pipeline one-by-one)
$list | ForEach-Object { ... } 
```

---

## 🔐 File & Path Checks

```powershell
Test-Path "C:\temp\file.txt"       # Returns $true or $false
(Get-Item "file.txt").Exists       # Alternative
```

---

## 🧪 One-Liners You’ll Actually Use (AD/Pentest)

```powershell
# Import PowerView quickly
Import-Module .\PowerView.ps1

# Find all Domain Admins
Get-NetGroupMember -GroupName "Domain Admins" -Recurse | Select-Object MemberName

# Check if a file exists, if not, create it
if (-not (Test-Path .\log.txt)) { New-Item -ItemType File -Path .\log.txt }

# Get current user and domain context
whoami /all
[System.Environment]::UserDomainName

# Base64 encode a command (for bypasses)
[Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes("whoami"))
```

---

## 🧠 Pro Tips (From Real-World Use)

- **`$_` vs `$PSItem`:** They are exactly the same in the pipeline. Use `$PSItem` in complex scripts because it is easier to read and search for.
- **Measure execution time:** Wrap slow AD queries in `Measure-Command { ... }`.
- **Format-Table vs Select-Object:** `Select-Object` actually changes the object (keeps data). `Format-Table` just changes how it *looks* on screen (breaks the pipeline). Always use `Select` before `Export-Csv`.
- **Get-Member is your best friend:** Don't know what properties an object has? Pipe it to `Get-Member` (or `gm`).
  ```powershell
  Get-DomainUser joe.evans | Get-Member
  ```

---

## 🔥 Mini Template (Production Ready AD Recon)

```powershell
<#
.SYNOPSIS
    Enumerates dangerous ACLs for a specific target user.
.DESCRIPTION
    Finds who has GenericAll/WriteDacl over a target and exports to CSV.
#>
param(
    [Parameter(Mandatory=$true)]
    [string]$TargetUser,
    
    [string]$Domain = "inlanefreight.local",
    
    [string]$OutputPath = ".\dangerous_acls.csv"
)

# Strict execution
$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] $Message" -ForegroundColor Cyan
}

try {
    Write-Log "Starting ACL enumeration for $TargetUser in $Domain"
    
    # Ensure PowerView is loaded
    if (-not (Get-Command Get-DomainObjectAcl -ErrorAction SilentlyContinue)) {
        throw "PowerView is not loaded. Run: Import-Module .\PowerView.ps1"
    }

    # The Core Logic
    $results = Get-DomainObjectAcl -Identity $TargetUser -Domain $Domain -ResolveGUIDs | 
        Where-Object { 
            $_.ActiveDirectoryRights -match "GenericAll|GenericWrite|WriteDacl|WriteOwner" -and
            $_.SecurityIdentifier -notmatch "S-1-5-32-544|S-1-5-18" # Filter out built-in admins
        } | 
        Select-Object IdentityReference, ActiveDirectoryRights, ObjectIdentity

    if ($results) {
        $results | Export-Csv -Path $OutputPath -NoTypeInformation
        Write-Log "Success! Found $($results.Count) dangerous ACLs. Saved to $OutputPath" -ForegroundColor Green
    } else {
        Write-Log "No dangerous ACLs found for $TargetUser." -ForegroundColor Yellow
    }
}
catch {
    Write-Error "Script failed: $($_.Exception.Message)"
    exit 1
}
```

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

