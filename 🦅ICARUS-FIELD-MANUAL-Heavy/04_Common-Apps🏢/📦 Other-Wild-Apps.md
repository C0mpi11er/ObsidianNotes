# 📦 Other-Wild-Apps
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ APPS_HUB]]

> [!TLDR]
> **WHEN:** Encountering non-standard enterprise applications (App Servers, Monitoring, Search, or CMS platforms) during internal or external assessments.
>
> **FLOW:** FINGERPRINT → TEST DEFAULT CREDS → CHECK VERSION-SPECIFIC CVEs → ABUSE BUILT-IN FUNCTIONALITY
>
> **PRIMARY CHECKS:** `nmap -sV`, `whatweb`, default credential lists, administrative upload interfaces
>
> **GOAL:** Rapidly identify, fingerprint, and exploit common enterprise applications that often run with high privileges and contain known vulnerabilities or weak default configurations.

---

## 🎯 OBJECTIVE

Provide a rapid reference guide for attacking frequently encountered enterprise applications beyond standard web servers. These systems (like WebLogic, Zabbix, Nagios, and vCenter) are high-value targets because they often possess deep network visibility, run as `SYSTEM` or `root`, and are frequently misconfigured with default credentials or outdated, vulnerable versions.

---

# 🔎 01 — DISCOVERY

## Automated

```bash
# Comprehensive service and version detection
nmap -sV -sC -p- 172.16.5.25

# Web application fingerprinting
whatweb http://172.16.5.25:<PORT>
nikto -h http://172.16.5.25:<PORT>
```

## Manual

### Default Credential Testing
Always test common default credentials first before attempting complex exploits:
- `admin:admin`
- `admin:password`
- `system:manager` (WebSphere)
- `nagiosadmin:PASSW0RD` (Nagios)

### Version-Specific Exploit Research
```bash
# Search for known exploits based on nmap/whatweb output
searchsploit <application_name> <version>
nmap --script vuln 172.16.5.25
```

> [!CHECK]  
> **Look for:**
> - Administrative interfaces exposed to the network.
> - File upload capabilities or API endpoints.
> - Applications running as high-privileged service accounts (e.g., vCenter as `SYSTEM`).

---

# 🧭 02 — DECISION TREE

```text
                     NON-STANDARD APP IDENTIFIED
                          │
                          ▼
                 Fingerprint App & Version
                 (nmap, whatweb, banners)
                          │
                          ▼
                 Test Default Credentials
                    │           │
                   YES          NO
                    │           │
                    ▼           ▼
              Gain Admin Access  Search Known CVEs
                    │           (searchsploit, GitHub)
                    ▼           │
             Abuse Built-in     │
             Functionality      │
             (Uploads, APIs)    │
                    │           │
                    └─────┬─────┘
                          ▼
                 Achieve RCE / Data Access
                          │
                          ▼
                 Verify Context & Cleanup
```

---

# 💥 03 — EXPLOITATION

## Attack Vector 1 — Application Servers

> [!WHEN]  
> Targeting Java EE environments hosting enterprise web services.

### WebLogic (Oracle)
- **Ports:** 7001, 7002
- **Vectors:** Deserialization RCE (190+ reported CVEs between 2007-2021), default credentials.
- **Exploitation:** Use Metasploit (`multi/http/weblogic_admin_handle_rce`) or standalone deserialization exploits.

### WebSphere (IBM)
- **Vectors:** Default credentials (`system:manager`), WAR file deployment, deserialization vulnerabilities.
- **Exploitation:** Authenticate to the admin console and deploy a malicious `.war` file containing a JSP web shell.

### Axis2
- **Vectors:** Default admin credentials, `.aar` (Axis Archive) file upload.
- **Exploitation:** Log into the Axis2 admin panel, navigate to "Upload Service", and upload a malicious `.aar` file containing a web shell.

---

## Attack Vector 2 — Monitoring Systems

> [!WHEN]  
> Targeting infrastructure monitoring tools that have deep network access and command execution capabilities.

### Nagios
- **Default Creds:** `nagiosadmin:PASSW0RD`
- **Vectors:** Multiple RCE vulnerabilities, command injection, SQL injection, XSS.
- **Exploitation:** Authenticate and abuse the "Check Command" configuration to inject OS commands, or exploit known CVEs in the web interface.

### Zabbix
- **Vectors:** SQL injection, authentication bypass, RCE via API.
- **Exploitation:** Abuse the Zabbix API to create a malicious script or trigger that executes OS commands on the monitored host or the Zabbix server itself.

---

## Attack Vector 3 — Data & Search Engines

> [!WHEN]  
> Encountering exposed database or search clusters.

### Elasticsearch
- **Ports:** 9200, 9300
- **Vectors:** Open instances (no authentication), data exposure, various CVEs.
- **Exploitation:** Query exposed indexes for sensitive data (credentials, PII) using the REST API (`curl http://172.16.5.25:9200/_search`). If vulnerable, exploit RCE CVEs (e.g., Groovy script injection in older versions).

---

## Attack Vector 4 — Enterprise Applications

