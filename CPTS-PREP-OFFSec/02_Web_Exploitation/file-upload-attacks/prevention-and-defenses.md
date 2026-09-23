```markdown
---
tags:
  - cpts
  - penetration-testing
  - file-upload-vulnerabilities
date: "2023-10-05"
status: complete
difficulty: intermediate
---

# Preventing File Upload Vulnerabilities

> **🎯 Objective:** Understand and implement security measures to prevent file upload vulnerabilities.

## Overview

This module covers methods of exploiting different file upload vulnerabilities, focusing on reporting action points for rectifying identified issues. It discusses secure coding practices and recommended actions against various types of file upload vulnerabilities.

---

## Extension Validation

### Dual Validation Approach
**The Problem:** File extensions play a crucial role in determining how files are executed by web servers and applications.
**The Solution:** Use both whitelist and blacklist approaches to ensure comprehensive protection.

#### Secure Implementation Example (PHP)
```php
$fileName = basename($_FILES["uploadFile"]["name"]);

// Blacklist test
if (preg_match('/^.*\.ph(p|ps|ar|tml)/', $fileName)) {
    echo "Only images are allowed";
    die();
}

// Whitelist test
if (!preg_match('/^.*\.(jpg|jpeg|png|gif)$/', $fileName)) {
    echo "Only images are allowed";
    die();
}
```

**Key Differences:**
- **Blacklist:** Checks if the extension exists anywhere within the file name.
- **Whitelist:** Checks if the file name ends with an allowed extension.

### Frontend + Backend Validation
Apply both front-end and back-end validation to reduce chances of users uploading unintended files and prevent false alerts.

---

## Content Validation

**Critical Principle:** Validate both file extension and content to prevent bypass attacks. Ensure that the file's actual content matches its declared type.

#### Comprehensive Validation Example (PHP)
```php
$fileName = basename($_FILES["uploadFile"]["name"]);
$contentType = $_FILES['uploadFile']['type'];
$MIMEtype = mime_content_type($_FILES['uploadFile']['tmp_name']);

// Whitelist test
if (!preg_match('/^.*\.png$/', $fileName)) {
    echo "Only PNG images are allowed";
    die();
}

// Content test
foreach (array($contentType, $MIMEtype) as $type) {
    if (!in_array($type, array('image/png'))) {
        echo "Only PNG images are allowed";
        die();
    }
}
```

### Validation Layers
1. **File Extension:** Basic filename validation.
2. **HTTP Content-Type Header:** Client-provided content type.
3. **File Signature/Magic Bytes:** Actual file content analysis.
4. **Cross-Validation:** Ensure all three match expected file type.

---

## Upload Disclosure Prevention

**Security Principle:** Avoid disclosing the uploads directory or providing direct access to uploaded files.

#### Secure Download Implementation (PHP)
```php
function secureDownload($fileId, $userId) {
    if (!isAuthorized($userId, $fileId)) {
        http_response_code(403);
        die("Access denied");
    }
    
    $fileInfo = getFileInfo($fileId);
    if (!$fileInfo) {
        http_response_code(404);
        die("File not found");
    }
    
    $filePath = validatePath($fileInfo['stored_name']);
    if (!$filePath || !file_exists($filePath)) {
        http_response_code(404);
        die("File not found");
    }
    
    header('Content-Disposition: attachment; filename="' . $fileInfo['original_name'] . '"');
    header('Content-Type: ' . $fileInfo['mime_type']);
    header('X-Content-Type-Options: nosniff');
    
    readfile($filePath);
}
```

### Security Headers
1. **Content-Disposition:** Instructs browser to download rather than render inline.
2. **Content-Type:** Specifies correct MIME type.
3. **X-Content-Type-Options:** Prevents browser MIME-type sniffing.

---

## Further Security Measures

**Defense-in-Depth:** Additional hardening techniques for comprehensive protection.

### System Function Restrictions
Disable dangerous functions in PHP configuration:
```ini
disable_functions = exec,shell_exec,system,passthru,popen,proc_open,file_get_contents,file_put_contents,fwrite,include,require
```

### Error Handling Security
Secure error management to prevent information disclosure:
```php
if (!move_uploaded_file($tmpName, $destination)) {
    error_log("File upload failed: $tmpName -> $destination");
    die("File upload failed. Please try again.");
}
```

### Web Server Configuration
Restrict PHP execution in uploads directory (Apache):
```apache
<Directory "/var/www/uploads">
    php_flag engine off
    AddType text/plain .php .php3 .phtml .pht
    RemoveHandler .php .phtml .php3 .php4 .php5
