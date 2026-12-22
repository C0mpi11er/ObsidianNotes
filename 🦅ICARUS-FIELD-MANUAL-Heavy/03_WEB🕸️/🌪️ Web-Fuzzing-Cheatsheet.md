# 🌪️ WEB FUZZING — CHEAT SHEET
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WEB_HUB]]

> [!TLDR]
> **Throw a wordlist at a web app and watch what sticks.** Fuzzing discovers hidden directories, files, parameters, vhosts and endpoints by hammering inputs and reading the responses. Match/filter on status, size, words or lines to separate signal from noise.
> 🗂️ Section hub → [[🗂️ WEB_HUB]]  ·  Deep note → [[🌪️ 18Web_Application_Attacks_Fuff]]

---

## 🎯 THE FUZZING LOOP
`PICK WORDLIST → set FUZZ keyword → fire → FILTER the noise → recurse into hits → repeat deeper`

> [!tip] The `FUZZ` keyword
> Put the literal word **`FUZZ`** wherever you want values injected — path, extension, parameter, Host header, even POST body. The fuzzer swaps each wordlist line into that spot.

---

## 🔁 RECURSIVE FUZZING (ffuf)

> [!example] Auto-dive into nested directories
> When a hit is itself a directory, recursion queues a fresh fuzz job inside it — so `/admin` found at the root automatically becomes `/admin/FUZZ`, and so on down the tree until the depth limit.

```bash
# Recurse into every directory it finds, ignoring wordlist comments, verbose
ffuf -w /usr/share/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt \
     -ic -v -u http://IP:PORT/FUZZ -e .html -recursion

# Bound it so you don't hammer the box: 2 levels deep, 500 req/sec
ffuf -w /usr/share/seclists/Discovery/Web-Content/directory-list-2.3-medium.txt \
     -ic -u http://IP:PORT/FUZZ -e .html -recursion -recursion-depth 2 -rate 500
```

| Flag | What it does |
| :--- | :--- |
| `-recursion` | Fuzz discovered directories automatically |
| `-recursion-depth N` | Cap how many levels deep it goes |
| `-ic` | Ignore comment lines (`#`) in the wordlist |
| `-rate N` | Cap requests/sec — be kind to the target |
| `-e .php,.html` | Append extensions to each word |

> [!warning] Be responsible
> Recursion + a big wordlist = a flood of requests that can knock a box over or trip WAF/IPS. Throttle with `-rate`, cap with `-recursion-depth`, and set `-timeout` so it doesn't hang on dead hosts.

---

## ⚡ ffuf — CORE COMMANDS

| Command | Use |
| :--- | :--- |
| `ffuf -u http://host/FUZZ -w wl.txt` | Basic directory/file fuzz |
| `ffuf ... -ic` | Ignore comments in the wordlist |
| `ffuf ... -c` | Colorize output |
| `ffuf ... -e .php,.html` | Add extensions per word |
| `ffuf ... -t 50` | 50 threads (faster) |
| `ffuf ... -mc 200` | **Match** only these status codes |
| `ffuf ... -mr "Welcome"` | Match a regex in the body |
| `ffuf ... -fc 403` | **Filter out** these status codes |
| `ffuf ... -fs 0` | Filter out responses of this size |
| `ffuf ... -x http://127.0.0.1:8080` | Route through a proxy (Burp) |

> [!tip] Match (`-m*`) vs Filter (`-f*`)
> `-mc/-ms/-mw/-ml` keep only what matches; `-fc/-fs/-fw/-fl` drop what matches. Start broad, then **filter the dominant junk size** (e.g. `-fs <size of the 404 page>`) to reveal the real hits.

---

## 🧰 OTHER FUZZERS

### gobuster
| Command | Use |
| :--- | :--- |
| `gobuster dir -u http://host -w wl.txt` | Directory fuzzing |
| `gobuster dir -u http://host -w wl.txt -x .php,.html` | With extensions |
| `gobuster dir ... -s 200` | Filter by status code |
| `gobuster dir ... -t 50` | 50 threads |
| `gobuster dir ... -o out.txt` | Save results |
| `gobuster dns -d host -w subs.txt` | Subdomain brute force |
| `gobuster dns -d host -w subs.txt -i` | Show resolved IPs |

