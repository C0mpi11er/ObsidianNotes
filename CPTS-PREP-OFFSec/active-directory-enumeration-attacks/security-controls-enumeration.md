---
tags:
  - cpts
  - active-directory
  - security-controls
  - evasion
  - applocker
  - laps
  - defender
date: "2026-08-14"
status: complete
difficulty: advanced
---

# 🛡️ Enumerating Security Controls

> [!ABSTRACT] Overview
> After gaining initial access to an Active Directory environment, understanding the defensive security controls in place is crucial for planning effective enumeration and attack strategies. Security controls can significantly impact tool selection, exploitation techniques, and post-exploitation activities. Organizations implement varying levels of protection, and these controls may not be applied uniformly across all systems.

> [!INFO] Why Enumerate Security Controls?
> **Strategic Planning:**
> - **Tool Selection:** Choose appropriate enumeration tools based on security restrictions.
> - **Attack Path Planning:** Identify potential bypasses and alternative techniques.
> - **Risk Assessment:** Understand detection capabilities and defensive posture.
> - **Stealth Operations:** Avoid triggering security controls during enumeration.
> 
> **Common Variations:**
> - **Inconsistent Policies:** Different protection levels across machine types (e.g., Servers vs. Workstations).
> - **Legacy Systems:** Older systems may have fewer protections.
> - **Department Differences:** Varying security standards between business units.
> - **Administrative Oversight:** Gaps in security policy implementation.

---

## 🦠 Windows Defender Enumeration

> [!INFO] Overview
> Windows Defender (Microsoft Defender) has significantly improved and by default blocks many penetration testing tools like PowerView and Mimikatz. Understanding its current status helps inform tool selection and evasion strategies.

> [!EXAMPLE] Checking Defender Status
> ```powershell
> # Primary Defender status check
> Get-MpComputerStatus
> 
> # Check Defender exclusions (if accessible)
> Get-MpPreference | Select-Object -ExpandProperty ExclusionPath
> Get-MpPreference | Select-Object -ExpandProperty ExclusionProcess
> 
> # Check if cloud protection is enabled
> (Get-MpPreference).MAPSReporting
> ```

> [!CHECK] Critical Parameters Interpretation
> | **Parameter** | **Value** | **Impact** | **Evasion Strategy** |
> |---|---|---|---|
> | **RealTimeProtectionEnabled** | True | High - Active scanning | Use obfuscated scripts, Living-off-the-Land (LoLBin) techniques. |
> | **BehaviorMonitorEnabled** | False | Medium - Behavioral analysis disabled | Can use more aggressive techniques. |
> | **OnAccessProtectionEnabled** | False | Low - File access not monitored | Direct file manipulation/dropping possible. |
> | **AMServiceEnabled** | True | High - Core protection active | Require AV evasion techniques or memory-only execution. |

---

## 🔒 AppLocker Enumeration & Bypasses

> [!INFO] Overview
> AppLocker is Microsoft's application whitelisting solution that controls which applications, scripts, and files users can execute. It provides granular control over executables, scripts, Windows Installer files, DLLs, and packaged apps.

> [!EXAMPLE] Enumerating AppLocker Policies
> ```powershell
> # Get effective AppLocker policy
> Get-AppLockerPolicy -Effective | select -ExpandProperty RuleCollections
> 
> # Check specific rule types in XML format
> Get-AppLockerPolicy -Effective -xml
> 
> # Alternative method using registry
> Get-ChildItem "HKLM:SOFTWARE\Policies\Microsoft\Windows\SrpV2" -Recurse
> ```

