```markdown
---
tags:
  - cpts
  - penetration-testing
  - enumerating-security-controls
date: "2023-10-17"
status: complete
difficulty: advanced
---

# Enumerating Security Controls

> **🎯 Objective:** Understand and enumerate security controls in an Active Directory environment to plan effective attack strategies.

## 📋 Overview

After gaining initial access, understanding the defensive security controls is crucial for planning enumeration and attack strategies. These controls can significantly impact tool selection, exploitation techniques, and post-exploitation activities.

**Key Concepts:**
- Security control assessment
- Tool selection based on restrictions
- Attack path planning
- Risk assessment

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Check Windows Defender status
Get-MpComputerStatus

# Enumerate AppLocker policies
Get-AppLockerPolicy -Effective | select -ExpandProperty RuleCollections

# Check PowerShell language mode
$ExecutionContext.SessionState.LanguageMode

# Identify LAPS deployment
Find-LAPSDelegatedGroups
```

### Service-Specific Enumeration
```bash
# Windows Defender status check
(Get-MpComputerStatus).RealTimeProtectionEnabled

# AppLocker policy analysis
Get-AppLockerPolicy -Effective | select -ExpandProperty RuleCollections

# PowerShell language mode
$ExecutionContext.SessionState.LanguageMode

# LAPS enumeration
Find-LAPSDelegatedGroups
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `creds.txt` / `credentials.xml` | Plaintext credentials |
| `backup.zip` / `*.bak` / `*.old` | Forgotten sensitive data |
| `KeePass (*.kdbx)` | Password database |
| `web.config` / `config.php` | DB connection strings |
| `groups.xml` / `services.xml` | GPP Password (cpassword) |
| `id_rsa` / `id_ed25519` | SSH private keys |
| `database.yml` / `.env` | Framework DB configs |
| `*.vpn` / `*.ovpn` | VPN profiles |
| `unattend.xml` / `sysprep.inf` | Windows unattend creds |
| `NTDS.dit` / `SAM` / `SYSTEM` | Domain hash extraction |

> [!TIP] Keyword Search Strategy
> Always grep for these keywords in downloaded files:
> ```text
> password | passwd | pwd | secret | token | key | credential
> conn | connect | auth | login | admin | root | backup
> ```

---

## 💥 Phase 2: Vulnerability Identification

### Common Findings Matrix

| Finding | Impact | Severity |
|---|---|---|
| Real-time protection active (Windows Defender) | High - Active scanning | Critical |
| Behavior monitoring disabled (Windows Defender) | Medium - Behavioral analysis disabled | Low |
| On-access protection inactive (Windows Defender) | Low - File access not monitored | Informational |
| PowerShell blocked by AppLocker | High - Restricted execution | Critical |
| Constrained language mode enabled | Medium - Limited functionality | High |

### Misconfiguration Checklist
- [ ] Real-time protection is active but behavior monitoring is disabled.
- [ ] On-access protection is inactive, allowing direct file manipulation.
- [ ] AppLocker policies block PowerShell and other critical tools.
- [ ] LAPS deployment is inconsistent across systems.

---

## 🔧 Additional Security Controls

### Windows Firewall
```powershell
# Check firewall status
Get-NetFirewallProfile

# Get firewall rules
Get-NetFirewallRule | Where-Object {$_.Enabled -eq "True"} | Select-Object DisplayName, Direction, Action

# Check for specific blocked ports
Test-NetConnection -ComputerName 127.0.0.1 -Port 445
```

### Event Log Monitoring
```powershell
# Check PowerShell logging
Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ModuleLogging" -ErrorAction SilentlyContinue
Get-ItemProperty "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging" -ErrorAction SilentlyContinue

# Check Sysmon installation
Get-Service | Where-Object {$_.Name -eq "Sysmon64" -or $_.Name -eq "Sysmon"}
```

### BitLocker
```powershell
# Check BitLocker status
Get-BitLockerVolume

