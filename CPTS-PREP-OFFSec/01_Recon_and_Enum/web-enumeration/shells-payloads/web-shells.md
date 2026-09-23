---
tags:
  - cpts
  - penetration-testing
  - "Web Shells"
date: "{{DATE}}"
status: complete
difficulty: intermediate

---

# Web Shells

> **🎯 Objective:** Understand the use and deployment of web shells in penetration testing.

---

## 📋 Overview

Web shells are server-side scripts that provide remote access to web servers through web browsers. They serve as a critical component in web application penetration testing, allowing attackers to execute commands, upload files, and maintain persistence on compromised web servers.

### Why Web Shells Matter
- **Browser-based access**: No special client software required.
- **Firewall evasion**: Traffic appears as normal HTTP/HTTPS.
- **Persistent access**: Remains accessible through web interface.
- **Platform agnostic**: Works across different operating systems.
- **Stealth operations**: Blends with legitimate web traffic.

---

## Laudanum Overview

### What is Laudanum?
Laudanum is a collection of pre-built web shells designed for various server-side technologies (ASP, ASPX, PHP, JSP).

#### Key Features
- Multi-platform support.
- Simple deployment.
- Basic functionality: command execution and file operations.

---

## Antak Webshell Overview

### What is Antak?
Antak is an advanced web shell built in ASP.NET and included within the Nishang project. It provides:
- PowerShell integration.
- Advanced UI with PowerShell-themed interface.
- Memory execution capabilities.
- Command encoding for obfuscation.

#### Key Features
- Native Windows support.
- Full administrative command access.
- .NET Framework functionality.
- Secure session handling.

---

## Deployment Guidelines

1. **Reconnaissance First**
   - Identify web server technology.
   - Determine supported file types.
   - Map upload functionality.
   - Test file restrictions.

2. **Shell Customization**
   - Remove identifying signatures.
   - Implement authentication.
   - Customize appearance.
   - Limit functionality as needed.

3. **Access Management**
   - Use HTTPS when possible.
   - Implement session management.
   - Monitor access attempts.
   - Plan for emergency removal.

---

## Security Considerations

1. **Authorization Scope**
   - Only deploy on authorized targets.
   - Follow engagement rules.
   - Document shell locations.
   - Remove after testing completion.

2. **Operational Security**
   - Use encrypted connections.
   - Avoid suspicious commands.
   - Monitor detection systems.
   - Maintain access logs.

3. **Cleanup Procedures**
   - Remove shells after use.
   - Clear access logs if possible.
   - Document artifacts created.
   - Verify complete removal.

---

## Detection and Evasion

### Common Detection Methods
- Signature-based detection: Known web shell signatures in files, suspicious function calls (system, exec, eval).
- Behavioral detection: Unusual command execution patterns, abnormal file access behaviors, suspicious network connections.
- Log analysis: Web server access logs, system command execution logs, file modification timestamps.

### Evasion Techniques
#### Code Obfuscation
```php
<?php
$a = 'system';
$b = $_GET['cmd'];
$a($b);
?>
```

#### Traffic Obfuscation
```php
<?php
$key = 'secretkey';
$cmd = openssl_decrypt($_POST['data'], 'AES-256-CBC', $key);
system($cmd);
?>
```

#### File System Evasion
```bash
# Match timestamps to legitimate files
touch -r /var/www/html/index.php /var/www/html/shell.php
```

---

## Troubleshooting Common Issues

### Upload Problems
- **File Type Restrictions**: Try different extensions.
- **Size Limitations**: Create minimal shells.
- **Content Filtering**: Obfuscate suspicious strings.

### Execution Issues
- **Permission Problems**: Check file permissions and set executable permissions.
- **Path Issues**: Use absolute paths.
- **Environment Variables**: Set PATH if needed.

---

## Legal and Ethical Considerations

### Authorized Testing Only
**Requirements:**
- Written authorization for target systems.
- Clear scope definition.
- Agreed-upon testing methods.
- Incident response procedures.

**Documentation:**
- Record all shell deployments.
- Document access times and activities.
- Maintain evidence chain.
- Prepare removal procedures.

---

## Conclusion

Web shells are powerful tools for maintaining access to web servers and executing remote commands through web interfaces. Both Laudanum and Antak provide comprehensive solutions for different scenarios:

### Key Takeaways
- **Multiple technologies**: Support for various web platforms.
- **Customization required**: Modify signatures and add authentication.
- **Stealth operations**: Blend with legitimate web traffic.
- **Upgrade paths**: Transition to more advanced shell types.
- **Detection awareness**: Understand and evade security controls.
- **Responsible use**: Deploy only on authorized targets.

Success with web shells requires understanding target environments, proper customization, and careful operational security. Regular practice with different web technologies and deployment scenarios will improve proficiency and effectiveness in real-world penetration testing engagements. Both Laudanum and Antak serve as excellent starting points for developing advanced web shell capabilities.

---

## Comparison: Laudanum vs. Antak

| Feature | Laudanum | Antak |
|---------|----------|-------|
| **Technology** | Multiple (ASP, PHP, JSP) | ASP.NET/PowerShell |
| **Interface** | Basic command interface | PowerShell-themed UI |
| **Authentication** | IP-based restrictions | Built-in user/password |
| **Features** | Basic command execution | Advanced (SQL, encoding) |
| **Platform** | Cross-platform | Windows/.NET focused |

---

## Learning Resources

### IPPSEC Video Resources
- **Recommended Learning:**
  - Search engine for penetration testing concepts.
  - Keyword search: "aspx" for related demonstrations.
  - Practical examples: Real-world ASPX shell usage.

- **Specific Recommendations:**
  - Cereal walkthrough: ASPX shell demonstration (1:17:00 - 1:20:00).
  - File upload techniques: Various boxes showing upload methods.
  - ASPX enumeration: Gobuster and directory discovery.

### Hands-on Practice
- Lab Scenarios:
  1. **File upload exploitation**: Practice with various upload filters.
  2. **ASPX shell customization**: Modify and deploy custom shells.
  3. **PowerShell integration**: Leverage advanced PowerShell features.
  4. **Persistence establishment**: Use Antak for persistent access.

---

## Troubleshooting Antak

#### Common Issues
- **Authentication Problems:**
```csharp
// Verify credential configuration
if (Request.Form["userpassword"] == "correctuser" && Request.Form["password"] == "correctpass")
```

- **PowerShell Execution Issues:**
```powershell
# Check PowerShell execution policy
Get-ExecutionPolicy

# Verify .NET Framework version
[System.Environment]::Version
```

- **File Upload Problems:**
Verify file extension acceptance, check file size limitations, verify upload directory permissions.

#### Performance Optimization
**Memory Management:**
```powershell
Remove-Variable -Name * -ErrorAction SilentlyContinue
[System.GC]::Collect()
```
**Connection Stability:**
Implement connection timeouts and error handling for network issues. Use connection pooling for database operations.

---

## Conclusion

Web shells are powerful tools in penetration testing, offering a range of functionalities from basic command execution to advanced features like PowerShell integration and memory-based script execution. Proper deployment, customization, and operational security practices ensure their effective use while adhering to ethical guidelines. Regular practice with different web technologies enhances proficiency in real-world scenarios.

---