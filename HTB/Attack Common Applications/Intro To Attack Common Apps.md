Here is the "Introduction to Attacking Common Applications" lecture remade into the exact, highly-structured Obsidian cheat sheet format you requested. 

You can copy and paste this directly into your vault!

***

# 🌐 Common Web Applications Attack Cheat Sheet

---

> [!info] 🧩 The Two Paths to Compromise
> When assessing common applications, always check both of these attack vectors:
> 
> **1. Known Public Vulnerabilities (CVEs)**
> Unpatched versions with public exploits (e.g., SQLi, RCE, LFI).
> 
> **2. Abusing Built-in Functionality (Misconfigurations)**
> Fully patched apps with dangerous features left exposed (e.g., default credentials, exposed admin panels, script consoles).

---

> [!tip] 🎯 Top Target Categories & Examples
> 
> | Category | Common Applications | Primary Attack Surface |
> | :--- | :--- | :--- |
> | **Web CMS** | WordPress, Drupal, Joomla | 3rd-party plugins, themes, weak admin creds |
> | **App Servers** | Apache Tomcat, WebLogic, WebSphere | Manager consoles, default deployments, JSP uploads |
> | **DevOps / CI/CD** | Jenkins, GitLab, GitHub | Script consoles, exposed API tokens, build pipelines |
> | **IT / Network Mgmt** | PRTG, Nagios, ManageEngine | Default creds, "Run Script" features (often as `SYSTEM`) |
> | **SIEM / Logging** | Splunk, Elasticsearch | Sensitive log data, authenticated RCE in older versions |
> | **Ticketing** | osTicket, Zendesk, JIRA | File uploads, sensitive customer/employee data exposure |

---

> [!tip] 💡 The "Feature Abuse" Mindset (Real-World Example)
> Don't just rely on public exploits. Understand how the app *normally* works to weaponize it.
> 
> **Example: Sonatype Nexus Repository OSS**
> 1. **Scenario A:** Log in with default `admin:admin123` ➔ Abuse the API to gain Remote Code Execution (RCE).
> 2. **Scenario B:** API is locked down ➔ Abuse the legitimate **"Tasks"** functionality to write and execute a custom Groovy script, achieving RCE without a single CVE.

---

> [!info] 🛠️ Lab Setup: Virtual Hosts (vhosts)
> In labs and real environments, one IP often hosts multiple domains. You must map them in your local `/etc/hosts` file.
> 
> **Quick Command to Add Vhosts:**
> ```bash
> IP=10.129.42.195
> printf "%s\t%s\n\n" "$IP" "app.inlanefreight.local dev.inlanefreight.local blog.inlanefreight.local" | sudo tee -a /etc/hosts
> ```
> 
> **Verify the Entry:**
> ```bash
> cat /etc/hosts | grep inlanefreight
> # Output: 10.129.42.195   app.inlanefreight.local dev.inlanefreight.local blog.inlanefreight.local
> ```

---

> [!warning] 🚫 Troubleshooting Vhosts
> If a spawned target's FQDN (e.g., `http://app.inlanefreight.local`) will not load in your browser:
> 1. Check if the target IP changed.
> 2. Update your `/etc/hosts` file with the new IP.
> 3. Clear your browser cache or use an Incognito window.

---

> [!info] 🔍 Enumeration First, Exploit Second
> Before running automated tools, manually interact with the application:
> - Check page source for version numbers.
> - Look for `robots.txt` or hidden admin directories (`/admin`, `/manager`, `/console`).
> - Test default credentials (`admin:admin`, `admin:password`, `root:root`).
> - Identify the underlying technology (PHP, Java, Ruby, Python).

---

# 🧠 Mental Model

> [!quote] 🎯 Think Like This
> 
> ```text
> Identify App ➔ Check Defaults/Misconfigs ➔ Search CVEs ➔ Abuse Features ➔ Foothold
> ```
> 
> **Typical Assessment Flow:**
> 
> ```bash
> nmap (find web ports) ➔ whatweb/wappalyzer (identify app) ➔ 
> test default creds ➔ searchsploit/github (find CVEs) ➔ 
> abuse built-in features (script consoles, uploads) ➔ get shell
> ```
> 
> **Golden Rule:** A web application is rarely the final goal. It is the **foothold** used to pivot deeper into the internal network.