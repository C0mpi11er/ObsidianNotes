# EyeWitnesss=======Commands
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ UTILS_HUB]]

Here is the **EyeWitness** cheat sheet, remade into the exact, highly-structured Obsidian format you requested. 

You can copy and paste this directly into your vault!

***

# 📸 EyeWitness Command Cheat Sheet

---

> [!info] 🧩 Basic Usage (The Go-To Command)
> Takes an Nmap XML file, screenshots all web services, and saves the report to a specific directory.
> 
> ```bash
> eyewitness --web -x <nmap_output.xml> -d <output_directory>
> ```
> 
> **Example**
> ```bash
> eyewitness --web -x web_discovery.xml -d inlanefreight_eyewitness
> ```

---

> [!tip] 📥 Input Options (What to Scan)
> 
> **From a text file (one URL per line):**
> ```bash
> eyewitness --web -f targets.txt -d output_dir
> ```
> 
> **From a single URL:**
> ```bash
> eyewitness --web --single http://10.10.10.10:8080 -d output_dir
> ```
> 
> **From Nessus XML output:**
> ```bash
> eyewitness --web -x scan_results.nessus -d output_dir
> ```

---

> [!info] ⚡ Timing & Performance (Speed it Up)
> 
> **Increase threads for faster scanning (Default is usually lower):**
> ```bash
> eyewitness --web -x nmap.xml -d output_dir --threads 10
> ```
> 
> **Increase timeout for slow networks (Default: 7 seconds):**
> ```bash
> eyewitness --web -x nmap.xml -d output_dir --timeout 15
> ```
> 
> **Add jitter/delay to avoid triggering rate-limiting or WAFs:**
> ```bash
> eyewitness --web -x nmap.xml -d output_dir --jitter 3 --delay 2
> ```

---

> [!tip] 🥷 Evasion & Proxy Options (Stay Hidden)
> 
> **Spoof User-Agent (Avoid default Selenium signatures):**
> ```bash
> eyewitness --web -x nmap.xml -d output_dir --user-agent "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
> ```
> 
> **Route traffic through a local proxy (e.g., Burp Suite):**
> ```bash
> eyewitness --web -x nmap.xml -d output_dir --proxy-ip 127.0.0.1 --proxy-port 8080 --proxy-type http
> ```
> 
> **Add custom cookies (e.g., to bypass auth walls or session checks):**
> ```bash
> eyewitness --web -x nmap.xml -d output_dir --cookies "session=abc123,admin=true"
> ```

---

> [!info] 🌐 Advanced Web Options (Handle Weird Ports)
> 
> **Force HTTP/HTTPS on non-standard ports:**
> ```bash
> # Treat port 8080 and 8443 as HTTP/HTTPS respectively
> eyewitness --web -x nmap.xml -d output_dir --add-http-ports 8080 --add-https-ports 8443
> ```
> 
> **Only scan specific ports from the input file:**
> ```bash
> eyewitness --web -f targets.txt -d output_dir --only-ports 80,443,8080
> ```
> 
> **Automatically try both http:// and https:// for bare IPs/hosts:**
> ```bash
> eyewitness --web -f targets.txt -d output_dir --prepend-https
> ```

---

> [!tip] 🔄 Resume Interrupted Scans
> If EyeWitness crashes or is stopped, it saves progress to an `ew.db` file in the output directory. You can pick up exactly where you left off.
> 
> ```bash
> eyewitness --web --resume /path/to/output_dir/ew.db
> ```

---

> [!warning] 🚫 Skip DNS Resolution (Faster for pure IPs)
> If your input file is already full of IP addresses and you don't need reverse DNS lookups, skip it to save time.
> 
> ```bash
> eyewitness --web -f ips.txt -d output_dir --no-dns
> ```

---

> [!info] 🔥 Full Feature "Stealth" Example
> A robust command for a real-world engagement: spoofed user agent, routed through Burp, increased timeout, and saving to a dated folder.
> 
> ```bash
> eyewitness --web -x nmap.xml \
>   -d eyewitness_$(date +%F) \
>   --threads 5 \
>   --timeout 15 \
>   --user-agent "Mozilla/5.0 (Windows NT 10.0; Win64; x64)" \
>   --proxy-ip 127.0.0.1 \
>   --proxy-port 8080 \
>   --proxy-type http
> ```

---

# 🧠 Mental Model

> [!quote] 🎯 Think Like This
> 
> ```text
> Nmap Scan ➔ XML Output ➔ EyeWitness ➔ HTML Report ➔ Triage "High Value" Targets
> ```
> 
> **Typical Workflow:**
> 1. Run `nmap -p 80,443,8000,8080,8443 --open -oX web.xml -iL scope.txt`
> 2. Run `eyewitness --web -x web.xml -d web_screenshots`
> 3. Open `web_screenshots/report.html` in your browser.
> 4. Sort by "High Value Targets" or "401/403 Unauthorized" to find admin panels, Tomcat, Jenkins, or default logins.
> 5. Manually investigate the juicy targets; ignore the generic "Apache2 Default" pages.

--- 

Let me know if you want to tackle **Aquatone** next, or if you are ready to move on to the next lecture section!

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[🗂️ UTILS_HUB]]
