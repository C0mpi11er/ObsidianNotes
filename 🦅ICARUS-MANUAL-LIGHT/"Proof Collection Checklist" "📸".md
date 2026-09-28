
## 📸 Proof Collection Checklist

> [!SUCCESS]
> **PROOF = POINTS**
> Every shell is not automatically a point. Capture the required flag/proof, identity, hostname/IP, and readable evidence.
>


### [ ] Required Screenshot Per Machine

> [!EXAMPLE]
> **Required Screenshot Per Machine**
>
```
# ── Linux local.txt (unprivileged user) ─────────────────────
cat /home/<USERNAME>/local.txt && whoami && id && hostname && ip addr show

# ── Linux proof.txt (root) ───────────────────────────────────
cat /root/proof.txt && whoami && id && hostname && ip addr show

# ── Windows local.txt (low-priv user) ───────────────────────
type C:\Users\<USERNAME>\Desktop\local.txt & whoami & hostname & ipconfig

# ── Windows proof.txt (SYSTEM / Administrator) ───────────────
type C:\Users\Administrator\Desktop\proof.txt & whoami & hostname & ipconfig /all
# If SYSTEM:
type C:\Users\Administrator\Desktop\proof.txt & whoami /all & hostname & ipconfig

# ── AD MS01 local.txt ────────────────────────────────────────
# Same as above depending on OS

# ── AD MS02 local.txt ────────────────────────────────────────
# Same as above

# ── AD DC proof.txt (Domain Admin / SYSTEM on DC) ────────────
type C:\Users\Administrator\Desktop\proof.txt & whoami & net group "Domain Admins" /domain & hostname & ipconfig

```


### [ ] Proof File Locations Reference
> [!SUCCESS]
> **EVIDENCE CHECKPOINT**
> Capture the proof now, then verify it is readable and tied to the correct host.
>

> [!EXAMPLE]
> **Proof File Locations Reference**
>
```
Linux:
    /root/proof.txt           ← requires root
    /home/<user>/local.txt    ← requires user access

Windows:
    C:\Users\Administrator\Desktop\proof.txt  ← requires admin/SYSTEM
    C:\Users\<user>\Desktop\local.txt         ← requires user
    Also check: Documents, root of C:\

If not found:
    Linux:  find / -name "*.txt" 2>/dev/null | xargs grep -l "OS{" 2>/dev/null
    Windows: dir /s /b C:\local.txt C:\proof.txt 2>nul
             dir /s /b C:\*.txt 2>nul | findstr "local\|proof"


```


### [ ] Final Verification Before Ending Exam

> [!EXAMPLE]
> **Final Verification Before Ending Exam**
>
```
POINTS TRACKER:
☐ AD MS01  — local.txt  = 10 pts  |  Flag: ____________  | Screenshot: ☐
☐ AD MS02  — local.txt  = 10 pts  |  Flag: ____________  | Screenshot: ☐
☐ AD DC    — proof.txt  = 20 pts  |  Flag: ____________  | Screenshot: ☐
☐ Box1     — local.txt  = 10 pts  |  Flag: ____________  | Screenshot: ☐
☐ Box1     — proof.txt  = 10 pts  |  Flag: ____________  | Screenshot: ☐
☐ Box2     — local.txt  = 10 pts  |  Flag: ____________  | Screenshot: ☐
☐ Box2     — proof.txt  = 10 pts  |  Flag: ____________  | Screenshot: ☐
☐ Box3     — local.txt  = 10 pts  |  Flag: ____________  | Screenshot: ☐
☐ Box3     — proof.txt  = 10 pts  |  Flag: ____________  | Screenshot: ☐

TOTAL:      /100   |   PASS THRESHOLD: 70

PRE-REPORT CHECKS:
☐ All screenshots show: flag + whoami + hostname + IP
☐ Notes detailed enough to recreate each attack step
☐ All commands documented for 24hr report
☐ No Metasploit used on more than 1 machine
☐ Report started / template ready


```


---

