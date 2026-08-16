---
tags:
  - cpts
  - methodology
  - pentesting-rules
  - best-practices
date: "2026-08-16"
status: complete
difficulty: beginner
---

# 🏆 Golden Rules of Pentesting

> [!ABSTRACT] Overview
> These principles apply throughout every engagement. Violating them is the **#1 cause** of exam and real-world failures.

---

## 🧠 Methodology Rules

> [!ATTENTION] Core Engagement Principles
> 1. **Enumerate EVERYTHING before you exploit ANYTHING.** Do not jump to exploitation the moment you see a service. A missed open port or misconfiguration could be the real attack path.
> 2. **Work methodically, phase by phase.** Jumping ahead wastes time and causes you to miss critical findings.
> 3. **Document as you go.** Never trust your memory. Screenshot every important finding immediately.
> 4. **When stuck, go back to enumeration.** 90% of the time the answer is already in your scan output — you missed something.
> 5. **Run full port scans, not just top-1000.** Many services run on non-standard ports intentionally.
> 6. **Always check UDP.** SNMP (161), TFTP (69), and DNS (53) live on UDP and are often missed.
> 7. **Re-enumerate after every privilege escalation.** New access = new attack surface.
> 8. **Try the simple things first.** Default credentials, anonymous logins, and version-specific public exploits are found far more often than complex 0-days.
> 9. **Don't burn tools unnecessarily.** Save noisy or destructive tools (`sqlmap`, `hydra` at high threads) for when you have a confirmed lead.
> 10. **Keep a checklist ticked off per host.** If you didn't run a check, assume it wasn't done.

