# 🧠 Business Logic Vulnerabilities
> 🏛️ [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]

> [!TLDR]
> **WHEN:** The app's *rules* can be broken by using it in ways the developers assumed nobody would — valid requests, invalid intent.
>
> **FLOW:** UNDERSTAND THE WORKFLOW → FIND ASSUMPTIONS → VIOLATE THEM → MEASURE IMPACT
>
> **PRIMARY CHECKS:** negative/huge values · skip steps · tamper trusted client data · abuse edge cases
>
> **GOAL:** Buy for free, escalate privilege, or bypass a control the UI "enforced".

---

## 🎯 OBJECTIVE

Business-logic flaws aren't injections — every request is technically valid. They arise from **flawed assumptions**: that users follow the intended sequence, that the client won't tamper with "trusted" values, that inputs stay in sensible ranges. You find them by understanding the workflow, then asking "what if I don't play along?"

---

# 🔎 01 — METHODOLOGY

> [!CHECK]
> For each workflow (checkout, transfer, registration, discount):
> - [ ] What does each step *assume* about the previous one?
> - [ ] Which values does the server take from the **client** without re-checking?
> - [ ] What happens at the **edges** — 0, negative, huge, empty, duplicate, out-of-order?

---

# 💥 02 — COMMON PATTERNS

## Numeric / quantity abuse
```text
quantity = -1           → refund / negative total
price sent by client    → change 1000 → 1
quantity = 99999999     → integer overflow / stock logic break
currency / rounding      → exploit float rounding over many items
```

## Flow / step manipulation
```text
- Skip steps: go straight to /order/confirm without /payment
- Re-apply a one-time discount code repeatedly
- Reorder steps so validation in step 2 never runs
- Complete purchase, then cancel payment but keep goods
```

## Trusting client-controlled state
```text
- Hidden fields: isAdmin, role, price, userId in the form/JSON
- Re-use another user's workflow token mid-flow (ties into access control)
- Change email/role during a multi-step "update profile"
```

## Edge cases & limits
```text
- Register 'admin ' (trailing space) to collide with 'admin'
- Length limits that truncate — 'attacker@target.com.evil' → '@target.com'
- Race the "redeem once" check (see Race Conditions)
```

> [!WHEN]
> Any value you can see in Burp that the server *doesn't recompute* — price, total, role, discount, account balance — is a candidate. Change it and see if the server believes you.

---

# 🧪 03 — VERIFICATION

> [!SUCCESS]
> You complete a transaction the app's rules should forbid — a negative/zero price order, an infinitely reused coupon, an admin role granted, or a step-skipping purchase. Impact is business impact: money, privilege, or data.

---

# 🛡️ 04 — DEFENSE

| Control | Why |
|---|---|
| Server-side recompute | Never trust client-sent price/total/role/quantity |
| Enforce workflow order | Validate state transitions server-side |
| Validate domain constraints | Reject negative/absurd values; sane bounds |
| Think like an attacker in design | Threat-model each workflow's assumptions |

---

# ⚡ 05 — QUICK REFERENCE

| Pattern | Test |
|---|---|
| Price/qty tamper | edit value in Burp, send 1 or -1 |
| Step skip | request final endpoint directly |
| Coupon reuse | replay discount request |
| Hidden field | flip `role`/`isAdmin`/`price` |
| Edge values | 0, negative, huge, empty, whitespace |

---

# 🧠 06 — MUST REMEMBER

> [!ABSTRACT]
> **No scanner finds these — only understanding does.** Map the intended workflow, list the assumptions baked into it, then break each one with a perfectly valid request. The recurring theme: the server trusts a value the client controls, or trusts that you followed the steps in order. Don't.

---

# 🧰 OPERATOR ARSENAL

### Value-tamper bank (in Burp)
```text
price / total / amount         → 1, 0, -1, 0.01, 9999999
quantity                        → -1, 0, 99999999 (overflow)
currency / discount code        → reuse, stack, negative
role / isAdmin / userId          → flip in body/JSON/hidden field
step token / stage               → skip, reorder, replay
email / username on update       → swap to victim's mid-flow
```
### Patterns that pay
```text
- Buy with negative quantity → credit/refund
- Apply one-time coupon N times (also see 🏁 Race-Conditions)
- Skip payment step: POST /order/confirm directly
- Register 'admin ' (trailing space) / unicode lookalikes to collide
- Length truncation: attacker@target.com.evil → @target.com
```

# ✅ ENGAGEMENT CHECKLIST
> [!CHECK]
> - [ ] Mapped each workflow + its hidden assumptions
> - [ ] Found every value the server trusts from the client (price/role/qty)
> - [ ] Tested edges: 0 / negative / huge / empty / whitespace / duplicate
> - [ ] Tried skipping / reordering / replaying steps
> - [ ] Quantified business impact (money / privilege / data)

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[PortSwigger_WebSecurity/README|Web Security]]
