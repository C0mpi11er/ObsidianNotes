---

# 🛠️ Nmap Master Cheat Sheet (Tactical Edition)

---

# NMAP=========COMMANDS
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ UTILS_HUB]]

Here is the fully polished, Obsidian-ready **Nmap Tactical Field Manual**, remade into the exact, highly-structured format you requested. 

You can copy and paste this directly into your vault!

***

# 🛠️ Nmap Tactical Field Manual (OSCP / HTB / Red-Team Edition)

---

> [!info] 🧠 Core Operator Mindset
> 
> **Recon Philosophy:**
> ```text
> Enumerate everything.
> Trust nothing.
> Validate assumptions.
> ```
> 
> 💡 Nmap is not “just a scanner.” It is your primary platform for:
> - Attack surface mapping & exposure analysis
> - Service fingerprinting & initial foothold intelligence
> - Active Directory infrastructure discovery
> - Firewall statefulness and defensive behavior analysis

---

# 🌐 Phase 1 — Host Discovery

> [!success] 🔍 Basic Ping Sweep
> 
> ```bash
> nmap -sn 10.10.10.0/24
> ```
> 
> 💡 **Mechanics:** Uses localized **ARP + ICMP** requests to identify active targets. Completely skips the port scanning engine for lightning-fast internal network mapping.

---

> [!tip] ⚔️ TCP Discovery (When ICMP is Blocked)
> 
> ```bash
> nmap -sn -PE -PS22,80,443,445 -PA3389 -n 10.10.10.0/24
> ```
> 
> 💡 **Strategy:** Combines ICMP Echo (`-PE`), TCP SYN (`-PS`), and TCP ACK (`-PA`) probes simultaneously. Guarantees high-fidelity target discovery inside stateful, enterprise-firewalled, or VPN environments.

---

> [!warning] 👻 Stealthier Discovery (No-ARP / Layer-3 Only)
> 
> ```bash
> nmap -sn -PE -PS22,80,443 -n --disable-arp-ping <SUBNET>
> ```
> 
> 💡 **Tactics:** 
> - `-n`: Strips out noisy, reverse DNS lookups.
> - `--disable-arp-ping`: Suppresses localized Layer-2 broadcast storms that alert Blue Teams.

---

# 🔥 Phase 2 — Full Port Enumeration

> [!danger] 💣 The Real OSCP Scan
> 
> ```bash
> sudo nmap -p- --min-rate 5000 --max-retries 2 -Pn -oG scans/all_ports.gnmap <IP>
> ```
> 
> 💡 **Strategy:** **NEVER** skip full port scans. High-value custom footholds almost always sit outside the standard top 1000 ports. Keep your eyes peeled for web UI alternates (`8080`, `8443`), remote entryways (`5985`, `5986`, `9001`), or backdoors (`31337`).

---

> [!success] ⚡ Fast Open-Port Discovery
> 
> ```bash
> nmap --top-ports 1000 --open -n -T4 <IP>
> ```
> 
> 💡 **Mechanics:** Only displays valid, operational connections (`--open`). Skips host resolution bottlenecks for immediate multi-host scoping.

---

> [!warning] 🧠 UDP Enumeration (Often Ignored)
> 
> ```bash
> sudo nmap -sU --top-ports 100 --min-rate 1000 -Pn -oN scans/udp_top100.nmap <IP>
> ```
> 
> 💡 **Critical Targets:** Core network protocols depend entirely on connectionless UDP sockets. Focus heavily on parsing **DNS (`53`)**, **Kerberos (`88`)**, **SNMP (`161`)**, **NFS (`111`/`2049`)**, and routing portals.

---

# 🧪 Phase 3 — Service Enumeration

> [!success] 🔬 Core Enumeration Command
> 
> ```bash
> nmap -sC -sV -p <PORTS> <IP>
> ```
> 
> 💡 **Mechanics:** Fires standard safe scripts (`-sC`) to dynamically parse system components. Inspects service banners (`-sV`) to uncover running software titles and precise version numbers.

---

> [!warning] ⚔️ Aggressive Enumeration
> 
> ```bash
> nmap -A --script-timeout 30s -p <PORTS> <IP>
> ```
> 
> 💡 **Payload Profile:** Highly active footprint. Enforces OS deduction, traceroute analysis, and extensive scripts simultaneously. `--script-timeout 30s` prevents hanging on degraded processes or honeypots.

---

> [!tip] 🪟 Reliable OS Detection
> 
> ```bash
> sudo nmap -O --osscan-guess --max-os-tries 2 <IP>
> ```
> 
> 💡 **Tactics:** Analyzes underlying TCP packet variations (TTL, Window Size, DF bits). Excellent workaround when system banners have been stripped or falsified.

---

# 🧨 Phase 4 — NSE Scripting Engine

> [!bug] 🔍 Vulnerability Enumeration
> 
> ```bash
> nmap --script vuln --script-timeout 45s -Pn <IP>
> ```
> 
> 💡 **Payload Profile:** Matches remote service configurations against known public exploits (CVEs). Identifies clear structural issues: missing security patches, outdated components, and active default paths.

