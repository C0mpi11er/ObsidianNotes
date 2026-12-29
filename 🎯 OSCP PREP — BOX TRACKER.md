

> 🏛️ [[🏛️ HOME]]

> [!TLDR] Your personal, tickable OSCP practice tracker — no more digging through a Google Sheet. Merged & curated from **TJ Null's NetSecFocus Trophy Room** _and_ the **LainKusanagi OSCP-like list**, grouped by difficulty, OS-tagged, with Active Directory flagged (your priority). **Click a box in reading/live-preview mode to mark it done.** ✅ 🗂️ Section hub → [[🗂️ START_HUB]] · Related → [[🗂️ AD_HUB]] · [[🗺️ 00_Exam_Workflow]]

> [!info]- 📖 How to use this tracker (expand)
> 
> - **Tick as you go** — each `☐` is a live checkbox in Obsidian.
> - **Order:** warm up on Easy → drill the 🏰 **AD block** hard (your gap) → run **PG Practice** reps in parallel (this is the backbone — most passers clear 40–70 PG boxes) → finish with Challenge boxes.
> - **Write every box up** in its own note while it's fresh — exam reps = report reps.
> - **PG is the priority platform** (you paid for it and it's closest to exam methodology). HTB is kept for the concepts PG rarely teaches — **SNMP, KeePass, and full AD kill chains**.
> - This set **merges both lists**; where a box appears on both, it's a strong signal to prioritise it.
> - 💡 Install the **Dataview** plugin if you want auto progress counts; otherwise tally by eye.

> [!tip] 🏷️ Legend  
> **Platform:** `HTB` Hack The Box · `PG` Proving Grounds Practice · `VH` VulnHub  
> **OS:** 🐧 Linux · 🪟 Windows · 🏰 Active Directory · 👾 BSD/other  
> **Difficulty:** 🟢 Easy · 🟡 Medium · 🔴 Hard · ⚫ Insane

> [!abstract] 🔗 Live sources of truth
> 
> - **TJ Null — NetSecFocus Trophy Room**: `docs.google.com/spreadsheets/d/1dwSMIAPIam0PuRBkCiDI88pU3yzrqqHkDtBngUHNCw8`
> - **LainKusanagi — OSCP-like machines**: `docs.google.com/spreadsheets/d/18weuz_Eeynr6sXFQ87Cd5F0slOj9Z6rt`
> - Difficulty-ordered PDF + tracker (Shellshock9001): `github.com/Shellshock9001/Tjs-Nulls-OSCP-list...`
> - Combined study tracker w/ difficulty (Obeyeater): `docs.google.com/spreadsheets/d/1nzEN0G6GzneWCfs6qte6Qqv-i8cV_j6po-tFlZAOx1k`

---

## 🟢 TIER 1 — WARM-UP (Easy HTB)

_Build the flag-hunting + reporting rhythm. Aim to clear ~15 of these fast._

**🐧 Linux**

- [ ] 🐧 **Lame** · HTB
- [ ] 🐧 **Bashed** · HTB
- [ ] 🐧 **Nibbles** · HTB
- [ ] 🐧 **Shocker** · HTB
- [ ] 🐧 **Beep** · HTB
- [ ] 🐧 **Valentine** · HTB
- [ ] 🐧 **Cronos** · HTB
- [ ] 🐧 **Nineveh** · HTB
- [ ] 🐧 **SolidState** · HTB
- [ ] 🐧 **OpenAdmin** · HTB
- [ ] 🐧 **Traceback** · HTB
- [ ] 🐧 **Postman** · HTB _(Redis → SSH key → webmin privesc)_
- [ ] 🐧 **Traverxec** · HTB
- [ ] 🐧 **Irked** · HTB
- [ ] 🐧 **FriendZone** · HTB
- [ ] 🐧 **Writeup** · HTB
- [ ] 🐧 **Networked** · HTB
- [ ] 🐧 **Mirai** · HTB
- [ ] 🐧 **Knife** · HTB
- [ ] 🐧 **Armageddon** · HTB
- [ ] 🐧 **ScriptKiddie** · HTB
- [ ] 🐧 **Previse** · HTB
- [ ] 🐧 **Horizontall** · HTB
- [ ] 🐧 **Tabby** · HTB
- [ ] 🐧 **Blocky** · HTB
- [ ] 🐧 **Blunder** · HTB
- [ ] 🐧 **Delivery** · HTB
- [ ] 🐧 **Doctor** · HTB
- [ ] 🐧 **Frolic** · HTB
- [ ] 🐧 **SwagShop** · HTB

**🪟 Windows**

- [ ] 🪟 **Legacy** · HTB
- [ ] 🪟 **Devel** · HTB
- [ ] 🪟 **Blue** · HTB
- [ ] 🪟 **Jerry** · HTB
- [ ] 🪟 **Granny** · HTB
- [ ] 🪟 **Grandpa** · HTB
- [ ] 🪟 **Optimum** · HTB
- [ ] 🪟 **Bounty** · HTB
- [ ] 🪟 **Netmon** · HTB _(SNMP → PRTG — rare concept, do it)_
- [ ] 🪟 **Love** · HTB
- [ ] 🪟 **Omni** · HTB _(Windows IoT)_
- [ ] 🪟 **Remote** · HTB
- [ ] 🪟 **Support** · HTB _(also an AD box — see Tier 3)_

**👾 Other (BSD / Solaris)**

- [ ] 👾 **Sense** · HTB _(FreeBSD)_
- [ ] 👾 **Luanne** · HTB _(NetBSD)_
- [ ] 👾 **Sunday** · HTB _(Solaris)_

---

## 🟡 TIER 2 — CORE (Medium HTB)

_The meat of OSCP prep — pivoting, chained web exploits, tougher privesc._

**🐧 Linux**

- [ ] 🐧 **Mango** · HTB
- [ ] 🐧 **Jarvis** · HTB
- [ ] 🐧 **Magic** · HTB
- [ ] 🐧 **Admirer** · HTB
- [ ] 🐧 **Cache** · HTB
- [ ] 🐧 **Popcorn** · HTB
- [ ] 🐧 **TartarSauce** · HTB
- [ ] 🐧 **Node** · HTB
- [ ] 🐧 **Haircut** · HTB
- [ ] 🐧 **Forge** · HTB
- [ ] 🐧 **Ophiuchi** · HTB
- [ ] 🐧 **Passage** · HTB
- [ ] 🐧 **Pit** · HTB _(SNMP → Centos Web Panel)_
- [ ] 🐧 **Ready** · HTB _(GitLab → Docker escape)_
- [ ] 🐧 **Seal** · HTB
- [ ] 🐧 **Shibboleth** · HTB
- [ ] 🐧 **SneakyMailer** · HTB
- [ ] 🐧 **Writer** · HTB

**🪟 Windows**

- [ ] 🪟 **Querier** · HTB
- [ ] 🪟 **Bart** · HTB
- [ ] 🪟 **Jeeves** · HTB
- [ ] 🪟 **Bastion** · HTB
- [ ] 🪟 **Access** · HTB
- [ ] 🪟 **Worker** · HTB _(Azure DevOps)_
- [ ] 🪟 **Bastard** · HTB
- [ ] 🪟 **Chatterbox** · HTB
- [ ] 🪟 **SecNotes** · HTB _(KeePass-adjacent / 2nd-order — rare concept)_
- [ ] 🪟 **Silo** · HTB _(Oracle DB)_

👾 **Poison** · HTB _(FreeBSD)_ — [ ]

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

> [!tip] 🏰 Pair with your notes Run each of these with [[🗂️ AD_HUB]] open — mark owned in [[🩸 12_BloodHound]], and let the reflex tables drive your next move. **Then** drill the AD-flavoured PG boxes in Tier 4 for the OffSec-style assumed-breach reps.

---

## 🎯 TIER 4 — PROVING GROUNDS PRACTICE (your backbone)

_The OSCP-like PG boxes — merged from TJ Null + LainKusanagi. This is where most of your reps should go. Run in parallel with HTB._

> [!warning] Verify names against your PG dashboard PG rotates/retires boxes and difficulty is community-voted. Treat this as a strong merged starter set and cross-check the **Proving Grounds tab** of both live sheets for the current full list.

### 🐧 Linux

_Roughly easy → hard. Clear the top block with no help before moving on._

- [x] 🐧 **Twiggy** · PG
- [x] 🐧 **Hub** · PG
- [x] 🐧 **Levram** · PG
- [x] 🐧 **Crane** · PG
- [x] 🐧 **pyLoader** · PG
- [x] 🐧 **Law** · PG
- [x] 🐧 **Plum** · PG
- [x] 🐧 **BullyBox** · PG
- [ ] 🐧 **Image** · PG
- [ ] 🐧 **Ochima** · PG
- [ ] 🐧 **ZenPhoto** · PG
- [ ] 🐧 **Extplorer** · PG
- [ ] 🐧 **Sorcerer** · PG
- [ ] 🐧 **Quackerjack** · PG
- [ ] 🐧 **MZEEAV** · PG
- [ ] 🐧 **Confusion** · PG
- [ ] 🐧 **PC** · PG
- [ ] 🐧 **RubyDome** · PG
- [ ] 🐧 **Exfiltrated** · PG
- [ ] 🐧 **Wombo** · PG
- [ ] 🐧 **Flimsy** · PG
- [ ] 🐧 **Hetemit** · PG
- [ ] 🐧 **Astronaut** · PG
- [ ] 🐧 **Cockpit** · PG
- [ ] 🐧 **Flu** · PG
- [ ] 🐧 **Dibble** · PG
- [ ] 🐧 **Payday** · PG
- [ ] 🐧 **Nibbles** · PG
- [ ] 🐧 **ClamAV** · PG
- [ ] 🐧 **Snookums** · PG
- [ ] 🐧 **Zino** · PG
- [ ] 🐧 **Walla** · PG
- [ ] 🐧 **Pelican** · PG
- [ ] 🐧 **Blackgate** · PG
- [ ] 🐧 **Muddy** · PG
- [ ] 🐧 **Scrutiny** · PG
- [ ] 🐧 **Pipe** · PG
- [ ] 🐧 **Fail** · PG
- [ ] 🐧 **Groove** · PG
- [ ] 🐧 **Fired** · PG
- [ ] 🐧 **Markers** · PG
- [ ] 🐧 **Pebbles** · PG
- [ ] 🐧 **Nukem** · PG
- [ ] 🐧 **Lavita** · PG
- [ ] 🐧 **BackupBuddy** · PG
- [ ] 🐧 **XposedAPI** · PG
- [ ] 🐧 **ProStore** · PG
- [ ] 🐧 **Boolean** · PG
- [ ] 🐧 **Codo** · PG
- [ ] 🐧 **Press** · PG
- [ ] 🐧 **Banzai** · PG
- [ ] 🐧 **Hunit** · PG
- [ ] 🐧 **Blogger** · PG
- [ ] 🔴 🐧 **Peppo** · PG _(ident enum → weak SSH cred → rbash escape → docker/PwnKit — NOT a brute-force box)_
- [ ] 🔴 🐧 **Postfish** · PG
- [ ] 🔴 🐧 **Sybaris** · PG
- [ ] 🔴 🐧 **Malbec** · PG
- [ ] 🔴 🐧 **Cassios** · PG
- [ ] 🔴 🐧 **Mantis** · PG
- [ ] 🔴 🐧 **Bottleup** · PG
- [ ] 🔴 🐧 **Lunar** · PG
- [ ] 🔴 🐧 **Clue** · PG
- [ ] 🔴 🐧 **Zipper** · PG
- [ ] 🔴 🐧 **Thor** · PG
- [ ] 🔴 🐧 **Rookie** · PG

### 🪟 Windows

- [ ] 🪟 **Algernon** · PG
- [ ] 🪟 **Slort** · PG
- [ ] 🪟 **AuthBy** · PG
- [ ] 🪟 **Nickel** · PG
- [ ] 🪟 **BillyBoss** · PG
- [ ] 🪟 **Squid** · PG
- [ ] 🪟 **Shenzi** · PG
- [ ] 🪟 **Jacko** · PG
- [ ] 🪟 **Medjed** · PG
- [ ] 🪟 **DVR4** · PG
- [ ] 🪟 **Butch** · PG
- [ ] 🪟 **Hepet** · PG
- [ ] 🪟 **Kevin** · PG
- [ ] 🪟 **MeatHead** · PG
- [ ] 🪟 **UT99** · PG
- [ ] 🪟 **Metallus** · PG
- [ ] 🪟 **Helpdesk** · PG
- [ ] 🪟 **Symbolic** · PG
- [ ] 🪟 **Craft2** · PG _(do Craft2, skip Craft)_

### 🏰 Active Directory–flavoured (OffSec style)

- [x] 🏰 **Hutch** · PG
- [ ] 🏰 **Heist** · PG
- [ ] 🏰 **Vault** · PG
- [ ] 🏰 **Resourced** · PG
- [ ] 🏰 **Nagoya** · PG
- [ ] 🏰 **Access** · PG

---

## 🔴 TIER 5 — CHALLENGE YOURSELF (Hard / Insane HTB)

_Only after the above feel routine. These push beyond exam difficulty — great for confidence and for the rare-concept reps PG misses._

**🐧 Linux**

- [ ] 🔴 🐧 **Brainfuck** · HTB _(⚫ Insane — crypto)_
- [ ] 🔴 🐧 **Falafel** · HTB
- [ ] 🔴 🐧 **Kotarak** · HTB
- [ ] 🔴 🐧 **Monitors** · HTB
- [ ] 🔴 🐧 **DevOops** · HTB
- [ ] 🔴 🐧 **Book** · HTB
- [ ] 🔴 🐧 **Dynstr** · HTB
- [ ] 🔴 🐧 **Pikaboo** · HTB
- [ ] 🔴 🐧 **Quick** · HTB

**🪟 Windows**

- [ ] 🔴 🪟 **Kotarak** · HTB
- [ ] 🔴 🪟 **Conceal** · HTB
- [ ] 🔴 🪟 **Object** · HTB _(Jenkins + AD)_
- [ ] 🔴 🪟 **Tally** · HTB _(SharePoint + MSSQL — KeePass concept)_
- [ ] 🔴 🪟 **Blackfield** · HTB
- [ ] 🔴 🪟 **Control** · HTB
- [ ] 🔴 🪟 **Breadcrumbs** · HTB
- [ ] ⚫ 🪟 **Sizzle** · HTB _(full AD chain)_
- [ ] ⚫ 🪟 **Sniper** · HTB
- [ ] ⚫ 🪟 **Pivotapi** · HTB _(pivoting + AD)_
- [ ] ⚫ 🪟 **APT** · HTB
- [ ] ⚫ 🪟 **Bankrobber** · HTB

**🏰 Harder AD**

- [ ] 🏰 **Mantis** · HTB
- [ ] 🏰 **Multimaster** · HTB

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
> - [ ] Cleared 15+ Easy boxes
> - [ ] Cleared all 🏰 AD boxes in Tier 3
> - [ ] Cleared 40+ PG Practice boxes _(passer sweet-spot is 40–70)_
> - [ ] Cleared the PG 🏰 AD-flavoured block
> - [ ] Did a full AEN / mock-exam run end to end
> - [ ] Report template polished and ready → [[🗂️ REPORT_HUB]]

---

> [!INFO] 🗂️ Navigation Section hub → [[🗂️ START_HUB]] · Related → [[🗂️ AD_HUB]] · [[🗂️ WINPE_HUB]] · [[🗺️ 00_Exam_Workflow]] · [[🗂️ REPORT_HUB]] · Home → [[README]]