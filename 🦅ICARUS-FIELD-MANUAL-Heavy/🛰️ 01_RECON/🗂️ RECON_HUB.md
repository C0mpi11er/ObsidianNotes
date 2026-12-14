# 🛰️ RECON — HUB

> [!TLDR] The job
> **Find everything alive and listening.** Breadth first, then depth into [[🗂️ ENUM_HUB]].
>
> 🔄 Flow → [[🔄 Recon_flow]]  ·  🏠 [[README]]

---

## 🚀 FIRST MOVES

> [!example]
> 1. 📡 Host discovery → [[📡 01_Host_Discovery]]
> 2. 🚪 Full TCP + top-port version scan → [[🚪 02_Port_Discovery]]
> 3. 🛠️ Service detail → [[🛠️ 03_Service_Enumeration]]
> 4. 🌊 Don't forget UDP (SNMP/IPMI) → [[🌊 04_UDP]]

---

## 🗺️ ALL RECON NOTES

> [!note]- Expand
> [[🔄 Recon_flow]] · [[📡 01_Host_Discovery]] · [[🚪 02_Port_Discovery]] · [[🛠️ 03_Service_Enumeration]] · [[🌊 04_UDP]] · [[📇 05_DNS]] · [[🌐 06_OSINT]] · [[🗺️ 07_Attack_Surface]]

> [!tip] Keep nmap moving while you work
> Launch `-p-` and immediately start on the top ports it already found. Idle scanning is wasted clock. Every open port → its note in [[🗂️ ENUM_HUB]].
