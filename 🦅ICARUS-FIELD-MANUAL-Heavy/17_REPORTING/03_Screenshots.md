# 03 — Screenshots
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ REPORT_HUB]]

> [!TLDR]
> **WHEN:** Capturing proof and reproduction steps — a good screenshot is self-contained and unambiguous.
>
> **FLOW:** SET CONTEXT → CAPTURE → ANNOTATE → NAME CONSISTENTLY
>
> **PRIMARY CHECKS:** identity + host + IP + action visible in frame
>
> **GOAL:** Screenshots a reader can trust without extra explanation.

## WHEN
Every milestone and every finding you'll write up.

## CHECK
- Is the attacker context visible (`whoami`, hostname, IP, target)?
- Is the relevant command **and** its output both in frame?
- Is anything sensitive that must be redacted?

## COMMAND
```bash
# Keep terminal context in the prompt so it's in every shot
export PS1='\u@\h [\w] \D{%F %T} \$ '
# Linux capture
flameshot gui        # annotate inline
scrot -s shot.png    # quick region grab
```

## OUTPUT
Annotated images where the proof and its context live in a single frame.

## NEXT
- File them with the rest → [[02_Evidence]]
- Reference them in the write-up → [[01_Finding_Template]] / [[06_Final_Report]]

## ALTERNATIVE
> [!TIP]
> Put date/time and host in the shell prompt (`PS1`) so **every** screenshot is self-dating. Redact with solid boxes, never blur — blur can be reversed.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ REPORT_HUB]]  ·  Manual home → [[README]]

