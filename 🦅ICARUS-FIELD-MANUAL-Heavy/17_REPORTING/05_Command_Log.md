# 05 — Command Log
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ REPORT_HUB]]

> [!TLDR]
> **WHEN:** Continuously — keep a timestamped record of every command run against every target.
>
> **FLOW:** AUTO-LOG SESSION → TAG BY HOST → PRESERVE TIMESTAMPS → ARCHIVE
>
> **PRIMARY CHECKS:** `script` / tmux logging running · per-host separation
>
> **GOAL:** A complete, timestamped command history for reproducibility, deconfliction, and the report appendix.

## WHEN
From the first command of the engagement to the last. This also protects you: if an incident is raised, your log proves what you did and when.

## CHECK
- Is a session logger running in every shell/tab?
- Can you tell which commands hit which host?
- Are timestamps preserved?

## COMMAND
```bash
# Full typescript with timing
script -q -f --timing=time.log session_$(date +%F_%H%M).log

# Timestamp every bash history entry (add to ~/.bashrc)
export HISTTIMEFORMAT='%F %T  '

# tmux: log a pane
# (prefix) : then  pipe-pane -o 'cat >> ~/logs/#W-#P.log'
```

## OUTPUT
Per-session `.log` files with timing — a defensible, replayable record.

## NEXT
- Fold into evidence → [[02_Evidence]]
- Appendix of the report → [[06_Final_Report]]

## ALTERNATIVE
> [!WARNING]
> Keep logs **off** the target (local to your attack box). Writing your command log onto the victim both pollutes evidence and hands a blue team your entire playbook.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ REPORT_HUB]]  ·  Manual home → [[README]]

