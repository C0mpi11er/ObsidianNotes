```markdown
---
tags:
  - cpts
  - penetration-testing
  - tomcat-discovery-enumeration
date: "2023-10-15"
status: complete
difficulty: intermediate
---

# Tomcat Discovery & Enumeration

> **🎯 Objective:** Master the identification, enumeration, and intelligence gathering techniques for Apache Tomcat servlet containers to uncover Java-based application attack surfaces and administrative interfaces in enterprise environments.

## Overview

Apache Tomcat represents a critical attack surface in enterprise environments, serving as the open-source servlet container for Java applications including Spring Framework, Gradle builds, and custom enterprise applications. With over 220,000 live websites and 904,000+ historical deployments, Tomcat often provides high-value targets for internal network penetration and external footholds into corporate infrastructure.

**Key Concepts:**
- Apache Tomcat
- Java-based application attack surfaces
- Administrative interfaces

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Basic server header analysis
curl -I http://target.com:8080/

# Example output revealing Tomcat:
HTTP/1.1 200 OK
Server: Apache-Coyote/1.1
Content-Type: text/html;charset=UTF-8
Date: Mon, 11 Aug 2024 10:00:00 GMT

# Alternative header patterns:
Server: Apache Tomcat/9.0.30
Server: Apache Tomcat
Server: Apache/2.4.41 (Ubuntu) # (reverse proxy - check further)
```

### Service-Specific Enumeration
```bash
default_apps=(
    "/docs"
    "/manager" 
    "/host-manager"
    "/examples"
    "/ROOT"
)

for app in "${default_apps[@]}"; do
    response=$(curl -s -o /dev/null -w "%{http_code}" "http://target.com:8080$app")
    echo "$app: HTTP $response"
done
```

### High-Value Targets to Search For

| File/Artifact | Why It Matters |
|---|---|
| `creds.txt` / `credentials.xml` | Plaintext credentials |
| `backup.zip` / `*.bak` / `*.old` | Forgotten sensitive data |
| `tomcat-users.xml` | User and role configurations |

---

## Configuration File Analysis

### tomcat-users.xml Reconnaissance
```bash
# If accessible via LFI or directory traversal:
curl -s http://target.com:8080/../../conf/tomcat-users.xml

# Common role permissions breakdown:
# manager-gui    - Full HTML interface access + status pages
# manager-script - HTTP API access + status pages (automation)
# manager-jmx    - JMX proxy access + status pages (monitoring)
# manager-status - Status pages only (limited access)
# admin-gui      - Host manager access (virtual host management)

# Parse users and roles from tomcat-users.xml:
curl -s http://target.com:8080/conf/tomcat-users.xml | \
  grep -oP 'username="[^"]*"' | cut -d'"' -f2

curl -s http://target.com:8080/conf/tomcat-users.xml | \
  grep -oP 'roles="[^"]*"' | cut -d'"' -f2
```

### Security Constraint Analysis
```bash
# Analyze web.xml for security configurations:
curl -s http://target.com:8080/WEB-INF/web.xml | grep -A 10 -B 5 "security-constraint"

# Look for authentication methods:
curl -s http://target.com:8080/WEB-INF/web.xml | grep -A 5 "auth-method"
```

### server.xml Analysis
```bash
# Analyze server configuration if accessible:
curl -s http://target.com:8080/../../conf/server.xml | grep -i connector

# Common connector configurations:
# HTTP Connector (8080, 8443)
# AJP Connector (8009) - Apache integration
# HTTPS Connector (8443) - SSL/TLS

# Extract listening ports:
curl -s http://target.com:8080/conf/server.xml | \
  grep -oP 'port="[^"]*"' | cut -d'"' -f2 | sort -u
```

---

## HTB Academy Lab Solutions

### Lab 1: Tomcat Version Detection
**Question:** "What version of Tomcat is running on the application located at http://web01.inlanefreight.local:8180?"

#### Step 1: Environment Setup
```bash
# Add VHost entry to /etc/hosts
echo "10.129.201.58 web01.inlanefreight.local" >> /etc/hosts

# Verify connectivity
curl -I http://web01.inlanefreight.local:8180/
```

#### Step 2: Version Detection Methods
```bash
# Method 1: Error page analysis (most reliable)
curl -s http://web01.inlanefreight.local:8180/invalid | grep -i tomcat

# Method 2: Documentation page analysis
curl -s http://web01.inlanefreight.local:8180/docs/ | grep -i tomcat

# Method 3: Server header analysis  
curl -I http://web01.inlanefreight.local:8180/ | grep -i server

# Method 4: Examples application
curl -s http://web01.inlanefreight.local:8180/examples/ | grep -i version
```

#### Step 3: Expected Answer Extraction
```bash
# Version format expected: X.X.X (e.g., 10.0.10)
# Primary method - error page:
curl -s http://web01.inlanefreight.local:8180/invalid | \
  grep -oP 'Apache Tomcat/\K[0-9.]+'

# Alternative - docs page:
curl -s http://web01.inlanefreight.local:8180/docs/ | \
  grep -oP 'Apache Tomcat [0-9.]+ \(\K[0-9.]+'

# HTB Answer: 10.0.10
```