# Check recovery key access
Get-ADObject -Filter "objectClass -eq 'msFVE-RecoveryInformation'" -Properties *
```

---

## 📊 Complete Security Controls Assessment Script

### Comprehensive Enumeration Script
```powershell
function Invoke-SecurityControlsEnum {
    Write-Host "`n=== SECURITY CONTROLS ENUMERATION ===" -ForegroundColor Cyan
    Write-Host "Starting comprehensive security assessment...`n" -ForegroundColor Yellow
    
    # Windows Defender
    Write-Host "[*] Checking Windows Defender..." -ForegroundColor Green
    try {
        $defender = Get-MpComputerStatus -ErrorAction Stop
        Write-Host "  [+] Windows Defender Status:" -ForegroundColor White
        Write-Host "      Real-time Protection: $($defender.RealTimeProtectionEnabled)" -ForegroundColor $(if($defender.RealTimeProtectionEnabled){"Red"}else{"Green"})
        Write-Host "      Behavior Monitor: $($defender.BehaviorMonitorEnabled)" -ForegroundColor $(if($defender.BehaviorMonitorEnabled){"Red"}else{"Green"})
        Write-Host "      On-Access Protection: $($defender.OnAccessProtectionEnabled)" -ForegroundColor $(if($defender.OnAccessProtectionEnabled){"Red"}else{"Green"})
    }
    catch {
        Write-Host "  [-] Cannot access Windows Defender status" -ForegroundColor Red
    }
    
    # AppLocker
    Write-Host "`n[*] Checking AppLocker..." -ForegroundColor Green
    try {
        $applocker = Get-AppLockerPolicy -Effective -ErrorAction Stop
        if ($applocker) {
            Write-Host "  [+] AppLocker is configured" -ForegroundColor Red
            $rules = $applocker.RuleCollections
            foreach ($collection in $rules) {
                $denyRules = $collection | Where-Object {$_.Action -eq "Deny"}
                if ($denyRules) {
                    Write-Host "      Blocked: $($denyRules.Name -join ', ')" -ForegroundColor Red
                }
            }
        }
    }
    catch {
        Write-Host "  [+] AppLocker not configured" -ForegroundColor Green
    }
    
    # PowerShell Language Mode
    Write-Host "`n[*] Checking PowerShell Language Mode..." -ForegroundColor Green
    $langMode = $ExecutionContext.SessionState.LanguageMode
    Write-Host "  Language Mode: $langMode" -ForegroundColor $(if($langMode -eq "FullLanguage"){"Green"}else{"Red"})
    
    # LAPS
    Write-Host "`n[*] Checking LAPS..." -ForegroundColor Green
    try {
        if (Get-Command Find-LAPSDelegatedGroups -ErrorAction SilentlyContinue) {
            $lapsGroups = Find-LAPSDelegatedGroups
            if ($lapsGroups) {
                Write-Host "  [+] LAPS is deployed" -ForegroundColor Yellow
                Write-Host "      Delegated groups found: $($lapsGroups.Count)" -ForegroundColor White
            }
        } else {
            Write-Host "  [!] LAPSToolkit not available for detailed enumeration" -ForegroundColor Yellow
        }
    }
    catch {
        Write-Host "  [-] LAPS enumeration failed" -ForegroundColor Red
    }
    
    # Additional checks
    Write-Host "`n[*] Additional Security Checks..." -ForegroundColor Green
    
    # Check UAC
    $uac = Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "EnableLUA" -ErrorAction SilentlyContinue
    Write-Host "  UAC Enabled: $($uac.EnableLUA -eq 1)" -ForegroundColor $(if($uac.EnableLUA -eq 1){"Red"}else{"Green"})
    
    # Check Windows Firewall
    try {
        $firewall = Get-NetFirewallProfile -ErrorAction Stop
        $enabled = $firewall | Where-Object {$_.Enabled -eq $true}
        Write-Host "  Windows Firewall Profiles Enabled: $($enabled.Count)/3" -ForegroundColor $(if($enabled.Count -gt 0){"Red"}else{"Green"})
    }
    catch {
        Write-Host "  Windows Firewall: Cannot determine status" -ForegroundColor Yellow
    }
    
    Write-Host "`n=== ASSESSMENT COMPLETE ===`n" -ForegroundColor Cyan
}

