
## ⏱️ Exam Day Tips

> [!ATTENTION]
> **EXAM OPERATIONS**
> Time-box rabbit holes, document every path, and capture evidence while the result is fresh.
>


### [ ] Before Starting (15 min prep)

> [!EXAMPLE]
> **Before Starting (15 min prep)**
>
```
☐ VPN connected — verify routing: ping <DC_IP>
☐ Note all IPs given: DC, MS01, MS02, Box1, Box2, Box3
☐ Update /etc/hosts with all IPs (add hostnames as you find them)
☐ Create loot structure:
    mkdir -p ~/exam/{ad/{ms01,ms02,dc},box{1,2,3}}/{scans,loot,exploits,screenshots}
☐ Open notes file per machine (use CherryTree / Obsidian / Markdown)
☐ Screenshot tool ready (Flameshot: flameshot gui)
☐ Start nmap scans on ALL targets immediately
☐ Start tmux: 1 window per machine, split panes
☐ Write provided AD credentials FIRST in notes


```


### [ ] Notes Template Per Machine

> [!EXAMPLE]
> **Notes Template Per Machine**
>
```
## Machine: <HOSTNAME> — <IP> — <OS>
**Status:** In Progress / Owned
**Flags:**
- local.txt:  ________________
- proof.txt:  ________________

### Ports / Services
| Port | Service | Version | Notes |
|------|---------|---------|-------|
| 80   | HTTP    | Apache 2.4.49 | LFI vuln |

### Attack Path
1. [ ] Enumeration: gobuster → found /admin
2. [ ] LFI at ?file= parameter → /etc/passwd readable
3. [ ] Log poisoning → RCE as www-data
4. [ ] linpeas → SUID /usr/bin/python3
5. [ ] GTFObins python SUID → root

### Commands Used (copy for report)
...

### Screenshots Taken
- [ ] local.txt with IP + whoami
- [ ] proof.txt with IP + whoami

```


### [ ] Critical Exam Rules

> [!EXAMPLE]
> **Critical Exam Rules**
>
```
☐ Screenshot format — EVERY flag must include:
    • cat /root/proof.txt (or type C:\...\proof.txt)
    • whoami (showing root / NT AUTHORITY\SYSTEM / Administrator)
    • hostname
    • ip addr / ipconfig

☐ Exact commands for screenshot:
    Linux:   cat /root/proof.txt && whoami && hostname && ip addr show
    Windows: type C:\Users\Administrator\Desktop\proof.txt & whoami & hostname & ipconfig /all

☐ Metasploit: ONLY 1 MACHINE — choose wisely
    → If stuck on standalone, use Metasploit there
    → Don't use on AD (manual AD is better documented anyway)

☐ msfvenom: ALLOWED on ALL machines (just payload generation)

☐ Screenshot IMMEDIATELY when you get a flag
    → Don't wait — connection drops happen

☐ AD set: flags may be in unusual locations — check:
    C:\Users\*\Desktop\*.txt
    C:\Users\*\Documents\*.txt
    Use: dir /s /b C:\*.txt 2>nul | findstr "local\|proof"


```


### [ ] Stuck? 15-Point Reset Checklist

> [!EXAMPLE]
> **Stuck? 15-Point Reset Checklist**
>
```
Time limit per vector: 45 minutes. If stuck → STOP → go through this list.

☐ 1.  Did full port scan finish? (-p- not just top 1000)
☐ 2.  Did UDP scan run? (SNMP=161 especially)
☐ 3.  Read ALL web page source code? (Ctrl+U in browser)
☐ 4.  Checked robots.txt, /.git, /.env, /backup?
☐ 5.  Tried ALL found credentials on ALL services?
☐ 6.  Default credentials tried? (admin:admin, admin:password, user:user)
☐ 7.  Exact version numbers googled for CVEs?
☐ 8.  searchsploit run on every service+version?
☐ 9.  All SMB shares checked and files downloaded?
☐ 10. SQL injection tested on every input field?
☐ 11. LFI tested on every file/page parameter?
☐ 12. linpeas/winpeas output fully read? (especially yellow/red)
☐ 13. sudo -l, SUID, capabilities, cron all checked?
☐ 14. Interesting file search done? (.conf, .bak, history files)
☐ 15. Is there a simpler path I'm overthinking?


```


### [ ] AD-Specific Tips

> [!EXAMPLE]
> **AD-Specific Tips**
>
```
☐ Start with provided creds → BloodHound FIRST (shows the path)
☐ Check ALL user descriptions for passwords (very common in OSCP)
☐ Check SYSVOL/GPP within first 10 minutes
☐ Kerberoast + AS-REP roast with initial creds immediately
☐ Password reuse is extremely common: found hash/pass → spray everywhere
☐ BloodHound query "Shortest Path to DA" → follow it literally
☐ Any GenericAll/WriteDACL/GenericWrite ACE → exploit immediately
☐ Check MSSQL linked servers — lateral movement via SQL is common
☐ Check if MSSQL service account has domain privileges
☐ nxc --users finds more than BloodHound sometimes
☐ After owning MS01 → re-run BloodHound from inside (catches more)


```


### [ ] Common Rabbit Holes (Avoid These)

> [!EXAMPLE]
> **Common Rabbit Holes (Avoid These)**
>
```
✗ Kernel exploits before trying any other method
✗ SSH brute force with rockyou (10M entries = too slow)
✗ Ignoring UDP entirely (SNMP community = creds/usernames)
✗ Not trying found creds on every other service
✗ Fuzzing for hours when page is static (no dynamic params)
✗ Spending >45 min on one attack vector
✗ Assuming no MSSQL linked servers without checking
✗ Forgetting PS history file (ConsoleHost_history.txt)
✗ Not checking web.config / app.config files for DB creds
✗ Giving up without trying GTFObins on EVERY SUID binary


```


---

