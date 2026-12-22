# 📖 Active Directory Trusts — Primer
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ AD_HUB]]

> [!TLDR]
> **WHEN:** You've compromised one domain and need to know whether that access can reach another domain or forest before attempting a trust attack.
>
> **FLOW:** ENUMERATE TRUSTS → DIRECTION → TRANSITIVITY → SID FILTERING → PICK ATTACK
>
> **PRIMARY CHECKS:** `Get-DomainTrustMapping` · `Get-ADTrust -Filter *` · `netdom query trust`
>
> **GOAL:** Read a trust correctly so you choose the right escalation (ExtraSids, cross-forest Kerberoast, foreign ACL) instead of guessing.

## 🎯 OBJECTIVE
Build the model you need *before* running a trust attack. Direction, transitivity, and SID filtering together tell you whether a path like ExtraSids is even possible. The lab forest is `INLANEFREIGHT.LOCAL` with child `LOGISTICS.INLANEFREIGHT.LOCAL` and a separate forest `FREIGHTLOGISTICS.LOCAL`. Hands-on attacks live in [[🌳 19_Trusts]] and [[🌲 _Xross_Forest_Abuse]].

---

# 🧱 01 — CORE CONCEPTS

| Term | Meaning |
|---|---|
| **Domain** | One security boundary with its own DCs, users, and `krbtgt`. |
| **Tree** | Domains sharing a contiguous namespace (`inlanefreight.local`, `logistics.inlanefreight.local`). |
| **Forest** | Trees sharing a schema + global catalog — the **real** security boundary. |
| **Trust** | A link letting principals in one domain authenticate to another. |

> [!INFO]
> The **forest**, not the domain, is the security boundary. A child-domain `krbtgt` compromise can escalate to the whole forest because of how intra-forest trusts treat SID history.

---

# 🧭 02 — DIRECTION & TRANSITIVITY

```text
   Domain A  ──────────────▶  Domain B      (A "trusts" B)
   (trusting)                 (trusted)
   Access flows the OTHER way:  users in B ──▶ resources in A
```

| Property | Options |
|---|---|
| **Direction** | One-way (A trusts B) or Two-way / bidirectional |
| **Transitivity** | Transitive (extends to further trusts) or Non-transitive (that link only) |

- **Parent-Child / Tree-Root** (intra-forest): two-way, transitive, auto-created.
- **External**: between domains in different forests; non-transitive by default.
- **Forest**: between two forest roots; transitive within each forest.
- **Shortcut**: speeds auth between distant domains in the same forest.

---

# 🛡️ 03 — SID FILTERING (THE GATEKEEPER)

> [!WARNING]
> SID filtering strips SIDs from outside the trusted domain out of a ticket's `SIDHistory` as it crosses the trust — it's what *should* stop the ExtraSids / SID-History attack.

- **Intra-forest (Parent-Child):** SID filtering **off by default** → ExtraSids works. This is why a child `krbtgt` → Enterprise Admin.
- **Cross-forest (Forest/External):** SID filtering **on by default** → injected foreign SIDs are dropped → prefer cross-forest Kerberoasting or foreign-principal ACL abuse.

> [!CHECK]
> - [ ] Intra-forest (parent-child)? → SID filtering likely off → **ExtraSids viable** → [[🌳 19_Trusts]]
> - [ ] Cross-forest? → SID filtering likely on → **cross-forest Kerberoast / foreign ACL** → [[🌲 _Xross_Forest_Abuse]]

---

# 🔎 04 — ENUMERATION

```powershell
# PowerView — map the whole trust mesh
Get-DomainTrust
Get-DomainTrustMapping
Get-DomainForeignGroupMember -Domain logistics.inlanefreight.local

# Native AD module
Get-ADTrust -Filter *
```
```cmd
:: netdom (built-in, OpSec-friendly)
netdom query /domain:inlanefreight.local trust
netdom query /domain:inlanefreight.local dc
```

---

# 🗺️ 05 — EXAM MENTAL MODEL

```text
TRUST DECISION
│
├── 1. Enumerate        → Get-DomainTrustMapping / netdom query trust
├── 2. Direction?       → who can reach whom
├── 3. Intra-forest?
│      ├── YES (child)  → SID filtering OFF → ExtraSids Golden Ticket → [[🌳 19_Trusts]]
│      └── NO (forest)  → SID filtering ON  → Kerberoast / foreign ACL → [[🌲 _Xross_Forest_Abuse]]
└── 4. Execute the matching attack note
```

---

# 🧠 06 — MUST REMEMBER

> [!ABSTRACT]
> **Direction is inverted from access**, and **the forest is the boundary, not the domain.** Intra-forest trusts don't filter SIDs by default — the single fact that makes child→parent Golden Ticket escalation (ExtraSids) possible. Cross-forest trusts filter SIDs, so pivot to Kerberoasting or foreign-principal ACL abuse.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ AD_HUB]]  ·  Manual home → [[README]]