# Execute the assessment
Invoke-SecurityControlsEnum
```

---

## 🎯 Key Attack Implications

### Security Control Impact Matrix

| **Control** | **High Impact** | **Medium Impact** | **Low Impact** |
|-------------|-----------------|-------------------|----------------|
| **Windows Defender** | Real-time scanning active | Behavior monitoring enabled | On-access protection disabled |
| **AppLocker** | PowerShell/cmd blocked | Script execution restricted | Default rules only |
| **Constrained Language** | NoLanguage/Restricted | ConstrainedLanguage | FullLanguage |
| **LAPS** | Fully deployed | Partial deployment | Not deployed |

### Adaptation Strategies

#### High Security Environment
```powershell
# When multiple controls are active:
- Use living-off-the-land techniques
- Leverage built-in Windows tools
- Focus on abuse of legitimate functionality
- Employ memory-only payloads
- Use signed binaries and DLL hijacking
```

#### Medium Security Environment
```powershell
# When some controls are present:
- Test specific bypass techniques
- Use alternative execution methods
- Leverage trusted directories/binaries
- Employ obfuscation techniques
```

#### Low Security Environment
```powershell
# When few controls are active:
- Standard PowerShell tools available
- Direct tool execution possible
- Minimal evasion required
- Focus on speed and efficiency
```

---

## ⚡ Quick Reference Commands

### Rapid Assessment
```powershell
# One-liner security assessment
Write-Host "Defender: $((Get-MpComputerStatus).RealTimeProtectionEnabled) | Language: $($ExecutionContext.SessionState.LanguageMode) | AppLocker: $(if(Get-AppLockerPolicy -Effective -ErrorAction SilentlyContinue){'Enabled'}else{'Disabled'})"

# Test common restrictions
Test-Path "C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -ErrorAction SilentlyContinue
$ExecutionContext.SessionState.LanguageMode
(Get-MpComputerStatus).RealTimeProtectionEnabled
```

### Bypass Testing
```powershell
# PowerShell alternative locations
%SystemRoot%\SysWOW64\WindowsPowerShell\v1.0\powershell.exe
%SystemRoot%\system32\WindowsPowerShell\v1.0\PowerShell_ISE.exe

# Test COM access in Constrained Language
try { New-Object -ComObject Excel.Application } catch { "COM Blocked" }

# Test .NET reflection
try { [System.IO.File]::ReadAllText("C:\Windows\System32\drivers\etc\hosts") } catch { ".NET Restricted" }
```

---

## 🔑 Key Takeaways

### Essential Enumeration Points
- **Always check security controls** before deploying tools or techniques.
- **Understand the defensive landscape** to plan effective attack paths.
- **Look for inconsistencies** in security policy implementation.
- **Test bypass techniques** systematically when restrictions are found.

### Critical Considerations
- **Not all systems are equal** - security controls may vary by host type.
- **Legacy systems** often have fewer protections than modern workstations.
- **Administrative workstations** typically have stronger controls.
- **Server systems** may have different security postures than endpoints.

### Strategic Planning
1. **Enumerate all security controls** on initial access.
2. **Identify gaps and inconsistencies** in defensive coverage.
3. **Adapt tool selection** based on control presence.
4. **Plan alternative techniques** for restricted environments.
5. **Document findings** for reporting and future reference.

---

*Understanding security controls is essential for effective Active Directory enumeration - know your restrictions before you engage, and always have a plan B when controls block your primary approach.*
```