---

> [!success] 🎯 Service-Specific NSE Targets
> 
> ```bash
> # Auditing FTP for Anonymous/Safe structures
> nmap --script "ftp* and safe" -p21 <IP>
> 
> # Probing SMB for exposures (e.g., EternalBlue)
> nmap --script "smb* and (safe or vuln)" -p445 <IP>
> 
> # Automated HTTP mapping
> nmap --script "http* and safe" -p80,443 <IP>
> ```

---

> [!info] 📂 Discover Available NSE Scripts
> 
> ```bash
> # List the absolute path directory
> ls /usr/share/nmap/scripts/
> 
> # Query existing scripts by functional categories
> grep "categories" /usr/share/nmap/scripts/*.nse
> ```

---

# 🌐 Phase 5 — Web Attack Surface Enumeration

> [!success] 🌍 HTTP Fingerprinting
> 
> ```bash
> nmap -p80,443 --script http-title,http-server-header,http-methods,http-canvas-fingerprinting <IP>
> ```
> 
> 💡 **Reveals:** Exposed development technologies, custom backend banners, and permitted request mutations (`GET`, `POST`, `OPTIONS`).

---

> [!tip] 🧭 Directory Enumeration
> 
> ```bash
> nmap --script http-enum --script-args http-enum.basepath=/ -p80,443 <IP>
> ```
> 
> 💡 **Mechanics:** Inspects structural configurations to locate standard administration portals, backup archives, or unlinked directories.

---

> [!warning] 🔥 SSL/TLS Analysis
> 
> ```bash
> nmap --script ssl-enum-ciphers,ssl-cert -p443 <IP>
> ```
> 
> 💡 **Reveals:** Deprecated cryptographic configurations (SSLv3, TLS 1.0) and uncovers alternative corporate subdomains within the valid TLS certificate fields.

---

> [!success] 🍪 HTTP Security Headers
> 
> ```bash
> nmap --script http-security-headers -p80,443 <IP>
> ```

---

# 🏢 Phase 6 — Windows / Active Directory Recon

> [!danger] 🧠 Essential AD Ports
> 
> ```bash
> sudo nmap -p53,88,135,139,389,445,464,593,636,3268,3269,3389 -sV -sC <IP>
> ```
> 
> 💡 **Crucial Infrastructure Validation:** Evaluates internal core frameworks: Kerberos (`88`), LDAP (`389`), SMB (`445`), and WinRM (`5985`/`5986`) in a single pass.

---

> [!success] 🔐 SMB Intelligence Gathering
> 
> ```bash
> nmap -p445 --script smb-os-discovery,smb2-security-mode,smb2-time <IP>
> ```
> 
> 💡 **Extracts:** Exact operating system versions, organizational domain names, and mandatory SMB signing constraints.

---

> [!tip] 👥 SMB Share & User Enumeration
> 
> ```bash
> # Anonymous Data Leak Audits
> nmap --script smb-enum-shares,smb-protocols -p445 <IP>
> 
> # Active Directory Account Enumeration
> nmap --script smb-enum-users,smb-enum-domains -p445 <IP>
> ```
> 
> 💡 **Mechanics:** Verifies if unauthenticated context binds can view network shared folders or enumerate domain users.

---

# ☠️ Phase 7 — Firewall Evasion

> [!success] 👻 SYN Stealth Scan
> 
> ```bash
> sudo nmap -sS -Pn <IP>
> ```
> 
> 💡 **Mechanics:** Drops connections using a structural Reset (`RST`) directly after the server responds with a `SYN-ACK`. Prevents fully established TCP sessions, sliding beneath legacy system log thresholds.

---

> [!warning] 🎭 Decoy Scanning
> 
> ```bash
> sudo nmap -D 10.10.5.2,10.10.5.4,10.10.5.9,ME -sS <IP>
> ```
> 
> 💡 **Mechanics:** Generates simultaneous spoofed probe queries originating from multiple random source points. Floods incident responder dashboards, masking your true machine IP (`ME`).

---

> [!danger] 🌐 Fragment Packets
> 
> ```bash
> sudo nmap -f --mtu 16 <IP>
> ```
> 
> 💡 **Mechanics:** Splits standard TCP header tracking across tiny 16-byte packet intervals. Triggers signature assembly errors on old IDSes, passing raw data safely to the target endpoint.

---

> [!tip] 🔥 Source Port Manipulation
> 
> ```bash
> sudo nmap --source-port 53 -Pn <IP>
> ```
> 
> 💡 **Tactics:** Masks traffic signatures as inbound DNS server replies to trick legacy edge routers that allow raw high-port inbound connections.

---

# ⚡ Phase 8 — Performance Tuning

> [!success] 🚀 CTF / HTB Speed Scan
> 
> ```bash
> nmap -T5 --min-rate 5000 --max-retries 2 --open -Pn <IP>
> ```
> 
> ⚠️ **Operator Warning:** **ONLY** use this aggressive sequence inside simulated Capture The Flag arenas. Running this across live enterprise networks can collapse unstable switches or trigger automatic perimeter lockdowns.

