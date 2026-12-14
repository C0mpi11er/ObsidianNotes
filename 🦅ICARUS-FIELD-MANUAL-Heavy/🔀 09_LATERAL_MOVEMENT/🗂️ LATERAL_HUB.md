# 🔀 LATERAL MOVEMENT — HUB

> [!TLDR] The job
> **One set of creds → every reachable host.** Spray, then execute.
>
> 🍘 Flow → [[🍘 CrackMapExec-Flow]]  ·  🏠 [[README]]

---

## 🧭 EXEC METHOD → NOTE

> [!question]- How do I land code on the remote host? (expand)
>
> | Method | Note |
> | :--- | :--- |
> | Mass validate + spray creds | [[🍘 CrackMapExec-Flow]] · [[🛜 NXC]] |
> | SMB service exec | [[🐧 05_PsExec]] |
> | WMI (quieter) | [[🧙‍♂️ 04_WMIexec]] |
> | Interactive desktop | [[🖥️ 03_RDP]] |

---

> [!danger] The spread reflex
> Got any NTLM hash or password? Before cracking, blast it across the subnet: `nxc smb <range> -u user -H <hash>`. A `(Pwn3d!)` anywhere = new foothold. Feed results back into [[🗂️ CREDS_HUB]] and [[🗂️ AD_HUB]].

> [!tip] Double-hop wall?
> If WinRM/PSRemoting creds "work" but you can't reach the next hop, that's the Kerberos double-hop. Fix → [[🚧 _Kerberos_double_hop_issue]].
