
> 🏛️ [[🏛️ HOME]] · [[🗂️ QREF_HUB]]
:
> [!TLDR]  
> **WHEN:** You've looted a `.db` / `.sqlite` / `.sqlite3` file, or need a quick local DB.  
> **FLOW:** OPEN → `.tables` → `.schema` → `SELECT` the juice → `.dump`/export  
> **GOAL:** Read every table fast; pull creds, tokens, config, history.

> [!oracle] Why it matters on engagements SQLite is _everywhere_ on disk — pgAdmin (`pgadmin4.db`), browsers (Firefox `logins.json`+`key4.db`, Chrome `Login Data`/`Cookies`/`History`), mobile apps, Signal, lots of web apps. Hunt these during post-ex: `find / -name '*.sqlite*' 2>/dev/null`.

---

## 🚪 01 — OPEN / INVOKE

```bash
sqlite3 app.db                 # open a database file
sqlite3                        # scratch in-memory DB (no file)
sqlite3 app.db ".tables"       # run one command and exit
sqlite3 app.db "SELECT * FROM users;"
sqlite3 -readonly app.db       # don't risk modifying evidence
sqlite3 -line app.db "..."     # one column per line output
file suspicious.db             # confirm it IS sqlite ("SQLite 3.x database")
```

## 🔎 02 — EXPLORE (dot-commands)

```text
.tables                 list all tables
.schema                 full CREATE statements for everything
.schema <table>         schema for one table
.databases              attached databases + file paths
.indexes [table]        list indexes
.fullschema             schema + sqlite_stat tables
.dump                   dump the WHOLE db as SQL (great for grep/exfil)
.dump <table>           dump one table as SQL
.read script.sql        run SQL from a file
.help                   list all dot-commands
.quit  (or .exit)       leave
```

## 🖥️ 03 — OUTPUT FORMATTING

```text
.headers on             show column names
.mode column            aligned columns   (also: list, csv, line, table, json, html, markdown, box, insert)
.mode box               pretty bordered table
.mode json              JSON output
.width 20 40            set column widths
.nullvalue NULL         how NULLs print
.output results.txt     redirect output to a file  (.output stdout to reset)
.once out.csv           send just the NEXT query to a file
```

> [!tip] Fast readable dump:
> 
> ```
> .headers on
> .mode box
> SELECT * FROM users;
> ```

## 📤 04 — IMPORT / EXPORT / BACKUP

```text
.mode csv
.import data.csv tablename      import CSV into a table
.output dump.sql
.dump                           export whole DB to SQL
.output table.csv               (with .mode csv) export a query to CSV
.backup backup.db               hot online backup of the DB
.clone newcopy.db               copy DB to a new file
```

## 🧮 05 — SQL BASICS

```sql
SELECT name FROM sqlite_master WHERE type='table';       -- list tables via SQL
SELECT sql  FROM sqlite_master WHERE name='users';       -- a table's schema via SQL
PRAGMA table_info(users);                                -- columns, types, pk
SELECT * FROM users WHERE username LIKE '%admin%';
SELECT count(*) FROM logs;
SELECT * FROM users ORDER BY id DESC LIMIT 20;
ATTACH DATABASE 'other.db' AS o;  SELECT * FROM o.secrets;
UPDATE users SET password='x' WHERE id=1;                -- (write mode only)
```

## 🕵️ 06 — PENTEST LOOT PATTERNS

```bash
# find SQLite files anywhere
find / -type f \( -name '*.db' -o -name '*.sqlite' -o -name '*.sqlite3' \) 2>/dev/null

# grep a db for secrets without knowing the schema
sqlite3 app.db .dump | grep -iE 'pass|pwd|secret|token|key|hash|cred'

# dump every table's rows quickly
for t in $(sqlite3 app.db ".tables"); do echo "== $t =="; sqlite3 -header -box app.db "SELECT * FROM $t LIMIT 20;"; done
```

> [!forge] High-value targets
> 
> - **pgAdmin:** `pgadmin4.db` → `SELECT * FROM user;` / saved server passwords
> - **Firefox:** `key4.db` + `logins.json` → decrypt with `firefox_decrypt.py`
> - **Chrome/Chromium:** `Login Data`, `Cookies`, `History` (values are DPAPI/keyring-encrypted)
> - **Web apps:** `database.sqlite`, `db.sqlite3` (Django) → users/sessions/API keys

> [!labyrinth] SQLi angle On a SQLite-backed web app, enumerate via injection: `sqlite_version()`, and dump schema from `sqlite_master` (`SELECT group_concat(sql) FROM sqlite_master`). → [[💉 11_SQL_Injection]]

---

## 🗺️ QUICK RECALL

```text
sqlite3 f.db  →  .tables  →  .schema <t>  →  .headers on; .mode box  →  SELECT *
loot:  find *.sqlite*  |  .dump | grep -i pass  |  attach & read
```

---

> [!INFO] 🗂️ Navigation 🏛️ Home → [[🏛️ HOME]] · Section hub → [[🗂️ QREF_HUB]] · Related → [[💊 Pillaging]] · [[💉 11_SQL_Injection]]