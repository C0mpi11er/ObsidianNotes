
---

# 🔍 01 — RECONNAISSANCE & UNIVERSAL ENUMERATION

> [!TLDR]
> **Mission:** Passive Recon → Active Discovery → Port/Service Scanning → Web/Protocol Deep Dive → Credential Testing → Document.
> 
> **Rule:** Never rely on a single tool for critical discovery. Context is king: a "low-severity" finding (like `phpinfo.php`) becomes critical if it reveals a path for LFI.
> 
> **HUD:** 🔵 Passive → 🟢 Active Discovery → 🟡 Port/Service → 🟠 Web/Protocol Deep Dive → 🔴 Auth Testing → 🟣 Document

---

> [!CHECK] **Phase 1: OSINT & Passive Reconnaissance (No-Touch)**
> - [ ] **Domain Intelligence:** `whois <domain>`, `dnsrecon -d <domain>` *(Identify registrars, name servers, historical IPs)*
> - [ ] **Subdomain Enumeration:** 
>   - [ ] `amass enum -passive -d <domain> -o subs.txt`
>   - [ ] `subfinder -d <domain> -o subs2.txt`
>   - [ ] Merge and deduplicate: `cat subs*.txt | sort -u > all_subs.txt`
> - [ ] **Technology Fingerprinting:** Wappalyzer, `whatweb <target>`, or `builtwith.com`
> - [ ] **Credential Leaks:** Check `haveibeenpwned.com`, `Dehashed`, or `Intelligence X` for domain emails/passwords.
> - [ ] **Source Code Recon:** Run `trufflehog` or `gitleaks` against public GitHub/GitLab repos associated with the target.
> - [ ] **Archive Hunting:** Check `web.archive.org` for old subdomains, developer comments, or exposed API keys.

---

> [!CHECK] **Phase 2 & 3: Active Host & Port Discovery**
> - [ ] **ARP Scan (Local Network):** `sudo arp-scan -l` or `netdiscover -r <subnet>`
> - [ ] **ICMP Sweep:** `nmap -sn -PE -PP -PM <subnet>` *(Bypasses simple ICMP blocks)*
> - [ ] **Fast Top Ports Scan:** `rustscan -a <target> -- -sC -sV -oN quick_scan.txt` *(or `nmap -p- --min-rate 1000`)*
> - [ ] **Comprehensive TCP Scan:** `nmap -sC -sV -p <identified_ports> -oA nmap_detailed <target>`
> - [ ] **Top UDP Ports Scan:** `sudo nmap -sU --top-ports 100 -oA nmap_udp <target>` *(Crucial for DNS, SNMP, DHCP, NetBIOS)*
> - [ ] **Vulnerability NSE Scripts:** `nmap --script vuln -p <ports> -oA nmap_vuln <target>`
> - [ ] **Consolidate:** Save all live hosts into `live_hosts.txt` for targeted scanning.

> [!EXAMPLE] **Nmap Output Organization**
> ```bash
> # Always use -oA to generate .nmap, .xml, and .gnmap simultaneously
> nmap -sC -sV -p- -oA nmap_full <target>
> 
> # Quick grep parsing for open ports later
> grep "open" *.gnmap
> ```

---

> [!CHECK] **Phase 4: Web Application Enumeration (The Deep Dive)**
> - [ ] **Manual Review:** Check `robots.txt`, `sitemap.xml`, `.git/`, `.env`, and view page source for hidden comments/JS files.
> - [ ] **Directory & File Fuzzing:** 
>   - [ ] `ffuf -u http://<target>/FUZZ -w /usr/share/seclists/Discovery/Web-Content/raft-medium-directories.txt -mc 200,301,302,403`
>   - [ ] `ffuf -u http://<target>/FUZZ -w /usr/share/seclists/Discovery/Web-Content/raft-medium-files.txt -e .php,.txt,.bak,.sql`
> - [ ] **Virtual Host (VHOST) Discovery:** `ffuf -u http://<target> -H "Host: FUZZ.<domain>" -w subs.txt -fs <size_of_default_page>`
> - [ ] **Parameter Discovery:** `arjun -u http://<target>/endpoint` or `paramspider -d <domain>`
> - [ ] **CMS-Specific Scans:** `wpscan --url <target> --enumerate u,vp,vt` or `joomscan -u <target>`
> - [ ] **JavaScript Analysis:** Download all `.js` files and run `LinkFinder` or `SecretFinder` for hardcoded API keys, internal IPs, or hidden endpoints.

