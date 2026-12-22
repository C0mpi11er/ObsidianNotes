# Web Fuzzing Cheat Sheet
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ WEB_HUB]]

## 1. Fuzzing vs. Brute-Forcing
| Feature | Brute-Forcing | Fuzzing |
| :--- | :--- | :--- |
| **Goal** | Guess a specific, known value (e.g., password, ID). | Discover hidden resources, vulnerabilities, or unexpected behaviors. |
| **Method** | Exhaustive, systematic trial of all combinations. | Injecting varied, unexpected, or malformed data dynamically. |
| **Tools** | Hydra, John the Ripper, Hashcat. | ffuf, gobuster, wenum, feroxbuster. |

## 2. Recursive Fuzzing
Automatically explores nested directories. When a directory is found, the tool adds it to a queue and fuzzes inside it.

**Key `ffuf` Flags for Recursion:**
- `-recursion`: Enables recursive scanning of discovered directories.
- `-recursion-depth 2`: Limits scanning to 2 levels deep (prevents endless loops).
- `-ic`: Ignores comments (lines starting with `#`) in wordlists.
- `-rate 500`: Limits requests to 500 per second (prevents server overload).
- `-timeout 10`: Sets a 10-second timeout per request.

**Example Recursive Command:**
```bash
ffuf -w /usr/share/seclists/Discovery/Web-Content/DirBuster-2007_directory-list-2.3-medium.txt -ic -u http://IP:PORT/FUZZ -e .html -recursion -recursion-depth 2 -rate 500
```

## 3. Essential SecLists Wordlists
Located in `/usr/share/seclists/Discovery/Web-Content/` (or `SecLists/` depending on distro).
- `common.txt`: Best starting point. Broad range of common files/directories.
- `directory-list-2.3-medium.txt`: Deeper dive specifically for directory names.
- `raft-large-directories.txt`: Massive collection for thorough campaigns.
- `big.txt`: Huge list of both files and directories. Casts the widest net.

## 4. Tooling Quick Reference

### ffuf (Fuzz Faster U Fool)
*Best for: Speed, flexibility, and advanced filtering.*
```bash
# Basic directory fuzzing
ffuf -u http://target.com/FUZZ -w wordlist.txt

# Ignore wordlist comments and colorize output
ffuf -u http://target.com/FUZZ -w wordlist.txt -ic -c

# Filter by specific status code (e.g., only show 200 OK)
ffuf -u http://target.com/FUZZ -w wordlist.txt -mc 200

# Filter by matching a specific word in the response
ffuf -u http://target.com/FUZZ -w wordlist.txt -mr "Welcome"

# Add extensions to every wordlist entry
ffuf -u http://target.com/FUZZ -w wordlist.txt -e .php,.html,.bak

# Use a proxy (e.g., Burp Suite)
ffuf -u http://target.com/FUZZ -w wordlist.txt -x http://127.0.0.1:8080

# Set thread count (default is usually 40)
ffuf -u http://target.com/FUZZ -w wordlist.txt -t 50
```

### gobuster
*Best for: Simple syntax, DNS subdomain enumeration.*
```bash
# Directory fuzzing
gobuster dir -u http://target.com -w wordlist.txt

# Directory fuzzing with extensions
gobuster dir -u http://target.com -w wordlist.txt -x .php,.html

# Filter by status code
gobuster dir -u http://target.com -w wordlist.txt -s 200

# Save output to a file
gobuster dir -u http://target.com -w wordlist.txt -o results.txt

# DNS Subdomain fuzzing (show IPs)
gobuster dns -d target.com -w subdomains.txt -i
```

### wenum (Wfuzz Fork)
*Best for: Complex parameter, POST data, and header fuzzing.*
```bash
# Basic fuzzing, hide 404 responses
wenum -c -w wordlist.txt --hc 404 -u http://target.com/FUZZ

# Fuzz POST data (login form)
wenum -c -w wordlist.txt -d 'username=FUZZ&password=secret' -u http://target.com/login

# Fuzz with a specific cookie
wenum -c -w wordlist.txt -b 'session=12345' -u http://target.com/FUZZ

# Add a custom header
wenum -c -w wordlist.txt -H 'User-Agent: Wenum' -u http://target.com/FUZZ

# Fuzz using a specific HTTP method (e.g., PUT)
wenum -c -w wordlist.txt -X PUT -u http://target.com/FUZZ

# Filter by response size (e.g., hide responses that are 50 bytes)
wenum -c -w wordlist.txt --hs 50 -u http://target.com/FUZZ
```

### feroxbuster
*Best for: Built-in, high-performance recursive scanning (written in Rust).*
```bash
# Basic recursive fuzzing
feroxbuster -u http://target.com -w wordlist.txt

# Exclude 404 responses
feroxbuster -u http://target.com -w wordlist.txt -C 404

# Set max recursion depth
feroxbuster -u http://target.com -w wordlist.txt --depth 3

# Disable recursion entirely
feroxbuster -u http://target.com -w wordlist.txt --no-recursion

# Follow redirects automatically
feroxbuster -u http://target.com -w wordlist.txt --redirect
```

## 5. Web API Fuzzing Quick Tips
- **REST**: Test all HTTP methods (GET, POST, PUT, DELETE). Fuzz JSON inputs. Check for IDOR (Insecure Direct Object Reference) by changing IDs in URLs (e.g., `/api/users/1` to `/api/users/2`).
- **SOAP**: Analyze the `.wsdl` file first. Fuzz XML payloads for XML Injection (XXE). Check SOAP headers and fault messages for information leakage.
- **GraphQL**: Check if Introspection is enabled (allows you to map the entire API schema). Test for deeply nested queries (DoS risk) and fuzz mutations (data alteration).

## 6. Helpful Miscellaneous Commands
```bash
# Add a local DNS entry to /etc/hosts
sudo sh -c 'echo "SERVER_IP academy.htb" >> /etc/hosts'

# Generate a numerical wordlist (1 to 1000) for ID fuzzing
for i in $(seq 1 1000); do echo $i >> ids.txt; done

# Send a manual POST request with curl (useful for testing before automating)
curl http://admin.academy.htb:PORT/admin/admin.php -X POST -d 'id=key' -H 'Content-Type: application/x-www-form-urlencoded'
```

---

Let me know if you want to expand on any specific tool's flags, or if you are ready to move on to the next section of your study material!

---
> [!INFO] 🗂️ Navigation
> 🏛️ Home → [[🏛️ HOME]]  ·  [[🗂️ WEB_HUB]]
