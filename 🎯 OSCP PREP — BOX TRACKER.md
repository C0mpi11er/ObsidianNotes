# 🎯 OSCP PREP — BOX TRACKER
> 🏛️ [[🏛️ HOME]]

> [!TLDR] Your personal, tickable OSCP practice tracker — no more digging through a Google Sheet. Curated from **TJ Null's NetSecFocus Trophy Room**, grouped by difficulty, OS-tagged, with Active Directory flagged (your priority). **Click a box in reading/live-preview mode to mark it done.** ✅ 🗂️ Section hub → [[🗂️ START_HUB]] · Related → [[🗂️ AD_HUB]] · [[🗺️ 00_Exam_Workflow]]

> [!info]- 📖 How to use this tracker (expand)
> 
> - **Tick as you go** — each `☐` is a live checkbox in Obsidian.
> - **Order:** warm up on Easy → drill the 🏰 **AD block** hard (your gap) → run **PG Practice** reps in parallel → finish with Challenge boxes.
> - **Write every box up** in its own note while it's fresh — exam reps = report reps.
> - This is a _curated starting set_, not the whole sheet. Sync new boxes from the live list below.
> - 💡 Install the **Dataview** plugin if you want auto progress counts; otherwise tally by eye.

> [!tip] 🏷️ Legend  
> **Platform:** `HTB` Hack The Box · `PG` Proving Grounds Practice · `VH` VulnHub  
> **OS:** 🐧 Linux · 🪟 Windows · 🏰 Active Directory · 👾 BSD/other  
> **Difficulty:** 🟢 Easy · 🟡 Medium · 🔴 Hard

> [!abstract] 🔗 Live source of truth Full, always-updated list → **NetSecFocus Trophy Room**: `docs.google.com/spreadsheets/d/1dwSMIAPIam0PuRBkCiDI88pU3yzrqqHkDtBngUHNCw8` Difficulty-ordered PDF + tracker → `github.com/Shellshock9001/Tjs-Nulls-OSCP-list...`

---

## 🟢 TIER 1 — WARM-UP (Easy)

_Build the flag-hunting + reporting rhythm. Aim to clear ~12–15 of these fast._

- [ ] 🐧 **Lame** · HTB
- [ ] 🪟 **Legacy** · HTB
- [ ] 🪟 **Devel** · HTB
- [ ] 🪟 **Blue** · HTB
- [ ] 🪟 **Jerry** · HTB
- [ ] 🪟 **Granny** · HTB
- [ ] 🪟 **Grandpa** · HTB
- [ ] 🪟 **Optimum** · HTB
- [ ] 🪟 **Bounty** · HTB
- [ ] 🪟 **Netmon** · HTB
- [ ] 🐧 **Bashed** · HTB
- [ ] 🐧 **Nibbles** · HTB
- [ ] 🐧 **Shocker** · HTB
- [ ] 🐧 **Beep** · HTB
- [ ] 🐧 **Valentine** · HTB
- [ ] 🐧 **Cronos** · HTB
- [ ] 🐧 **Nineveh** · HTB
- [ ] 🐧 **SolidState** · HTB
- [ ] 👾 **Sense** · HTB
- [ ] 🐧 **OpenAdmin** · HTB
- [ ] 🐧 **Traceback** · HTB
- [ ] 🐧 **Postman** · HTB
- [ ] 🐧 **Traverxec** · HTB
- [ ] 🐧 **Irked** · HTB
- [ ] 🐧 **FriendZone** · HTB
- [ ] 🐧 **Writeup** · HTB

---

## 🟡 TIER 2 — CORE (Medium)

_The meat of OSCP prep — pivoting, chained web exploits, tougher privesc._

- [ ] 🐧 **Mango** · HTB
- [ ] 🐧 **Jarvis** · HTB
- [ ] 🐧 **Networked** · HTB
- [ ] 🐧 **SwagShop** · HTB
- [ ] 🐧 **Node** · HTB
- [ ] 👾 **Poison** · HTB
- [ ] 🐧 **TartarSauce** · HTB
- [ ] 🐧 **Magic** · HTB
- [ ] 🐧 **Admirer** · HTB
- [ ] 🐧 **Cache** · HTB
- [ ] 🐧 **Blocky** · HTB
- [ ] 🐧 **Popcorn** · HTB
- [ ] 🪟 **Querier** · HTB
- [ ] 🪟 **Bart** · HTB
- [ ] 🪟 **Jeeves** · HTB
- [ ] 🪟 **Bastion** · HTB
- [ ] 🪟 **Access** · HTB
- [ ] 🪟 **Worker** · HTB _(Azure DevOps)_

---

## 🏰 TIER 3 — ACTIVE DIRECTORY (your priority)

_The gap standalone PG Practice left you. Work these in order — they teach the full domain kill chain._

