```markdown
---
tags:
  - cpts
  - penetration-testing
  - footprinting
date: "2023-10-05"
status: complete
difficulty: intermediate
---

# Footprinting

> **🎯 Objective:** Gather information about the target organization without direct interaction to understand its infrastructure, technologies, and potential attack vectors.

---

## 📋 Overview

Footprinting is a critical phase in penetration testing that involves gathering detailed information about a target's network and systems. This includes identifying subdomains, services, and third-party integrations which can be used as entry points for further exploitation.

**Key Concepts:**
- **Certificate Transparency**: Publicly accessible logs of SSL certificates.
- **DNS Enumeration**: Discovering DNS records to find subdomains and internal infrastructure.
- **Third-Party Services**: Identifying external services integrated with the target organization.

---

## 🔍 Phase 1: Discovery & Enumeration

### Initial Reconnaissance
```bash
# Certificate Transparency Search
curl -s https://crt.sh/?q=example.com | jq .

# DNS enumeration using dig
dig A example.com
dig MX example.com
dig NS example.com
```

### Service-Specific Enumeration
```bash
# Shodan reconnaissance for IP addresses
shodan host 10.129.24.93

# Bulk scan from IP list
for i in $(cat ip-addresses.txt); do shodan host $i; done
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
| Misconfigured DNS settings | Unauthorized access to internal networks | High |
| Open ports and services | Potential exploitation of vulnerabilities | Medium |
| Third-party service misconfigurations | Exposure of sensitive data | Critical |

### Misconfiguration Checklist
- [ ] Misconfigured DNS allow-transfer settings
- [ ] Unrestricted zone transfers
- [ ] Publicly accessible cloud storage buckets

---

## ⚔️ Phase 3: Exploitation

### Attack Vector 1: DNS Zone Transfer
```bash
# Attempt full zone transfer (AXFR)
dig axfr domain.com @dns-server
```

### Attack Vector 2: Certificate Transparency Subdomain Discovery
```bash
# Extract unique subdomains from certificate transparency logs
curl -s https://crt.sh/?q=example.com | jq . | grep name | cut -d":" -f2 | grep -v "CN=" | cut -d'"' -f2 | awk '{gsub(/\\n/,"\n");}1;' | sort -u
```

### Attack Vector 3: Third-Party Service Exploitation
```bash
# Identify third-party services and their potential vulnerabilities
curl https://example.com/.well-known/security.txt
```

---

## 🧠 Phase 4: Post-Exploitation

### Privilege Escalation Paths
```bash
# Use discovered SSH keys to escalate privileges
ssh -i id_rsa user@target_ip
```

### Persistence & Lateral Movement
```bash
# Maintain persistence using cron jobs or scheduled tasks
crontab -l
echo "* * * * * /path/to/malicious_script.sh" | crontab -
```

---

## 🗺️ Exam Mental Model

```text
Footprinting -> DNS Enumeration -> Subdomain Discovery -> Service Identification -> Vulnerability Assessment
```

> [!SUCCESS] Footprinting Rule of Thumb
> Always start with certificate transparency and DNS enumeration to gather initial information.

---

## Third-Party Service Identification

### Services and Attack Vectors

| Service | Attack Vectors | Notes |
|---------|---------------|--------|
| **Atlassian** | JIRA/Confluence exploits, credential attacks | Software development platform |
| **Google Gmail** | Open GDrive folders, document access | Email management |
| **LogMeIn** | Centralized remote access, credential reuse | Single point of failure |
| **Mailgun** | API vulnerabilities (IDOR, SSRF) | Email API service |
| **Outlook/Office365** | OneDrive, Azure blob storage, SMB | Document management |
| **INWX** | Domain management, DNS poisoning | Hosting provider |

### IP Address Discovery from SPF

```bash
# From SPF record
ip4:10.129.24.8    # Internal mail server
ip4:10.129.27.2    # Internal service
ip4:10.72.82.106   # Additional internal host
```

---

## Passive Information Gathering Workflow

### Phase 1: Initial Domain Analysis
1. **Certificate Transparency** - crt.sh enumeration
2. **DNS enumeration** - All record types
3. **Subdomain compilation** - Unique list creation

### Phase 2: Infrastructure Mapping
1. **IP resolution** - Direct vs CDN/third-party
2. **Shodan reconnaissance** - Port/service discovery
3. **Technology stack** - Service fingerprinting

### Phase 3: Third-Party Analysis
1. **TXT record analysis** - Service identification
2. **Provider mapping** - Attack surface expansion
3. **Integration points** - API endpoints, SSO

