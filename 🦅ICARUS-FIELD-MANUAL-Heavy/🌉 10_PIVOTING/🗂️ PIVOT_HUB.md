# 🌉 PIVOTING — HUB

> [!TLDR] The job
> **Reach the subnets the compromised host can see but you can't.**
>
> 🔄 Flow → [[🔄 00_PIVOT_WORKFLOW]]  ·  📋 Cheatsheet → [[📋 06_Port-Forwarding-Cheatsheet]]  ·  🏠 [[README]]

---

## 🚀 FIRST MOVES

> [!example]
> 1. 🗺️ Map the far side — new interfaces, ARP, routes → [[🗺️ 01_Network_Discovery]]
> 2. 🔄 Stand up the tunnel → [[🔄 00_PIVOT_WORKFLOW]]
> 3. 🍘 Spray known creds into the new range → [[🍘 CrackMapExec-Flow]]
> 4. 🔁 Loop the kill chain from [[🗂️ ENUM_HUB]]

---

## 🧭 PICK YOUR TUNNEL

> [!oracle]- "Which one should I use?" (expand)
> | Situation | Tool | Note |
> | :--- | :--- | :--- |
> | Have SSH, need one service | `ssh -L` | [[🔐 02_SSH_Tunneling]] |
> | Have SSH, need whole subnet | `ssh -D` + proxychains | [[🔐 02_SSH_Tunneling]] · [[🧦 05_Proxychains_Socks_Sshuttle]] |
> | Can't reach pivot, it reaches you | `ssh -R` / chisel reverse | [[🔐 02_SSH_Tunneling]] · [[🧅 04_Chisel]] |
> | Want native SYN/UDP/ICMP scans | **Ligolo-Ng** | [[🦎 03_Ligolo-NG]] |
> | HTTP-only egress, no SSH | **Chisel** | [[🧅 04_Chisel]] |
> | Transparent route, have root | **sshuttle** | [[🧦 05_Proxychains_Socks_Sshuttle]] |
> | Bounce one TCP port | **socat** | [[🧦 05_Proxychains_Socks_Sshuttle]] |
> | DNS/ICMP-only egress | dnscat2 / icmptunnel | [[📋 06_Port-Forwarding-Cheatsheet]] |
> | Windows, no OpenSSH | plink / netsh / chisel.exe | [[📋 06_Port-Forwarding-Cheatsheet]] |

> [!warning] The SOCKS tax
> Through any SOCKS proxy (ssh -D, chisel SOCKS, msf): **`nmap -sT -Pn -n` only** — no SYN/UDP/ICMP. Need those → **[[🦎 03_Ligolo-NG]]**.

---

## 🗺️ ALL PIVOTING NOTES
> [!note]- Expand
> [[🔄 00_PIVOT_WORKFLOW]] · [[🗺️ 01_Network_Discovery]] · [[🔐 02_SSH_Tunneling]] · [[🦎 03_Ligolo-NG]] · [[🧅 04_Chisel]] · [[🧦 05_Proxychains_Socks_Sshuttle]] · [[📋 06_Port-Forwarding-Cheatsheet]]
> Command-only quick refs: [[Ligolo-NG============COMMANDS]] · [[Socat]]

> [!tip] After the tunnel is up
> Re-run enumeration against the new range ([[🗂️ ENUM_HUB]]), spray creds ([[🍘 CrackMapExec-Flow]]), and catch shells through a listener/relay.

> [!INFO] 🗂️ Navigation
> 🏛️ [[🏛️ HOME]] · [[🦅ICARUS-FIELD-MANUAL-Heavy/README|Field Manual]] · [[🗺️ MASTER-INDEX]]
