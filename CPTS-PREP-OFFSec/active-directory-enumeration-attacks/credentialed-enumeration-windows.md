### 🎯 HTB Academy Lab Solutions

#### 🔍 **Question 1: "Using Bloodhound, determine how many Kerberoastable accounts exist within the INLANEFREIGHT domain. (Submit the number as the answer)"**

**Solution Process:**
```cypher
# Method 1: BloodHound Raw Query
MATCH (u:User) WHERE u.hasspn=true RETURN count(u)

# Method 2: Pre-built Query Analysis
# Go to Analysis tab -> "Find All Kerberoastable Users"
# Count the returned nodes

# Method 3: PowerView verification
Get-DomainUser -SPN | Measure-Object | Select-Object Count

# Method 4: ActiveDirectory module verification
Get-ADUser -Filter {ServicePrincipalName -ne "$null"} | Measure-Object | Select-Object Count
```

**Expected Answer Format:** `[number]` (e.g., `13`)

#### ⚡ **Question 2: "What PowerView function allows us to test if a user has administrative access to a local or remote host?"**

**Solution:**
```powershell
# The function is: Test-AdminAccess
Test-AdminAccess -ComputerName HOSTNAME

# Alternative verification:
Get-Help Test-AdminAccess
```

**Expected Answer:** `Test-AdminAccess`

#### 📁 **Question 7: "Run Snaffler and hunt for a readable web config file. What is the name of the user in the connection string within the file?"**

**Solution Process:**
```cmd
# Step 1: Run Snaffler to find web.config files
.\Snaffler.exe -d INLANEFREIGHT.LOCAL -s -v data | findstr -i "web.config"

# Example output might show:
# [File] {Red}<KeepExtExactRed|R|^\.config$|1024B|...>(\\HOST\Share\path\web.config) .config

# Step 2: Access the file and examine connection strings
type "\\HOSTNAME\Share\path\web.config"

# Look for connection string patterns like:
# <connectionStrings>
#   <add name="DefaultConnection" connectionString="Server=...;User ID=USERNAME;Password=..." />
# </connectionStrings>

# Step 3: Extract the username from the connection string
```

**Expected Answer Format:** `[username]` (e.g., `sqlservice`)

#### 🔐 **Question 8: "What is the password for the database user?"**

**Solution Process:**
```cmd
# Continue from Question 7 - examine the same web.config file
# Look for the connection string:
# connectionString="Server=server;User ID=username;Password=PASSWORD_HERE;"

# Extract the password value from the connection string
```

**Expected Answer Format:** `[password]` (e.g., `MyV3ryStr0ngP@ssw0rd!`)

---

## 🔧 Advanced Enumeration Techniques

### 🎯 **Comprehensive User Analysis**
```powershell
# Find high-value user accounts
Get-DomainUser -Properties admincount,serviceprincipalname,memberof | Where-Object {$_.admincount -eq 1 -or $_.serviceprincipalname -ne $null}

# Analyze password policies and account settings
Get-DomainUser -Properties pwdlastset,lastlogontimestamp,useraccountcontrol | Where-Object {$_.useraccountcontrol -match "DONT_EXPIRE_PASSWORD"}

# Find users with constrained delegation
Get-DomainUser -TrustedToAuth -Properties trustedtodelegated,serviceprincipalname
```

### 🖥️ **Computer and Service Analysis**
```powershell
# Find computers with specific services
Get-DomainComputer -Properties operatingsystem,serviceprincipalname | Where-Object {$_.serviceprincipalname -match "MSSQL|HTTP|CIFS"}

# Identify file servers and shares
Get-DomainFileServer
Get-DomainDFSShare

# Find computers with sessions from high-value users
Find-DomainUserLocation -UserGroupIdentity "Domain Admins"
```

### 🔐 **Permission and ACL Analysis**
```powershell
# Find interesting ACLs
Find-InterestingDomainAcl -ResolveGUIDs

# Find modifiable GPOs
Get-DomainGPO | Where-Object {$_.gpcfilesyspath -like "*SYSVOL*"}

# Analyze dangerous privileges
Get-DomainUser -AdminCount | Get-DomainObjectAcl -ResolveGUIDs | Where-Object {$_.ActiveDirectoryRights -match "GenericAll|WriteDacl|WriteOwner"}
```

---

## ⚡ Quick Reference Commands

### 🔧 **Essential One-Liners**
```powershell
# Quick Kerberoastable account count
(Get-ADUser -Filter {ServicePrincipalName -ne "$null"}).Count

# Find Domain Admins with PowerView
Get-DomainGroupMember -Identity "Domain Admins" | Select-Object MemberName

# Quick admin access test
Test-AdminAccess -ComputerName (Get-Content hosts.txt)

# Fast SPN enumeration
Get-DomainUser -SPN | Select-Object samaccountname,serviceprincipalname

# Trust relationship summary
Get-DomainTrust | Select-Object SourceName,TargetName,TrustDirection,TrustType
```

### 🔍 **Data Analysis and Correlation**
```powershell
# Cross-reference users and groups
$users = Get-DomainUser -Properties memberof
$groups = Get-DomainGroup
$users | ForEach-Object { 
    $_.memberof | ForEach-Object { 
        if($_ -match "Domain Admins|Enterprise Admins|Backup Operators") { 
            Write-Host "High-value group membership: $($_.samaccountname) -> $_" 
        } 
    } 
}

# Correlate sessions with admin rights
$admins = Get-DomainGroupMember -Identity "Domain Admins"
$sessions = Get-NetSession
$admins | ForEach-Object { 
    $sessions | Where-Object {$_.UserName -eq $_.MemberName} 
}
```

---

## 🔑 Key Takeaways

### ✅ **Windows Enumeration Advantages**
- **Native Tool Integration**: Access to ActiveDirectory PowerShell module and built-in cmdlets
- **Stealth Operations**: Blend in with legitimate administrative activities
- **Comprehensive Analysis**: Deep attribute and relationship enumeration
- **Visual Intelligence**: BloodHound provides unmatched attack path visualization

### 🎯 **Strategic Priorities**
1. **Kerberoastable Accounts**: Identify service accounts with SPNs for credential extraction
2. **Administrative Rights**: Map local admin access across domain systems
3. **Sensitive File Discovery**: Use Snaffler to find configuration files and credentials
4. **Attack Path Analysis**: Leverage BloodHound for relationship mapping and privilege escalation paths
5. **Trust Relationships**: Understand cross-domain attack opportunities

### ⚠️ **Operational Considerations**
- **Tool Placement**: Document all tools transferred to domain systems
- **Artifact Cleanup**: Remove tools and logs at engagement conclusion
- **Stealth vs Speed**: Balance comprehensive enumeration with detection avoidance
- **Data Correlation**: Cross-reference findings from multiple tools for accuracy

### 🚀 **Next Steps After Enumeration**
- **Kerberoasting**: Extract and crack service account credentials
- **ASREPRoasting**: Target accounts without Kerberos pre-authentication
- **Privilege Escalation**: Exploit identified admin rights and permissions
- **Lateral Movement**: Use discovered credentials and access rights for network traversal

---

*Windows-based credentialed enumeration provides the deepest insight into Active Directory environments - leveraging native tools and comprehensive frameworks to map the entire domain landscape and identify critical attack paths.*