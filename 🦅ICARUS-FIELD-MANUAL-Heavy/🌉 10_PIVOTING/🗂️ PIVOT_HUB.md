# 🌉 PIVOTING — HUB

> [!TLDR] The job
> **Reach the subnets the compromised host can see but you can't.**
>
> 🔄 Flow → [[🔄 00_PIVOT_WORKFLOW]]  ·  🏠 [[README]]

---

## 🚀 FIRST MOVES

> [!example]
> 1. 🗺️ Map the far side — new interfaces, ARP, routes → [[🗺️ 01_Network_Discovery]]
> 2. 🔄 Stand up the tunnel → [[🔄 00_PIVOT_WORKFLOW]]
> 3. 🍘 Spray known creds into the new range → [[🍘 CrackMapExec-Flow]]
> 4. 🔁 Loop the kill chain from [[🗂️ ENUM_HUB]]

---

> [!tip] Tool picker
> - **Ligolo-ng** — cleanest full-subnet access (interface + route). Default choice.
> - **Chisel** — fast SOCKS when you just need proxychains.
> - **SSH -L/-D** — already-have-SSH, no uploads needed.