### feroxbuster (recursion-first)
| Command | Use |
| :--- | :--- |
| `feroxbuster -u http://host -w wl.txt` | Basic fuzz (recurses by default) |
| `feroxbuster ... -x php,html` | Include extensions |
| `feroxbuster ... -C 404` | Exclude a status code |
| `feroxbuster ... --depth 3` | Max recursion depth |
| `feroxbuster ... --no-recursion` | Turn recursion off |
| `feroxbuster ... --redirect` | Follow redirects |
| `feroxbuster ... -o out.txt` | Save output |

### wenum (wfuzz fork)
| Command | Use |
| :--- | :--- |
| `wenum -c -w wl.txt --hc 404 -u http://host/FUZZ` | Fuzz, hide 404s |
| `wenum ... -d 'username=FUZZ&password=secret' -u .../login` | Fuzz POST data |
| `wenum ... -b 'session=12345' -u .../FUZZ` | Send a cookie |
| `wenum ... -H 'User-Agent: x' -u .../FUZZ` | Custom header |
| `wenum ... -X PUT -u .../FUZZ` | Fuzz a specific method |
| `wenum ... --hs 50 -u .../FUZZ` | Hide responses by size |

---

## 📚 WORDLISTS (SecLists)

| Path | When |
| :--- | :--- |
| `.../Web-Content/common.txt` | Fast first pass, high-value hits |
| `.../Web-Content/directory-list-2.3-medium.txt` | Deeper directory dig |
| `.../Web-Content/raft-large-directories.txt` | Thorough directory sweep |
| `.../Web-Content/big.txt` | Wide net: dirs + files |
| `.../DNS/subdomains-top1million-*.txt` | Subdomain/vhost fuzzing |

> [!note] Wordlist strategy
> Start small (`common.txt`) for quick wins, escalate to medium/large only if needed. Combine lists for breadth, and **customize** with words specific to the target's stack. Bigger list = slower + noisier, so scale deliberately.

---

## 🧪 BEYOND DIRECTORIES

> [!example] What else to fuzz
> - **Extensions:** `-u http://host/indexFUZZ -w extensions.txt`
> - **Parameters (GET):** `-u 'http://host/page?FUZZ=val'`
> - **Parameter values / IDs:** generate a range → `for i in $(seq 1 1000); do echo $i; done > ids.txt`
> - **Virtual hosts:** `-u http://host/ -H "Host: FUZZ.host"` then filter the default-response size
> - **POST data / logins:** fuzz the body with `-d` / `--data`

---

## 🔌 API FUZZING (quick hits)

> [!info] REST
> Test **every** HTTP method (GET/POST/PUT/DELETE) — bugs hide in the ones devs forgot to lock. Fuzz input fields with wrong types/formats, read error messages for info disclosure, probe authN/authZ, and check rate limits.

> [!info] SOAP
> Pull the **WSDL** to learn operations and inputs. Fuzz XML against the schema, test for XML injection, poke SOAP headers and WS-Security config, and read SOAP fault messages for leakage.

> [!info] GraphQL
> Abuse **introspection** to dump the schema, then test deeply nested/complex queries (DoS), fuzz argument types, try aliasing/batching for leakage, and verify authz per query. Mutations change data — test their input validation hard. → `03_WEB🕸️/GraphQl`

---

## 🧷 HANDY
```bash
# Local DNS entry so vhosts resolve
sudo sh -c 'echo "SERVER_IP academy.htb" >> /etc/hosts'
# Numeric ID wordlist
for i in $(seq 1 1000); do echo $i >> ids.txt; done
```

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ WEB_HUB]]  ·  Related → [[🌪️ 18Web_Application_Attacks_Fuff]] · [[🕵️ 01_Information_Gathering]] · [[🌐 15_HTTP]]  ·  Home → [[README]]
