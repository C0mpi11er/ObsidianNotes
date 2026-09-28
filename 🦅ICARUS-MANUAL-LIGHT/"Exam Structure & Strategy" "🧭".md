
## 🧭 Phase 0: Exam Structure & Strategy

> [!TLDR]
> **MISSION CONTROL**
> Lock in the scoring model, time budget, Metasploit restriction, and evidence workflow before attacking.
>


### [ ] Point Breakdown

> [!EXAMPLE]
> **Point Breakdown**
>
```
AD Set (3 machines):       40 pts total
  ├─ MS01 (entry point):   10 pts → local.txt  [PROVIDED CREDS = foothold here]
  ├─ MS02 (pivot target):  10 pts → local.txt  [reached via MS01]
  └─ DC01 (domain admin):  20 pts → proof.txt  [requires DA / SYSTEM]

Standalone Box 1:          20 pts (local.txt = 10 + proof.txt = 10)
Standalone Box 2:          20 pts (local.txt = 10 + proof.txt = 10)
Standalone Box 3:          20 pts (local.txt = 10 + proof.txt = 10)

TOTAL:                     100 pts | PASS: ≥ 70 pts


```


> [!ATTENTION]
> **ASSUMED BREACH**
> The exam starts the AD set with valid domain credentials; treat this as an authenticated enumeration problem.
>
>
> `Username: stephanie / Password: Password123 / Domain: corp.local / DC IP: 192.168.x.x`
>
> [!TLDR]
> **AD START STATE**
> You begin inside the network as a low-privileged domain user. Enumerate → escalate → lateral move → Domain Admin → DC.
>
>
> Your job: enumerate → escalate → lateral move → DA → DC


### [ ] Time Strategy (23h 45min)

> [!EXAMPLE]
> **Time Strategy (23h 45min)**
>
```
Hour 0-0:30   Setup: VPN, loot dirs, /etc/hosts, nmap all targets in parallel
Hour 0:30-4:  ATTACK AD SET FIRST — 40 pts guaranteed path
              ├── Enumerate with provided creds (BloodHound, nxc, LDAP)
              ├── Low-hanging fruit: Kerberoast, AS-REP, descriptions, shares
              ├── Lateral MS01 → MS02 → DC
              └── Screenshot every proof immediately
Hour 4-8:     Standalone Box 1 (pick easiest from nmap results)
Hour 8-13:    Standalone Box 2
Hour 13-18:   Standalone Box 3
Hour 18-22:   Revisit stuck machines with fresh eyes
Hour 22-23:   Final screenshots, verify all proofs readable, report notes


```


### [ ] Minimum Pass Scenarios

> [!EXAMPLE]
> **Minimum Pass Scenarios**
>
```
Scenario A (Recommended): Full AD (40) + 2 full standalones (40)          = 80 ✓
Scenario B:                Full AD (40) + 1 full (20) + 1 partial (10)    = 70 ✓
Scenario C:                Full AD (40) + 2 local.txt (10+10) + 1 root    = 70 ✓
Scenario D (No AD):        3 full standalones (60) + AD partial (10)       = 70 ✓
Scenario E:                2 full standalones (40) + full AD (40) - 10 err = 70 ✓


```


### [ ] Metasploit Rule

> [!EXAMPLE]
> **Metasploit Rule**
>
```
✓ msfvenom        → use freely for payload generation on ALL machines
✓ Metasploit      → use fully on EXACTLY 1 machine (your choice)
✗ Metasploit      → CANNOT use on more than 1 machine
✓ Manual exploits → use on everything


```


---