### Phase 4: Cloud Resource Discovery
1. **Google dorking** - Cloud storage enumeration
2. **GrayHatWarfare** - Bucket/container discovery
3. **Source code analysis** - Direct cloud links
4. **Automated scanning** - Cloud enumeration tools

### Phase 5: Intelligence Synthesis
1. **Attack vector prioritization**
2. **Credential attack targets**
3. **Technical debt identification**
4. **Cloud exposure assessment**

---

## Tools and Commands

### Essential Tools
```bash
# Certificate transparency
curl + jq + crt.sh

# DNS enumeration
dig, nslookup, host

# Infrastructure reconnaissance  
shodan, censys

# Cloud storage discovery
domain.glass, grayhatwarfare.com

# Subdomain enumeration
sublist3r, amass, subfinder

# Cloud enumeration tools
cloud_enum, s3scanner, AWSBucketDump

# Visual reconnaissance
aquatone, eyewitness
```

### One-Liner Commands
```bash
# Quick subdomain extraction
curl -s https://crt.sh/?q=DOMAIN\&output=json | jq -r '.[].name_value' | sort -u

# IP address compilation
for i in $(cat subs.txt); do host $i | grep "has address" | cut -d" " -f4; done | sort -u

# Bulk Shodan scanning
cat ips.txt | while read ip; do shodan host $ip; done

# Cloud storage detection in DNS
for i in $(cat subdomains.txt); do host $i | grep -E "(amazonaws|blob\.core\.windows|storage\.googleapis)"; done

# Check website source for cloud references
curl -s https://target.com | grep -E "(amazonaws|blob\.core\.windows|storage\.googleapis)"

# AWS S3 bucket access test
aws s3 ls s3://bucket-name --no-sign-request

# Generate bucket name variations
echo "company" | sed 's/.*/&\n&-backup\n&-backups\n&-dev\n&-prod\n&-assets\n&-logs/'
```

---

## Defensive Measures

### Information Leakage Prevention
- Minimize certificate transparency exposure
- Secure TXT record information
- Implement proper SPF/DMARC policies
- Regular third-party service audits

### Monitoring and Detection
- Certificate transparency monitoring
- DNS query logging
- Shodan/Censys alerts
- Third-party integration reviews

---

## Cloud Resources Discovery

### Overview

Cloud services (AWS, Azure, GCP) are essential for modern companies but often misconfigured, leading to unauthorized access to sensitive data.

### Common Cloud Storage Types

| Provider | Storage Type | URL Pattern |
|----------|-------------|-------------|
| **AWS** | S3 Buckets | `*.amazonaws.com` |
| **Azure** | Blob Storage | `*.blob.core.windows.net` |
| **GCP** | Cloud Storage | `*.storage.googleapis.com` |

### Discovery Methods

#### DNS Enumeration
```bash
# Often cloud storage appears in DNS records
for i in $(cat subdomainlist);do host $i | grep "has address" | grep company.com | cut -d" " -f1,4;done

# Example output showing AWS S3:
blog.company.com 10.129.24.93
company.com 10.129.27.33
matomo.company.com 10.129.127.22
s3-website-us-west-2.amazonaws.com 10.129.95.250  # ← AWS S3 detected
```

#### Google Dorking for Cloud Storage

**AWS S3 Discovery:**
```bash
# Google search queries
intext:"company_name" inurl:amazonaws.com
site:amazonaws.com "company_name"
site:s3.amazonaws.com "company_name"
filetype:pdf site:amazonaws.com "company_name"
```

**Azure Blob Discovery:**
```bash
intext:"company_name" inurl:blob.core.windows.net
site:blob.core.windows.net "company_name" 
filetype:pdf site:blob.core.windows.net "company_name"
```

**GCP Storage Discovery:**
```bash
intext:"company_name" inurl:storage.googleapis.com
site:storage.googleapis.com "company_name"
```

#### Source Code Analysis

**Check website source for cloud references:**
```html
<!-- DNS prefetch hints in HTML -->
<link rel="dns-prefetch" href="//company.blob.core.windows.net">
<link rel="preconnect" href="https://company.blob.core.windows.net" crossorigin>

<!-- Direct links to cloud resources -->
<img src="https://company-assets.s3.amazonaws.com/logo.png">
<script src="https://company.blob.core.windows.net/js/app.js"></script>
```

### Specialized Tools

#### Domain.Glass
```bash
# Website: https://domain.glass/
# Features:
- Infrastructure mapping
- Cloudflare detection
- SSL certificate analysis
- Social media presence
- External tool integration
```

#### GrayHatWarfare
```bash
# Website: https://grayhatwarfare.com/
# Features:
- AWS S3 bucket enumeration
- Azure blob container search
- GCP storage bucket discovery
- File type filtering
- Content preview
```

