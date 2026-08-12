```markdown
---
tags:
  - cpts
  - penetration-testing
  - drupal-discovery-enumeration
date: "2023-10-18"
status: complete
difficulty: intermediate
---

# Drupal Discovery & Enumeration

> **🎯 Objective:** Master the identification, enumeration, and intelligence gathering techniques for Drupal installations to complete comprehensive CMS security assessment capabilities across the three major content management platforms.

## Overview

Drupal, launched in 2001, represents the third pillar of the CMS Trinity alongside WordPress and Joomla. While holding a smaller market share (2.4% of CMS market), Drupal powers critical infrastructure including 56% of government websites and 38% of enterprise sites. This makes thorough enumeration essential for comprehensive security assessments.

## Initial Discovery

### Confirming Drupal Installation
- **Generator Meta Tag:** `curl -s http://target.com | grep 'generator'`
- **Powered By Footer:** `curl -s http://target.com | grep 'powered by drupal'`
- **Node URLs:** Check `/node/X` paths for content.

### Version Detection
- **CHANGELOG.txt:** `curl -s http://target.com/CHANGELOG.txt | head -n 5`
- **README.txt:** `curl -s http://target.com/README.txt | head -n 10`
- **Meta Tags:** `curl -s http://target.com | grep 'generator'`
- **Assets:** Check for version-specific CSS and JS files.

### Architecture Analysis
- **Directory Structure:** `/sites/all/modules`, `/modules/contrib`
- **Clean URLs vs Query Parameters:** Test both formats.
- **Multi-site Configuration:** Check `/sites/sites.php` or similar.

## Content Analysis

### Node Enumeration
- Sequential content discovery: `drupal-node-discovery.sh target.com 100`
- Type analysis: Extract titles and types from node pages.

### User Interface Discovery
- Registration, password reset, profile access.
- URL Structure Analysis: Clean URLs vs query parameters.

## Module & Theme Discovery

### Active Module Enumeration
- Core modules: `curl -s http://target.com/modules/ | grep 'href'`
- Contributed modules: `/sites/all/modules`

### Theme Discovery
- Active themes: `curl -s http://target.com/themes/ | grep 'href'`
- Available themes.

### Custom Code Detection
- Site-specific modules and modifications.
- Development module check (devel, field_ui).

## Configuration & Security Assessment

### Settings.php Analysis
- Attempt to access settings.php: `curl -s http://target.com/sites/default/settings.php`
- Look for backup/development files.

### Multi-site Configuration
- Additional site discovery via `/sites/sites.php`.

### Update Status Review
- Check for security updates and patch levels.
- Available updates endpoint (if accessible).

### Security Header Analysis
- Analyze Drupal security headers: `curl -I http://target.com`

## Automated Enumeration Tools

### DroopeScan - Advanced Drupal Scanner

#### Installation & Setup
```bash
sudo pip3 install droopescan
droopescan --help
```

#### Basic Drupal Scanning
```bash
droopescan scan drupal -u http://target.com
```

#### Advanced Options
- Enumerate specific components: `--enumerate p`, `--enumerate t`
- Control scan intensity: `--threads 10 --timeout 30`
- Scan multiple targets: `--url-file targets.txt`
- Output to file: `--output json > drupal_scan.json`

### Custom Drupal Enumeration Scripts

#### Comprehensive Module Brute Force
```bash
#!/bin/bash
target="$1"
wordlist="/usr/share/seclists/Discovery/Web-Content/CMS/drupal_modules.txt"

if [ ! -f "$wordlist" ]; then
    echo "[!] Wordlist not found. Creating basic module list..."
    cat > drupal_modules.txt << 'EOF'
admin_menu
backup_migrate
captcha
cck
ctools
date
devel
entity
features
field_group
google_analytics
imageapi
imagefield
imce
jquery_ui
libraries
link
location
menu_block
module_filter
panels
pathauto
recaptcha
rules
token
transliteration
views
webform
wysiwyg
EOF
    wordlist="drupal_modules.txt"
fi

echo "[+] Enumerating Drupal modules on $target"
echo "[+] Using wordlist: $wordlist"

while IFS= read -r module; do
    for path in "/sites/all/modules/$module" "/modules/$module"; do
        response=$(curl -s -o /dev/null -w "%{http_code}" "$target$path/")
        if [ "$response" = "200" ] || [ "$response" = "403" ]; then
            echo "[+] Found module: $module ($path) - HTTP $response"
            
            info_response=$(curl -s "$target$path/${module}.info")
            version=$(echo "$info_response" | grep -oP 'version = "\K[^"]+')
            description=$(echo "$info_response" | grep -oP 'description = "\K[^"]+')
            echo "    Version: $version"
            echo "    Description: $description"
        fi
    done
done < "$wordlist"
```