</Directory>
```

### Container and Infrastructure Security
Isolate uploads from main application using Docker/containers, network segmentation, and chroot jails.

---

## Additional Security Checklist

**File Processing Security**
- **File Size Limits:** Set reasonable limits.
- **Malware Scanning:** Use ClamAV for integration.
- **Library Updates:** Keep all file processing libraries updated.

### Web Application Firewall (WAF)
Implement WAF rules to protect against SQL injection, XSS, and directory traversal:
```apache
SecRule FILES "@detectSQLi" "id:1001,phase:2,block,msg:'SQL Injection in file'"
```

### Content Sanitization
- **Image Reprocessing:** Strip metadata.
- **Document Sanitization:** Convert documents to safe formats.

### Monitoring and Logging
Log security events for monitoring:
```php
function logSecurityEvent($event, $details) {
    error_log(json_encode([
        'timestamp' => date('Y-m-d H:i:s'),
        'ip' => $_SERVER['REMOTE_ADDR'],
        'user_agent' => $_SERVER['HTTP_USER_AGENT'],
        'event' => $event,
        'details' => $details
    ]), 3, '/var/log/security.log');
}
```

### Rate Limiting
Implement upload rate limiting using Redis:
```php
function checkUploadRate($userId) {
    $redis = new Redis();
    $redis->connect('127.0.0.1', 6379);
    
    $key = "upload_rate:$userId";
    $current = $redis->get($key) ?: 0;
    
    if ($current >= 10) {
        return false;
    }
    
    $redis->incr($key);
    $redis->expire($key, 3600);
    
    return true;
}
```

---

## Penetration Testing Checklist

### Security Assessment Points
- **Extension Validation:** Whitelist and blacklist implementation.
- **Content Validation:** MIME type checking and file signature verification.
- **Access Control:** Hide upload directories and use controlled access mechanisms.
- **System Hardening:** Disable dangerous functions, sanitize error messages, enforce file size limits.
- **Infrastructure Security:** WAF protection, antivirus scanning, proper permissions.

### Recommended Mitigations
1. Implement dual validation (whitelist + blacklist).
2. Add content validation alongside extension checks.
3. Hide upload directories and use controlled access.
4. Disable dangerous system functions.
5. Implement comprehensive logging and monitoring.
6. Add file size and rate limiting.
7. Deploy WAF protection as secondary defense.
8. Regular security updates for all libraries.
9. Malware scanning for all uploads.
10. Proper error handling without information disclosure.

---

## 🗺️ Exam Mental Model

```text
File Upload Security:
- Extension Validation (Whitelist + Blacklist)
- Content Validation (MIME Type, File Signature)
- Access Control (Hidden Directories, Controlled Downloads)
- System Hardening (Disable Functions, Error Handling)
- Infrastructure Security (WAF, Antivirus, Permissions)
```

> [!SUCCESS] Rule of Thumb
> Always validate both file extension and content to prevent bypass attacks.

---

## 🛡️ Defensive Perspective

| Attack | Detection | Mitigation |
|---|---|---|
| File Upload Vulnerability | Log suspicious file uploads | Implement dual validation, access control, WAF protection |

---

## 📚 Key Takeaways

> [!ABSTRACT] Must Remember
> 1. Use both whitelist and blacklist approaches for extension validation.
> 2. Validate content type and file signature to prevent bypass attacks.
> 3. Hide upload directories and use controlled download mechanisms.

---

## 🔗 Related Topics

- [[File Integrity Monitoring]]
- [[Web Application Security]]
- [[Error Handling Best Practices]]

---

## 🧪 Practice

- [ ] HTB Room: FileUpload
- [ ] CTF Challenge: Secure Uploads
```