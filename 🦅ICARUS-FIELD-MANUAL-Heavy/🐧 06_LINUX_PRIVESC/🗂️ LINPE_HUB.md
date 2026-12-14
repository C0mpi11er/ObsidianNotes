# 🐧 LINUX PRIVESC — HUB

> [!TLDR] The job
> **Low-priv shell → root.** Enumerate loud, pick the first clean lane, escalate.
>
> 📜 Checklist → [[📜  Linux Privilege Escalation Checklist]]  ·  🔝 Auto → [[🔝LinPeas-Flow]]  ·  🏠 [[README]]

---

## 🚀 FIRST MOVES

> [!example]
> 1. ⚡ Quick manual enum first — `id`, `sudo -l`, `uname -a`, SUID sweep → [[⚡ 00_QUICK_ENUM]]
> 2. 🔝 Then let LinPEAS confirm → [[🔝LinPeas-Flow]]
> 3. 🎯 Match the top finding to a lane below. `sudo -l` and SUID are the two fastest wins — check them before anything else.

---

## 🧭 FINDING → LANE

> [!question]- What did enum give me? (expand)
>
> | Finding | Lane |
> | :--- | :--- |
> | `sudo -l` shows something | [[🦸 01_SudoRights Abuse]] (→ GTFOBins) |
> | SUID binary | [[🆔 02_SUID]] (→ GTFOBins) |
> | Capability (`cap_setuid`…) | [[🧢 03_Capabilities]] |
> | Writable cron / script | [[⏰ 04_Cron]] |
> | Weak service / writable unit | [[⚙️ 05_Services]] |
> | Writable `$PATH` dir | [[🛣️ 08_Path_Hijacking]] |
> | Wildcard in root cmd (`tar *`) | [[🃏 11_Wildcards]] |
> | In `docker` group | [[🐳 15_Docker]] |
> | In `lxd`/`lxc` group | [[📦 16_LXD]] |
> | Kubernetes present | [[☸️ 17_Kubernetes(k8)]] |
> | Member of interesting group | [[👥 _Groups]] |
> | Restricted shell (rbash) | [[⛓️ 18_Restricted_Shells]] |
> | Nothing but an old kernel | kernel 0-days below |

---

## 🧨 KERNEL / 0-DAY (when config is clean)

> [!danger] Last resort — match the kernel, then fire
> - 🚰 Dirty Pipe (5.8–5.16) → [[🚰 _Dirty_Pipe]]
> - 👮 PwnKit / Polkit (pkexec) → [[👮 13_Polkit]]
> - 🧱 Netfilter → [[🧱 20_Netfiltter]]
> - 🌽 General kernel → [[🌽 14_Kernel]]  ·  sudo CVEs → [[_Sudo_CVE]]

---

## 🔗 INTERNAL-BASED (hijacking)

> [!note]- Expand
> [[🐍 09_Py_Library_Hijacking]] · [[📦 _Shared_Object_Hijacking]] · [[🔗 _Shared_Lib]]

---

> [!tip] Before you reach for a kernel exploit
> 95% of boxes fall to `sudo -l`, SUID, cron, or a group. Kernel 0-days are noisy and can crash the box — exhaust config-based lanes first. Stuck? → [[🆘 05_WHEN_STUCK]]. Hardening view → [[🛡️ 12_Hardening_linux]].