#### Node Content Discovery Script
```bash
#!/bin/bash
target="$1"
max_nodes="${2:-100}"

echo "[+] Discovering Drupal content nodes on $target"
echo "[+] Testing up to $max_nodes nodes..."

found_nodes=()

for i in $(seq 1 $max_nodes); do
    for url_format in "/node/$i" "/?q=node/$i"; do
        response=$(curl -s -o /dev/null -w "%{http_code}" "$target$url_format")
        if [ "$response" = "200" ]; then
            echo "[+] Node $i: $target$url_format"
            found_nodes+=("$i")
            
            content=$(curl -s "$target$url_format")
            title=$(echo "$content" | grep -oP '<title>\K[^<]+' | head -n 1)
            content_type=$(echo "$content" | grep -oP 'content-type-\K[a-z-]+' | head -n 1)
            
            echo "    Title: $title"
            echo "    Type: $content_type"
            break
        fi
    done
done

echo "[+] Summary: Found ${#found_nodes[@]} accessible nodes"
printf '%s\n' "${found_nodes[@]}"
```

## Version-Specific Vulnerability Research

### Drupal 7 Security Landscape

#### Common Drupal 7 Vulnerabilities
- SQL Injection (Drupalgeddon)
- Remote Code Execution
- Cross-Site Scripting
- Authentication Bypass
- Privilege Escalation

#### Drupalgeddon Vulnerability Series
```bash
# CVE-2014-3704 - Affects: Drupal 7.0 - 7.31
# CVE-2018-7600 - Affects: Drupal 6.x, 7.x, 8.x
# CVE-2018-7602 - Affects: Drupal 7.x, 8.x (partial fix bypass)
```

### Module-Specific Security Research

#### High-Risk Module Categories
```bash
# File upload modules: imagefield, filefield, media, imce
# User input modules: webform, contact, comment, forum
# Development modules: devel, stage_file_proxy, field_ui, views_ui
```

## Intelligence Gathering Workflow

### Comprehensive Enumeration Checklist

#### Phase 1: Initial Discovery
- **Drupal Confirmation:** Generator meta tag, powered by footer, node URLs
- **Version Detection:** CHANGELOG.txt, README.txt, meta tags, assets
- **Architecture Analysis:** Directory structure, clean URLs, multi-site
- **Admin Interface Discovery:** Login page, admin paths accessibility

#### Phase 2: Content Analysis  
- **Node Enumeration:** Sequential content discovery and type analysis
- **User Interface Discovery:** Registration, password reset, profile access
- **Content Type Mapping:** Articles, pages, custom types identification
- **URL Structure Analysis:** Clean URLs vs query parameters

#### Phase 3: Module & Theme Discovery
- **Active Module Enumeration:** Core and contributed modules identification
- **Theme Discovery:** Active and available themes analysis
- **Custom Code Detection:** Site-specific modules and modifications
- **Development Module Check:** Dangerous dev modules exposure

#### Phase 4: Configuration & Security Assessment
- **Configuration File Analysis:** Settings.php accessibility and backups
- **Multi-site Configuration:** Additional site discovery
- **Update Status Review:** Security updates and patch levels
- **Security Header Analysis:** Protection mechanisms evaluation

## Defensive Considerations

### Security Hardening Recommendations

#### Core Security Measures
```bash
1. Remove/rename update.php after updates
2. Disable PHP module in production
3. Remove development modules (devel, field_ui, views_ui)
4. Block access to CHANGELOG.txt and README.txt
5. Implement proper file permissions (644 files, 755 directories)
6. Enable security updates and monitoring
```

#### File System Hardening
```bash
find /var/www/drupal/ -type f -exec chmod 644 {} \;
find /var/www/drupal/ -type d -exec chmod 755 {} \;
chmod 444 /var/www/drupal/sites/default/settings.php

<Files "*.info">
  Order deny,allow
  Deny from all
</Files>
```

### Monitoring and Detection

#### Attack Pattern Recognition
```bash
tail -f /var/log/apache2/access.log | grep -E "(CHANGELOG|node/[0-9]+|admin|settings\.php)"
```

#### Security Monitoring Setup
```bash
find /var/www/drupal/ -name "*.php" -type f -exec md5sum {} \; > drupal_hashes.txt

inotifywait -m -r -e modify /var/www/drupal/sites/default/settings.php
```

## Cross-Module Integration

### Drupal in Multi-CMS Environments

#### CMS Fingerprinting Automation
```bash
#!/bin/bash
target="$1"

echo "[+] CMS Identification for $target"

if curl -s "$target/wp-admin/" | grep -q "WordPress"; then
    echo "[+] WordPress detected"
fi

if curl -s "$target/" | grep -qi "joomla"; then
    echo "[+] Joomla detected"
fi

if curl -s "$target/" | grep -qi "drupal"; then
    echo "[+] Drupal detected"
    version=$(curl -s "$target/CHANGELOG.txt" | grep -m1 "Drupal" 2>/dev/null)
    echo "    Version: $version"
fi
```

#### Integration with Other Modules
- **File Upload Attacks:** Drupal media module vulnerabilities
- **Command Injection:** Drupal module command execution
- **SQL Injection:** Drupalgeddon and database attacks
- **XSS Attacks:** Drupal input filtering bypasses

## Next Steps

After Drupal enumeration, proceed to:
1. **Drupal Attacks & Exploitation** - Drupalgeddon and module vulnerabilities
2. **Servlet Containers** - Java application attacks  
3. **Development Tools** - CI/CD and build system attacks

**💡 Key Takeaway:** Drupal enumeration requires understanding of the node-based content system, version-specific file locations, and module architecture. While less common than WordPress, Drupal installations often power critical enterprise and government infrastructure, making thorough enumeration essential for comprehensive security assessments.
```