# 02 — Evidence
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ REPORT_HUB]]

> [!TLDR]
> **WHEN:** Throughout the engagement — capture evidence the moment you achieve something, not afterward from memory.
>
> **FLOW:** CAPTURE → LABEL → HASH → ORGANIZE BY FINDING
>
> **PRIMARY CHECKS:** screenshot + command + output + timestamp per step
>
> **GOAL:** A complete, verifiable evidence trail that lets anyone reproduce each finding.

## WHEN
At every step that matters: discovery, exploitation, privesc, objective. Evidence you didn't capture live is usually gone.

## CHECK
- Does each finding have: the command, the output, a screenshot, and a timestamp?
- Is sensitive data redacted where required by scope?
- Is each file named so you know which finding it belongs to?

## COMMAND
```bash
# Record the whole terminal session automatically
script -q engagement_$(date +%F).log       # 'exit' to stop
# or tmux logging / asciinema for replayable sessions

# Hash each evidence artifact
sha256sum evidence/* > evidence/HASHES.txt
```

## OUTPUT
An organized `evidence/` tree (one folder per host/finding) with hashed, timestamped artifacts.

## NEXT
- Visuals → [[03_Screenshots]]
- Commands log → [[05_Command_Log]]
- Build the narrative → [[04_Attack_Path]] → [[06_Final_Report]]

## ALTERNATIVE
> [!TIP]
> Run `script` or `tmux` logging from the first minute. Re-deriving exact commands and outputs the night before the report is due is the classic avoidable disaster.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ REPORT_HUB]]  ·  Manual home → [[README]]