**GrayHatWarfare Search Examples:**
```bash
# Search patterns
company_name
company-name
company_abbreviation
companyname

# File type filters
.pdf, .doc, .xlsx, .txt, .zip, .sql, .config
```

#### Automated Tools
```bash
# CloudEnum
git clone https://github.com/initstring/cloud_enum.git
python3 cloud_enum.py -k company_name

# S3Scanner  
python3 s3scanner.py -l buckets.txt

# AWSBucketDump
python3 AWSBucketDump.py -l buckets.txt
```

### High-Value Targets

#### Critical Files to Search For

| File Type | Examples | Risk Level |
|-----------|----------|------------|
| **SSH Keys** | `id_rsa`, `id_rsa.pub`, `.pem` | 🔴 Critical |
| **Configurations** | `config.xml`, `.env`, `settings.conf` | 🔴 Critical |
| **Database Dumps** | `.sql`, `.db`, `.sqlite` | 🔴 Critical |
| **Source Code** | `.git`, `.zip`, `.tar.gz` | 🟡 High |
| **Documents** | `.pdf`, `.docx`, `.xlsx` | 🟡 Medium |
| **Credentials** | `passwords.txt`, `.htpasswd` | 🔴 Critical |

#### Example: SSH Key Discovery
```bash
# GrayHatWarfare search results showing leaked SSH keys
Bucket: company-backups.s3.amazonaws.com
Files:
- id_rsa          (1.6KB) - Private SSH key
- id_rsa.pub      (0.4KB) - Public SSH key  
- server_backup.tar.gz (45MB)
```

### Common Misconfigurations

#### AWS S3 Bucket Issues
```bash
# Public read access
aws s3 ls s3://company-bucket --no-sign-request

# List bucket contents
aws s3 sync s3://company-bucket . --no-sign-request

# Common bucket naming patterns
company-name
company-backups
company-logs
company-dev
company-prod
company-assets
```

#### Azure Blob Storage
```bash
# Anonymous access patterns
https://company.blob.core.windows.net/container/file.pdf

# Common container names
backups, logs, assets, documents, uploads, temp
```

### Cloud Resource Workflow

#### Phase 1: Initial Discovery
1. **DNS enumeration** - Look for cloud storage references
2. **Source code analysis** - Check website for cloud links
3. **Google dorking** - Search for public cloud storage

#### Phase 2: Targeted Search
1. **Company name variations** - Full name, abbreviations, domains
2. **GrayHatWarfare** - Systematic bucket enumeration
3. **Domain.glass** - Infrastructure mapping

#### Phase 3: Content Analysis
1. **File enumeration** - List accessible files
2. **Sensitive data identification** - SSH keys, configs, databases
3. **Access testing** - Download capabilities

#### Phase 4: Exploitation
1. **SSH key usage** - Access to company servers
2. **Configuration abuse** - Database access, API keys
3. **Data exfiltration** - Sensitive document download

### Detection and Prevention

#### Defensive Measures
- **Bucket policies** - Restrict public access
- **IAM controls** - Least privilege access
- **Monitoring** - Log bucket access
- **Encryption** - Encrypt data at rest
- **Regular audits** - Check for public buckets

#### Detection Methods
- **Cloud security tools** - AWS Config, Azure Security Center
- **Third-party scanners** - Check for public exposure
- **Certificate monitoring** - Track cloud-related certificates

### Real-World Impact

#### Common Scenarios
1. **Employee mistakes** - Accidental public bucket creation
2. **Legacy configurations** - Old buckets left public
3. **Development oversight** - Test/dev buckets exposed
4. **Third-party integrations** - Vendor access misconfigurations

#### Business Impact
- **Data breaches** - Customer information exposure
- **Intellectual property theft** - Source code, documents
- **Compliance violations** - GDPR, HIPAA penalties
- **Infrastructure compromise** - SSH key-based access

---

## Key Takeaways

1. **Certificate Transparency** is a goldmine for subdomain discovery.
2. **TXT records** reveal extensive third-party integrations.
3. **Shodan** provides detailed technical intelligence.
4. **SPF records** can leak internal IP addresses.
5. **Third-party services** expand attack surface significantly.
6. **Cloud resources** are often misconfigured and publicly accessible.
7. **Google dorking** is highly effective for cloud storage discovery.
8. **SSH keys in cloud storage** provide direct server access.

---

## References

- HTB Academy: Footprinting Module
- Certificate Transparency: https://crt.sh/
- Shodan: https://www.shodan.io/
- RFC 6962: Certificate Transparency 
```