### Lab 2: Admin User Role Analysis  
**Question:** "What role does the admin user have in the configuration example?"

#### Step 1: Configuration File Analysis
```bash
<role rolename="manager-gui" />
<user username="tomcat" password="tomcat" roles="manager-gui" />

<role rolename="admin-gui" />
<user username="admin" password="admin" roles="manager-gui,admin-gui" />
```

#### Step 2: Role Analysis
```bash
# Admin user roles breakdown:
# username="admin" has roles="manager-gui,admin-gui"

# Specific question asks for "the role" (singular)
# Primary/distinctive role for admin user: admin-gui

# HTB Answer: admin-gui
```

---

## Intelligence Gathering Workflow

### Systematic Tomcat Assessment

#### Phase 1: Discovery & Fingerprinting
- [ ] **Service Detection** - Port scanning and service identification
- [ ] **Version Fingerprinting** - Error pages, documentation, headers
- [ ] **Application Discovery** - Default apps, custom deployments
- [ ] **Directory Enumeration** - Hidden paths and administrative interfaces

#### Phase 2: Administrative Interface Assessment
- [ ] **Manager Application Access** - /manager, /host-manager testing
- [ ] **Default Credential Testing** - Common username/password combinations
- [ ] **Authentication Mechanism Analysis** - HTTP Basic, Form-based, LDAP
- [ ] **Role and Permission Mapping** - User capabilities and access levels

#### Phase 3: Application Analysis
- [ ] **WAR File Discovery** - Deployed applications identification
- [ ] **JSP Enumeration** - Server-side page discovery
- [ ] **Configuration File Access** - web.xml, tomcat-users.xml analysis
- [ ] **Framework Identification** - Spring, Struts, custom applications

#### Phase 4: Vulnerability Research
- [ ] **Version-Specific CVEs** - Known vulnerability research
- [ ] **Configuration Weaknesses** - Security misconfigurations
- [ ] **Application Vulnerabilities** - Custom code analysis
- [ ] **Privilege Escalation Vectors** - Manager interface abuse

---

## Enterprise Deployment Patterns

### Internal Network Reconnaissance

#### Multi-Instance Discovery
```bash
# Tomcat commonly runs on multiple ports in enterprise environments:
common_ports=(8080 8443 8009 8180 8280 8380 8480 8580 8680 8780 8880 8980)

for port in "${common_ports[@]}"; do
    echo "Testing port $port:"
    curl -I "http://target.com:$port/" 2>/dev/null | head -n 1
done

# AJP connector detection (port 8009):
nmap -sV -p 8009 target.com
```

#### Load Balancer Detection
```bash
# Identify load-balanced Tomcat instances:
curl -I http://target.com:8080/ | grep -i "x-forwarded\|load-balancer\|cluster"

# Session affinity testing:
curl -c cookies.txt http://target.com:8080/
curl -b cookies.txt http://target.com:8080/ | grep -i jsessionid
```

### Development vs Production Discrimination

#### Environment Identification
```bash
dev_indicators=(
    "dev"
    "test"
    "staging"  
    "uat"
    "debug"
    "localhost"
)

for indicator in "${dev_indicators[@]}"; do
    curl -s http://target.com:8080/ | grep -i "$indicator" && \
      echo "Development indicator found: $indicator"
done

# Check for debug/development features:
curl -s http://target.com:8080/examples/ | grep -i "example\|test\|debug"
```

---

## Security Assessment Priorities

### High-Value Target Identification

#### EyeWitness Integration
```bash
# Tomcat typically appears first in EyeWitness "High Value Targets"
# Automated screenshot and service identification:
eyewitness --web -f tomcat_targets.txt

# Generate target list for EyeWitness:
cat > tomcat_targets.txt << 'EOF'
http://target1.com:8080
http://target2.com:8180
https://target3.com:8443
EOF
```

#### Risk Prioritization
```bash
# High-risk Tomcat configurations:
1. Default credentials (tomcat:tomcat, admin:admin)
2. Exposed manager applications (/manager, /host-manager)
3. Directory listing enabled on /webapps
4. Outdated versions with known CVEs
5. Development features in production
6. Weak authentication mechanisms
7. Excessive user privileges (admin-gui roles)
```

---

## Next Steps

After Tomcat enumeration, proceed to:
1. **[Tomcat Attacks & Exploitation](tomcat-attacks.md)** - WAR file uploads and manager abuse
2. **[Java Application Security](java-application-security.md)** - Servlet and JSP vulnerabilities
3. **[Jenkins Discovery](jenkins-discovery.md)** - CI/CD infrastructure enumeration

**💡 Key Takeaway:** Tomcat enumeration focuses on administrative interface discovery, version identification, and configuration analysis. Enterprise environments frequently contain multiple Tomcat instances with weak default credentials, making systematic enumeration crucial for identifying high-value attack vectors and internal network footholds.
```