- [ ] 🏰 **Active** · HTB _(GPP creds → Kerberoast)_
- [ ] 🏰 **Sauna** · HTB _(AS-REP → autologon → DCSync)_
- [ ] 🏰 **Forest** · HTB _(AS-REP → ACL abuse → DCSync)_
- [ ] 🏰 **Monteverde** · HTB _(Azure AD sync creds)_
- [ ] 🏰 **Resolute** · HTB _(DnsAdmins)_
- [ ] 🏰 **Cascade** · HTB _(LDAP + AD Recycle Bin)_
- [ ] 🏰 **Blackfield** · HTB _(AS-REP → SeBackup → NTDS)_
- [ ] 🏰 **Fuse** · HTB _(print creds → LoadDriver)_
- [ ] 🏰 **Intelligence** · HTB _(gMSA → constrained delegation)_
- [ ] 🏰 **Return** · HTB _(printer creds → Server Operators)_
- [ ] 🏰 **Support** · HTB _(RBCD)_
- [ ] 🏰 **Reel** · HTB _(phishing → AD, harder)_

> [!tip] 🏰 Pair with your notes Run each of these with [[🗂️ AD_HUB]] open — mark owned in [[🩸 12_BloodHound]], and let the reflex tables drive your next move.

---

## 🎯 TIER 4 — PROVING GROUNDS PRACTICE (you paid for this)

_The OSCP-like PG boxes. Run these in parallel with HTB for standalone-box reps._

> [!warning] Verify names against your PG dashboard PG rotates/retires boxes and difficulty is community-voted. Treat this as a strong starter set and cross-check the **Proving Grounds tab** of the live sheet for the current full list.

**🐧 Linux**

- [ ] 🐧 **Twiggy** · PG
- [ ] 🐧 **Peppo** · PG
- [ ] 🐧 **Snookums** · PG
- [ ] 🐧 **ClamAV** · PG
- [ ] 🐧 **Astronaut** · PG
- [ ] 🐧 **Hunit** · PG
- [ ] 🐧 **Blogger** · PG
- [ ] 🐧 **Exfiltrated** · PG
- [ ] 🐧 **Pelican** · PG
- [ ] 🐧 **Payday** · PG
- [ ] 🐧 **Sorcerer** · PG

**🪟 Windows**

- [ ] 🪟 **Algernon** · PG
- [ ] 🪟 **Kevin** · PG
- [ ] 🪟 **BillyBoss** · PG
- [ ] 🪟 **Shenzi** · PG
- [ ] 🪟 **AuthBy** · PG
- [ ] 🪟 **Jacko** · PG
- [ ] 🪟 **Craft** · PG
- [ ] 🏰 **Hutch** · PG _(AD-flavoured)_
- [ ] 🏰 **Heist** · PG _(AD-flavoured)_
- [ ] 🏰 **Vault** · PG _(AD-flavoured)_
- [ ] 🏰 **Resourced** · PG _(AD-flavoured)_
- [ ] 🏰 **Nagoya** · PG _(AD-flavoured)_

---

## 🔴 TIER 5 — CHALLENGE YOURSELF (Hard)

_Only after the above feel routine. These push beyond exam difficulty — good for confidence._

- [ ] 🪟 **Kotarak** · HTB
- [ ] 🏰 **Mantis** · HTB
- [ ] 🏰 **Sizzle** · HTB
- [ ] 🏰 **Multimaster** · HTB
- [ ] 🐧 **Brainfuck** · HTB
- [ ] 🐧 **Falafel** · HTB

---

## 🧱 FUNDAMENTALS (optional but valuable)

_Buffer-overflow basics aren't a dedicated exam task anymore, but understanding the concept still helps._

- [ ] 🐧 **Brainpan 1** · VH _(classic manual BOF)_
- [ ] 🐧 **Tr0ll 1** · VH
- [ ] 🐧 **Tr0ll 2** · VH

---

> [!warning] ⚖️ Reality check This list **does not guarantee a pass** — it builds methodology. Clear boxes _without_ walkthroughs for the last stretch, write every one up, and time-box like it's the real exam. → [[🗺️ 00_Exam_Workflow]] · [[🆘 05_WHEN_STUCK]]

> [!success] 🏁 Milestones
> 
> - [ ] Cleared 10+ Easy boxes
> - [ ] Cleared all 🏰 AD boxes in Tier 3
> - [ ] Cleared 15+ PG Practice boxes
> - [ ] Did a full AEN / mock-exam run end to end
> - [ ] Report template polished and ready → [[🗂️ REPORT_HUB]]

---

> [!INFO] 🗂️ Navigation Section hub → [[🗂️ START_HUB]] · Related → [[🗂️ AD_HUB]] · [[🗂️ WINPE_HUB]] · [[🗺️ 00_Exam_Workflow]] · [[🗂️ REPORT_HUB]] · Home → [[README]]