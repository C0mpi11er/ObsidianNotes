# 🗺️ 01_Network_Discovery
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ PIVOT_HUB]]

> [!CHECK] Key Objectives
> 1. **Enumerate internal network** - identify hosts, services, attack vectors.
> 2. **Document findings** for later use.
> 3. **Find domain user account** or SYSTEM access on a domain-joined host.

---

## 📡 1. Passive Network Analysis

> [!EXAMPLE] Wireshark Traffic Capture
> Monitor network traffic to identify hosts and services without sending packets.
> ```bash
> # Start Wireshark GUI
> sudo -E wireshark
> 
> # Command line alternative
> sudo tcpdump -i ens224
> ```
> **Key Findings:**
> - **ARP packets** reveal active hosts: `172.16.5.5`, `172.16.5.25`, `172.16.5.50`, `172.16.5.100`, `172.16.5.125`.
> - **MDNS queries** reveal hostnames: `ACADEMY-EA-WEB01.local`.

> [!EXAMPLE] Responder Passive Analysis
> Analyze LLMNR, NBT-NS, and MDNS traffic passively (no poisoning).
> ```bash
> # Passive analysis mode
> sudo responder -I ens224 -A
> ```
> **Benefits:** Non-intrusive reconnaissance, discovers additional hosts not seen in basic scans, identifies naming conventions and network structure.

---

## 🎯 2. Active Host Discovery

> [!EXAMPLE] FPing Network Sweep
> ICMP sweep to identify live hosts quickly.
> ```bash
> # Quick ICMP sweep with summary
> fping -asgq 172.16.5.0/23
> ```
> 
> **Example Output:**
> ```text
> 172.16.5.5
> 172.16.5.25
> 172.16.5.50
> 172.16.5.100
> 172.16.5.125
> 172.16.5.200
> 172.16.5.225
> 172.16.5.238
> 172.16.5.240
> 
>      510 targets
>        9 alive
>      501 unreachable
> ```
> 
> **Flags Explained:**
> - `-a` : Show targets that are alive
> - `-s` : Print stats at end of scan  
> - `-g` : Generate target list from CIDR
> - `-q` : Quiet (don't show per-target results)

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ PIVOT_HUB]]  ·  Manual home → [[README]]