> [!ATTENTION] AppLocker Bypass Strategies
> **Common PowerShell Bypass Locations:**
> If `%SYSTEM32%\WINDOWSPOWERSHELL\V1.0\POWERSHELL.EXE` is blocked, try:
> - `%SystemRoot%\SysWOW64\WindowsPowerShell\v1.0\powershell.exe` (32-bit)
> - `%SystemRoot%\system32\WindowsPowerShell\v1.0\PowerShell_ISE.exe`
> - `pwsh.exe` (PowerShell Core)
> 
> **Writable Directory Identification (Trusted Folders):**
> AppLocker often allows execution from specific writable directories:
> - `C:\Windows\System32\spool\drivers\color\`
> - `C:\Windows\System32\Microsoft\Crypto\RSA\MachineKeys\`
> - `C:\Windows\System32\Tasks_Migrated\`
> - `C:\Windows\Tasks\`

---

## 🔐 PowerShell Constrained Language Mode (CLM)

> [!INFO] Overview
> PowerShell Constrained Language Mode (CLM) restricts many PowerShell features needed for effective post-exploitation, including COM objects, unapproved .NET types, XAML-based workflows, PowerShell classes, and `Add-Type`.

> [!EXAMPLE] Checking Language Mode
> ```powershell
> # Quick language mode check
> $ExecutionContext.SessionState.LanguageMode
> 
> # Possible values:
> # - FullLanguage: No restrictions
> # - ConstrainedLanguage: Limited functionality (CLM)
> # - RestrictedLanguage: Severely limited
> # - NoLanguage: PowerShell disabled
> ```

> [!CHECK] Language Mode Impact Analysis
> | **Mode** | **Capabilities** | **Restrictions** | **Bypass Difficulty** |
> |---|---|---|---|
> | **FullLanguage** | Complete PowerShell functionality | None | N/A |
> | **ConstrainedLanguage** | Basic cmdlets, limited .NET | No COM, limited types, no `Add-Type` | Medium (Requires bypasses like `runsquid` or downgrades) |
> | **RestrictedLanguage** | Very basic functionality | Most features blocked | High |
> | **NoLanguage** | PowerShell completely disabled | Everything blocked | Very High |

> [!EXAMPLE] Testing Specific Restrictions
> ```powershell
> # Test COM object access
> try { $wmi = New-Object -ComObject "WbemScripting.SWbemLocator"; Write-Host "[+] COM accessible" } catch { Write-Host "[-] COM blocked" }
> 
> # Test Add-Type capability
> try { Add-Type -TypeDefinition "public class Test { }"; Write-Host "[+] Add-Type accessible" } catch { Write-Host "[-] Add-Type blocked" }
> ```

---

## 🔑 LAPS (Local Administrator Password Solution)

> [!INFO] Overview
> Microsoft LAPS randomizes and rotates local administrator passwords on Windows hosts to prevent lateral movement using shared local admin credentials. Passwords are stored in the `ms-Mcs-AdmPwd` attribute in Active Directory.

> [!EXAMPLE] LAPS Enumeration with LAPSToolkit
> ```powershell
> # Import LAPSToolkit
> Import-Module .\LAPSToolkit.ps1
> 
> # Enumerate groups with LAPS password read permissions
> Find-LAPSDelegatedGroups
> 
> # Find users/groups with extended rights (including LAPS password read)
> Find-AdmPwdExtendedRights
> 
> # Attempt to read LAPS passwords (requires appropriate permissions)
> Get-LAPSComputers
> ```

> [!EXAMPLE] Manual LAPS Enumeration (Without LAPSToolkit)
> ```powershell
> # Query LDAP for LAPS-enabled computers and read the password attribute
> $Searcher = New-Object System.DirectoryServices.DirectorySearcher
> $Searcher.Filter = "(&(objectCategory=computer)(ms-MCS-AdmPwd=*))"
> $Searcher.PropertiesToLoad.Add("ms-MCS-AdmPwd") | Out-Null
> $Searcher.PropertiesToLoad.Add("ms-MCS-AdmPwdExpirationTime") | Out-Null
> $Searcher.PropertiesToLoad.Add("cn") | Out-Null
> 
> $Results = $Searcher.FindAll()
> foreach ($Computer in $Results) {
>     $ComputerName = $Computer.Properties["cn"][0]
>     $Password = $Computer.Properties["ms-MCS-AdmPwd"][0]
>     Write-Host "Computer: $ComputerName | Password: $Password"
> }
> ```

> [!ATTENTION] LAPS Attack Strategies
> - **Targeting LAPS Admins:** Identify groups with read access to LAPS passwords and target those users via Kerberoasting or Phishing.
> - **Computer Account Hijacking:** If you have `GenericAll` or `WriteOwner` on a computer account, you can read its LAPS password because the creator of the computer object has "All Extended Rights".

---

## 🔧 Additional Security Controls

> [!EXAMPLE] Windows Firewall & Event Log Monitoring
> ```powershell
> # Check Windows Firewall status
> Get-NetFirewallProfile
> Get-NetFirewallRule | Where-Object {$_.Enabled -eq "True"} | Select-Object DisplayName, Direction, Action
> 
> # Check if PowerShell logging is enabled
> Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging" -ErrorAction SilentlyContinue
> Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging" -ErrorAction SilentlyContinue
> 
> # Check Sysmon installation
> Get-Service | Where-Object {$_.Name -eq "Sysmon64" -or $_.Name -eq "Sysmon"}
> ```

---

## 📊 Complete Security Controls Assessment Script

> [!EXAMPLE] Comprehensive Enumeration Script
> ```powershell
> function Invoke-SecurityControlsEnum {
>     Write-Host "`n=== SECURITY CONTROLS ENUMERATION ===" -ForegroundColor Cyan
>     
>     # Windows Defender
>     Write-Host "[*] Checking Windows Defender..." -ForegroundColor Green
>     try {
>         $defender = Get-MpComputerStatus -ErrorAction Stop
>         Write-Host "  Real-time Protection: $($defender.RealTimeProtectionEnabled)" -ForegroundColor $(if($defender.RealTimeProtectionEnabled){"Red"}else{"Green"})
>         Write-Host "  Behavior Monitor: $($defender.BehaviorMonitorEnabled)" -ForegroundColor $(if($defender.BehaviorMonitorEnabled){"Red"}else{"Green"})
>     } catch { Write-Host "  [-] Cannot access Windows Defender status" -ForegroundColor Red }
>     
>     # AppLocker
>     Write-Host "`n[*] Checking AppLocker..." -ForegroundColor Green
>     try {
>         $applocker = Get-AppLockerPolicy -Effective -ErrorAction Stop
>         if ($applocker) { Write-Host "  [+] AppLocker is configured" -ForegroundColor Red }
>     } catch { Write-Host "  [+] AppLocker not configured" -ForegroundColor Green }
>     
>     # PowerShell Language Mode
>     Write-Host "`n[*] Checking PowerShell Language Mode..." -ForegroundColor Green
>     $langMode = $ExecutionContext.SessionState.LanguageMode
>     Write-Host "  Language Mode: $langMode" -ForegroundColor $(if($langMode -eq "FullLanguage"){"Green"}else{"Red"})
>     
>     # LAPS
>     Write-Host "`n[*] Checking LAPS..." -ForegroundColor Green
>     if (Get-Command Find-LAPSDelegatedGroups -ErrorAction SilentlyContinue) {
>         $lapsGroups = Find-LAPSDelegatedGroups
>         if ($lapsGroups) { Write-Host "  [+] LAPS is deployed. Delegated groups found: $($lapsGroups.Count)" -ForegroundColor Yellow }
>     } else { Write-Host "  [!] LAPSToolkit not available" -ForegroundColor Yellow }
>     
>     Write-Host "`n=== ASSESSMENT COMPLETE ===`n" -ForegroundColor Cyan
> }
> 
> Invoke-SecurityControlsEnum
> ```

---

## 🎯 Key Attack Implications & Adaptation

> [!CHECK] Security Control Impact Matrix
> | **Control** | **High Impact** | **Medium Impact** | **Low Impact** |
> |---|---|---|---|
> | **Windows Defender** | Real-time scanning active | Behavior monitoring enabled | On-access protection disabled |
> | **AppLocker** | PowerShell/cmd blocked | Script execution restricted | Default rules only |
> | **Constrained Language** | NoLanguage/Restricted | ConstrainedLanguage | FullLanguage |
> | **LAPS** | Fully deployed & strictly monitored | Partial deployment | Not deployed |

> [!INFO] Adaptation Strategies
> **High Security Environment:**
> - Use Living-off-the-Land (LoLBin) techniques.
> - Leverage built-in Windows tools (WMI, COM, MSBuild).
> - Employ memory-only payloads (e.g., Cobalt Strike Beacon, reflective DLL injection).
> - Use signed binaries and DLL hijacking.
> 
> **Medium Security Environment:**
> - Test specific bypass techniques (e.g., CLM bypass via `runscripthelper.exe`).
> - Leverage trusted directories/binaries to bypass AppLocker.
> - Employ heavy obfuscation techniques for PowerShell.
> 
> **Low Security Environment:**
> - Standard PowerShell tools available (PowerView, Mimikatz).
> - Direct tool execution possible.
> - Focus on speed and efficiency.

---

## ⚡ Quick Reference Commands

> [!EXAMPLE] Rapid Assessment One-Liners
> ```powershell
> # One-liner security assessment
> Write-Host "Defender: $((Get-MpComputerStatus).RealTimeProtectionEnabled) | Language: $($ExecutionContext.SessionState.LanguageMode) | AppLocker: $(if(Get-AppLockerPolicy -Effective -ErrorAction SilentlyContinue){'Enabled'}else{'Disabled'})"
> 
> # Test common restrictions
> Test-Path "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ErrorAction SilentlyContinue
> $ExecutionContext.SessionState.LanguageMode
> (Get-MpComputerStatus).RealTimeProtectionEnabled
> ```

> [!EXAMPLE] Bypass Testing
> ```powershell
> # PowerShell alternative locations
> %SystemRoot%\SysWOW64\WindowsPowerShell\v1.0\powershell.exe
> %SystemRoot%\system32\WindowsPowerShell\v1.0\PowerShell_ISE.exe
> 
> # Test COM access in Constrained Language
> try { New-Object -ComObject Excel.Application } catch { "COM Blocked" }
> 
> # Test .NET reflection
> try { [System.IO.File]::ReadAllText("C:\Windows\System32\drivers\etc\hosts") } catch { ".NET Restricted" }
> ```

---

## 🔑 Key Takeaways

> [!TLDR] Summary & Best Practices
> **Essential Enumeration Points:**
> - **Always check security controls** before deploying tools or techniques to avoid instant detection.
> - **Understand the defensive landscape** to plan effective attack paths.
> - **Look for inconsistencies** in security policy implementation (e.g., AppLocker on workstations but not on servers).
> - **Test bypass techniques** systematically when restrictions are found.
> 
> **Critical Considerations:**
> - **Not all systems are equal:** Security controls may vary by host type (Workstation vs. Server vs. DC).
> - **Legacy systems** often have fewer protections than modern workstations.
> - **Administrative workstations** (PAWs) typically have the strongest controls.
> 
> **Strategic Planning:**
> 1. Enumerate all security controls on initial access.
> 2. Identify gaps and inconsistencies in defensive coverage.
> 3. Adapt tool selection based on control presence.
> 4. Plan alternative techniques for restricted environments.
> 
> *Understanding security controls is essential for effective Active Directory enumeration - know your restrictions before you engage, and always have a plan B when controls block your primary approach.*