> [!WHEN]  
> Targeting high-impact management or collaboration platforms.

### vCenter (VMware)
- **Vectors:** Weak credentials, critical CVEs (e.g., Apache Struts 2 RCE, CVE-2021-22005 OVA upload).
- **Impact:** Often runs as `NT AUTHORITY\SYSTEM` or `root`, providing immediate domain/infrastructure compromise.
- **Exploitation:** Use Metasploit or public PoCs for unauthenticated RCE via the vSphere Client.

### SharePoint / Internal Wikis
- **Vectors:** Known CVEs, search functionality abuse, document repository access.
- **Exploitation:** Search uploaded documents for plaintext credentials, connection strings, or internal network diagrams. Exploit known deserialization or file upload flaws in specific versions.

### DotNetNuke (DNN)
- **Vectors:** Authentication bypass, directory traversal, file upload bypass, arbitrary file download.
- **Exploitation:** Exploit the `InstallWizard` or known cookie-based auth bypasses to gain admin access, then use the built-in file manager to upload an `.aspx` web shell.

---

# 🧪 04 — VERIFICATION

After exploitation:

```bash
# Verify RCE context (e.g., via WebLogic Metasploit session)
meterpreter > getuid
# Expected: nt authority\system (common for vCenter/WebLogic)

# Verify data access (e.g., Elasticsearch)
curl -s http://172.16.5.25:9200/_cat/indices?v
```

> [!SUCCESS]  
> Command execution is confirmed, or sensitive data is successfully retrieved from the application.

---

# 🧹 05 — CLEANUP

> [!WARNING]  
> Enterprise applications often have strict integrity checks. Leave no trace.

### Action
- Undeploy any malicious `.war`, `.aar`, or `.aspx` files via the application's administrative interface.
- Remove any malicious scripts or triggers created in monitoring systems (Nagios/Zabbix).
- Clear web server access logs if possible, or note the artifacts for the final report.

---

# 🗺️ 06 — EXAM MENTAL MODEL

```text
NOTABLE APPS ATTACK FLOW
│
├── 1. Fingerprint: nmap -sV, whatweb
├── 2. Defaults: Test admin:admin, system:manager, nagiosadmin:PASSW0RD
├── 3. App Servers: WebLogic (Deserialization), WebSphere (WAR), Axis2 (.aar)
├── 4. Monitoring: Nagios (Command injection), Zabbix (API RCE)
├── 5. Enterprise: vCenter (CVE-2021-22005), DNN (Auth bypass), SharePoint (Docs)
└── 6. Verify → Cleanup
```

---

# ⚡ 07 — QUICK REFERENCE

| Application | Default Creds | Common Ports | Primary Attack Vector |
|---|---|---|---|
| **WebLogic** | `weblogic:weblogic` | 7001, 7002 | Deserialization RCE, Metasploit |
| **WebSphere** | `system:manager` | 9043, 9060 | WAR file deployment, Deserialization |
| **Axis2** | `admin:axis2` | 8080 | `.aar` file upload via admin panel |
| **Nagios** | `nagiosadmin:PASSW0RD` | 80, 443 | Command injection, Known CVEs |
| **Zabbix** | `Admin:zabbix` | 80, 10051 | API abuse, SQLi, Script RCE |
| **Elasticsearch** | None (often open) | 9200, 9300 | Data exposure, Groovy RCE (old) |
| **vCenter** | `administrator@vsphere.local` | 443, 5480 | CVE-2021-22005, Struts 2 RCE |
| **DotNetNuke** | `host:host` | 80, 443 | Auth bypass, Arbitrary download/upload |

---

# 🛡️ 08 — DEFENSIVE NOTES

| Application | Detection | Mitigation |
|---|---|---|
| **App Servers** | Unexpected `.war`/`.aar` deployments; Deserialization gadget chains in network traffic | Change default credentials; Restrict admin console access by IP; Apply vendor patches |
| **Monitoring** | Creation of new check commands/scripts; Unusual API calls to Zabbix/Nagios | Enforce MFA; Restrict API access; Audit configuration changes |
| **Elasticsearch** | Unauthenticated access to `/_search` or `/_cat` endpoints | Enable X-Pack security; Bind to localhost or internal VLANs only |
| **vCenter** | Exploitation of `vSphere-ui` logs; Unexpected OVA uploads | Patch immediately; Isolate vCenter management network; Monitor for `SYSTEM` process anomalies |

---

# 🧠 09 — MUST REMEMBER

> [!ABSTRACT]  
> **The most critical vulnerabilities are often in the "forgotten" management applications.** While everyone focuses on the public-facing web server, the internal Nagios, Zabbix, or vCenter instance is frequently running with `SYSTEM` privileges, has default credentials, and provides a direct path to total infrastructure compromise. Always fingerprint thoroughly and test defaults first.

> [!TLDR]  
> **1. Fingerprint → 2. Test Defaults → 3. Check CVEs → 4. Abuse Built-in Uploads/APIs → 5. Cleanup.**

---

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ APPS_HUB]]  ·  Manual home → [[README]]

