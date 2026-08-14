```markdown
---
tags:
  - cpts
  - penetration-testing
  - living-off-the-land
date: "2023-10-05"
---

# Living Off the Land

## Overview
Living off the land (LotL) is a technique used in penetration testing and ethical hacking to perform tasks using only native tools available on Windows systems. This approach minimizes detection by security controls, as these commands blend with normal administrative activities.

## System Information Gathering
### Commands
- `systeminfo`: Provides detailed system information.
- `hostname`, `%USERDOMAIN%`, `%LOGONSERVER%`: Basic host and domain details.
- `ipconfig /all`: Network configuration including IP addresses, subnets, gateways, and DNS servers.

### Example Usage
```cmd
@echo off
echo === Basic Host Information ===
hostname
echo %USERDOMAIN%
echo %LOGONSERVER%

echo === Network Configuration ===
ipconfig /all | findstr /i "IP Address\|Subnet\|Gateway\|DNS"
```

## Security Configuration Assessment
### Commands
- `sc query windefend`: Windows Defender configuration.
- `Get-MpComputerStatus`: PowerShell command to retrieve Defender status.

### Example Usage
```powershell
# Method 1: PowerShell Get-MpComputerStatus
Get-MpComputerStatus | Select-Object AMProductVersion

# Method 2: WMI Query
wmic /namespace:\\root\Microsoft\Windows\Defender path MSFT_MpComputerStatus get AMProductVersion
```

## Active Sessions and Network Topology
### Commands
- `qwinsta`: Lists active sessions.
- `arp -a`: Displays known hosts on the network.
- `route print`: Shows routing table.

### Example Usage
```cmd
@echo off
echo === Active Sessions ===
qwinsta

echo === ARP Table ===
arp -a

echo === Network Topology ===
route print
```

## Domain Structure Enumeration
### Commands
- `net group /domain`: Lists all domain groups.
- `dsquery user`: Enumerates users in the domain.
- `dsquery computer`: Enumerates computers in the domain.

### Example Usage
```cmd
# List of domain groups
net group /domain

# Specific organizational unit
dsquery user "OU=Finance,OU=Employees,OU=Corp,DC=INLANEFREIGHT,DC=LOCAL"
```

## WMI and LDAP Queries
### Commands
- `wmic ntdomain list /format:list`: Lists domain information.
- `dsquery * -filter "(userAccountControl:1.2.840.113556.1.4.803:=2)"`: Finds disabled accounts.

### Example Usage
```cmd
# WMI query for domain controllers
wmic /node:"TARGET_HOST" /user:"DOMAIN\USER" /password:"PASSWORD" computersystem get Name,Domain

# LDAP filter for disabled users with administrative privileges
dsquery * -filter "(&(objectCategory=person)(objectClass=user)(userAccountControl:1.2.840.113556.1.4.803:=2)(adminCount=1))" -attr sAMAccountName description
```

## Rapid Enumeration Script
```cmd
@echo off
echo === Basic Host Information ===
hostname
echo %USERDOMAIN%
echo %LOGONSERVER%

echo === Network Configuration ===
ipconfig /all | findstr /i "IP Address\|Subnet\|Gateway\|DNS"

echo === Domain Groups ===
net group /domain

echo === Local Administrators ===
net localgroup administrators

echo === Security Configuration ===
sc query windefend

echo === Active Sessions ===
qwinsta

echo === ARP Table ===
arp -a

echo === Domain Controllers ===
dsquery * -filter "(userAccountControl:1.2.840.113556.1.4.803:=8192)" -attr sAMAccountName
```

## Key Takeaways
### Advantages of Native Tools
- **No File Transfer**: Eliminates the need to upload files.
- **Reduced Detection**: Lower probability of triggering security controls.
- **Legitimate Activity**: Commands blend with normal administrative tasks.
- **Universal Availability**: Available on all Windows domain systems.

### Strategic Enumeration Priorities
1. **System Context**: Understand host role and privilege level.
2. **Security Posture**: Assess defensive capabilities and monitoring.
3. **Network Topology**: Map accessible systems and network segments.
4. **Domain Structure**: Identify users, groups, and trust relationships.
5. **Attack Vectors**: Locate privilege escalation and lateral movement opportunities.

### Operational Security Considerations
- **PowerShell Logging**: Script Block Logging captures command history.
- **Event Generation**: Net commands and WMI queries create Event Log entries.
- **Behavioral Analysis**: Unusual command patterns may trigger EDR alerts.
- **Version Downgrade**: PowerShell v2.0 bypasses modern logging capabilities.
- **Alternative Syntax**: Use `net1` instead of `net` to avoid string detection.

### Escalation Pathways
After native enumeration, typical next steps include:
- **Credential Harvesting**: Memory dumps, registry extraction, file hunting.
- **Privilege Escalation**: Service misconfigurations, scheduled tasks, permissions.
- **Lateral Movement**: PSRemoting, WMI execution, service account abuse.
- **Persistence**: Registry modifications, service creation, scheduled tasks.

---

Living off the land demonstrates that comprehensive Active Directory enumeration is possible using only native Windows tools - proving that security through obscurity is insufficient and that proper access controls and monitoring are essential for domain protection.
```