> [!ATTENTION] **Do Not Ignore 403 Forbidden**
> A `403` on a directory (e.g., `/admin`) doesn't mean it's not there. 
> - [ ] Use `ffuf` with the `-fc 403` flag to filter it out.
> - [ ] Try bypassing it (e.g., `X-Original-URL` headers, trailing slashes `/admin/`, or HTTP method overrides).

---

> [!CHECK] **Phase 5: Common Service Enumeration (Protocol Specific)**
> - [ ] **SMB (445/TCP):** 
>   - [ ] `enum4linux-ng -A <target>`
>   - [ ] `smbclient -L //<target>/` *(Check for anonymous/null access)*
>   - [ ] `cme smb <target> -u 'nop' -p '' --shares`
> - [ ] **SSH (22/TCP):** 
>   - [ ] `ssh -v user@<target>` *(Check supported algorithms and versions)*
>   - [ ] Check for default/weak credentials or exposed private keys in web dirs.
> - [ ] **FTP (21/TCP):** 
>   - [ ] `ftp anonymous@<target>` *(Test for anonymous login and writable directories)*
>   - [ ] Check for version-specific exploits (e.g., vsftpd 2.3.4).
> - [ ] **DNS (53/UDP & TCP):** 
>   - [ ] Zone Transfer: `dig axfr @<target> <domain>`
>   - [ ] Subdomain brute-force: `gobuster dns -d <domain> -w subdomains.txt`
> - [ ] **SNMP (161/UDP):** 
>   - [ ] `onesixtyone -c /usr/share/seclists/Discovery/SNMP/common-snmp-community-strings.txt <target>`
>   - [ ] `snmpwalk -v2c -c public <target>`
> - [ ] **RPC / NFS (111, 2049/TCP):** 
>   - [ ] `rpcinfo -p <target>`
>   - [ ] `showmount -e <target>` *(Look for `*` or wide-open exports)*

---

> [!WARNING] **Phase 6: Authentication & Credential Testing**
> **Respect lockout policies!** Do not spray blindly without confirming thresholds.
> - [ ] **Default Credentials:** Test common defaults (admin:admin, root:root, etc.) on web panels, routers, or exposed services.
> - [ ] **Password Spraying:** If a valid username list is found, test 1-2 common passwords (e.g., `Welcome1`, `Company2023!`) against the service.
> - [ ] **Brute-Force (Last Resort):** Use `hydra` or `medusa` *only* if explicitly authorized and lockout policies are confirmed to be disabled or high-threshold.

---

> [!DONE] **Phase 7: Documentation & Organization**
> - [ ] **Update Target List:** Add newly discovered subdomains, IPs, or services to your master tracking sheet.
> - [ ] **Screenshot Everything:** Use `Eyewitness` or `httpx -screenshot` to visually document all discovered web applications.
> - [ ] **Maintain a Command Log:** Keep a running `commands.txt` or Obsidian note of every tool and flag used, along with its output.
> - [ ] **Tag Findings:** Immediately tag potential vulnerabilities in your notes (e.g., `#vuln/sqli`, `#vuln/lfi`, `#cred/hardcoded`) for easy report generation later.

---

> [!ATTENTION] **Pro-Tips for Elite Enumeration**
> - [ ] **The "Two-Tool" Rule:** If `nmap` misses a port, verify with `rustscan` or `masscan`. If `gobuster` finds nothing, try `ffuf` with a different wordlist.
> - [ ] **Chain Your Tools:** Pipe tools together for maximum efficiency. 
>   - *Example:* `subfinder -d target.com | httpx -silent | nuclei -t cves/ -o nuclei_results.txt`
> - [ ] **Always Use `-oA` in Nmap:** The `.gnmap` file is incredibly useful for quick `grep` parsing later.

---

> [!EXAMPLE] **Obsidian Setup Tip**
> Copy and paste this YAML frontmatter at the top of your new note. The checkboxes (`- [ ]`) will become interactive. Duplicate this template for every new engagement!
> ```yaml
> ---
> client: "Target Corp"
> engagement_type: "External Blackbox"
> start_date: 2023-10-27
> status: "In Progress"
> tags: [recon, enumeration, checklist]
> ---
> ```

---