---

> [!tip] 🧠 Reliable Real-World Speed
> 
> ```bash
> sudo nmap -T4 --max-retries 2 --min-rate 1000 --initial-rtt-timeout 50ms <IP>
> ```

---

# 📦 Phase 9 — Output & Reporting

> [!success] 💾 Save Everything (Professional Evidence Gathering)
> 
> ```bash
> mkdir -p scans && sudo nmap -oA scans/initial_recon -p- --min-rate 3000 <IP>
> ```
> 
> 💡 **Resulting Output Profiles:**
> - `scans/initial_recon.nmap`: Standard flat format for quick terminal reference.
> - `scans/initial_recon.gnmap`: Grepable layout for lightning-fast command-line string operations.
> - `scans/initial_recon.xml`: Structured markup file ready for secondary automation integration (e.g., EyeWitness).

---

> [!tip] 🔎 Parse Open Ports Quickly
> 
> ```bash
> grep "/open/tcp/" scans/initial_recon.gnmap | awk -F'/' '{print $1}' | awk '{print $NF}' | sort -u | tr '\n' ',' | sed 's/,$//'
> ```

---

> [!info] 📂 XML for Automation
> 
> ```bash
> xsltproc scans/initial_recon.xml -o scans/report.html
> ```

---

# 🧠 Mental Model

> [!quote] 🎯 Think Like This
> 
> ```text
> 🗺️ [1. Map Live Subnet] ---> 🔓 [2. Full TCP Sweep] ---> 🛰️ [3. Top-Port UDP] 
>                                                                  |
> 💥 [6. Execute Vector] <--- 🔬 [5. Focused Scripts] <--- 🔍 [4. Target Banners]
> ```
> 
> **Typical Workflow:**
> 
> ```bash
> # 1. Find live hosts
> nmap -sn 10.10.10.0/24 -oG live_hosts.gnmap
> 
> # 2. Full port sweep on alive targets
> sudo nmap -p- --min-rate 5000 -Pn -iL live_hosts.gnmap -oA scans/all_ports
> 
> # 3. Deep dive on discovered open ports
> sudo nmap -sC -sV -p <DISCOVERED_PORTS> -Pn <IP> -oA scans/service_enum
> 
> # 4. Automate visual triage
> eyewitness --web -x scans/all_ports.xml -d web_screenshots
> ```

---

> [!info] 🧩 High-Value NSE Categories
> 
> | Category | Tactical Implementation Profile |
> | :--- | :--- |
> | **`auth`** | Probes targeting authentication bypass mechanics or weak system endpoints. |
> | **`brute`** | Automates dictionary-based credential spraying against discovered endpoints. |
> | **`default`** | Standard baseline operational suite running safe scripts automatically. |
> | **`discovery`** | Deep information-gathering actions aimed at mining corporate infrastructure layouts. |
> | **`intrusive`** | Noisy, aggressive scripts with high potential to trigger logging alerts or crash processes. |
> | **`safe`** | Low-risk discovery interactions built to skip structural overloads. |
> | **`vuln`** | Cross-references target version layouts against public exploit databases. |

---

> [!success] 🎯 Services Pentesters Attack First
> 
> - **`SMB (445)`** → Null sessions, credential harvesting, or critical system-level RCE.
> - **`LDAP (389)`** → Active Directory schema harvesting and anonymous binds.
> - **`Kerberos (88)`** → User account identification and structural AS-REP Roasting options.
> - **`HTTP (80/443)`** → Custom code flaws, source code leaks, or old web platforms.
> - **`FTP (21)`** → Anonymous read-write permissions enabling malicious script drops.
> - **`SNMP (161)`** → Cleartext community strings leaking internal network maps.

---

> [!note] 🔀 Pivot Enumeration (Ligolo-NG / SSH Tunnels)
> 
> ```bash
> nmap -Pn -sS -p- --min-rate 200 --max-retries 2 --open --disable-arp-ping <IP>
> # run for dicovered ports
> nmap -Pn -sS -sC -sV -p <port1,port2,port3> --max-retries 2 --open --disable-arp-ping <IP>
> ```
> 
> 💡 **Why this is modified:** Standard Layer-2 discoveries (like automated ARP sweeps) break down entirely across internal pivoting tooling. `--disable-arp-ping` forces raw Layer-3 scanning, preventing Nmap from inaccurately flagging an internal host as offline.

---

> [!danger] 🧠 Elite Pentest Mindset
> 
> ```text
> Nmap does not hack systems.
> Nmap reveals opportunities.
> ```
> 
> **The real skill is:**
> ✔ Interpreting output variations
> ✔ Correlating seemingly isolated open ports
> ✔ Spotting systemic infrastructure anomalies
> ✔ Chaining weak findings into full RCE pathways
> 
> 💡 **The Reality:** Real systems drop because of basic configuration failure, exposed assets, and credential oversight—not complex exploits.

***

Let me know if you want to tweak any sections, or if you are ready to paste the next lecture!

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[🗂️ UTILS_HUB]]
