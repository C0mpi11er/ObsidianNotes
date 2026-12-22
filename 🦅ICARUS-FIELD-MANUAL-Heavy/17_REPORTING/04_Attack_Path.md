# 04 — Attack Path
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ REPORT_HUB]]

> [!TLDR]
> **WHEN:** Writing the report — reconstruct the end-to-end chain from first access to objective.
>
> **FLOW:** ORDER THE STEPS → TIE EACH TO EVIDENCE → SHOW PRIV TRANSITIONS → DIAGRAM
>
> **PRIMARY CHECKS:** each hop has entry point, action, result, evidence ref
>
> **GOAL:** A clear narrative + diagram showing exactly how compromise happened and where to break the chain.

## WHEN
After the engagement, assembling the technical narrative of [[06_Final_Report]].

## CHECK
- Is every hop accounted for (no "and then I was admin" gaps)?
- Does each step cite its evidence ([[02_Evidence]])?
- Are privilege transitions explicit (www-data → user → root → DA)?

## COMMAND
```text
Example chain:
  Web (SQLi) ──▶ creds in DB ──▶ SSH as svc ──▶ sudo misconfig ──▶ root
      │              │              │               │
   finding-1      finding-2      finding-3       finding-4   (each → evidence ref)
```

## OUTPUT
A step-by-step attack path (text + diagram) mapping each hop to its evidence and the control that failed.

## NEXT
- Mark the **single cheapest fix** that breaks the chain → feeds remediation in [[06_Final_Report]]
- Render the diagram on a Whiteboard if useful for the client debrief.

## ALTERNATIVE
> [!TIP]
> Always highlight the **weakest link** — the one fix (patch, config, password) that would have stopped the whole chain. Clients act on that far more than on a flat list of findings.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ REPORT_HUB]]  ·  Manual home → [[README]]

